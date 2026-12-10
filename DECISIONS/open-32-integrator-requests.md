<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-32 What chapter 32 needs from the integrator, the engine owner and the site owner

Status: engine side triaged 2026-12-08, engine requests resolved or deferred with a reason (Mastery pre-flight, 2026-12-08) ("Engine owner triage (Mastery pre-flight, 2026-12-08)", below); earlier status: open; ask also that `Function.cantor_surjective` and `Function.cantor_injective` stay **unregistered**: 32-03-ex2 asks the learner to prove Cantor's theorem, and check 12 refuses the library name only while no row introduces it (the hook shows it through a `#check` demo, not `{{name …}}`). §2 and §3 are **blocking** for §16.2 (every reference solution must pass check 12); §1 is a wording fix in global files the chapter may not edit, and **blocking for §12 accuracy** (the M54 callout renders a false global truth until it lands); §4 is not blocking (the demos use `error unclassified <text>`); §5 to §7 are records; §8 is a site request, not blocking. §9 to §11 (gate builder) are engine and CI requests, not blocking. §12 to §16 (fixer round 1, 2026-12-02) and §17 (fixer round 2) are engine, generator and integrator requests, not blocking. Recorded 2026-12-01 by the chapter 32 lead.

## 1. On this pin, `Set α` is a one-field structure, not `α → Prop` (integrator, owner wording) — blocking for §12 accuracy

**Evidence.** `math/chapters/32-sets-and-functions/demos/SetIsABox.lean` pins `#print Set` under `#guard_msgs`: `structure Set.{u} (α : Type u) : Type u`, one field `Set.Mem : α → Prop`, constructor `Set.ofPred`. Mathlib's own source (`Mathlib/Data/Set/Defs.lean`) says "`Set X` is a one-field structure wrapping a predicate `X → Prop`", and `setOf` is a deprecated alias of `Set.ofPred` (since 2026-07-09). `demos/SetNotAFunction.lean` pins the two type mismatches that follow: a set where `ℕ → Prop` is expected, and a function where `Set ℕ` is expected.

**What the chapter does now.** 32-01 teaches "a set is a predicate, in a one-field box": `Set.ofPred` puts a predicate in, `∈` takes it out (`Set.mem_ofPred_eq`). It never says `Set α` *is* `α → Prop`.

**Request.** Reword, in the files the chapter does not own:

- `site/misconceptions/M54.json` `truth`: "`Set α` is `α → Prop`" → "On the course's Mathlib pin, `Set α` is a one-field structure that wraps a predicate `α → Prop`; a set is a value, not a type."
- `CURRICULUM.md` 32-01: "`Set α` is `α → Prop`" → "`Set α` wraps a predicate `α → Prop` (a one-field structure on this pin)".
- `AUTHORING.md` §2.7, the `:::from-math` row's example ("`Set α` is `α → Prop`; think characteristic function") → "`Set α` wraps `α → Prop`; think characteristic function". Owner wording.
- `tools/registry/constructs.math.json`, entry `Set α`: the meaning "sets of elements of a type, as predicates" is still right.

## 2. Construct rows (integrator: schedule rows; engine owner: registry demos) — blocking

`chapter.json` lists every proposal per lesson. A policy spike on a scratch copy (`.prove-out/scratch/ch32/course`, deleted after the run; one item per lesson holding the planned reference proofs; `./prove --root <copy> check 32-0N-ex9 --reference`) refused exactly the names below and nothing else. 32-05's spike passed as it stands.

