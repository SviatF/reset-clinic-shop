import test from "node:test";
import assert from "node:assert/strict";
import { readFile } from "node:fs/promises";

const catalog = JSON.parse(
  await readFile(new URL("../data/products.json", import.meta.url), "utf8"),
);

const requested = [
  ["dermafirm-rx-melavita-c-exosome-cream-50", "Dermafirm", "50 мл", "cream", 3870],
  ["dermafirm-peptology-boosting-cream-pdrn-50", "Dermafirm", "50 мл", "cream", 2100],
  ["dermafirm-rx-hydra-exosome-toner-200", "Dermafirm", "200 мл", "toning", 2580],
  ["sensilis-skin-glow-pearl-30", "Sensilis", "30 мл", null, 1493.5],
  ["sensilis-origin-pro-egf5-serum-30", "Sensilis", "30 мл", "serums", 5404],
  ["sensilis-supreme-booster-30", "Sensilis", "30 мл", "serums", 3283],
  ["hydropeptide-vital-eyes-15", "HydroPeptide", "15 мл", "eye-care", 5090.4],
  ["hydropeptide-cashmere-cleanse-200", "HydroPeptide", "200 мл", "cleansing", 2454.3],
  ["hydropeptide-micellar-facial-cloths-30", "HydroPeptide", "30 серветок", "cleansing", 909],
  ["hydropeptide-face-lift-30", "HydroPeptide", "30 мл", "cream", 3772.35],
  ["hydropeptide-miracle-mask-30", "HydroPeptide", "30 мл", "cream", 2181.6],
  ["hydropeptide-daily-drench-30", "HydroPeptide", "30 мл", "serums", 3590.55],
  ["hydropeptide-travel-size-cashmere-cleanse-30", "HydroPeptide", "30 мл", "cleansing", 909],
  ["hydropeptide-firm-a-fix-nectar-50", "HydroPeptide", "50 мл", "serums", 5454],
  ["hydropeptide-rejuvenating-mask-30", "HydroPeptide", "30 мл", "cream", 2181.6],
  ["hydropeptide-balancing-mask-30", "HydroPeptide", "30 мл", "cream", 2181.6],
  ["hydropeptide-aquaboost-30", "HydroPeptide", "30 мл", "cream", 3136.05],
  ["hydropeptide-purifying-cleanser-200", "HydroPeptide", "200 мл", "cleansing", 2545.2],
];

const slugsWithOfficialInci = new Set([
  "sensilis-origin-pro-egf5-serum-30",
  "sensilis-supreme-booster-30",
  "hydropeptide-vital-eyes-15",
  "hydropeptide-cashmere-cleanse-200",
  "hydropeptide-micellar-facial-cloths-30",
  "hydropeptide-face-lift-30",
  "hydropeptide-miracle-mask-30",
  "hydropeptide-daily-drench-30",
  "hydropeptide-travel-size-cashmere-cleanse-30",
  "hydropeptide-firm-a-fix-nectar-50",
  "hydropeptide-rejuvenating-mask-30",
  "hydropeptide-balancing-mask-30",
  "hydropeptide-purifying-cleanser-200",
]);

test("requested products are published once with complete storefront metadata", () => {
  assert.equal(requested.length, 18, "the repeated Cashmere Cleanse link is imported once");

  assert.equal(
    catalog.filter((product) => product.id.startsWith("requested_20261201_")).length,
    requested.length,
  );

  for (const [slug, brand, size, subcategory, price] of requested) {
    const matches = catalog.filter((product) => product.slug === slug);
    assert.equal(matches.length, 1, `${slug} must exist exactly once`);

    const [product] = matches;
    assert.equal(product.brand, brand);
    assert.equal(product.size, size);
    assert.equal(product.category, "face");
    assert.equal(product.status, "active", `${slug} must be visible in the catalog`);
    assert.equal(product.inventory_status, "auto", `${slug} has merchant-confirmed availability`);
    assert.equal(product.stock_quantity, 0);
    assert.equal(product.track_stock, false); // quantity not supplied; do not invent a count
    assert.equal(product.currency, "UAH");
    assert.equal(product.price, price, `${slug} must retain its verified reference price`);
    assert.match(product.image_url || "", /^https:\/\//, `${slug} needs an exact product photo`);
    assert.ok(product.description?.length >= 80, `${slug} needs a useful description`);
    if (slugsWithOfficialInci.has(slug)) {
      assert.ok(product.inci?.length >= 100, `${slug} needs the official INCI published by its supplier`);
    }
    if (subcategory) assert.ok(product.subcategory_slugs?.includes(subcategory));
  }
});

test("catalog slugs and ids remain unique after the import", () => {
  assert.equal(new Set(catalog.map((product) => product.slug)).size, catalog.length);
  assert.equal(new Set(catalog.map((product) => product.id)).size, catalog.length);
});
