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
