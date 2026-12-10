// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Indicogni LLC
//
// Shared helpers for the CI lint scripts in scripts/ci/. Zero dependencies (Node 20+).
// Adapted from the sibling TLA+ course (MIT, same copyright holder).
//
// Every lint lists files through git, so CI sees exactly the committed tree and a local run
// sees tracked files plus new files that are not ignored. Findings print as
//   error    path:line  message
// and, when GITHUB_ACTIONS is set, also as workflow annotations.

import { execFileSync } from 'node:child_process';
import { readFileSync, existsSync, statSync } from 'node:fs';
import { join, dirname, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';

// CI_LINT_ROOT points the lints at another git checkout (used by scripts/ci/selftest.sh).
export const ROOT = process.env.CI_LINT_ROOT ? resolve(process.env.CI_LINT_ROOT) : resolve(dirname(fileURLToPath(import.meta.url)), '..', '..');

/** Repository-relative paths (forward slashes) of tracked and untracked-but-not-ignored files. */
export function listFiles() {
  let out;
  try {
    out = execFileSync('git', ['ls-files', '-z', '--cached', '--others', '--exclude-standard'], { cwd: ROOT, encoding: 'utf8', maxBuffer: 1 << 28 });
  } catch (e) {
    throw new Error(`git ls-files failed: ${e.message}`);
  }
  const seen = new Set();
  return out.split('\0').filter((p) => p && !seen.has(p) && seen.add(p) && existsSync(join(ROOT, p)) && statSync(join(ROOT, p)).isFile()).sort();
}

const BINARY_EXT = /\.(png|jpe?g|gif|ico|webp|pdf|zip|gz|tgz|jar|class|pyc|woff2?|ttf|otf|bin|st)$/i;

/** Read a file as UTF-8 text, or return null for binary files. Line endings are normalised. */
export function readText(rel) {
  if (BINARY_EXT.test(rel)) return null;
  const buf = readFileSync(join(ROOT, rel));
  if (buf.subarray(0, 8000).includes(0)) return null;
  return buf.toString('utf8').replace(/\r\n?/g, '\n');
}

export class Findings {
  constructor(tool) { this.tool = tool; this.errors = []; this.warnings = []; }
  error(file, line, msg) { this.errors.push({ file, line, msg }); }
  warn(file, line, msg) { this.warnings.push({ file, line, msg }); }
  /** Print findings and a summary; returns the exit code (1 when any error). */
  finish({ quiet = false } = {}) {
    const gha = !!process.env.GITHUB_ACTIONS;
    const fmt = (x) => `${x.file}${x.line ? `:${x.line}` : ''}  ${x.msg}`;
    const esc = (s) => String(s).replace(/%/g, '%25').replace(/\r/g, '%0D').replace(/\n/g, '%0A');
    const escProp = (s) => esc(s).replace(/:/g, '%3A').replace(/,/g, '%2C');
    if (!quiet) for (const w of this.warnings) console.log(`warning  ${fmt(w)}`);
    for (const e of this.errors) console.log(`error    ${fmt(e)}`);
    if (gha) {
      // Annotations are capped per step by GitHub; the plain lines above are the full record.
      for (const x of [...this.errors.slice(0, 50), ...this.warnings.slice(0, 20)]) {
        const kind = this.errors.includes(x) ? 'error' : 'warning';
        const loc = x.file ? ` file=${escProp(x.file)}${x.line ? `,line=${x.line}` : ''}` : '';
        console.log(`::${kind}${loc},title=${escProp(this.tool)}::${esc(x.msg)}`);
      }
    }
    console.log(`${this.tool}: ${this.errors.length} errors, ${this.warnings.length} warnings`);
    return this.errors.length ? 1 : 0;
  }
}

/** Simple argv access: flag(name) for booleans, opt(name) for "--name value". */
export function args(argv = process.argv.slice(2)) {
  return {
    flag: (n) => argv.includes(`--${n}`),
    opt: (n, d = null) => { const k = argv.indexOf(`--${n}`); return k >= 0 && k + 1 < argv.length ? argv[k + 1] : d; },
  };
}

/**
 * `--shard K/N` (CI runs N shards side by side): `{ k, n }`, or `{ k: 1, n: 1 }` without the
 * option; exits 2 on a malformed value. `inShard(i)` keeps the i-th unit (0-based) when
 * i mod N is K-1, so the N shards together cover every unit exactly once.
 */
export function shardOpt(a) {
  const v = a.opt('shard');
  if (v === null) return { k: 1, n: 1, inShard: () => true, label: '' };
  const m = /^(\d+)\/(\d+)$/.exec(v);
  const k = m ? Number(m[1]) : 0;
  const n = m ? Number(m[2]) : 0;
  if (!m || k < 1 || k > n) { console.error(`--shard wants K/N with 1 <= K <= N, not ${v}`); process.exit(2); }
  return { k, n, inShard: (i) => i % n === k - 1, label: ` (shard ${k}/${n})` };
}

/** Files changed between a base ref and HEAD (three-dot: since the merge base). Null if git cannot tell. */
export function changedFiles(base) {
  if (!base) return null;
  try {
    const out = execFileSync('git', ['diff', '--name-only', '-z', '--diff-filter=ACMR', `${base}...HEAD`], { cwd: ROOT, encoding: 'utf8' });
    return out.split('\0').filter(Boolean);
  } catch {
    return null;
  }
}

/**
 * Untrusted fixture folders (AUTHORING §7.12, §13.6; root AGENTS.md names the same paths): AI
 * items, reviews, checkpoint reviews, the audit fixtures of gates, exercises and checkpoints, and
 * capstone implementations.
 */
export const UNTRUSTED = [
  /^(math\/)?chapters\/[^/]+\/ai\//,
  /^(math\/)?chapters\/[^/]+\/review\//,
  /^(math\/)?checkpoints\/[^/]+\/review\//,
  /^(math\/)?checkpoints\/.+\/audit\//,
  /^(math\/)?chapters\/[^/]+\/(gate|exercises)\/.*audit\//,
  /^(math\/)?capstones\/.+\/impl\//,
  // canned agent replies of a lesson (26-05); the contract folders beside them are course text
  // (open-26-05-requests §1)
  /^(math\/)?chapters\/[^/]+\/impl\/agent-handoff\//,
];
export const isUntrusted = (p) => UNTRUSTED.some((rx) => rx.test(p));

/** Generated files: owned by `./prove dev …`, never hand-edited (AUTHORING §9.7). */
export const isGenerated = (p) => /^generated\//.test(p) || /(^|\/)PREDICT(-ANSWERS)?\.md$/.test(p) || p === 'drills/CARDS.md';