| Lesson | Items | Counted toward the six | Refused in the spike |
|---|---|---|---|
| 32-01 | `∉`; the set-builder binder `extBinder` (part of `{x \| p x}`, which the registry has); `Set.ext`, `Set.mem_ofPred_eq`, `Even`, `Odd`, `Nat.even_iff`, `Nat.odd_iff`, `Iff.symm` | `∉` (with `{x \| p x}`, `∈`, `⊆` already in the row) | `Set.mem_ofPred_eq`, `Nat.even_iff`, `Nat.odd_iff`, `Iff.symm`; `extBinder` and `∉` in 32-03's Cantor proof (`{x \| x ∉ f x}` written by the learner) |
| 32-02 | `∩`, `∪`, `\`, `ᶜ`, `∅`; `Set.univ`, `Set.mem_inter_iff`, `Set.mem_union`, `Set.mem_compl_iff`, `Set.mem_sdiff`, `Set.mem_univ`, `Set.notMem_empty` | five notations | `Set.mem_inter_iff`, `Set.mem_union`, `Set.mem_compl_iff`, `Set.notMem_empty` (the notations were not refused because the spike wrote them only in supplied statements; learner-written statements in the gate, the AI items and kills items need them) |
| 32-03 | `''` (image), `⁻¹'` (preimage); `Set.image`, `Set.preimage`, `Set.range`, `Function.Injective`, `Function.Surjective`, `Function.Bijective`, `Function.LeftInverse`, `Function.RightInverse`, `Set.mem_image`, `Set.mem_preimage`, `Set.mem_image_of_mem`, `Set.mem_range`, `Set.inter_comm`, `Function.comp_apply` | two notations | `Set.mem_image_of_mem`, `Set.inter_comm`, `extBinder`, `∉` |
| 32-04 | `noncomputable`, `Classical.choose` (already in the row); `Classical.choose_spec` | none new | `Classical.choose_spec`; `Function.Surjective` written in `unfold Function.Surjective` (row above); `Not` (§3) |
| 32-05 | `Setoid`, `Quotient` (already in the row); `Quotient.mk`, `Quotient.sound`, `Quotient.exact`, `Quotient.lift`, `Quotient.ind`, `Equivalence`, `Equivalence.refl`, `Equivalence.symm`, `Equivalence.trans`; `≈`; `⟦a⟧` **reading only** (the course's setoids are definitions, not instances, so learners write `Quotient.mk s a`) | `≈` | none in the spike |

Concept closure (§3.7 rule 10): 41-00 introduces `Quotient.mk`, `Quotient.lift` and `Quotient.sound` on the software paths only; the 32-05 row gives the math paths the same names, so chapter 41 needs no bridge for them on `mastery-math`.

Tactics: every chapter 32 tactic is already scheduled and registered (`ext`, `aesop`, `tauto`, `convert`, `convert (convert_to)`, `congr!`, `choose`, `contrapose!`); the spike accepted all of them.

- 32-02 builder, 2026-12-02: `./prove check 32-02-ex2 --reference` and `32-02-st --reference` fail only on check 12 for `Set.notMem_empty`, `Set.mem_sdiff` and `Set.mem_union` (so `Set.mem_sdiff` is refused too, not only the four names in the table's 32-02 row); 32-02-ex1 passes. The `#check` cards the 32-02 row's registry demos can reuse: `Set.mem_inter_iff`, `Set.mem_union`, `Set.mem_compl_iff`, `Set.mem_sdiff` (`demos/SetOperations.lean`), `Set.mem_univ` and `Set.univ` (new `demos/UnivAndEmpty.lean`), `Set.notMem_empty` (`demos/OldSetNames.lean`). The site build refuses `{{name …}}` for every unregistered constant ("unknown constant"), so lesson 32-02 writes them, and `Set.ext`, as code spans. Restore when the rows land: in `lessons/02-set-algebra-by-element-chasing.md`, the "Lemma" column of the dictionary table back to `{{name Set.mem_inter_iff}}`, `{{name Set.mem_union}}`, `{{name Set.mem_compl_iff}}`, `{{name Set.mem_sdiff}}`, `{{name Set.mem_univ}}`, `{{name Set.notMem_empty}}`, `{{name Set.ext}}`.
- 32-03 builder, 2026-12-02: one constant added to the 32-03 row, `mul_eq_zero` (in `chapter.json` and the lesson's front matter; used by `examples/SquarePreimage.lean`, the reveal of commit a; `#check` card in the new `demos/FunctionCards.lean`). `./prove check 32-03-ex2 --reference` fails only on check 12 for `extBinder` and `∉` in the learner's `{x | x ∉ f x}` (as the table says); 32-03-ex1, 32-03-ex3 and 32-03-st pass with `--reference`. `Function.cantor_surjective` stays unregistered: the learner walk confirms check 12 refuses `exact Function.cantor_surjective f` in 32-03-ex2. `#check` cards the 32-03 row's registry demos can reuse: `Set.mem_image` (`demos/FunctionWords.lean`); `Set.mem_preimage`, `Set.mem_image_of_mem`, `Set.mem_range`, `Set.inter_comm`, `Function.comp_apply`, `Function.Bijective` (`#print`), `Function.RightInverse` (`rightInverse_is`), `mul_eq_zero` (`demos/FunctionCards.lean`); `Function.Injective`, `Function.Surjective`, `Function.LeftInverse`, `Set.image`, `Set.preimage` (`demos/FunctionWords.lean`). Restore when the rows land: in `lessons/03-functions.md`, the code spans `Set.mem_image_of_mem`, `Set.mem_image`, `Set.range`, `Set.mem_range`, `Set.mem_preimage`, `Function.LeftInverse`, `Function.RightInverse`, `Set.inter_comm` back to `{{name …}}` (never `Function.cantor_surjective` or `Function.cantor_injective`).
- 32-05 builder, 2026-12-02: the table's "none in the spike" for 32-05 no longer holds. `./prove check 32-05-ex2 --reference` fails only on check 12 for `Quotient.exact`, `Quotient.sound` and `Quotient.ind` (the last written in `induction x using Quotient.ind`), and `32-05-st --reference` only for `Equivalence.trans` (written `h.trans`); 32-05-ex1 and 32-mx pass. On a scratch copy with the row's names admitted (`search = true`, not shipped) all four references pass every other check. No `chapter.json` change: the row already lists these names. `#check` cards the 32-05 row's registry demos can reuse: `Setoid` (`#print`), `Equivalence.refl`/`symm`/`trans` (applied cards), `Quotient.mk`, `Quotient.sound`, `Quotient.exact`, `Quotient.lift` (`demos/QuotientParts.lean`); `Quotient.ind` (new `demos/QuotientInd.lean`). The site refuses `{{name …}}` for all of them except `Setoid`, so restore when the rows land: in `lessons/05-finset-versus-set-relations-and-quotients.md`, the code spans `Equivalence r` (first use, "In Lean, …"), `Quotient.mk`, `Quotient.sound`, `Quotient.exact`, `Quotient.lift`, `Quotient.ind` at their first prose mention in REASON back to `{{name …}}`. `Quotient.eq` (which closes `mk_eq_iff` in one step) and `Setoid.ker_lift_injective` should stay unregistered. A separate engine request, not blocking: `show` parses as Mathlib's own `show` kind in files that import `Mathlib.Tactic.Common` or `Mathlib.Tactic.Ring`, and check 12 refuses it (`DECISIONS/open-32-05-show-kind.md`).
- 32-04 builder, 2026-12-02: no `chapter.json` change; the 32-04 row stands. All three references pass with `--reference` today (`32-04-ex1`, `32-04-ex2`, `32-04-st`): the items need `choose`, `contrapose!`, `obtain`, `refine`, `rw`, `linarith` and no library constant, so check 12 refuses nothing in them. The refused names live in the lesson's worked files only: `examples/NotSurjective.lean` writes `unfold Function.Surjective` and `push Not` (the `Function.Surjective` row of 32-03 and §3), and `demos/PushNotShapes.lean` writes `push Not` (demos are not policed). The site build refuses `{{name Classical.choose_spec}}` ("unknown constant"), so `lessons/04-choice-and-noncomputable.md` writes it as a code span at its two prose mentions (the paragraph after the `#check` cards in "From a sealed pair to a function", and the account lookup); restore both to `{{name Classical.choose_spec}}` when the row lands (`#check` card: `demos/ChoiceAxioms.lean`). Engine owner, not blocking: `tactics_require` matches the registry **id**, not the name. `tactics_require = { … = ["contrapose!"] }` reports "must use `contrapose!`" even when the learner wrote it; `["contrapose-bang"]` works, but the learner then reads "must use `contrapose-bang`" (`exercises/04-ex1-turn-it-around/check.toml`). Request: accept the registry name and print the name in the message.
- gate builder, 2026-12-02: no `chapter.json` change. `./prove check <ID> --reference` passes today for `32-gate`, `32-gate-twin`, `32-review` and `32-ai2`; `32-ai1` fails only on check 12 for `Even` in the learner's definition (`∀ n, Even n → n ∈ S`, the 32-01 row). `32-ai2`'s statement `Function.Bijective (fun n : ℤ => n + 3)` sits in a region that starts at the header (§7.6 exception) and passes because it equals the locked statement; a learner who changes that header, or the review's, meets check 12 on `Function.Injective`, `Function.Bijective` and `''` until the 32-03 row lands. Learner-written statements in the gate's `helpers` region (`Function.Injective`, `∪`) are refused today too. **Gate-leak list, additions from the twin** (no lesson, example or demo may prove these, renamed or permuted): composing two one-to-one relations (`OneToOne (relComp r s)`), the relational image of a union, the relational image of `s` cut down to `t` contained in the relational image of `s` cut down by the preimage of `t` (`relImage_inter_sub`, fixer round 1), Cantor for relations (`¬ ∀ p : α → Prop, ∃ a, ∀ x, r a x ↔ p x`), a relation reversed by `g` and onto every output gives each output back an input (`back_of_onto`, fixer round 1), and the twin's relation `FourApart` ("a multiple of 4 apart" on `ℤ`, fixer round 1; it replaced `ModThree`, which was the lesson's `sameRem` at 3) with its `Equivalence`. The gate's own laws 3 and 5 changed in fixer round 1 too: `f '' (s ∩ f ⁻¹' t) = f '' s ∩ t` (`image_inter_preimage`) and `(h : ∀ x, g (f x) = x) (hf : Function.Surjective f) : ∀ y, f (g y) = y` (`rightInverse_of_leftInverse`). The review's statement (`f '' (s ∩ t) = f '' s ∩ f '' t` for injective `f`) and the AI items' definitions (`EvenComplete`, `shift_bijective`) should also stay out of lessons. Keep `Set.image_union`, `Set.preimage_inter`, `Set.image_inter`, `Set.image_inter_preimage`, `Function.Injective.comp`, `Function.LeftInverse.injective`, `Function.LeftInverse.surjective`, `Function.LeftInverse.rightInverse_of_surjective`, `Function.cantor_surjective` and `Function.cantor_injective` **unregistered**: gate mutant M4 and the review's wrong fix rely on check 12 refusing them.

- Fixer round 1, 2026-12-02: still **blocking**. Today's verdicts (`PROVE_MATH_JOBS=1 ./prove check <ID> --reference`), five items fail outright and the two read-the-state items fail on their Lean file only (their `ANSWERS.toml` passes):
  - `32-01-ex2`: "goal not met: expected pass, got 2 failed checks": policy on `Nat.odd_iff` and `Set.mem_ofPred_eq` (line 21, `OddTwoWays.odds_two_ways`).
  - `32-02-ex2`: "got 1 failed check": policy on `Set.notMem_empty` (line 40, `MinusUnion.suspended_editors_disjoint`).
  - `32-02-st`: `ActiveEditors.lean` "got 2 failed checks", policy on `Set.mem_union` and `Set.mem_sdiff` (line 19); `ANSWERS.toml` "goal met: every answer matches the protected answers (2 questions)".
  - `32-03-ex2`: "got 2 failed checks": policy on the constructs `extBinder` (the bound `x` of `{x | x ∉ f x}`, line 20) and `∉` (line 21). These two need **registry entries** (`tools/registry/constructs.math.json`, engine owner) as well as schedule rows: unlike the constants of the table, they are syntax kinds, and no row can introduce a kind the registry does not list.
  - `32-05-ex2`: "got 5 failed checks": policy on `Quotient.exact`, `Quotient.sound` (twice) and `Quotient.ind` (twice).
  - `32-05-st`: `CloseIsNotEqual.lean` "got 1 failed check", policy on `Equivalence.trans` (line 19); `ANSWERS.toml` passes.
  - `32-ai1`: "got 1 failed check": policy on `Even` in the learner's `EvenComplete` (line 35).
  When the rows (and the two registry entries) land: rerun `--reference` and a learner walk on all 22 items, and restore the `{{name …}}` spans listed in the builder bullets above. Fixer round 1 moved some of them: in `lessons/03-functions.md` the cards and code spans for `Set.mem_image_of_mem`, `Set.mem_range`, `Set.mem_preimage`, `Function.Bijective`, `Function.LeftInverse`, `Function.RightInverse` and `Function.comp_apply` now sit in the "Cards" fold of "The vocabulary of functions", and `Set.InjOn`, `Set.SurjOn`, `Set.MapsTo` appear as code spans in a `:::from-math` (cards in `demos/FunctionCards.lean`; prose only, no row needed). In `lessons/02-set-algebra-by-element-chasing.md` the "Lemma" column of the dictionary table is unchanged, and its cards moved into a `:::deeper` fold. One more constant now in a 32-03 example, `congrArg` (registered at 07-02); `congrFun` is not registered, so `examples/AtAPoint.lean` and the gate hint use `congrArg (fun g => g a) h`.

- **Fixer round 2, 2026-12-02: still BLOCKING.** `generated/schedule.constructs.json` (last written 2026-12-02 05:15, by another hand) still has only three chapter 32 rows: 32-01 `Set α`, `{x | p x}`, `∈`, `⊆`; 32-04 `noncomputable`, `Classical.choose`; 32-05 `Setoid`, `Quotient`. There is no 32-02 or 32-03 row. **Exact rows and names the chapter needs** (the lessons' front matter and `chapter.json`, compared mechanically against the schedule):

  | Lesson | Row items missing from the schedule |
  |---|---|
  | 32-01 | `∉`, `Set.ext`, `Set.mem_ofPred_eq`, `Even`, `Odd`, `Nat.even_iff`, `Nat.odd_iff`, `Iff.symm` |
  | 32-02 (no row yet) | `∩`, `∪`, `\`, `ᶜ`, `∅`, `Set.univ`, `Set.mem_inter_iff`, `Set.mem_union`, `Set.mem_compl_iff`, `Set.mem_sdiff`, `Set.mem_univ`, `Set.notMem_empty` |
  | 32-03 (no row yet) | `''`, `⁻¹'`, `Set.image`, `Set.preimage`, `Set.range`, `Function.Injective`, `Function.Surjective`, `Function.Bijective`, `Function.LeftInverse`, `Function.RightInverse`, `Set.mem_image`, `Set.mem_preimage`, `Set.mem_image_of_mem`, `Set.mem_range`, `Set.inter_comm`, `Function.comp_apply`, `mul_eq_zero` |
  | 32-04 | `Classical.choose_spec` |
  | 32-05 | `Quotient.mk`, `Quotient.sound`, `Quotient.exact`, `Quotient.lift`, `Quotient.ind`, `Equivalence`, `Equivalence.refl`, `Equivalence.symm`, `Equivalence.trans`, `≈`, `⟦a⟧` (reading only) |

  **Registry entries (engine owner, `tools/registry/constructs.math.json`)**, needed besides the rows, because a row cannot introduce a syntax kind the registry does not list: (1) the set-builder binder, syntax kind `extBinder` as check 12 names it ("`x` is not part of the course yet … (construct `extBinder`)"), part of `{x | p x}` (entry `set-builder`, kind `Mathlib.Meta.setBuilder`), so it should count with that entry and not on its own; (2) `∉`, kind `«term_∉_»`, reading "is not in", meaning "`a ∉ s` is `¬(a ∈ s)`", counting with `∈` (entry `mem-math`).

  **Which items have an honest route today.** Only two graded items are fully unpassable until the rows land: **32-03-ex2** (Cantor: the learner must write `{x | x ∉ f x}`, and `extBinder` and `∉` are refused, with no other way to name the diagonal set) and **32-05-ex2** (classes of a function: `Quotient.sound`, `Quotient.exact` and `Quotient.ind` are refused, and no course-introduced name builds or opens an equation of classes). The other five have honest routes that pass today: 32-02-ex2 and 32-05-st now pass with their references as shipped (round 2 rewrote both to the honest route, `rintro ⟨⟩` on a membership in `∅` and `rintro ⟨-, -, htrans⟩` on the `Equivalence`); 32-01-ex2 (prove `odds_two_ways` by restating each membership with `have`/`change` and `omega`, without `Nat.odd_iff`), 32-02-st (`ext u`, `constructor` and two chases, without `simp only [Set.mem_sdiff, Set.mem_union]`) and 32-ai1 (write `EvenComplete` as `∀ n, (∃ r, n = r + r) → n ∈ S`, without `Even`) pass on a scratch copy (AUDIT-LOG/32.md, fixer round 2). Those three references keep their lemma routes on purpose: the lemmas are the skill the items teach, so they wait for this section.
  Verdicts today, one at a time with `PROVE_MATH_JOBS=1 ./prove check <ID> --reference`, are in AUDIT-LOG/32.md, fixer round 2. The chapter stays out of "done", and its review round is not closed, until the rows and the two registry entries land and all 22 items pass `--reference`.
  Restore table updates from round 2: the `{{name …}}` spans of 32-02's cards are gone with its cards fold (the dictionary table's "Lemma" column is the only place to restore); 32-03's cards moved from the lesson to `CONCEPTS.md` (32-03 section), so restore the lesson's code spans `Set.mem_image_of_mem`, `Set.mem_preimage`, `Set.range`, `Function.LeftInverse`, `Function.RightInverse`, `Set.inter_comm` only; 32-05's `Quotient.mk`, `Quotient.sound`, `Quotient.exact`, `Quotient.lift`, `Quotient.ind` code spans in REASON are unchanged.

