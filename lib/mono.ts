import "server-only";

import { createPublicKey, verify } from "node:crypto";
import { readProducts } from "@/lib/commerce-json";
import { certificateFromSlug, isLegacyCertificateSlug } from "@/lib/certificate-products";
import { splitVolumeSlug, resolveVolume } from "@/lib/product-volumes";
import { getProductPricing } from "@/lib/product-pricing";
import { ONE_UAH_TEST_PRODUCT_SLUG, withOneUahTestProduct } from "@/lib/payment-test-product";

const MONO_API = "https://api.monobank.ua";
export const SITE_URL = process.env.SITE_URL || "https://reset-clinic-shop.vercel.app";

export type CheckoutCartItem = { slug: string; qty: number };

export type NormalizedCheckoutItem = {
  productId: string;
  slug: string;
  name: string;
  sku: string | null;
  qty: number;
  unitAmount: number;
  totalAmount: number;
  /** Product catalog media, never supplied by the customer. */
  imageUrl: string | null;
};

/**
 * Monobank's basketOrder.icon needs a public, absolute HTTPS image URL.
 * Product media stored under /shop-media/ must be served through /api/media/
 * so the payment provider can fetch it without a browser session.
 * Missing or invalid photos are omitted rather than replaced with unrelated ones.
 */
export function monoProductIcon(source: string | null | undefined): string | undefined {
  if (!source || typeof source !== "string") return undefined;
  let image = source.trim();
  if (!image) return undefined;
  if (image.startsWith("/shop-media/")) {
    image = "/api/media/" + image.slice("/shop-media/".length);
  }
  if (image.startsWith("/") && !image.startsWith("//")) {
    try {
      image = new URL(image, SITE_URL).href;
    } catch {
      return undefined;
    }
  }
  try {
    const url = new URL(image);
    if (url.protocol !== "https:" || url.username || url.password) return undefined;
    const hostname = url.hostname.toLowerCase();
    if (!hostname.includes(".") || hostname === "localhost" ||
        hostname.endsWith(".local") || hostname.endsWith(".internal") ||
        /^\d+\.\d+\.\d+\.\d+$/.test(hostname) ||
        hostname.startsWith("[") || url.port) return undefined;
    return url.href;
  } catch {
    return undefined;
  }
}

export type MonoInvoiceStatus = {
  invoiceId: string;
  status: "created" | "processing" | "hold" | "success" | "failure" | "reversed" | "expired";
  amount: number;
  finalAmount?: number;
  ccy: number;
  reference?: string;
  destination?: string;
  failureReason?: string;
  errCode?: string;
  modifiedDate?: string;
  paymentInfo?: { maskedPan?: string; paymentSystem?: string; paymentMethod?: string };
};

function token() {
  const value = process.env.MONOPAY_TOKEN;
  if (!value) throw new Error("MONOPAY_TOKEN is not configured");
  return value;
}

export async function monoFetch(path: string, init: RequestInit = {}) {
  const headers = new Headers(init.headers);
  headers.set("X-Token", token());
  headers.set("Accept", "application/json");
  if (init.body && !headers.has("Content-Type")) headers.set("Content-Type", "application/json");
  return fetch(`${MONO_API}${path}`, { ...init, headers, cache: "no-store" });
}

