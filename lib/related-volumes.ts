import type { ProductRecord } from "./commerce-types";

export type RelatedVolume = { slug: string; ml: number };

function millilitres(size: string | null): number | null {
  const match = /^\s*(\d+)\s*(?:ml|мл)\s*$/iu.exec(size || "");
  const value = match ? Number(match[1]) : 0;
  return Number.isSafeInteger(value) && value > 0 && value <= 10000 ? value : null;
}

function identity(product: ProductRecord): string | null {
  const ml = millilitres(product.size);
  if (!ml || !product.brand || !product.name) return null;
  // Remove only the matching volume from the name. Preserve SPF, shade and other numbers.
  const name = product.name.normalize("NFKC").toLocaleLowerCase("uk")
    .replace(/(\d+)\s*(?:ml|мл)(?![\p{L}\p{N}])/giu, (full, amount: string) =>
      Number(amount) === ml ? " " : full)
    .replace(/[^\p{L}\p{N}]+/gu, " ").trim();
  if (!name) return null;
  return JSON.stringify([product.brand.trim().toLocaleLowerCase("uk"), product.category,
    (product.product_line || "").trim().toLocaleLowerCase("uk"), name]);
}

export function relatedVolumes(current: ProductRecord, products: ProductRecord[]): RelatedVolume[] {
  const key = identity(current);
  if (!key || current.status !== "active") return [];
  const matches = products.filter(p => p.status === "active" && identity(p) === key &&
    Number.isFinite(Number(p.price)) && Number(p.price) > 0);
  const seen = new Set<number>();
  for (const p of matches) {
    const ml = millilitres(p.size)!;
    if (seen.has(ml)) return []; // Ambiguous duplicates require manual review.
    seen.add(ml);
  }
  if (matches.length < 2 || !matches.some(p => p.slug === current.slug)) return [];
  return matches.map(p => ({ slug: p.slug, ml: millilitres(p.size)! })).sort((a,b) => a.ml-b.ml);
}
