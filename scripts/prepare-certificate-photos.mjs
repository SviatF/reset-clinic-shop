import { mkdir, readFile, writeFile, rename } from "node:fs/promises";
import { createHash } from "node:crypto";
import { fileURLToPath } from "node:url";
import path from "node:path";
import sharp from "sharp";

const root = fileURLToPath(new URL("../", import.meta.url));
const dir = path.join(root, "public", "gift-cards");
const commit = "663cfba7a0d2749aa1917e206e1b82a1cc188fa4";
const sources = [
  ["IMG_5045", "dda62fae631114d13f584a95cf9425c0aa7ccfb8"],
  ["IMG_5046", "c43c926b71baf96189ed4dd8738cf4a64584f27e"],
  ["IMG_5047", "af65976e1021e1c686806ac8bc1b8b3cd4b57549"],
  ["IMG_5048", "fd2953c39a8eb767f7a99d1a430a16ef45b38ad4"],
];
await mkdir(dir, { recursive: true });
for (const [name, expected] of sources) {
  const target = path.join(dir, name + ".webp");
  try {
    const existing = await readFile(target);
    const meta = await sharp(existing).metadata();
    if (meta.format === "webp" && meta.width && meta.height) continue;
  } catch {}
  const url = "https://raw.githubusercontent.com/SviatF/reset-clinic/" + commit + "/" + name + ".JPG";
  const response = await fetch(url, { signal: AbortSignal.timeout(60000) });
  if (!response.ok) throw new Error(name + ": HTTP " + response.status);
  const bytes = Buffer.from(await response.arrayBuffer());
  const actual = createHash("sha1").update("blob " + bytes.length + "\0").update(bytes).digest("hex");
  if (actual !== expected) throw new Error(name + ": source checksum mismatch");
  const out = await sharp(bytes).rotate().resize({ width: 1200, height: 1600, fit: "inside", withoutEnlargement: true }).webp({ quality: 84 }).toBuffer();
  await writeFile(target + ".tmp", out);
  await rename(target + ".tmp", target);
  console.log(name + ": " + out.length + " bytes");
}
