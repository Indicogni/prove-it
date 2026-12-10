<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-41 Schedule rows and registry entries chapter 41 needs

Status: open (integrator: schedule rows and `chapter.json`; engine owner: registry entries where a name has none). §1 is **blocking** for Gate 41, its twin and every 41-00 and 41-03 item on the `mastery-math` path; §2 to §4 are blocking for the items of 41-02 to 41-04 that write the names. Recorded 2026-12-08 by the chapter 41 lead.

## Evidence

A policy spike on a scratch copy (`.prove-out/scratch/lead41/course`, deleted after the run): a 41-03 item whose reference proves `Quotient.mk modSetoid 2 = Quotient.mk modSetoid 7` with `apply Quotient.sound` and `Quotient.mk modSetoid 2 ≠ Quotient.mk modSetoid 3` with `Quotient.exact`, graded with `./prove --root <copy> check 41-03-ex1 --reference`:

```text
policy: `Quotient.sound` is not available yet at lesson 41-03; it is introduced later (line 15, ProbeEx.two_eq)
policy: `Quotient.exact` is a real library name, but it is not introduced in the course yet, so it cannot be used here; prove the step from what the course has introduced (line 22, ProbeEx.two_ne)
policy: `Nat.rec` is a real library name, but it is not introduced in the course yet, so it cannot be used here; prove the step from what the course has introduced (line 23, ProbeEx.two_ne)
```

The first line is the path intersection: the core registry introduces `Quotient.sound` at 41-00 only, and 41-00 is not on `mastery-math`. Learners on that path meet quotients in 32-05, a math-package lesson whose row lives in the math registry, which a core item never reads (`Prove.Check.policyInput`: core items load `constructs.core.json` only).

The same spike, extended, refused `grind`, `simpa`, `split`, `try?`, `ext` and `decide +kernel` at 41-03 ("introduced in …, a lesson that not every path through lesson 41-03 takes"): variant 3 of `./prove path mastery-math --list` (through `math-express`) skips 09, 10-03 to 10-05, 11 except 11-03, 12-04 and chapters 20 to 26. By the same rule `subst` (21-02), `injection` (24-03), `bv_decide` (23-02) and `trace_state` (11-06) are out too. That is not a request; every chapter 41 brief keeps to the intersection.

## §1 Quotients on both Mastery paths (BLOCKING)

**Request.** In `generated/schedule.constructs.json`, extend the 41-00 row (core) to the names Gate 41 and the chapter's quotient items write, and make the math-path introduction visible to core items:

| Row | Items | Paths |
|---|---|---|
| 41-00 (core) | `Setoid`, `Quotient`, `Quotient.mk`, `Quotient.lift`, `Quotient.sound` (present); add `Quotient.exact`, `Quotient.ind`, `Quotient.lift₂`, `Equivalence`, `Equivalence.refl`, `Equivalence.symm`, `Equivalence.trans`, `≈` | `mastery-software` |
| `also_introduced_in` on the 41-00 row | the same items except `Quotient.lift₂` | lesson 32-05, paths `["mastery-math"]` (32-05 teaches each of them, `math/chapters/32-sets-and-functions/lessons/05-…`) |
| `also_introduced_in` on the 41-00 row | `Quotient.lift₂` | lesson 41-03, paths `["mastery-math"]` (32-05 does not teach it; 41-03 shows its `#check` card from `demos/QuotientCards.lean`) |

and the same lists in `chapter.json` (41-00's `constructs`; `Quotient.lift₂` in 41-03's). `≈` needs a registry entry with its reading ("is related to", typed `\approx`) if the core registry has none.

**What the chapter does now.** The briefs keep these names out of learner regions and references until the rows land only where a lesson can do without them; Gate 41, its twin and the 41-00 and 41-03 quotient items cannot, and their AUDIT-LOG entries record them as blocked on this section.

## §2 41-01 Universes

