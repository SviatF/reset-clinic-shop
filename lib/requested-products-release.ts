const REQUESTED_PRODUCT_PREFIX = "requested_20261201_";
const STOCK_CONFIRMED_AT = "2026-12-01T18:25:00.000Z";

type CatalogIdentity = {
  id: string;
  slug: string;
  stock_quantity?: number;
  track_stock?: boolean;
  inventory_status?: "auto" | "unknown" | "out_of_stock";
  updated_at?: string;
};

/**
 * Preserve missing-product release fallback and apply the merchant's one-time
 * availability confirmation to older versions of those 18 rows only.
 * No quantity was supplied: keep any actual positive tracked quantity, otherwise
 * use the existing non-quantity-tracked availability mode. Never override a
 * later admin update. Other product fields and unrelated rows are untouched.
 */
export function appendMissingRequestedProducts<T extends CatalogIdentity>(
  current: T[],
  bundledSource: T[],
): T[] {
  const requested = bundledSource.filter(product => product.id.startsWith(REQUESTED_PRODUCT_PREFIX));
  const confirmed = new Set(requested
    .filter(product => product.updated_at === STOCK_CONFIRMED_AT && product.inventory_status === "auto")
    .map(product => product.slug));
  const updated = current.map(product => {
    if (!confirmed.has(product.slug)) return product;
    if (product.updated_at && Date.parse(product.updated_at) >= Date.parse(STOCK_CONFIRMED_AT)) return product;
    return {
      ...product,
      track_stock: product.track_stock === true && Number(product.stock_quantity) > 0,
      inventory_status: "auto" as const,
      updated_at: STOCK_CONFIRMED_AT,
    };
  });
  const ids = new Set(updated.map(product => product.id));
  const slugs = new Set(updated.map(product => product.slug));
  const missing = requested.filter(product => !ids.has(product.id) && !slugs.has(product.slug));
  return missing.length ? [...updated, ...missing] : updated;
}