## 3. `push Not` is refused in every math item (engine owner) — blocking

**Evidence.** In the 32-04 spike, `push Not` (registered at 30-01) was refused on the identifier after it: "`Not` is a real library name, but it is not introduced in the course yet, so it cannot be used here" (line of `push Not`, `Spike04.not_surj_iff`). The tactic's argument resolves to the constant `Not`, which no row introduces.

**Request.** Register the constant `Not` with the `push Not` row (30-01), or exempt the argument of `push` from the constant walk. Chapter 30 meets the same refusal.

## 4. Message kinds (engine owner)

Three messages the chapter reads have no course kind in `generated/lean-kinds.json`; the demos pin them with `expect = "error unclassified <text>"`.

| Message start | Lean tag | Demo | Suggested kind |
|---|---|---|---|
| ``Tactic `tauto` failed`` | none | `demos/TautoAfterExt.lean` | `tauto-failed` |
| `failed to compile definition, consider marking it as 'noncomputable'` | `lean.dependsOnNoncomputable` | `demos/NeedsNoncomputable.lean` | `needs-noncomputable` |
| ``Could not synthesize a `ToExpr`, `Repr`, or `ToString` instance`` | none | `demos/SetCannotCount.lean` | widen `no-printer`, whose prefix is the core text ``could not synthesize a `Repr` or `ToString` instance`` |

