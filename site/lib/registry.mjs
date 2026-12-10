// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Indicogni LLC
//
// The tactic and construct registries as the site reads them (AUTHORING §3.2, §3.7, §4.3, §9.4).
//
// Sources, in order of authority:
//   generated/tactics.{core,math}.json      engine registries: one entry per `id` (a tactic, or a
//   generated/constructs.{core,math}.json   tactic plus a form such as `rw-at`); constants carry `constant`
//   generated/schedule.{tactics,constructs}.json   the binding seeds: display names (`<;>`, `·`),
//                                           forms, first lessons per path
// The registries win; the schedule supplies display names and stands in for a registry that has
// not been generated yet (the site fixture, and the math package before `./prove dev tactics`).
//
//   tacticIndex({ regs, schedule })      -> { entries: Map(id -> entry), resolve(name) -> entry | null }
//   constructIndex({ regs, schedule })   -> { constants: Map(name -> entry), notation: [entry], resolve(name) }
//   firstLesson(entry, lessonId)         -> true when some introducing lesson is at or before lessonId
//
// An entry: { id, display, forms, meaning, territory, fails, reading, firsts: [{ lesson, paths }], pkg, source }

/** Display names whose registry id cannot be read off the name or the syntax kind. */
export const TACTIC_ALIASES = { '·': 'cdot', '<;>': 'then-all' };

const slug = (s) => String(s).toLowerCase().replace(/[^\p{L}\p{N}_?!]+/gu, '-').replace(/^-|-$/g, '');

/** The token a Lean syntax kind spells, when it spells one: «tactic_<;>_» -> <;>. */
export function kindToken(kind) {
  const last = String(kind || '').split('.').pop();
  const m = /^«tactic_?(.*?)_?»$/.exec(last);
  if (!m) return null;
  const tok = m[1].split('_').filter(Boolean);
  return tok.length === 1 ? tok[0] : null;
}

const firstsOf = (xs) => (xs || []).map((x) => ({ lesson: String(x.lesson), paths: x.paths || (x.path && x.path !== '*' ? [x.path] : []) }));
const mergeFirsts = (a, b) => {
  const out = [...a];
  for (const f of b) if (!out.some((x) => x.lesson === f.lesson)) out.push(f);
  return out.sort((x, y) => x.lesson.localeCompare(y.lesson));
};

export function tacticIndex({ regs = [], schedule = null } = {}) {
  const entries = new Map();
  const names = new Map(); // display name or alias -> id
  for (const reg of regs) {
    for (const e of reg.data.entries || []) {
      if (!e.id || entries.has(e.id)) continue;
      entries.set(e.id, {
        id: e.id, display: e.id, forms: [], meaning: e.meaning || '', territory: e.territory || '', fails: e.fails || '', reading: '',
        firsts: firstsOf(e.introducedBy), pkg: e.package || reg.data.package || '', kind: e.kind || '', source: reg.file, versionScoped: !!e.versionScoped,
      });
      names.set(e.id, e.id);
      // The engine writes the schedule's display name on each entry (`then-all` has name `<;>`).
      if (e.name && e.name !== e.id) { entries.get(e.id).display = String(e.name); if (!names.has(e.name)) names.set(String(e.name), e.id); }
      const tok = kindToken(e.kind);
      if (tok && tok !== e.id && !names.has(tok)) names.set(tok, e.id);
    }
  }
  for (const [alias, id] of Object.entries(TACTIC_ALIASES)) if (entries.has(id)) names.set(alias, id);
  const fromRegistry = entries.size > 0;
  for (const s of schedule?.data.entries || []) {
    const name = String(s.name || s.key);
    const form = s.form ? String(s.form) : null;
    // Which registry entry is this schedule row? Same key; a form suffix (rw-at for rw (at-location));
    // else the base entry of the same name, an alias, or the syntax-kind token.
    let id = entries.has(s.key) ? s.key : null;
    if (!id && form) {
      const f = form.replace(/^\+/, '');
      id = [...entries.keys()].find((k) => k.startsWith(`${name}-`) && f.startsWith(k.slice(name.length + 1))) || null;
    }
    if (!id) id = names.get(name) || null;
    if (!id && !fromRegistry) {
      id = form ? `${slug(name)}-${slug(form)}` : slug(name) || name;
      if (!entries.has(id)) entries.set(id, { id, display: name, forms: [], meaning: s.note || '', territory: '', fails: '', reading: '', firsts: [], pkg: s.package || '', kind: '', source: schedule.file, versionScoped: false });
    }
    if (!id) continue; // scheduled, but not in any generated registry yet (a later package)
    const e = entries.get(id);
    if (!form) { e.display = name; if (!names.has(name)) names.set(name, id); }
    else {
      if (!e.forms.includes(form)) e.forms.push(form);
      // A form with its own registry entry reads as the tactic plus the form: `rw (at-location)`.
      if (e.id !== name && e.display === e.id) e.display = `${name} (${form})`;
    }
    e.firsts = mergeFirsts(e.firsts, firstsOf(s.introduced_in));
  }
  return {
    entries,
    resolve: (name) => { const id = names.get(String(name)) ?? (entries.has(name) ? name : null); return id ? entries.get(id) : null; },
  };
}

