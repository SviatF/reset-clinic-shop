import test from "node:test";
import assert from "node:assert/strict";
import { relatedVolumes } from "../lib/related-volumes.ts";
const row = (slug, size, name, extra={}) => ({slug,size,name,brand:"Brand",category:"face",status:"active",price:100,...extra});
test("matches same named products across volumes without copying prices",()=>{
 const a=row("a","30 мл","Serum 30 мл"), b=row("b","50 ml","Serum 50 ml");
 assert.deepEqual(relatedVolumes(a,[a,b]),[{slug:"a",ml:30},{slug:"b",ml:50}]);
});
test("does not mix shades, inactive products or duplicate sizes",()=>{
 const a=row("a","30 мл","Serum SPF 30 30 мл");
 const b=row("b","50 мл","Serum SPF 50 50 мл");
 assert.deepEqual(relatedVolumes(a,[a,b]),[]);
 const c=row("c","50 мл","Serum SPF 30 50 мл",{status:"draft"});
 assert.deepEqual(relatedVolumes(a,[a,c]),[]);
 const d=row("d","30 мл","Serum SPF 30 30 мл");
 assert.deepEqual(relatedVolumes(a,[a,c,d]),[]);
});
