<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-site Back-references on the routes of Mastery (mathematics)

Status: resolved 2026-12-09 ("Integrator resolution (Phase 5 fixes, 2026-12-09)"). Recorded 2026-12-09 by the site owner, while applying the Mastery review's site items.

## Evidence

The Mastery review found that the site expanded only the first entry of a `path_choice`, so it showed Mastery (mathematics) as the whole Core: Mathematics route. `site/lib/paths.mjs` now expands a `path_choice` as the engine does (`Course.expand`): one variant per base path, each with the Mastery `closure`, and the base path's fast lane kept for the Math lens (the engine's variant 2). `./prove path mastery-math --list` and the site agree on all three variants (checked 2026-12-09 against the built engine).

The route-aware back-reference lint (`lint.lintRouteRefs`) now reads those routes too. A learner on Mastery (mathematics) who came through Mathematics express never takes 09-01 to 09-05, 11-04, 11-05 or 26-03, and the closure gives them 09-06 and 11-06 without the lessons before them; on the Math lens's fast lane, 01-04 is replaced by 01-00. These paragraphs point back to a lesson such a learner never visited:

| File and line | Points back to | From |
|---|---|---|
| `chapters/09-recursion-and-specs/lessons/06-run-it-a-verified-function-in.md:25` | 09-02, 09-05 | 09-06 |
| same file, lines 45, 164, 293, 370 | 09-05, 09-02, 09-01, 09-04 | 09-06 |
| `chapters/11-stuck/lessons/06-shrink-the-problem-long-goals-fragile.md:26`, `:210` | 11-05, 11-04 | 11-06 |
| `chapters/41-under-the-hood/lessons/02-what-inductive-generates.md:104` | 09-03 | 41-02 |
| ~~`chapters/42-proof-engineering/lessons/05-working-at-community-scale.md:26`~~ | ~~11-04~~ | 42-05: resolved 2026-12-09 (recall card and RECALL paragraph now name 42-03; AUDIT-LOG/42.md, fixer round 3) |
| `chapters/43-macros/lessons/01-how-lean-reads-a-file.md:187` | 01-04 (also off the Math lens's fast lane through Core: Mathematics) | 43-01 |
| `chapters/45-proofs-in-an-ai-world/lessons/03-auditing-an-ai-proof.md:181` | 09-04, 26-03 | 45-03 |

## What the site does now

These routes are `soft` in the lint: a back-reference missing only on them is a warning that names the route ("mastery-math through math-express"), not an error. Every route the lint checked before stays an error.

## Request

1. Chapter owners: give each paragraph an alternative or a qualifier, as the warning says ("on the core paths, …", or "(or {{lesson …}} on the fast lane)"). For 09-06 and 11-06, which the closure supplies on their own, a sentence that names what the reader needs from the earlier lessons of the chapter is enough.
2. Integrator: decide whether the closure should also bring the lessons a closure lesson's own prose leans on (09-06 leans on 09-01 to 09-05), or whether the prose should stand alone.
3. Site owner, once both are answered: make these routes hard (drop `soft` in `ROUTES`, `site/build.mjs`).

Added 2026-12-09 (chapter 42 fixer): the RECALL check ("recall item on every route") now reads `ROUTES` too, with the same `soft` rule. On the math-express route it warns on 09-06 (recall 09-02-a, 09-05-a) and 11-06 (recall 11-05-a), the same closure lessons as above; request 2 covers them.

Added 2026-12-09 (Phase 4 final gate): the same closure broke two references in `./prove check --all`. `09-06-ex2m` was refused "`Nat.dvd_gcd` is introduced in 09-01, a lesson that not every path through lesson 09-06 takes … one route of Mastery (mathematics) does not take it", and `11-review` the same for `ite_eq_left` and `ite_eq_right` (11-01). Fixes: `Nat.dvd_gcd` is also introduced at 09-06 on `mastery-math` (`also_introduced_in` on the 09-01 row of `generated/schedule.constructs.json`, 09-06's `constructs`, and a `#check` card in 09-06's math block, which already glossed it); `11-review` sets `search = true` (allowed from 11-03 on core paths, and every route through 11-06 takes 11-03 first). Request 2 above still decides whether the closure should bring 09-01 and 11-01 instead; if it does, both fixes can be reverted.

## Integrator resolution (Phase 5 fixes, 2026-12-09)

1. Request 2 decided: closure-lesson prose must stand alone; the closure is not widened (`DECISIONS/0009-integrator-rulings-phase5.md`, ruling 2). 44-02 no longer requires 09-06 (it glosses `#[a, b]` and `xs[i]!`; `#[…]` is introduced again at 44-02, `Array.size` and `Array.toList` at 44-04, on `mastery-math`), so 09-06 is off the math-express route of Mastery (mathematics). 11-06 stays in the closure for 42-01.
2. Request 1 applied by the integrator for the remaining rows: 11-06 (RECALL card `11-05-a|08-04-a`, RECALL sentence with 08-04 as the alternative, the 11-04 lemma described as proved in the file), 41-02 (09-03 qualified and glossed), 42-04 (09-06 qualified, elan glossed; a new row once 09-06 left the route), 43-01 (01-00 as the fast-lane alternative to 01-04), 45-03 (09-04 and 26-03 qualified "on the core paths", each tag defined in place). `Nat.dvd_mul_left` is introduced again at 10-01 on `math-express` and `mastery-math` (#check card), so 45-02-ex2m's reference passes on that route.
3. Request 3 applied: `ROUTES` in `site/build.mjs` marks no route `soft`. `node site/build.mjs` reports no back-reference or RECALL warning; a regression on any route is now an error.

