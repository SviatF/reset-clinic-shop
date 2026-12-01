import assert from "node:assert/strict";
import { readFile } from "node:fs/promises";
import test from "node:test";

const workflow = await readFile(
  new URL("../.github/workflows/deploy-cloudflare.yml", import.meta.url),
  "utf8",
);

test("production deploy applies D1 migrations before publishing the Worker", () => {
  const migration = workflow.indexOf("wrangler d1 migrations apply reset-clinic-shop-db --remote");
  const deploy = workflow.indexOf("npm run cf:deploy");

  assert.ok(migration >= 0, "production workflow must apply pending D1 migrations");
  assert.ok(deploy > migration, "D1 migration must succeed before the Worker is deployed");
});

test("production deploy verifies all requested catalog rows without logging D1 content", () => {
  assert.match(workflow, /requested_count/);
  assert.match(workflow, /requested_20261201_/);
  assert.match(workflow, /expected 18 requested products/i);
  assert.doesNotMatch(workflow, /SELECT content[,\s]/);
});
