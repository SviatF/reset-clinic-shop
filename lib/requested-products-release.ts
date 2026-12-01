const REQUESTED_PRODUCT_PREFIX = "requested_20261201_";

type CatalogIdentity = { id: string; slug: string };

/**
 * Release overlay for the requested 2026-12-01 catalog positions.
 *
 * Production normally persists these rows through the matching D1 migration.
 * This read-safe fallback keeps the storefront complete when a deployment token
 * can publish the Worker but cannot apply D1 migrations. Existing D1 rows always
 * win by id or slug, so administrator edits are never overwritten. Any later
 * catalog mutation receives the same merged array and persists the missing rows.
 */
export function appendMissingRequestedProducts<T extends CatalogIdentity>(
  current: T[],
  bundledSource: T[],
): T[] {
  const ids = new Set(current.map((product) => product.id));
  const slugs = new Set(current.map((product) => product.slug));
  const missing = bundledSource.filter((product) =>
    product.id.startsWith(REQUESTED_PRODUCT_PREFIX)
    && !ids.has(product.id)
    && !slugs.has(product.slug)
  );
  return missing.length ? [...current, ...missing] : current;
}
