// Convert only the glyphs we need ("2","0") into a three.js typeface JSON (same logic as TTFLoader).
import { readFileSync, writeFileSync } from 'node:fs';
import opentype from './lib/opentype.module.js';
const [, , src, out, chars] = process.argv;
const buf = readFileSync(src);
const font = opentype.parse(buf.buffer.slice(buf.byteOffset, buf.byteOffset + buf.byteLength));
const scale = (100000) / ((font.unitsPerEm || 2048) * 72);
const glyphs = {};
for (const ch of chars) {
  const g = font.charToGlyph(ch);
  const token = { ha: Math.round(g.advanceWidth * scale), x_min: Math.round(g.xMin * scale), x_max: Math.round(g.xMax * scale), o: '' };
  g.path.commands.forEach((c) => {
    if (c.type.toLowerCase() === 'c') c.type = 'b';
    token.o += c.type.toLowerCase() + ' ';
    if (c.x !== undefined && c.y !== undefined) token.o += Math.round(c.x * scale) + ' ' + Math.round(c.y * scale) + ' ';
    if (c.x1 !== undefined && c.y1 !== undefined) token.o += Math.round(c.x1 * scale) + ' ' + Math.round(c.y1 * scale) + ' ';
    if (c.x2 !== undefined && c.y2 !== undefined) token.o += Math.round(c.x2 * scale) + ' ' + Math.round(c.y2 * scale) + ' ';
  });
  glyphs[ch] = token;
}
writeFileSync(out, JSON.stringify({
  glyphs, familyName: font.getEnglishName('fullName'), ascender: Math.round(font.ascender * scale), descender: Math.round(font.descender * scale),
  underlinePosition: font.tables.post.underlinePosition, underlineThickness: font.tables.post.underlineThickness,
  boundingBox: { xMin: font.tables.head.xMin, xMax: font.tables.head.xMax, yMin: font.tables.head.yMin, yMax: font.tables.head.yMax },
  resolution: 1000, original_font_information: font.tables.name,
}));
console.log('ok', Object.keys(glyphs), glyphs['0'].ha, glyphs['2'].ha);
