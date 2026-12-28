import type { ProductRecord, ProductVolume } from "./commerce-types";

const marker = "~vol~";

export function volumeSlug(slug: string, ml: number) {
  return `${slug}${marker}${ml}`;
}

export function splitVolumeSlug(slug: string): { base: string; ml: number | null } {
  const index = slug.lastIndexOf(marker);
  if (index < 0) return { base: slug, ml: null };
  const suffix = slug.slice(index + marker.length);
  if (!/^[1-9]\d{0,4}$/.test(suffix)) throw new Error("Некоректний об’єм товару");
  return { base: slug.slice(0, index), ml: Number(suffix) };
}

export function validateVolumes(value: unknown, size: string | null | undefined): ProductVolume[] {
  if (value == null) return [];
  if (!Array.isArray(value) || value.length > 30) throw new Error("Некоректний список об’ємів");
  const base = /^\s*(\d+)\s*(?:ml|мл|mL|мЛ)\s*$/i.exec(size || "");
  if (value.length && !base) throw new Error("Для варіантів вкажіть основний об’єм у мл, наприклад 30 мл");
  const seen = new Set<number>(base ? [Number(base[1])] : []);
  return value.map((v: any) => {
    const ml = Number(v?.ml), price = Number(v?.price), stock = Number(v?.stock_quantity);
    if (!Number.isInteger(ml) || ml < 1 || ml > 10000 || seen.has(ml))
      throw new Error("Об’єми мають бути унікальними цілими числами від 1 до 10000 мл");
    if (!Number.isFinite(price) || price <= 0 || price > 10000000 || Math.abs(price * 100 - Math.round(price * 100)) > 0.000001)
      throw new Error("Вкажіть коректну ціну для кожного об’єму");
    if (!Number.isInteger(stock) || stock < 0 || stock > 1000000) throw new Error("Некоректний залишок об’єму");
    seen.add(ml);
    return { ml, price: Math.round(price * 100) / 100, stock_quantity: stock, sku: typeof v?.sku === "string" ? v.sku.trim().slice(0,120) || null : null };
  });
}

export function resolveVolume(product: ProductRecord, slug: string) {
  const parsed = splitVolumeSlug(slug);
  if (parsed.base !== product.slug) return null;
  if (parsed.ml === null) return { volume: null };
  const volume = product.volumes?.find(v => v.ml === parsed.ml);
  return volume ? { volume } : null;
}
