import { NextResponse } from "next/server";
import { readProducts } from "@/lib/commerce-json";
import { certificateFromSlug } from "@/lib/certificate-products";
import { splitVolumeSlug, resolveVolume } from "@/lib/product-volumes";
import { getProductPricing } from "@/lib/product-pricing";

export const runtime = "nodejs";
export const dynamic = "force-dynamic";

/** Sync an existing browser cart with current sale prices; the bank always
 * independently calculates authoritative charges through normalizeOrder(). */
export async function POST(request: Request) {
  try {
    const body = await request.json();
    const slugs = body?.slugs;
    if (!Array.isArray(slugs) || slugs.length > 50 || slugs.some((slug: unknown) => typeof slug !== "string" || slug.length > 180))
      return NextResponse.json({ error: "Некоректний кошик" }, { status: 400 });
    const products = await readProducts();
    const bySlug = new Map(products.filter((item) => item.status === "active").map((item) => [item.slug, item]));
    const prices: Record<string, number> = {};
    const images: Record<string, string | null> = {};
    for (const slug of slugs as string[]) {
      const certificate = certificateFromSlug(slug);
      if (certificate) {
        prices[slug] = certificate.price;
        continue;
      }
      let base: string;
      try { base = splitVolumeSlug(slug).base; } catch { continue; }
      const item = bySlug.get(base);
      const resolved = item && resolveVolume(item, slug);
      if (item && resolved && Number(item.price) > 0) {
        prices[slug] = resolved.volume ? resolved.volume.price : getProductPricing(item).price;
        images[slug] = item.image_url || null;
      }
    }
    return NextResponse.json({ prices, images }, { headers: { "Cache-Control": "no-store" } });
  } catch {
    return NextResponse.json({ error: "Не вдалося перевірити актуальні ціни" }, { status: 503 });
  }
}
