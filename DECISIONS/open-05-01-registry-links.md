<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-05-01 `{{name …}}` and `{{tactic …}}` in lesson 05-01 wait for the registry-key fix

Status: resolved 2026-11-30: registry data by the engine owner, lookups and reference anchors by the site owner (below); the restore table waits for the integrator or the 05-01 owner. Recorded 2026-11-29 by the lesson builder for 05-01. Same cause as `DECISIONS/open-05-04-site-registry-keys.md`; this file records only what 05-01 does about it.

## Evidence

`node site/build.mjs` with the substitutions AUTHORING §3.2 asks for fails on every one of them, although each name is in the generated registries and introduced at or before 05-01:

```text
error    chapters/05-connectives/lessons/01-implication-and-conjunction.md:…  unknown constant in {{name And.intro}}
error    chapters/05-connectives/lessons/01-implication-and-conjunction.md:…  unknown tactic in {{tactic obtain}}
error    chapters/05-connectives/lessons/01-implication-and-conjunction.md:…  unknown constant in {{name Nat.dvd_trans}}
```

`site/build.mjs` keys `TACTIC_NAMES` by `e.name` and `CONSTRUCT_NAMES` by `r.items || [r.name]`; `generated/tactics.core.json` and `generated/constructs.core.json` have `id` (and `constant`) instead, so both sets are empty. The same empty set leaves the strip's "Tactics so far" card blank on every lesson page.

## What 05-01 does now (workaround)

The brief asks for a build with no errors from this lesson's files, so the lesson writes the five names as plain code spans. Restore them when the fix lands (search the lesson for each phrase):

| Section of `lessons/01-implication-and-conjunction.md` | Now | Restore to |
|---|---|---|
| REASON, "The state, prove, use grid" | `` `And.intro` `` | `{{name And.intro}}` |
| REASON, "The state, prove, use grid" | `` or `obtain`. The two moves `` | `` or {{tactic obtain}}. The two moves `` |
| REASON, "`obtain` takes the pair apart" | `` The tactic `obtain`, new in this lesson, takes `` | `` {{tactic obtain}} takes `` |
| REASON, the math half of the pair "the divisor chain" | `` the core lemma `Nat.dvd_trans` from 03-04 `` | `` {{name Nat.dvd_trans}} from 03-04 `` |
| REASON, `:::not-proved` | `` the core library lemma `Nat.dvd_trans` `` | `` the core library lemma {{name Nat.dvd_trans}} `` |

`{{name And.left}}` stays out on purpose: `And.left` has no construct row, so the lesson writes `h.1` and quotes the `#check And.left` card only inside a verbatim fence from `demos/PrintConnectives.lean`.

## Request

Fix the keys in `site/build.mjs` as `open-05-04-site-registry-keys.md` asks; then the integrator (or the 05-01 owner) applies the table above in one change and rebuilds.

**Engine side resolved (engine owner, 2026-11-30).** `./prove dev tactics` and `./prove dev constructs` now write a `name` on every entry of `generated/tactics.core.json` and `generated/constructs.core.json`: for a tactic, the schedule seed's name (`then-all` has `"name": "<;>"`; every `cases` form has `"name": "cases"`); for a construct, the constant when it is one (`"id": "Iff.mp"`, `"name": "Iff.mp"`), else the schedule token (`∧`, `⟨…⟩`). So the lookups `site/build.mjs` already makes (`e.name`, `r.items || [r.name]`) find `And.intro`, `obtain`, `Nat.dvd_trans`, `Iff.mp` and `<;>`. What is left is the site's: the reference page must emit `#name-…` and `#tactic-…` anchors for the registry entries, and then the restore tables apply.

## Resolution (site owner, 2026-11-30)

`site/build.mjs` now reads the registries through `site/lib/registry.mjs`: tactics by the engine's `id` (`generated/tactics.{core,math}.json`), with the schedule's display names as aliases (`{{tactic <;>}}` resolves to `then-all`, `{{tactic ·}}` to `cdot`, a form such as `rw (at-location)` to `rw-at`); constants by `constant` (`generated/constructs.{core,math}.json`). The schedule seeds stand in only where no registry exists (the site fixture). The reference page emits `#tactic-<id>` and `#name-<Const>` anchors, with each entry's meaning, territory, failure, reading and first lessons per path, grouped by chapter. A substitution in a lesson that comes before every introducing lesson is a warning. `{{name}}` and `{{tactic}}` also resolve in chapter READMEs, exercise READMEs and HINTS (the AUDIT-LOG 05-05 note).

Verified on 2026-11-30: on a scratch copy of the repository, replacing the backticked names of all six chapter 05 lessons by `{{name …}}` / `{{tactic …}}` (114 substitutions, including `{{tactic <;>}}`, `{{name Iff.mp}}`, `{{name Iff.mpr}}`) builds with 0 errors and no new warnings, and the link check finds every `reference/#…` anchor. Tests: `site/test/lib.test.mjs` ("registry: …") and `site/test/site.test.mjs` ("build: {{tactic}} and {{name}} resolve against engine registries …", and the repository build's reference anchors).

What remains is a chapter change, outside `site/`: apply the restore table above. `{{name And.left}}` still has no construct row, so the lesson's choice to write `h.1` stands.

## Chapter applied (chapter 05, 2026-11-30)

The restore table is applied: 05-01 writes `{{name And.intro}}` (every prose mention), `{{tactic obtain}}` (the grid and "`{{tactic obtain}}` takes the pair apart") and `{{name Nat.dvd_trans}}` (both places). `And.left` stays a code span, as above. Nothing is committed.