Also: `generated/out/32-sets-and-functions/demos/ForAllInNat.txt` prints `Membership ?m.1 Type`; §8.10 says the normaliser turns `?m.9` into `?m`.

## 5. Names on the pin (record for every math chapter)

Checked with `#check` on the pin (`demos/OldSetNames.lean` pins the first four):

| Old name, as found online | On this pin |
|---|---|
| `Set.mem_setOf_eq`, `Set.mem_setOf` | deprecated: `Set.mem_ofPred_eq`, `Set.mem_ofPred` |
| `Set.mem_diff`, `Set.diff_subset` | deprecated: `Set.mem_sdiff`, `Set.sdiff_subset` |
| `Set.not_mem_empty` | unknown: `Set.notMem_empty` |
| `Set.image_subset` | unknown: `Set.image_mono` |
| `Set.compl_compl` | unknown: `compl_compl` |
| `setOf` | deprecated alias of `Set.ofPred` |
| `import Mathlib.Data.Setoid.Basic` | deprecated module: `Mathlib.Order.Setoid.Basic` |
| `import Mathlib.Data.Real.Basic` | deprecated module: `Mathlib.Basic.Real.Basic` |

Display: Lean prints `x ∉ s` as `¬x ∈ s` (`demos/OldSetNames.lean`, `Set.notMem_empty`).

