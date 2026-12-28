import test from "node:test";
import assert from "node:assert/strict";
import { readFile } from "node:fs/promises";
import ts from "typescript";

const source = await readFile(new URL("../lib/product-volumes.ts", import.meta.url), "utf8");
const js = ts.transpileModule(source, { compilerOptions: { module: ts.ModuleKind.ESNext, target: ts.ScriptTarget.ES2022 } }).outputText;
const { volumeSlug, splitVolumeSlug, validateVolumes, resolveVolume } = await import("data:text/javascript;base64," + Buffer.from(js).toString("base64"));
const extra = {ml:50,price:1250,stock_quantity:3,sku:"SKU-50"};

test("volume identities remain distinct and resolve only configured options", () => {
  const product = {slug:"serum",volumes:[extra]};
  const slug = volumeSlug("serum",50);
  assert.deepEqual(splitVolumeSlug(slug), {base:"serum",ml:50});
  assert.deepEqual(resolveVolume(product,slug), {volume:extra});
  assert.deepEqual(resolveVolume(product,"serum"), {volume:null});
  assert.equal(resolveVolume(product,volumeSlug("serum",100)),null);
  assert.throws(()=>splitVolumeSlug("serum~vol~bad"));
});
test("admin validation rejects duplicate volumes, invalid prices and stock", () => {
  assert.deepEqual(validateVolumes([extra],"30 мл"),[extra]);
  assert.deepEqual(validateVolumes(undefined,null),[]);
  assert.throws(()=>validateVolumes([{...extra,ml:30}],"30 мл"));
  assert.throws(()=>validateVolumes([extra,extra],"30 мл"));
  assert.throws(()=>validateVolumes([{...extra,price:0}],"30 мл"));
  assert.throws(()=>validateVolumes([{...extra,stock_quantity:-1}],"30 мл"));
  assert.throws(()=>validateVolumes([extra],""));
});
