import assert from "node:assert/strict";
import { brotliCompressSync, brotliDecompressSync } from "node:zlib";
import { compress, decompress } from "./_build/smoke/brotli.js";

for (const repeat of [1, 0, 1400, 40000, 1400]) {
  const input = Buffer.from("MoonBit Brotli component 🌕".repeat(repeat));
  for (const output of [compress.compress(input), compress.compressWithQuality(input, 4)]) {
    assert.deepEqual(brotliDecompressSync(output), input);
  }
  assert.deepEqual(Buffer.from(decompress.decompress(brotliCompressSync(input))), input);
}

assert.throws(() => decompress.decompress(new Uint8Array()), /Unexpected end of input/);
