// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Indicogni LLC
//
// live.lean-lang.org links, built at build time exactly as lean4web parses them (AUTHORING §10.6;
// verified against lean4web's code-atoms.ts and UrlParsing.tsx by R5): `#codez=` is LZ-string
// compressToBase64 with the trailing "=" removed, and every value goes through
// encodeURIComponent with "(" and ")" escaped as well. Links, never embeds (the CSP forbids frames).

import { compressToBase64, decompressFromBase64 } from './vendor/lz-string.mjs';

export const LIVE = 'https://live.lean-lang.org/';
export const PROJECT = 'mathlib-stable';
/** Above this many characters of source, a link gets too long to share; use #url= instead. */
export const MAX_CODE = 6000;
export const CAVEAT = 'Runs the playground’s current stable Lean; messages may differ from this page. Verdicts come from ./prove.';

const enc = (s) => encodeURIComponent(s).replace(/[()]/g, (c) => '%' + c.charCodeAt(0).toString(16));

/** Build a link for a piece of Lean source. */
export function liveLink(code, { project = PROJECT } = {}) {
  const args = [];
  if (project) args.push(['project', project]);
  args.push(['codez', compressToBase64(code).replace(/=*$/, '')]);
  return LIVE + '#' + args.map(([k, v]) => `${k}=${enc(v)}`).join('&');
}

/** Decode a link the way lean4web does (used by the round-trip test). */
export function decodeLiveLink(url) {
  const hash = String(url).split('#')[1] ?? '';
  const args = Object.fromEntries(hash.split('&').map((s) => s.split('=')).filter((x) => x[0]).map(([k, v]) => [k, decodeURIComponent(v ?? '')]));
  if (args.code !== undefined) return { ...args, source: args.code };
  return { ...args, source: args.codez !== undefined ? decompressFromBase64(args.codez) : '' };
}

/**
 * The source a {{live <key>[#decl]}} link carries: the whole file, or one declaration (from its
 * keyword line to the next blank line followed by a top-level command), with the file's
 * imports, its header comment and its namespace kept so the snippet elaborates on its own.
 */
export function liveSource(text, decl) {
  const src = String(text).replace(/\r\n?/g, '\n').replace(/\s+$/, '') + '\n';
  if (!decl) return src;
  const lines = src.split('\n');
  const start = lines.findIndex((l) => new RegExp(`^(@\\[[^\\]]*\\]\\s*)?(theorem|lemma|def|abbrev|example|instance|structure|inductive)\\s+${decl.replace(/[.*+?^${}()|[\]\\]/g, '\\$&')}\\b`).test(l));
  if (start < 0) return null;
  let end = start + 1;
  while (end < lines.length && !(lines[end].trim() === '' && /^\S/.test(lines[end + 1] || ''))) end++;
  const head = lines.filter((l) => /^import\s/.test(l));
  const ns = lines.find((l) => /^namespace\s/.test(l));
  const body = lines.slice(start, end).join('\n');
  return [...head, ...(head.length ? [''] : []), ...(ns ? [ns, ''] : []), body, ...(ns ? ['', `end ${ns.split(/\s+/)[1]}`] : []), ''].join('\n');
}