export async function normalizeOrder(items: CheckoutCartItem[]) {
  if (!Array.isArray(items) || !items.length) throw new Error("Кошик порожній");
  // Reject abandoned gift-card SKUs before accessing any external product store.
  if (items.some(item => isLegacyCertificateSlug(String(item?.slug || "")))) {
    throw new Error("Сертифікат старого зразка більше недоступний. Видаліть його з кошика та оберіть універсальний сертифікат з актуальним номіналом.");
  }
  // Universal gift certificates have fixed denominations checked on the server,
  // independently of the optional cosmetic products store.
  const needsStore = items.some(item => !certificateFromSlug(String(item?.slug || "")));
  const products = needsStore ? withOneUahTestProduct(await readProducts()) : [];
  const bySlug = new Map(products.filter((item) => item.status === "active").map((item) => [item.slug, item]));
  const merged = new Map<string, number>();
  for (const item of items) {
    const slug = typeof item?.slug === "string" ? item.slug : "";
    if (isLegacyCertificateSlug(slug)) throw new Error("Сертифікат старого зразка більше недоступний. Видаліть його з кошика та оберіть універсальний сертифікат із актуальним номіналом.");
    const base = splitVolumeSlug(slug).base;
    const product = bySlug.get(base);
    if (!slug || (!certificateFromSlug(slug) && (!product || !resolveVolume(product, slug)))) throw new Error("У кошику є недоступний товар");
    const qty = Math.max(1, Math.min(20, Math.trunc(Number(item.qty) || 1)));
    merged.set(slug, Math.min(20, (merged.get(slug) || 0) + qty));
  }
  if (merged.has(ONE_UAH_TEST_PRODUCT_SLUG) &&
      (merged.size!==1 || merged.get(ONE_UAH_TEST_PRODUCT_SLUG)!==1)) {
    throw new Error("Тестовий товар за 1 грн потрібно оплачувати окремо, в кількості 1 шт.");
  }
  const normalized: NormalizedCheckoutItem[] = [];
  for (const [slug, qty] of merged) {
    const gift = certificateFromSlug(slug);
    if (gift) {
      const unitAmount = gift.price * 100;
      normalized.push({ productId: gift.productId, slug: gift.slug, name: gift.name, sku: gift.sku, qty, unitAmount, totalAmount: unitAmount * qty, imageUrl: null });
      continue;
    }
    const item = bySlug.get(splitVolumeSlug(slug).base)!;
    const volume = resolveVolume(item, slug)!.volume;
    if (item.inventory_status === "out_of_stock" || item.inventory_status === "unknown")
      throw new Error(`Товар «${item.name}» недоступний для замовлення`);
    if (item.track_stock && Number(volume ? volume.stock_quantity : item.stock_quantity) < qty) throw new Error(`Недостатньо товару «${item.name}» у наявності`);
    // Prices are always resolved from the catalog on the server.
    const unitAmount = Math.round((volume ? volume.price : getProductPricing(item).price) * 100);
    if (!Number.isFinite(unitAmount) || unitAmount <= 0) throw new Error(`Некоректна ціна товару «${item.name}»`);
    normalized.push({ productId: item.id, slug, name: volume ? `${item.name} — ${volume.ml} мл` : item.name, sku: volume ? volume.sku : item.sku, qty, unitAmount, totalAmount: unitAmount * qty, imageUrl: item.image_url || item.secondary_image_url || null });
  }
  return { items: normalized, amount: normalized.reduce((sum, item) => sum + item.totalAmount, 0) };
}

let cachedPublicKey: ReturnType<typeof createPublicKey> | null = null;

async function fetchWebhookPublicKey(force = false) {
  if (cachedPublicKey && !force) return cachedPublicKey;
  const response = await monoFetch("/api/merchant/pubkey");
  if (!response.ok) throw new Error(`mono pubkey request failed: ${response.status}`);
  const data = (await response.json()) as { key?: string };
  if (!data.key) throw new Error("mono pubkey missing");
  const decoded = Buffer.from(data.key, "base64");
  const utf8 = decoded.toString("utf8");
  cachedPublicKey = createPublicKey(utf8.includes("BEGIN PUBLIC KEY") ? utf8 : decoded);
  return cachedPublicKey;
}

async function verifyWithKey(rawBody: string, signatureBase64: string, forceRefresh = false) {
  const key = await fetchWebhookPublicKey(forceRefresh);
  const signature = Buffer.from(signatureBase64, "base64");
  return verify("sha256", Buffer.from(rawBody, "utf8"), key, signature);
}

export async function verifyMonoWebhook(rawBody: string, signatureBase64: string) {
  if (!signatureBase64) return false;
  try {
    if (await verifyWithKey(rawBody, signatureBase64, false)) return true;
    return await verifyWithKey(rawBody, signatureBase64, true);
  } catch {
    return false;
  }
}
