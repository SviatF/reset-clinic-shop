import assert from "node:assert/strict";
import { readFile } from "node:fs/promises";
import test from "node:test";
import { appendMissingRequestedProducts } from "../lib/requested-products-release.ts";

const source = JSON.parse(
  await readFile(new URL("../data/products.json", import.meta.url), "utf8"),
);
const requested = source.filter((product) => product.id.startsWith("requested_20261201_"));

test("storefront release overlays exactly the 18 requested products", () => {
  const current = [{ id: "existing", slug: "existing", name: "Existing" }];
  const result = appendMissingRequestedProducts(current, source);

  assert.equal(requested.length, 18);
  assert.deepEqual(result.slice(0, 1), current);
  assert.deepEqual(result.slice(1), requested);
});

test("storefront release preserves D1 edits and never adds unrelated seed rows", () => {
  const edited = { ...requested[0], name: "Назва, відредагована в D1" };
  const current = [edited];
  const result = appendMissingRequestedProducts(current, source);

  assert.equal(result.length, 18);
  assert.equal(result.find((product) => product.slug === edited.slug).name, edited.name);
  assert.equal(result.some((product) => product.id === "oliere_hair_001"), false);
  assert.equal(new Set(result.map((product) => product.slug)).size, result.length);
});

test("merchant stock confirmation updates old rows only, preserving quantities and later admin edits", () => {
  const stale = { ...requested[0], stock_quantity: 0, track_stock: true, inventory_status: "unknown", updated_at: "2026-12-01T00:00:00.000Z", name: "Custom name" };
  const counted = { ...requested[1], stock_quantity: 4, track_stock: true, inventory_status: "unknown", updated_at: "2026-12-01T00:00:00.000Z" };
  const later = { ...requested[2], inventory_status: "out_of_stock", updated_at: "2026-12-02T00:00:00.000Z" };
  const unrelated = { id: "other", slug: "other", stock_quantity: 0, track_stock: true, inventory_status: "out_of_stock" };
  const result = appendMissingRequestedProducts([stale, counted, later, unrelated], source);
  assert.equal(result[0].inventory_status, "auto");
  assert.equal(result[0].track_stock, false);
  assert.equal(result[0].stock_quantity, 0);
  assert.equal(result[0].name, "Custom name");
  assert.equal(result[1].inventory_status, "auto");
  assert.equal(result[1].stock_quantity, 4);
  assert.equal(result[1].track_stock, true);
  assert.deepEqual(result[2], later);
  assert.deepEqual(result[3], unrelated);
  assert.deepEqual(appendMissingRequestedProducts(result, source), result);
});
