// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Indicogni LLC
//
// Checks on a built dist/ tree, shared by site/test/dist.test.mjs (open-site-fixer §25):
//   visibleText(html)            -> the text a reader sees (no tags, scripts, styles, attributes)
//   badWords(html)               -> [{ word, context }]: undefined, null, NaN, [object Object]
//   duplicateIds(html)           -> [id] that occur more than once
//   readRedirects(file)          -> Map(from -> to)
//   resolveUrl(out, map, path)   -> { ok, page, frag, why }: where a URL lands after one redirect

import { readFileSync, existsSync } from 'node:fs';
import { join } from 'node:path';

const ENTITIES = { amp: '&', lt: '<', gt: '>', quot: '"', apos: "'", nbsp: ' ' };
export function visibleText(html) {
  return String(html)
    .replace(/<(script|style|template)\b[\s\S]*?<\/\1>/gi, ' ')
    .replace(/<!--[\s\S]*?-->/g, ' ')
    .replace(/<(title|desc)\b[^>]*>/gi, ' ').replace(/<\/(title|desc)>/gi, ' ')
    .replace(/<[^>]+>/g, ' ')
    .replace(/&(#\d+|#x[0-9a-f]+|[a-z]+);/gi, (m, e) => (e[0] === '#' ? String.fromCodePoint(e[1] === 'x' ? parseInt(e.slice(2), 16) : Number(e.slice(1))) : ENTITIES[e] ?? m));
}

/**
 * Words that mean a template printed a missing value. Prose and code may say them on purpose
 * (Lean's `none`, JavaScript's `null` in a teaching aside): the allow-list names those contexts.
 */
const ALLOW = [
  /\bnull\b[^.]{0,40}\b(pointer|reference|check)/i, /(JavaScript|Java|C#|SQL|JSON|TypeScript|Python)[^.]{0,80}\b(null|undefined|NaN)\b/i,
  /\b(null|undefined|NaN)\b[^.]{0,80}(JavaScript|Java|C#|SQL|JSON|TypeScript|Python)/i, /\bundefined behaviou?r\b/i, /\b(is|are|left|stays?|remains?) undefined\b/i,
  /\bundefined\b (in|for|at|on|by|when|where|because|mathematically)/i, /\bundefined (value|values|expression|quantity|point|term|operation)s?\b/i,
  // Junk values and partial functions: "undefined" on paper, and other languages' sentinels.
  /"undefined"|\(undefined\)/, /\/\s*0\s+\d+\s+undefined\b/, /\/0, undefined\b/, /none looks like null\b/, /\bnull from a lookup\b/, /\bNaN from a floating-point\b/,
  // The AI taxonomy tag null-default.
  /\bnull-default\b/,
  // NaN, the floating-point value (20-02, 31-04, the glossary): a sentence about Float, IEEE 754 or equality.
  /\bNaN\b[\s\S]*\b(Float|IEEE|floating-point|f64|not a number|BEq|nan_ne)\b|\b(Float|IEEE|floating-point|f64|not a number|BEq|nan_ne)\b[\s\S]*\bNaN\b/i,
  // A wrong choice quoted in a reveal ("If you picked "undefined, like division by zero"").
  /"undefined, like/,
];
export function badWords(html) {
  const text = visibleText(html).replace(/\s+/g, ' ');
  const out = [];
  for (const m of text.matchAll(/\b(undefined|null|NaN)\b|\[object Object\]/g)) {
    const context = text.slice(Math.max(0, m.index - 90), m.index + m[0].length + 90);
    if (m[0] !== '[object Object]' && ALLOW.some((re) => re.test(context))) continue;
    out.push({ word: m[0], context });
  }
  return out;
}

export function duplicateIds(html) {
  const seen = new Map();
  // ids inside inline SVG <defs> are made unique per figure by the build; every id counts.
  for (const m of String(html).matchAll(/\sid="([^"]+)"/g)) seen.set(m[1], (seen.get(m[1]) || 0) + 1);
  return [...seen].filter(([, n]) => n > 1).map(([id]) => id);
}

export function readRedirects(file) {
  const map = new Map();
  for (const l of readFileSync(file, 'utf8').split('\n')) {
    const [from, to] = l.trim().split(/\s+/);
    if (from && to) map.set(from, to);
  }
  return map;
}

/** Where a URL lands: follow one redirect, then the page must exist and hold the fragment's id. */
export function resolveUrl(out, map, url) {
  let to = map.get(url) || map.get(url.replace(/\/$/, '')) || url;
  // A short-URL forwarding page (/x/<ID>/): follow its meta refresh once.
  const stub = join(out, to.split('#')[0].replace(/\/?$/, '/'), 'index.html');
  const fwd = existsSync(stub) && /<meta http-equiv="refresh" content="0; url=([^"]+)">/.exec(readFileSync(stub, 'utf8'));
  if (fwd) to = fwd[1].replace(/&amp;/g, '&');
  const [path, frag] = to.split('#');
  const file = path.endsWith('.html') ? join(out, path) : join(out, path, 'index.html');
  if (!existsSync(file)) return { ok: false, why: `${url} -> ${to}: no page` };
  if (frag && !readFileSync(file, 'utf8').includes(` id="${frag}"`)) return { ok: false, why: `${url} -> ${to}: no id ${frag}` };
  return { ok: true, page: path, frag };
}
