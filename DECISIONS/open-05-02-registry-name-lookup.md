<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-05-02 `{{tactic …}}` and `{{name …}}` resolve nothing against the generated registries

Status: open question (site owner, then integrator). Recorded 2026-11-29 by the lesson builder for 05-02. Same cause as `DECISIONS/open-05-04-site-registry-keys.md`; this file records the evidence found independently and, in the table below, what 05-02 does about it.

## Evidence

`site/build.mjs` builds its lookup sets from a `name` field:

```js
const TACTIC_NAMES = new Set((TACTIC_REG?.data.entries || []).map((e) => e.name));
const CONSTRUCT_NAMES = new Set((CONSTRUCT_REG?.data.rows || CONSTRUCT_REG?.data.entries || []).flatMap((r) => r.items || [r.name]).filter(Boolean));
```

`loadRegistry` prefers `generated/tactics.core.json` and `generated/constructs.core.json` when they exist, and they do. Their entries carry `id` (and, for constants, `constant`), never `name`; only the seeds `generated/schedule.*.json` have `name`. So both sets are empty, and every `{{tactic rcases}}` or `{{name Or.inl}}` in a chapter lesson fails the build with "unknown tactic in {{tactic rcases}}" / "unknown constant in {{name Or.inl}}". The site fixture builds because its root has no `tactics.core.json` and falls back to the schedule seed.

Checked with `node -e` on the two registries: 0 of 76 tactic entries and 0 construct entries have a `name` field.

## Workaround in 05-02

The lesson writes the names in backticks. These places should become substitutions once the lookup is fixed (line numbers in `chapters/05-connectives/lessons/02-disjunction-is-an-inductive-with-two.md` as of this record; search for the backticked name in the sentence quoted):

| Where | Now | Becomes |
|---|---|---|
| REASON, "`Or.inl` is read "or, in left"…" | `` `Or.inl` ``, `` `Or.inr` `` | `{{name Or.inl}}`, `{{name Or.inr}}` |
| REASON, the connective table | `` `And.intro` ``, `` `Or.inl` ``, `` `Or.inr` `` | `{{name …}}` for each |
| REASON, "It was built by `Or.inl` or by `Or.inr`" | backticks | `{{name Or.inl}}`, `{{name Or.inr}}` |
| REASON, "The tactic `rcases` does the split" | `` `rcases` `` | `{{tactic rcases}}` |
| REASON, "The tactic `cases` does the same split" | `` `cases` `` | `{{tactic cases}}` |
| REASON, "The tactic `left` picks `Or.inl` … `right` picks `Or.inr`" | backticks | `{{tactic left}}`, `{{name Or.inl}}`, `{{tactic right}}`, `{{name Or.inr}}` |
| REASON, the divisor fork, "one use of `Nat.dvd_trans`" | backticks | `{{name Nat.dvd_trans}}` |

## Request

Read the identifier the registries actually carry, for example `e.name ?? e.id` for tactics and `r.items || [r.constant ?? r.name ?? r.id]` for constructs (constants are listed by `constant`; `{{name}}` takes a constant name). Then the integrator, or the 05-02 builder, applies the table above.
