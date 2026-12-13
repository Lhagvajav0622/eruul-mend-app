// Tead токенууд -> Flutter (Dart) + Admin (CSS). i18n -> хоёр апп руу хуулна.
// Ажиллуулах: node tokens/build.mjs
import { readFileSync, writeFileSync, copyFileSync, mkdirSync } from "node:fs";
import { dirname, join } from "node:path";
import { fileURLToPath } from "node:url";

const root = join(dirname(fileURLToPath(import.meta.url)), "..");
const t = JSON.parse(readFileSync(join(root, "tokens/tead.json"), "utf8"));

const camel = (s) => s.replace(/[^a-zA-Z0-9]+(.)/g, (_, c) => c.toUpperCase()).replace(/^./, (c) => c.toLowerCase());
const kebab = (s) => s.replace(/[\/\s]+/g, "-").toLowerCase();
const argb = (hex) => {
  const h = hex.replace("#", "");
  const a = h.length === 8 ? h.slice(6, 8) : "ff";
  return `0x${a}${h.slice(0, 6)}`.toUpperCase().replace("0X", "0x");
};

// ---------- Dart ----------
let dart = `// ЭНЭ ФАЙЛЫГ ГАРААР ЗАСАХГҮЙ. tokens/tead.json → node tokens/build.mjs
// ignore_for_file: constant_identifier_names
import 'package:flutter/material.dart';

/// Tead semantic өнгө. Light / Dark хоёр хувилбартай.
@immutable
class TeadColors extends ThemeExtension<TeadColors> {
`;
const colorKeys = Object.keys(t.color);
for (const k of colorKeys) dart += `  final Color ${camel(k)};\n`;
dart += `\n  const TeadColors({\n${colorKeys.map((k) => `    required this.${camel(k)},`).join("\n")}\n  });\n\n`;
for (const mode of ["light", "dark"]) {
  dart += `  static const ${mode} = TeadColors(\n${colorKeys
    .map((k) => `    ${camel(k)}: Color(${argb(t.color[k][mode])}),`)
    .join("\n")}\n  );\n\n`;
}
dart += `  @override\n  TeadColors copyWith() => this;\n\n  @override\n  TeadColors lerp(ThemeExtension<TeadColors>? other, double t) => t < 0.5 || other is! TeadColors ? this : other;\n}\n\n`;

dart += `/// Зай, радиус (px)\nabstract final class TeadSize {\n`;
for (const [k, v] of Object.entries(t.dimension)) dart += `  static const double ${camel(k)} = ${v};\n`;
dart += `}\n\n/// Текстийн хэв маяг (Golos Text)\nabstract final class TeadText {\n  static const String font = '${t.font}';\n`;
for (const [k, v] of Object.entries(t.type)) {
  dart += `  static const TextStyle ${camel(k)} = TextStyle(fontFamily: font, fontSize: ${v.size}, height: ${(v.lineHeight / v.size).toFixed(3)}, fontWeight: FontWeight.w${v.weight}, fontVariations: [FontVariation('wght', ${v.weight})], letterSpacing: ${((v.size * v.letterSpacingPercent) / 100).toFixed(2)});\n`;
}
dart += `}\n`;
const dartOut = join(root, "mobile/lib/core/theme/tokens.g.dart");
mkdirSync(dirname(dartOut), { recursive: true });
writeFileSync(dartOut, dart);

// ---------- CSS ----------
let css = `/* ЭНЭ ФАЙЛЫГ ГАРААР ЗАСАХГҮЙ. tokens/tead.json → node tokens/build.mjs */\n:root {\n  --font: "${t.font}", system-ui, sans-serif;\n`;
for (const k of colorKeys) css += `  --${kebab(k)}: ${t.color[k].light};\n`;
for (const [k, v] of Object.entries(t.dimension)) css += `  --${kebab(k)}: ${v}px;\n`;
css += `}\n\n@media (prefers-color-scheme: dark) {\n  :root:not([data-theme="light"]) {\n`;
for (const k of colorKeys) css += `    --${kebab(k)}: ${t.color[k].dark};\n`;
css += `  }\n}\n\n:root[data-theme="dark"] {\n`;
for (const k of colorKeys) css += `  --${kebab(k)}: ${t.color[k].dark};\n`;
css += `}\n\n`;
for (const [k, v] of Object.entries(t.type)) {
  css += `.t-${kebab(k)} { font-size: ${v.size}px; line-height: ${v.lineHeight}px; font-weight: ${v.weight}; letter-spacing: ${v.letterSpacingPercent / 100}em; }\n`;
}
const cssOut = join(root, "admin/src/styles/tokens.css");
mkdirSync(dirname(cssOut), { recursive: true });
writeFileSync(cssOut, css);

// ---------- i18n ----------
for (const lang of ["mn", "en"]) {
  const src = join(root, `i18n/${lang}.json`);
  for (const dest of [`mobile/assets/i18n/${lang}.json`, `admin/src/i18n/${lang}.json`]) {
    mkdirSync(dirname(join(root, dest)), { recursive: true });
    copyFileSync(src, join(root, dest));
  }
}
console.log(`✓ ${colorKeys.length} өнгө, ${Object.keys(t.type).length} текст хэв маяг, mn/en текст`);
