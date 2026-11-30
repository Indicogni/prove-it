<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-05-01 `{{name …}}` and `{{tactic …}}` in lesson 05-01 wait for the registry-key fix

Status: open question (site owner, then integrator). Recorded 2026-11-29 by the lesson builder for 05-01. Same cause as `DECISIONS/open-05-04-site-registry-keys.md`; this file records only what 05-01 does about it.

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