**Request.** Rows at 41-01 (all paths): the command `universe` (`Lean.Parser.Command.universe`), the term `Sort u` (`Lean.Parser.Term.sort`), and `Type u` with a level argument if the registered `Type` entry (01-04) does not already accept the level (the engine owner confirms which kind a level argument parses to). Readings: `Sort u` "sort u", `Type u` "type u".

**What the chapter does now.** Universe-polymorphic definitions appear in demos (`demos/UniversePoly.lean`) and in supplied, locked parts of items; learner regions do not write `universe` or `Sort` until the row lands.

## §3 41-02 and 41-03 library names

**Request.** Rows (constants, core, all paths unless noted):

- 41-02: `Nat.rec` (its `#check` card is in `demos/TreeRecursor.lean`), `Nat.casesOn` if a builder shows it, and `noncomputable` (core entry: the math registry has it at 32-04), because 41-02 meets the code generator's refusal of a recursor (`demos/RecursorNoCode.lean`) and its Core item writes a `noncomputable def` with `Tree.rec`; 41-03 revisits it with choice (M23). For `mastery-math`, an `also_introduced_in` of lesson 32-04 for `noncomputable`.
- 41-03: `funext` as a constant (the tactic has its row at 07-04; the term `funext h` does not), `Quot`, `Quot.mk`, `Quot.lift`, `Quot.ind`, `Nonempty`, `Nonempty.intro`, `Classical.choose`, `Classical.choose_spec`. For `mastery-math`, an `also_introduced_in` of lesson 32-04 for `Classical.choose` and `Classical.choose_spec`, which 32-04 teaches.

**What the chapter does now.** 41-03's Diaconescu proof lives in `demos/Diaconescu.lean`, outside any policed item. The 41-03 Stretch that fills in one step of it waits for this section.

## §4 41-04 transparency and proof irrelevance

**Request.**

- Schedule rows at 41-04 for the registered attributes waiting on a row: `attr-reducible` (`@[reducible]`) and `attr-irreducible` (`@[irreducible]`) (`./prove dev constructs --check` lists both as "registered, waiting for a schedule row").
- A tactic registry entry and schedule row for `with_reducible` (`Lean.Parser.Tactic.withReducible`) at 41-04, the one tactic 41-04 introduces.
- Constants at 41-04: `proof_irrel`, `Subsingleton`, `isTrue`, `isFalse` (cards in `demos/ProofIrrelevance.lean` and `demos/PrintDecidable.lean`).
- 41-04 also uses subtypes on both Mastery paths: chapter 40's `DECISIONS/open-40-construct-rows.md` §1 (subtypes at 40-00 on `mastery-math`) covers it.

**What the chapter does now.** The transparency demos (`demos/Transparency.lean` and its six failing companions) are unpoliced demos; learner regions in 41-04 items use `unfold`, `show`, `exact` and `rfl` until the rows land.

## §5 Smaller names the briefs avoid

`True` and `True.intro` have no row (`True.intro` is "registered, waiting for a schedule row"); a learner region that writes `True` is refused today. `Nat.add_mod`, `Nat.add_succ` and `Nat.succ_ne_zero` have no row; chapter 41 items use `omega` with numeral moduli instead. No request unless the integrator prefers rows.

## Restore table (chapter applies when a row lands)

| Section | Files | Workaround now | Restore |
|---|---|---|---|
| §1 | `gate/`, `gate/twin/`, 41-00 and 41-03 items | none possible; recorded as blocked | run `--reference` on both Mastery paths; delete the AUDIT-LOG blocker line |
| §2 | 41-01 items | `universe` and `Sort u` only in supplied lines | let learner regions write them where the brief asks |
| §3 | 41-02, 41-03 items; the 41-03 Stretch | recursor and choice names only in supplied lines and demos | allow them in learner regions; ship the Stretch |
| §4 | 41-04 items | `unfold`/`show` in learner lines | allow `with_reducible` and the attributes where the brief asks |

## Note from the 41-04 builder (2026-12-08)

