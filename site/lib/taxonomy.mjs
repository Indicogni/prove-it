// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Indicogni LLC
//
// The AI taxonomy (AUTHORING §4.11) from its one source, ai/TAXONOMY.md: `## <group>` headings,
// then per tag `### <tag>`, a `Meaning:` line and an `Example:` line. The reference page renders
// it (site/build.mjs) and scripts/ci/taxonomy.mjs generates the capstone hand-offs' tag tables
// from it (DECISIONS/open-capstone-policy-engine-requests.md §6).

/** [{ tag, group, meaning, example }] in file order. */
export function parseTaxonomy(text) {
  const out = [];
  let group = '';
  let cur = null;
  for (const raw of String(text).split('\n')) {
    const l = raw.trimEnd();
    let m;
    if ((m = /^## (.+)$/.exec(l))) { group = m[1].trim(); cur = null; continue; }
    if ((m = /^### (\S+)$/.exec(l))) { cur = { tag: m[1], group, meaning: '', example: '' }; out.push(cur); continue; }
    if (!cur) continue;
    if ((m = /^Meaning: (.+)$/.exec(l))) cur.meaning = m[1].trim();
    else if ((m = /^Example: (.+)$/.exec(l))) cur.example = m[1].trim();
  }
  return out;
}

/** Problems with the parsed taxonomy against the tag list of site/site.json (`ai_tags`). */
export function taxonomyProblems(entries, tags) {
  const ps = [];
  const names = entries.map((e) => e.tag);
  for (const e of entries) {
    if (!e.meaning) ps.push(`ai/TAXONOMY.md: ${e.tag} has no "Meaning:" line`);
    if (!e.example) ps.push(`ai/TAXONOMY.md: ${e.tag} has no "Example:" line`);
  }
  if (JSON.stringify(names) !== JSON.stringify(tags)) ps.push(`ai/TAXONOMY.md lists [${names.join(', ')}], site/site.json ai_tags lists [${tags.join(', ')}]; keep the same tags in the same order`);
  return ps;
}

/** The lines of a generated tag table, each prefixed with `indent`. */
export function tagTable(tags, entries, indent = '') {
  const by = new Map(entries.map((e) => [e.tag, e]));
  const rows = ['| Tag | Meaning |', '|---|---|', ...tags.map((t) => `| \`${t}\` | ${by.get(t)?.meaning ?? '(not in ai/TAXONOMY.md)'} |`)];
  return rows.map((r) => indent + r);
}

/**
 * Regenerate every `<!-- taxonomy: tag … -->` … `<!-- /taxonomy -->` block of a Markdown text.
 * Returns { text, problems }.
 */
export function fillTables(text, entries) {
  const lines = String(text).split('\n');
  const out = [];
  const problems = [];
  for (let i = 0; i < lines.length; i++) {
    const m = /^(\s*)<!-- taxonomy: ([^>]*?) -->$/.exec(lines[i]);
    if (!m) { out.push(lines[i]); continue; }
    const tags = m[2].trim().split(/\s+/);
    for (const t of tags) if (!entries.some((e) => e.tag === t)) problems.push(`tag ${t} is not in ai/TAXONOMY.md`);
    let j = i + 1;
    while (j < lines.length && !/^\s*<!-- \/taxonomy -->$/.test(lines[j])) j++;
    if (j >= lines.length) { problems.push(`a taxonomy block at line ${i + 1} is not closed with <!-- /taxonomy -->`); out.push(lines[i]); continue; }
    out.push(lines[i], ...tagTable(tags, entries, m[1]), lines[j]);
    i = j;
  }
  return { text: out.join('\n'), problems };
}
