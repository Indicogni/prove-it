// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Indicogni LLC
//
// Blueprint graphs: one stage of generated/deps/<key>.json (tools/ARCHITECTURE.md, "Blueprint
// Viewer"), laid out in layers for the `:::deps` directive, the Blueprint Viewer's static view and
// the lab itself (copied to assets/labs/blueprint.js). Pure functions; nothing here touches the DOM.
//
// A stage is { file, nodes: [{ name, kind, line, statement, status, axioms, uses }], edges: [{ from, to }],
// sorry, blocked, errors }. An edge a → b says that a's statement or proof uses b.

export const STATUS = {
  proved: { word: 'proved', glyph: '✓' },
  defined: { word: 'defined', glyph: '✓' },
  sorry: { word: 'sorry', glyph: '◌' },
  blocked: { word: 'blocked', glyph: '⊘' },
};

/** The last component of a dotted name (PrimeCyclic.exists_ne_one → exists_ne_one). */
export const shortName = (n) => String(n || '').split('.').pop();

/** What each node uses and what uses it, inside the stage only. */
export function links(stage) {
  const names = new Set(stage.nodes.map((n) => n.name));
  const uses = new Map(stage.nodes.map((n) => [n.name, new Set()]));
  const usedBy = new Map(stage.nodes.map((n) => [n.name, new Set()]));
  const add = (a, b) => { if (a !== b && names.has(a) && names.has(b)) { uses.get(a).add(b); usedBy.get(b).add(a); } };
  for (const n of stage.nodes) for (const u of n.uses || []) add(n.name, u);
  for (const e of stage.edges || []) add(e.from, e.to);
  return { uses, usedBy };
}

/**
 * Layers, top first: a node sits one layer above the highest node it uses, so the main theorem is at
 * the top and the leaves (nodes that use nothing in the file) at the bottom. Within a layer, file order.
 */
export function layers(stage) {
  const { uses } = links(stage);
  const depth = new Map();
  const visit = (name, seen) => {
    if (depth.has(name)) return depth.get(name);
    if (seen.has(name)) return 0; // a cycle cannot come from Lean; stay finite anyway
    seen.add(name);
    let d = 0;
    for (const u of uses.get(name) || []) d = Math.max(d, visit(u, seen) + 1);
    depth.set(name, d);
    return d;
  };
  for (const n of stage.nodes) visit(n.name, new Set());
  const max = Math.max(0, ...depth.values());
  const out = Array.from({ length: max + 1 }, () => []);
  for (const n of [...stage.nodes].sort((a, b) => (a.line ?? 0) - (b.line ?? 0))) out[max - depth.get(n.name)].push(n);
  return out.filter((l) => l.length);
}

/** The nodes with `sorry` that a blocked node waits for, through any chain of uses. */
export function blockedBy(stage, name) {
  const { uses } = links(stage);
  const status = new Map(stage.nodes.map((n) => [n.name, n.status]));
  const out = new Set();
  const seen = new Set();
  const walk = (n) => {
    for (const u of uses.get(n) || []) {
      if (seen.has(u)) continue;
      seen.add(u);
      if (status.get(u) === 'sorry') out.add(u);
      walk(u);
    }
  };
  walk(name);
  return stage.nodes.filter((n) => out.has(n.name)).map((n) => n.name);
}

/** One line per stage, for a caption or an announcement: "6 sorry, 0 blocked". */
export function stageCounts(stage) {
  return `${stage.sorry} sorry, ${stage.blocked} blocked`;
}