## 6. Borrowed figure I33 (home 21-02)

I33 "Types, sets, subtypes" is placed in 32-01 by the register but drawn by chapter 21. If `chapters/21-invariants-in-types/figures/I33-*.svg` does not exist when 32-01 is built, 32-01 leaves the directive out and its own concept figure I3201 covers §3.6 rule 2. Directive to insert in 32-01 REASON, after the section on sets and types: `:::figure I33 caption="What you're looking at: a type, a set of its elements, and the subtype those elements form; only the type and the subtype are types." misread="a set is a smaller type"`.

## 7. First-time lessons

The build instruction for the math branch mentions the first-time lessons 35-00 and 36-00. CURRICULUM §4.6 lists none for chapter 32 ("32 assumes injective and surjective functions, defined in its trunk"), so chapter 32 has no `32-00`; 32-03 defines every function word from zero.

## 8. Glyphs the site does not read aloud yet (site owner)

`site/lib/lean-highlight.mjs` (`UNICODE`) has `∈`, `∉`, `⊆`, `∪`, `∩`, `∅` and `∘`, but no entry for four glyphs chapter 32 prints in every lesson from 32-02 on, and its reading of `⁻¹` ("inverse") is wrong inside the preimage notation `⁻¹'`.

**Request.** Add `ᶜ` (input `\compl` or `\^c`, read "complement"), `≈` (`\approx`, "is related to"), `⟦` and `⟧` (`\[[`, `\]]`, "the class of"), and a reading for the two-character notations `''` ("the image under") and `⁻¹'` ("the preimage under"), checked against the Lean 4 editor extension's abbreviation table. Until then the lessons give each reading and input in prose at first use.