/** A library constant: a capitalised dotted name (Or.inl, Nat.dvd_add) or a registry `constant`. */
const looksConstant = (s) => /^[A-Za-z_][\w'!?]*(\.[\w'!?]+)+$|^[A-Z][\w'!?]*$/.test(String(s));

export function constructIndex({ regs = [], schedule = null } = {}) {
  const constants = new Map();
  const notation = [];
  for (const reg of regs) {
    for (const e of reg.data.entries || []) {
      const entry = { id: e.id, display: e.constant || e.id, reading: e.reading || '', meaning: e.meaning || '', firsts: firstsOf(e.introducedBy), pkg: reg.data.package || '', counts: e.counts !== false, source: reg.file, type: e.type || null };
      // A constant registered in both packages (Setoid: core at 41-00, math at 32-05) keeps the first
      // entry's text and every package's introducing lessons (DECISIONS/open-32-05-setoid-registry).
      // A notation entry in both packages (`noncomputable`, `equiv-rel`) is one entry the same way.
      if (e.constant) { if (!constants.has(e.constant)) constants.set(e.constant, entry); else { const c = constants.get(e.constant); c.firsts = mergeFirsts(c.firsts, entry.firsts); } } else {
        const n = notation.find((x) => x.id === entry.id);
        if (n) n.firsts = mergeFirsts(n.firsts, entry.firsts); else notation.push(entry);
      }
    }
  }
  const fromRegistry = constants.size + notation.length > 0;
  for (const row of schedule?.data.rows || []) {
    for (const it of row.items || []) {
      const first = { lesson: String(row.lesson), paths: [] };
      if (looksConstant(it) && /\./.test(it)) {
        if (constants.has(it)) { const e = constants.get(it); e.firsts = mergeFirsts(e.firsts, [first]); continue; }
        if (!fromRegistry) constants.set(it, { id: it, display: it, reading: '', meaning: '', firsts: [first], pkg: row.package || '', counts: false, source: schedule.file, type: null });
      } else if (!fromRegistry && !notation.some((n) => n.display === it)) {
        notation.push({ id: `${slug(it) || 'item'}-${notation.length + 1}`, display: it, reading: '', meaning: '', firsts: [first], pkg: row.package || '', counts: true, source: schedule.file, type: null });
      }
    }
  }
  return { constants, notation, resolve: (name) => constants.get(String(name)) || null };
}

/** Is some introducing lesson of the entry at or before `lessonId` in course order? */
export function introducedBy(entry, lessonId) {
  if (!entry || !entry.firsts.length) return true; // nothing to compare against
  return entry.firsts.some((f) => f.lesson <= lessonId);
}

/**
 * The `#check` cards a Lean file pins under `#guard_msgs` (AUTHORING §3.7 rule 6): Map(name ->
 * { line, info }), `info` being the pinned message ("Nat.cast_add.{u_1} … : ↑(m + n) = ↑m + ↑n").
 * A Mathlib-branch lesson may cite such a name with {{name …}} (open-30-requests §4).
 */
export function pinnedCheckCards(text) {
  const out = new Map();
  const lines = String(text).replace(/\r\n?/g, '\n').split('\n');
  lines.forEach((l, k) => {
    const m = /^\s*#check\s+@?([^\s(]+)\s*$/.exec(l);
    if (!m || k < 1 || !/^\s*#guard_msgs\b.*\bin\s*$/.test(lines[k - 1])) return;
    // The pinned message is the doc comment directly above #guard_msgs: /-- info: Name … -/
    let a = k - 2;
    while (a >= 0 && !/\/--/.test(lines[a])) a--;
    const info = a >= 0 ? lines.slice(a, k - 1).join('\n').replace(/^\s*\/--\s*info:\s*/, '').replace(/\s*-\/\s*$/, '').trim() : '';
    if (!out.has(m[1])) out.set(m[1], { line: k + 1, info });
  });
  return out;
}
