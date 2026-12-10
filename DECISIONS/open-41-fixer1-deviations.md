<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-41 Fixer round 1: deviations, cuts and plans

Status: resolved 2026-12-09 (chapter 41 content fixer): §3 is superseded by the `41-03-ex4m` that shipped (sums of classes, now a stretch item), and §6 is dropped (see §6). Before: open: "6. Items that write the 41-04 constructs", chapter 41, the plans of §3, §4 and §6 waited on construct rows (`open-41-construct-rows.md` §4). Recorded 2026-12-08 by the chapter 41 fixer (round 1).

## 1. Stage IV (AUTHORING §3.3) in the Core items and the gate

**What changed.** Each lesson now has a Core variant whose key statement the learner writes, in the file's `helpers` region, pinned by a hidden check (`helpers_checked`) that uses it as a proof of the exact statement: `41-00-ex2` (`minute_not_respected`), `41-01-ex2` (`map_tag`, `map_id`, at every floor), `41-02-ex2` (`sizeR_eq`), `41-03-ex2` (`transport`), `41-04-ex2m` (`divides3_iff`), `41-05-ex2` (`fast_eq`). Gate 41 and its twin now lock only the kill theorems that grade the learner's relation (§5.1 kind 5, as chapters 34 to 36 do), `add_respects` among them; the learner states the six (twin: five) theorems about `add`, `neg`/`total` and the classes, named in the README's interface table with their explicit arguments. GAP comments in Core items are one-line goals; the methods moved to each item's hint 2.

**Deviations, with reasons.**

- **The kills stay locked.** §3.3 says the stage IV gate "supplies only the interface". A learner definition can only be graded by kill theorems whose statements the course fixes (§5.1 kind 5); they are part of the interface, as in Gates 34 to 36.
- **`41-01-ex2` does not have the learner change `Tagged`'s binder.** The finding asked for `Tagged (α : Type)` shipped, with locked uses on a proof and a box, so that the learner generalises it. Two engine facts prevent that: the statement lock elaborates the starter's statements, and a locked use on a proof does not elaborate against `(α : Type)` (the lock then records `sorry`; verified, "statement was changed: expected `sorry = 7`"); and a GAP region's starter keeps the solution's declaration header (`tools/Common/Gap.lean`, `placeholderBody`), so a header the learner must change cannot ship in a region. The item keeps the skill in another form: the learner states `map_tag` and `map_id` in `helpers`, where `Sort u` is refused until `open-41-construct-rows.md` §2 lands, so they must write binders that range over every floor (`{α β}`), and the hidden checks use both at `Sort v`. `{α β : Type}` fails them with a universe mismatch (learner walk on a scratch copy). Restore when §2 lands: allow `Sort u` in the statements; a binder change in the structure itself needs an engine form for "a header the learner rewrites".
- **Hidden witnesses.** A learner-stated theorem cannot be named in `witness_applies` ("course problem: `witness_applies` names `transport`, which the challenge does not declare"), so `41-03-ex2`'s witness lives in its hidden fragment, unchecked by the applies rule.

## 2. Lesson structure

- **The required `:::built-but` moved from 41-05 to 41-03.** 41-05's two blocks rendered `@readonly` demos (`SkipKernelBuilds`, `KernelRejects`: `import Lean`, `run_cmd`, `addDecl`, not only an option), which §3.7 rule 7 keeps to hook, `:::preview` and `:::deeper`. Directives do not nest, so both moved into the existing preview fold as prose bullets with `{{output}}` and `{{fact}}`; the trunk keeps a prose summary. The chapter's built-but is now `demos/Footprints.lean` in 41-03 (a file that builds clean while one theorem rests on a declared axiom), and 41-05 gained a non-read-only `:::read-the-error` (`demos/TermMismatch.lean`).
- **41-04's `RwNoUnfold` read-the-error was removed** to keep REASON within 1,600 words after the four new read-the-error blocks the findings asked for (`OrNoData`, `DecideNeedsInstance`, `ChoiceDecideStuck`, `GcdSubStuck`); the same message is read in card `41-04-b` and in the transparency table's plain-words column.
- **`noncomputable` is proposed at 41-02, not 41-04** (`open-41-construct-rows.md`, fixer note).
- **`decide +kernel` and `with_reducible_and_instances`** appear only in `:::deeper` from `@readonly` demos (`KernelIgnoresIrreducible.lean`, `InstanceReducible.lean`): neither is on every path at 41-04.
- **Optional figure I4107** (funext as a quotient) was not drawn; card `41-03-a` now tests only the trunk fact.

## 3. Mathlib practice items under `math/chapters/41-under-the-hood/` (blocked; tier-1 cut #7 until the engine lands)

The brief asks for math-lens Mathlib practice items there. The engine cannot resolve an item under `math/chapters/4x-…` (`open-41-05-requests.md` §2), so the chapter's math-lens Core items stay core `ex2m` items, and `41-05-ex2m` runs its Mathlib file from that folder as an answers-only item. **Plan once §2 lands:** one graded Mathlib item, `41-03-ex4m` "the classical footprint of ℝ": the learner proves `(2 : ℝ) + 2 = 4` and `0 < Real.sqrt 2` with `norm_num`/`positivity`, then writes in `ANSWERS.toml` which of `Real.linearOrder` and `Real.instField` each proof reaches (evidence: `math/chapters/41-under-the-hood/demos/RealFootprint.lean`, which now pins both instances' footprints).

## 4. AI items

The brief's second AI item is cut (cut #2, recorded here; one AI item, `41-ai1`, ships). `41-ai1`'s README now says that any honest proof of `zero_add_honest` counts, `Nat.zero_add` (07-02) included.

## 5. Not done this round, and why

- The programmer, mathematician and student reader passes and a full learner walk in the real course wait for `open-41-construct-rows.md` §1, as the finding itself conditions them; until then six items cannot pass in the course. Builder walks this round used a scratch copy with the rows hand-added (`AUDIT-LOG/41.md`).
- The mutant-kill row of the definition of done is unverified in the course for the same reason (`open-41-engine-requests.md` §5).

## 6. Items that write the 41-04 constructs (plan, waiting on `open-41-construct-rows.md` §4)

Once `@[irreducible]` and `with_reducible` have rows, `41-04-ex2` gains a learner region that seals a second storage helper with `@[irreducible]` and states its characterising lemma, graded by the same kind of hidden check as the stage IV items above.

**Dropped (chapter 41 content fixer, 2026-12-09).** The plan is not applied. `41-04-ex2` already practises the skill 41-04 asks of a caller: proving facts about a definition sealed with `@[irreducible]` through its published equation, with `unfold` and `decide` turned off. Writing the seal and choosing the characterising lemma is the author's side of the same API, which lesson 42-02 ("Designing a lemma API") teaches: seal a definition, publish its equations, and prove callers' facts through them. A second learner region with its own hidden check would add a Core step to a lesson already at its time stamp, for a skill the next chapter teaches. Reopen if a reader walk shows learners reaching Gate 42 unable to write `@[irreducible]` with an equation lemma.

## 3, superseded

The `41-03-ex4m` that shipped is "sums of classes" (`Quotient.lift₂` on the integers modulo 3), not "the classical footprint of ℝ": the two-argument lift is what the mathematics path needs before Gate 41. It is a stretch item, as its siblings `40-05-ex4m` and `42-04-ex4m` are. `math/chapters/41-under-the-hood/demos/RealFootprint.lean` stays as a demo.