Fixer round 1 (2026-12-02): the lessons now write `\subseteq` for `⊆` and add "`⊂` (`\ssub`) is strict subset" in 32-01; the 32-02 dictionary leaves the input cell of `ᶜ` and `\` empty, because the abbreviation table was not available on the build machine to confirm `\compl` and `\\`. **Request, site owner:** the input card in `site/lib/lean-highlight.mjs` gives `\sub` for `⊆`; in the Lean 4 abbreviation table `\sub` gives `⊂`, so the card should say `\subseteq`. Confirm the inputs of `ᶜ` and `\`, and the chapter will add them back.

## 9. A review whose fix changes the statement cannot lock it, nor expect a linter outcome (engine owner) — not blocking

**Evidence.** `review/` (32-review) ships a teammate's lemma whose docstring promises `f '' (s ∩ t) = f '' s ∩ f '' t` for injective `f` while the statement says `⊆`; the evidence is Lean's warning "Variable name `hf` is not explicitly referenced". The brief asked for `expect = "linter unusedVariables"` and `locked = ["image_inter_of_injective"]`. On the pin (`PROVE_MATH_JOBS=1 ./prove check 32-review`, starter as shipped): with `locked`, the starter fails its frame ("starter state not as expected: you changed the statement of `image_inter_of_injective`", the same as `DECISIONS/open-20-review-statement-lock.md`); without `locked` but with the hidden statement pin and witness, a `linter` starter outcome fails too ("starter state not as expected: expected linter unusedVariables, got 4 failed checks": the hidden pin, the witness and check 12 on `''` in the changed header are judged in starter state).

**What the chapter does now.** The workaround of open-20: no `locked` key; the protected `solutions/…/review/Hidden.lean` pins the statement (`image_inter_eq`, the theorem at `=` with the same arguments); the course check `image_inter_witness` below the region applies the theorem to doubling on `ℕ` at `=`, so the starter fails with `expect = "error type-mismatch"` (a message that shows `⊆` against `=`), and the `hf` warning is printed beside it. The pass line lacks "checked by the kernel against the locked statement" and "every hypothesis used".

**Request.** As open-20: in starter state, judge an `@shipped` region that starts at a theorem header against the shipped header, and the solution's only once the marker is gone; also skip the witness and hidden checks in starter state, so that `expect = "linter unusedVariables"` can describe the starter. Restore table: `review/check.toml` gets `locked = ["image_inter_of_injective"]`, `witness_applies = { image_inter_witness = "image_inter_of_injective" }` and, once the starter judgement changes, `expect = "linter unusedVariables"`.

## 10. The vacuity guard does not count numerals as objects for `ℤ` and `ℕ` written in Mathlib notation (engine owner) — not blocking

**Evidence.** `./prove dev vacuity 32-gate` with `def UpToSign (a b : ℤ) : Prop`: "lists the reference objects: NOT CAUGHT (no object of the right type found in the `kills` statements)". `Prove.referenceObjects` treats numerals as objects only when the first binder type is spelled `Nat` or `Int` (`numeric := ty.isEmpty || ["Nat", "Int"].contains ty`).

**What the chapter does now.** The gate writes `def UpToSign (a b : Int)` and the twin `def ModThree (a b : Nat)`; both READMEs say `Int`/`ℤ` and `Nat`/`ℕ` are the same type. The guard then catches all three variants for both, plus four regression variants each under `solutions/…/gate[/twin]/vacuity/extra/`.

**Request.** Treat `ℕ` and `ℤ` like `Nat` and `Int` there. Restore table: the two headers back to `ℤ` and `ℕ` in starter, solution and mutants (`gate/SetsAndFunctions.lean`, `gate/twin/RelationLaws.lean`), and the README sentences on `Int` and `Nat`.

## 11. `scripts/ci/gate-attacks.mjs` does not run math-package gates (integrator, CI) — not blocking

**Evidence.** The script lists attacks under `solutions/chapters/NN-*/gate/…` only; `math/solutions/chapters/32-sets-and-functions/gate/{mutants,twin/mutants}/M1`–`M6` are never run. The gate builder ran each on a scratch copy (`./prove --root <copy> check 32-gate` and `32-gate-twin`); all twelve fail for their stated reason (AUDIT-LOG/32.md, gate entry).

**Request.** Add `math/solutions/chapters/*/gate[/twin]/{mutants,cheats}` (targets `math/chapters/*/gate[/twin]`) to the script, with `PROVE_MATH_JOBS` respected.

## 12. Check 12 names a bound variable instead of the syntax (engine owner) — not blocking

**Evidence.** `./prove check 32-03-ex2 --reference` prints "`x` is not part of the course yet, so it cannot be used here (construct `extBinder`)" for the reference's `{x | x ∉ f x}`. A learner reads that their variable `x` is forbidden. On a scratch copy, a `by_cases` variant of the same proof adds "axioms: `x` (not available yet, see above) also brings in classical reasoning", which blames the classical step on the binder.

**Request.** When check 12 refuses a construct, never print a bound variable's name as the offender. Name the syntax and the lesson that introduces it, for example "set-builder notation `{x | …}` is introduced in lesson 32-01", and keep the axiom message about the step that brought `Classical.choice` (here the `by_cases`).

## 13. The PREDICT feedback parser splits on every ` | ` (engine owner, `./prove dev gen`) — not blocking

**Evidence.** `math/solutions/chapters/32-sets-and-functions/PREDICT-ANSWERS.md`, 32-01-a, feedback `w`, was cut at "`6 ∈ {n : ℕ`": the feedback held the set-builder `{n : ℕ | Even n}`, whose bar has spaces around it. The site renderer joins the rest of the line again (`site/lib/md.mjs`, `rest.join(' | ')`); the generator does not. Choice labels have the same limit on both sides (`splitBar`), so a choice cannot quote a set-builder at all.

**What the chapter does now.** The feedback and choices are reworded so that no ` | ` appears after the key (32-01 commit a feedback `w`, commit b choices in words).

**Request.** Split a `feedback:` or `band:` line on the first ` | ` only, and a `choice:` line on the first and the last (or accept `\|` as an escaped bar, as tables do).

## 14. `./prove goals <file>` without a line prints counts only (engine owner) — not blocking

**Evidence.** `./prove goals math/chapters/32-sets-and-functions/demos/TautoAfterExt.lean` prints "1. line 15: ext u  ->  1 goals" and "2. line 16: tauto  ->  failed"; the states the read-the-state items ask about appear only with a line, `./prove goals …/TautoAfterExt.lean:15`.

**What the chapter does now.** The five read-the-state READMEs give one command per anchored step with its line number written out (01-st lines 17 and 18, 02-st 15 and 16, 03-st 15, 04-st 15 to 17, 05-st 25 and 26), checked on the pin. Exercise READMEs are read raw in the editor, so `{{fact … line}}` would not resolve there.

**Request.** Without a line, print the before and after state of every `-- @at` step (or add `--anchors`), so a README can say `./prove goals <file>` and stay right when the file moves.

**Fixer round 2, 2026-12-02.** The read-the-state READMEs and `HINTS.md` no longer print line numbers (BUILDER-NOTES rule 3): each names the line by its content ("the `unfold below` line", "the `rw` line") and says that `./prove goals <file>:<line>`, with the line number the editor shows, prints that step's states. Still open: when this lands, give each README the one command `./prove goals <file>`.

## 15. Figure I33 in 32-01 is replaced by its math variant I33b (integrator, chapter 21 owner) — not blocking

I33 (home 21-02) draws `Nat`, `Port` and `//`, the software skin. Fixer round 1 drew `I33b` ("A set of natural numbers and its subtype", home 32, registered in this chapter's `figures/figures.json` and `chapter.json`) and placed it in 32-01 instead. **Request:** remove the `32-01` placement from I33's row in `chapters/21-invariants-in-types/figures/figures.json`, or record that I33b stands for it there.

## 16. `show` is refused in math items (engine owner; see `DECISIONS/open-32-05-show-kind.md`)

Fixer round 1 teaches `change` wherever a lesson, `CONCEPTS.md` or `HINTS.md` gives a restating move, and the demos `QuotientParts.lean` and `QuotientInd.lean` now use `change` as well. The engine request stands; `open-32-05-show-kind.md` records that 32-01-ex1 is affected too.

## 17. Check 12 polices one spelling of a structure field and not another (engine owner) — not blocking

**Evidence.** In 32-05-st, `h.trans` on `h : Equivalence WithinOne` is refused ("`Equivalence.trans` is a real library name, but it is not introduced in the course yet", `./prove check 32-05-st --reference` before round 2), while the numeric projection `h.3` of the same field passes check 12 (BUILDER-NOTES: "`h.1` is fine"). `rintro ⟨-, -, htrans⟩`, an anonymous-constructor pattern on the structure, also passes. The three spellings reach the same field.

**What the chapter does now.** It teaches neither `.3` nor `h.trans` as a workaround: the 32-05-st reference and hint 3 destructure the `Equivalence` with `rintro ⟨-, -, htrans⟩`, the pattern move the chapter already teaches. Lesson 32-05 still shows `h.trans` in its `#check` cards, which is reading, not writing.

**Request.** Police a structure field the same way whatever the spelling: either resolve a numeric projection to its field name before the constant walk (so `h.3` on an `Equivalence` is refused exactly when `h.trans` is), or treat field access on a hypothesis as part of the structure's own construct, so that a scheduled `Equivalence` admits all three spellings.

## Chapter integrator status, 2026-12-02

- §2 still open and still **blocking**: `generated/schedule.constructs.json` has only the original 32-01 (`Set α`, `{x | p x}`, `∈`, `⊆`), 32-04 and 32-05 rows. `--reference` fails on check 12 alone for 32-01-ex2, 32-02-ex2, 32-02-st, 32-03-ex2, 32-05-ex2, 32-05-st and 32-ai1; with `search = true` on a scratch copy all but 32-03-ex2 pass, and 32-03-ex2 needs the constructs `extBinder` and `∉` registered as well (AUDIT-LOG/32.md, integration entry).
- §1: until M54 is reworded, the M54 callout in 32-01 renders "`Set α` is `α → Prop`" from the global file; the chapter adds a correcting sentence in the callout body. Remove it when M54 changes.
- §6 resolved inside the chapter: I33 is drawn by chapter 21 and placed in 32-01.
- Fixer round 1, 2026-12-02: §2 still blocking (verdicts above); §1 marked blocking for §12 accuracy; the in-chapter correcting sentence stays in the M54 callout of 32-01 until M54 is reworded. §6 is superseded by §15 (I33b).
- Fixer round 2, 2026-12-02: §2 still **blocking**, with the exact rows, the two registry entries and the per-item verdicts recorded in §2 and AUDIT-LOG/32.md; only 32-03-ex2 and 32-05-ex2 are fully unpassable today. §1 stays **blocking for §12 accuracy**: the owner is asked for M54's reworded `truth` (suggested: "On the course's Mathlib pin, `Set α` is a one-field structure that wraps a predicate `α → Prop`; a set is a value, not a type."). Until it lands, the 32-01 callout's correcting sentence reads as a refinement ("More exactly, on the course's pin, `Set α` wraps …"); delete it when M54 changes. New §17 (numeric projection gap).

## Site owner, 2026-12-02 (branch round): resolution

§8 landed, every input checked against the Lean 4 editor extension's `abbreviations.json`: `ᶜ` `\compl` (also `\^c`) "complement", `≈` `\approx` (also `\~~`) "is related to", `⟦` `\[[` "the class of", `⟧` `\]]`, `''` "image of" (only between spaces, so `h''` is a name) and `⁻¹'` "inverse image of". The table has `\sub`, `\ss` and `\subseteq` all give `⊆` (`\ssub` gives `⊂`); the site card now shows `\subseteq`, as the lessons do. Set difference `\` is typed `\\` (also `\setminus`).

## Integrator, branch fixes (2026-12-02)

§1: M54's truth, CURRICULUM 32-01 and AUTHORING §2.7 reworded as proposed; the correcting sentence left the 32-01 callout. §2: the rows of the fixer-round-2 table landed in `generated/schedule.constructs.json` (they match `chapter.json` exactly; `split-check` reports no 32 difference), with registry entries for the syntax (`∉`, `∩`, `∪`, `\`, `ᶜ`, `∅`, `''`, `⁻¹'`, `≈`, `⟦a⟧` reading only, and the set-builder binder `Batteries.ExtendedBinder.extBinder` under the `{x | p x}` key) and every constant; the Cantor names, `Quotient.eq`, `Setoid.ker_lift_injective` and the gate's list stay unregistered. §11: the CI `math` job runs the math attacks. §15: the stale placement of I33 at 32-01 is removed from chapter 21's register. Chapter applied.

## Engine owner resolution (branch fixes, 2026-12-02)

Engine owner, branch fixes: §2 (`extBinder` of `{x | p x}`) resolved: binder sub-nodes inside the notation that holds them are judged with that notation; §3 (`Not` of `push Not`) resolved; §10 (`ℕ` in the vacuity guard) resolved; §13 (PREDICT directives and bars) resolved; §16 (`show`) resolved; §9, §12, §14 partly (see open-25-goals-anchor, open-24-engine-messages); §17 (`h.trans` vs `h.3`) open.

## Engine owner triage (Mastery pre-flight, 2026-12-08)

- Done: §2, §3, §10, §12 (binder sub-nodes are judged with their notation, so `x` of `{x | …}` is no longer named), §13, §14, §16. §9 **header half resolved 2026-12-08** (see open-20-review-statement-lock: `locked` can return to 32-review).
- Deferred, later: §9's second half (judging a starter with `expect = "linter unusedVariables"` while its hidden pin and witness fail; reason: the starter's `error type-mismatch` expectation describes it correctly today, and changing which checks run in starter state needs its own red-team pass); §17 (`h.trans` against `h.3`; reason: the chapter destructures with `rintro`, about 20 lines with the field resolution of check 12).