Not blocking; 41-04 ships within today's rows. Evidence from `./prove check 41-04-ex1` on a scratch copy (deleted): a learner line writing `x.val` on a value of `{n : Nat // n ≠ 0}` is refused at 41-04 ("`Subtype.val` is not available yet at lesson 41-04"), which is open-40-construct-rows §1 seen from chapter 41; the 41-04-ex1 README asks for `x.1` instead. `Subtype.ext` is refused as unregistered; no 41-04 item needs it. The 41-04 builder added `demos/IrreducibleRfl.lean` (`rfl` on an `@[irreducible]` definition, `expect = "error rfl-failed"`) for the lesson's transparency table. Restore when §4 lands: the lesson may write `{{name proof_irrel}}`, `{{tactic with_reducible}}`; no item changes are needed.

## Note from the chapter 41 integrator (2026-12-08)

Still open and still blocking; nothing here changes the request. Evidence that the rows are the only obstacle: on a scratch copy (`.prove-out/scratch/int41/course`, deleted) whose `generated/constructs.core.json` gave `Setoid`, `Quotient`, `Quotient.mk`, `Quotient.lift`, `Quotient.sound`, `Quotient.exact`, `Quotient.ind` and `Quotient.lift₂` introductions at 41-00 and 32-05 (and `Quotient.lift₂` also at 41-03), and `Nat.rec` one at 41-02, every blocked item passes `--reference`: `41-00-ex2m`, `41-02-ex1`, `41-02-ex2m`, `41-review`, `--gate 41` and `--gate 41 --twin` ("goal met: pass … tactics within the 41-0N policy"). In the course today, `node scripts/ci/referenced-items.mjs --core --chapters 41` reports 26 policy lines, all on those names.

41-00 now teaches `Quotient.ind` (REASON, "A statement about every class", from the pinned card in `demos/QuotientCards.lean` and the new `remOf_lt` in `demos/Buckets.lean`), because Gate 41, its twin and `41-review` need it on the software path and 41-00 did not show it. When §1 lands, add `Quotient.ind` (with the other §1 names) to 41-00's `constructs` in the front matter and in `chapter.json`.

## Fixer round 1 (2026-12-08): rows proposed in the chapter, re-escalated as BLOCKING

Per AUTHORING §4.3 and §16.1 (builders propose construct rows in their `chapter.json` in the same change as the lesson that needs them), the chapter now proposes the rows in both front matter and `chapter.json`:

| Lesson | `constructs` now | `introduces` now |
|---|---|---|
| 41-00 | `Setoid`, `Quotient`, `Quotient.mk`, `Quotient.lift`, `Quotient.sound`, `Quotient.exact`, `Quotient.ind`, `Quotient.lift₂`, `Equivalence`, `Equivalence.refl`, `Equivalence.symm`, `Equivalence.trans`, `≈` | (none) |
| 41-01 | `universe`, `Sort u` (§2) | (none) |
| 41-02 | `Nat.rec`, `Tree.rec`, `noncomputable` (§3) | (none) |
| 41-03 | the three axioms (present), `Quot`, `Quot.mk`, `Quot.lift`, `Quot.ind`, `Nonempty`, `Classical.choose`, `Classical.choose_spec` (§3), `Quotient.lift₂` (the `mastery-math` introduction of §1) | (none) |
| 41-04 | `@[reducible]`, `@[irreducible]`, `proof_irrel`, `isTrue`, `isFalse`, `Bool.Reflects` (§4) | `with_reducible` (§4) |

`node scripts/ci/split-check.mjs` reports, until the schedule rows land: "41-00 … 41-04: constructs disagree with generated/schedule.constructs.json" and "tactic 41-04: with_reducible is in introduces but not in generated/schedule.tactics.json". Those lines are the proposal, not a defect to work around.

Notes for the integrator:

- `also_introduced_in` (schedule data, not `chapter.json`): on the 41-00 row, every §1 name except `Quotient.lift₂` at lesson 32-05 for `["mastery-math"]`; `Quotient.lift₂` at lesson 41-03 for `["mastery-math"]`. 41-03 now teaches `Quotient.lift₂` with a worked example (`examples/BucketProofs.lean`, `add5`, state `@p1`) and a warm-up fold, so math-path learners practise it before Gate 41.
- `Tree.rec` stands for "the recursor of an inductive type the learner's file declares": it is not a library constant. If the registry has no form for that, drop it from the row; `41-02-ex2` passes without it today.
- `noncomputable`: CURRICULUM places it at 41-04, but 41-02 is where a learner first meets it (`demos/RecursorNoCode.lean`, `41-02-ex2`'s header), so the chapter proposes 41-02; 41-04 refers back. On `mastery-math`, `also_introduced_in` 32-04.
- `Bool.Reflects`: 41-04 prints it (`demos/PrintDecidable.lean`) to explain `Decidable`'s second field.

**Re-escalated as BLOCKING** for the definition of done (§16.2): §1 blocks Gate 41, its twin, `41-review` and `41-00-ex2m`; §3 blocks `41-02-ex1` and `41-02-ex2m`. Evidence (2026-12-08): in the course, `./prove check <ID> --reference` fails on these six only, and only on check-12 lines naming those constants (`node scripts/ci/referenced-items.mjs --core --chapters 41` → "26 errors", all policy lines); on a scratch copy with the rows hand-added to `generated/constructs.core.json` (script kept under `.prove-out/scratch/fix41/bin/rows.py` during the round, deleted after), every one of the 28 items, the gate and the twin print "goal met". Dated CI exceptions are requested in `open-41-gate-requests.md` §1 (fixer-round entry).

Once the rows land: rerun `--reference` on all six on both Mastery paths (`./prove path mastery-math --list` variants and `mastery-software`), delete the "Known issue (2026-12-08)" lines from `gate/README.md`, `gate/twin/README.md`, `review/REVIEW.md` and the READMEs of `41-00-ex2m`, `41-02-ex1` and `41-02-ex2m`, and rerun the mutant evidence (`AUDIT-LOG/41.md`).

## Fixer round 2 (2026-12-08): still not landed; items blocked, chapter withheld

`generated/schedule.constructs.json` and `generated/constructs.core.json` are unchanged since 2026-12-02: neither holds `Quotient.lift₂` or `Nat.rec` (`grep -c` gives 0 for both files). The integrator has not landed §1 or §3 this round, and the chapter does not edit generated schedule data. Per the round-2 finding:

- The six "Known issue" paragraphs are gone from `gate/README.md`, `gate/twin/README.md`, `review/REVIEW.md` and the READMEs of `41-00-ex2m`, `41-02-ex1`, `41-02-ex2m`. Learners are not told to ignore grader lines.
- `41-00-ex2m`, `41-02-ex1`, `41-02-ex2m`, `41-review`, Gate 41 and its twin are recorded as **blocked** in `AUDIT-LOG/41.md`, and the chapter is **withheld from release** until the rows land and the checks of the restore table pass on both Mastery paths.
- A seventh item joins them: the new math-lens Core item `41-03-ex4m` (`math/chapters/41-under-the-hood/exercises/03-ex4m-sums-of-classes/`) writes `Quotient.lift₂` and needs it at 41-03 on `mastery-math` in the math registry too (`generated/constructs.math.json` has `Setoid`, `Quotient`, `Quotient.mk-math`, `Quotient.lift-math`, `Quotient.sound-math`, `Quotient.exact`, `Quotient.ind` at 32-05, and no `Quotient.lift₂`). It is also blocked on the engine: `./prove check 41-03-ex4m` prints "no item, file or folder", the same resolver gap as `40-05-ex4m` (`open-40-engine-requests.md` §4, fixer round 1). Its reference compiles (`cd math && lake env lean solutions/chapters/41-under-the-hood/exercises/03-ex4m-sums-of-classes/SumsOfClasses.lean`, exit 0).
- §2 (`universe`, `Sort u`) has not landed either. `41-01-ex2` keeps `Sort u` out of learner lines; its README now only warns that the check does not accept `Sort u` in the learner's own lines yet, and lesson 41-01 now teaches the route that passes (a binder with no type gets a fresh level, `demos/UniversePoly.lean`, `twiceAuto`). When §2 lands: allow `Sort u` in the item and delete that README sentence.

Restore, once the rows land: run `./prove check <ID> --reference` for the seven items on every variant of `./prove path mastery-math --list` and on `mastery-software` (on the math path `Quotient.ind` and `Quotient.exact` resolve through the 32-05 rows, `Quotient.lift₂` through 41-03); run `node scripts/ci/referenced-items.mjs --core --chapters 41` until it reports 0; run `node scripts/ci/gate-attacks.mjs --only 41 --core` and check that each gate and twin mutant is refused for its `WHAT.md` reason, not on policy; then do the three reader walks and lift the release hold in `AUDIT-LOG/41.md`.

## Integrator resolution (Mastery fixes, 2026-12-09)

- **§1 landed.** The 41-00 row now holds `Setoid`, `Quotient`, `Quotient.mk`, `Quotient.lift`, `Quotient.sound`, `Quotient.exact`, `Quotient.ind`, `Quotient.lift₂`, `Equivalence` with `refl`/`symm`/`trans`, and `≈` (registry entry `equiv-rel`, read "is related to", as 41-00 and 32-05 read it; the math entry's reading changed to match). `also_introduced_in`: every name but `Quotient.lift₂` at 32-05 on `mastery-math`, `Quotient.lift₂` at 41-03 on `mastery-math`.
- **§2 landed:** a 41-01 row with `universe` (`Lean.Parser.Command.universe`) and `Sort u` (`Lean.Parser.Term.sort`); `Type u` parses to the registered `Type` kind.
- **§3 landed:** 41-02 row `Nat.rec`, `noncomputable` (core entry; `also_introduced_in` 32-04 on `mastery-math`); `Tree.rec` dropped from the row and from 41-02's `constructs` (a recursor the file declares is not a library constant, so it is never refused). 41-03 row: the three axioms, `Quot`, `Quot.mk`, `Quot.lift`, `Quot.ind`, `Nonempty`, `Classical.choose`, `Classical.choose_spec` (the last two also at 32-04 on `mastery-math`). `funext` and `Nonempty.intro` were not in 41-03's list and got no row.
- **§4 landed:** 41-04 row `attr-reducible`, `attr-irreducible` (41-04's front matter and `chapter.json` now use these registry keys, as 10-01 uses `attr-simp`), `proof_irrel`, `isTrue`, `isFalse` (`Decidable.isTrue`, `Decidable.isFalse`), `Bool.Reflects`; tactic `with_reducible` at 41-04.
- `scripts/ci/split-check.mjs` now compares a lesson's `constructs` with the schedule as sets, so an `also_introduced_in` entry may repeat names the lesson's own row has (32-04, 32-05) and order carries no meaning.
- **Engine (check 12 message):** a refusal of a name introduced on some paths only says which lesson introduces it, which path does not take it, and whether that path is the learner's (`Grade.notYet`; the constant branch used to say "introduced later"). Selftest rows 340 and 341.
- **Verdicts:** `./prove check 41 --reference`: "0 in starter state, 38 passed, 0 not met" (the math-lens `41-03-ex4m` included, after the chapter's fix of `open-41-03-ex4m-reference.md` in the same round). `--gate 41 --reference` and `--gate 41 --twin --reference`: goal met. `node scripts/ci/referenced-items.mjs --core --chapters 40,41,42,43,44,45`: 0 refused. `gate-attacks --only 41 --core`: 31 attacks, 2 accepted variants, 0 failed.
- **Restore table applied (integrator part):** `41-01-ex2`'s README no longer says `Sort u` is refused; `41-mx` and `41-04-ex1` READMEs say `x.val` and `x.1` both work (learner walks on a scratch copy: `x.val`, `x.property`, `y.1`, `y.2` in learner lines, "goal met: pass … tactics within the 41-05 policy" and "… 41-04 policy"). Left to the chapter: the 41-03 Stretch that waits for §3, the lesson's `{{name proof_irrel}}`/`{{tactic with_reducible}}` spans, the three reader walks and lifting the release hold in `AUDIT-LOG/41.md`.
