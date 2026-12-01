import assert from "node:assert/strict";
import { readFile } from "node:fs/promises";
import test from "node:test";

let DatabaseSync;
try {
  ({ DatabaseSync } = await import("node:sqlite"));
} catch {
  // node:sqlite was introduced after the project's minimum Node 20 runtime.
  // Static migration checks still run there; execution checks run on Node 22+.
}

const products = JSON.parse(await readFile(new URL("../data/products.json", import.meta.url), "utf8"));
const requested = products.filter((product) => product.id.startsWith("requested_20261201_")).map(product => ({ ...product, track_stock: true, inventory_status: "unknown", updated_at: "2026-12-01T00:00:00.000Z" }));
const migration = await readFile(
  new URL("../migrations/0002_add_requested_products.sql", import.meta.url),
  "utf8",
);

function databaseWithExistingCatalog(extra = []) {
  const database = new DatabaseSync(":memory:");
  database.exec(`
    CREATE TABLE shop_documents (
      pathname TEXT PRIMARY KEY NOT NULL,
      content TEXT NOT NULL,
      version INTEGER NOT NULL DEFAULT 1,
      updated_at TEXT NOT NULL DEFAULT (datetime('now'))
    );
  `);
  const existing = [
    { id: "existing-product", slug: "existing-product", name: "Existing product" },
    ...extra,
  ];
  database.prepare(
    "INSERT INTO shop_documents(pathname, content, version) VALUES (?, ?, 7)",
  ).run("data/products.json", JSON.stringify(existing));
  return database;
}

test("migration contains all exact requested rows and a fail-closed document guard", () => {
  assert.equal(requested.length, 18);
  assert.match(migration, /CREATE TABLE requested_products_20261201_guard/);
  assert.match(migration, /CHECK \(valid = 1\)/);
  assert.match(migration, /COUNT\(\*\) = 1/);
  for (const product of requested) {
    assert.match(migration, new RegExp(product.id));
    assert.match(migration, new RegExp(product.slug));
  }
  assert.equal((migration.match(/^UPDATE shop_documents$/gm) || []).length, requested.length);
});

function storedProducts(database) {
  const row = database.prepare(
    "SELECT content, version FROM shop_documents WHERE pathname = ?",
  ).get("data/products.json");
  return { products: JSON.parse(row.content), version: row.version };
}

test("production D1 migration appends the exact requested catalog rows", { skip: !DatabaseSync }, () => {
  assert.equal(requested.length, 18);
  const database = databaseWithExistingCatalog();

  database.exec(migration);

  const stored = storedProducts(database);
  assert.equal(stored.products.length, 19);
  assert.equal(stored.version, 25);
  assert.deepEqual(stored.products.slice(1), requested);
});

test("production D1 migration is idempotent and preserves an existing matching row", { skip: !DatabaseSync }, () => {
  const preserved = { ...requested[0], name: "Назва, відредагована адміністратором" };
  const database = databaseWithExistingCatalog([preserved]);

  database.exec(migration);
  database.exec(migration);

  const stored = storedProducts(database);
  assert.equal(stored.products.length, 19);
  assert.equal(stored.version, 24);
  assert.equal(
    stored.products.find((product) => product.slug === preserved.slug).name,
    preserved.name,
  );
  assert.deepEqual(
    stored.products.filter((product) => product.id.startsWith("requested_20261201_")).map((product) => product.slug),
    requested.map((product) => product.slug),
  );
});

test("production D1 migration rejects a missing or invalid products document", { skip: !DatabaseSync }, () => {
  const missing = new DatabaseSync(":memory:");
  missing.exec(`
    CREATE TABLE shop_documents (
      pathname TEXT PRIMARY KEY NOT NULL,
      content TEXT NOT NULL,
      version INTEGER NOT NULL DEFAULT 1,
      updated_at TEXT NOT NULL DEFAULT (datetime('now'))
    );
  `);
  assert.throws(() => missing.exec(migration), /CHECK constraint failed/);

  const invalid = new DatabaseSync(":memory:");
  invalid.exec(`
    CREATE TABLE shop_documents (
      pathname TEXT PRIMARY KEY NOT NULL,
      content TEXT NOT NULL,
      version INTEGER NOT NULL DEFAULT 1,
      updated_at TEXT NOT NULL DEFAULT (datetime('now'))
    );
    INSERT INTO shop_documents(pathname, content) VALUES ('data/products.json', 'not-json');
  `);
  assert.throws(() => invalid.exec(migration), /CHECK constraint failed/);
});

test("stock confirmation migration updates only older requested rows and is idempotent", { skip: !DatabaseSync }, async () => {
  const stockMigration = await readFile(new URL("../migrations/0003_confirm_requested_stock.sql", import.meta.url), "utf8");
  const counted = { ...requested[1], stock_quantity: 4, track_stock: true, inventory_status: "unknown" };
  const later = { ...requested[2], inventory_status: "out_of_stock", updated_at: "2026-12-02T00:00:00.000Z" };
  const database = databaseWithExistingCatalog([counted, later]);
  database.exec(migration);
  database.exec(stockMigration);
  const stored = storedProducts(database);
  assert.equal(stored.products.length, 19);
  assert.equal(stored.products.filter(p => p.inventory_status === "auto").length, 17);
  const first = stored.products.find(p => p.slug === requested[0].slug);
  assert.equal(first.track_stock, false);
  assert.equal(first.stock_quantity, 0);
  const countedAfter = stored.products.find(p => p.slug === counted.slug);
  assert.equal(countedAfter.stock_quantity, 4);
  assert.equal(countedAfter.track_stock, true);
  assert.deepEqual(stored.products.find(p => p.slug === later.slug), later);
  assert.deepEqual(stored.products[0], { id: "existing-product", slug: "existing-product", name: "Existing product" });
  database.exec(stockMigration);
  assert.deepEqual(storedProducts(database), stored);
});
