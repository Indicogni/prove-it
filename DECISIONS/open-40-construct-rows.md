<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-40 Schedule rows chapter 40 needs on the mathematics Mastery path

Status: open (integrator: schedule rows and `chapter.json`; engine owner: registry entries where a name has none). §1 and §2 are **blocking** for chapter 40's definition of done on the `mastery-math` path; §3 is blocking for 40-04's exercises. Recorded 2026-12-08 by the chapter 40 lead.

The software paths meet subtypes, `Fin` and `subst` in chapter 21. The mathematics paths do not take chapter 21, and lesson 40-00 is their bridge (`for_paths: [mastery-math]`, CURRICULUM §4.7, AUTHORING §3.7 rule 10). Today the bridge introduces only `Fin n`.

## Evidence

A policy spike on a scratch copy (`.prove-out/scratch/40-lead/course`, deleted after the run), one item per lesson, each graded with `./prove --root <copy> check <ID> --reference`:

```text
40-00-ex1  policy: `Fin.ext` is not available yet at lesson 40-00; it is introduced later (line 31, S00.fin_eq)
40-00-ex1  policy: `Subtype.property` is not available yet at lesson 40-00; it is introduced later (line 36, S00.pos_bound)
40-03-ex1  policy: `subst h` is introduced in 21-02, a lesson that not every path through lesson 40-03 takes, so it cannot be used here (line 38, S03.a2)
40-04-ex1  policy: `subst h` is introduced in 21-02, a lesson that not every path through lesson 40-04 takes, so it cannot be used here (line 27, S04.cons_heq)
40-04-ex1  policy: `eq_of_heq` is a real library name, but it is not introduced in the course yet, so it cannot be used here; prove the step from what the course has introduced (line 53, S04.eq_of)
```

Everything else the chapter plans passed on both Mastery paths: the indexed family `inductive Vec (α : Type) : Nat → Type`, `induction xs with`, `cases xs with` on a `Vec α (n + 1)`, `rcases i with ⟨_ | k, h⟩` on a `Fin (n + 1)`, `nomatch`, `nofun`, `cases h : e` at 40-02, `generalize … at` at 40-03, `simp only [h]`, `cases h` on an equation, `HEq` goals closed by `rfl`, `▸`.

## §1 Subtypes at 40-00 on `mastery-math` (BLOCKING)

**Request.** Add 40-00, paths `["mastery-math"]`, to the 21-02 row's items `{x : α // p x}`, `.val`, `.property` and to the 21-03 row's items `Fin.ext`, `Fin.val_inj` (an `also_introduced_in` entry on each row, as the `↑` row does for 31-02), and the same lists in 40-00's `constructs` in `chapter.json`. Optional: `Subtype.ext`, which 40-00 shows on a `#check` card (`demos/SubtypePieces.lean`); on the software paths it has no row either, so it would be a new row at 21-02 with 40-00 for `mastery-math`.

**What the chapter does now.** The 40-00 brief keeps `Fin.ext` and `.property` out of learner regions and references until the rows land: properties are used through `omega` (which reads a `Fin` bound by itself) or through a supplied lemma; lesson text shows them from demos.

## §2 `subst` at 40-03 on `mastery-math` (BLOCKING)

CURRICULUM §4.7 lists `subst` among 40-03's alternatives, and the tactic is the cleanest answer to the chapter's hook (`demos/HiddenIndex.lean`): `n` is a local variable, so `subst h` replaces it everywhere, the type of `xs` included.

**Request.** Add `{ "lesson": "40-03", "paths": ["mastery-math"] }` to the `subst` entry of `generated/schedule.tactics.json` (the shape of `cases (h : e)`, ruling 0007 #5), and `subst` to 40-03's `introduces` in `chapter.json`, so that 40-03 introduces `generalize`, `conv` and, on the mathematics path, `subst` (three tactics, within the four of §3.7 rule 1).

**What the chapter does now.** Examples and references in 40-03 and 40-04 that need the move use `cases h` on the equation (`cases` is scheduled at 05-02; `cases h` with `h : i = j` passed the spike's 40-03 item on both Mastery paths), and the lesson shows `subst h` in prose and in a demo until the row lands.

## §3 `cast` and `HEq` at 40-04

**Request.** A row at 40-04 (all paths) with `cast`, `HEq`, `eq_of_heq`, `heq_of_eq`, `cast_eq`; the reading of `≍`, the notation Lean prints for `HEq` (`demos/CastAndHEq.lean`: `HEq.refl : ∀ {α : Sort u} (a : α), a ≍ a`), as a reading-only item, because learners write `HEq a b`. The registry needs a reading and an input for `≍`; the input abbreviation must be confirmed from the editor's abbreviation table before the site shows it.

**What the chapter does now.** Locked statements and supplied lemmas may mention `cast` and `HEq` (check 12 reads learner regions only); learner regions use `rfl`, `cases`, `induction` and the file's own lemmas until the row lands.

## Restore table (chapter applies when a row lands)

| Row | Files | Workaround now | Restore |
|---|---|---|---|
| §1 | 40-00 exercises and references | `omega` for bounds, no `Fin.ext` in learner lines | allow `Fin.ext` and `.property` in references; delete the README warning lines |
| §2 | 40-03, 40-04 references | `cases h` on the equation | `subst h` where the lesson teaches it |
| §3 | 40-04 exercises | no `cast`/`HEq` constants in learner lines | allow them |

## Note from the 40-00 builder (2026-12-08)

What 40-00 does now, until §1 lands (verified with `./prove check <ID> --reference` on all four items):

- A learner line that writes `d.val` or `d.property` on a subtype value is refused (`policy: \`Subtype.val\` is not available yet at lesson 40-00`), while the positional names `d.1` and `d.2` pass (scheduled at 02-00/02-01, and the mathematics paths used them on subtypes in 32-01). `Fin.val` and `.isLt` on `Fin` values pass. So 40-00's exercises ask for `d.1`/`d.2`; the lesson shows `.val`/`.property` from demos only, and `demos/PairPositions.lean` pins that Lean prints `three.1` as `three.val` and `three.2` as `three.property`.
- Lines to delete when §1 lands: the first paragraph of PRACTICE in `lessons/00-values-that-carry-proofs.md` ("In these exercises, write the two fields …"), and the matching sentence in the READMEs of `00-ex1-a-positive-divisor` and `00-ex2m-adding-residues` ("Write the two fields … `d.val` and `d.property` in your own lines yet."). The references need no change (they already pass), but `d.val`/`d.property` may then replace `d.1`/`d.2` in `solutions/…/00-ex2m-adding-residues/AddResidues.lean`.
- `Fin.ext` and `Subtype.ext` appear only as `#check` cards from `demos/FinPieces.lean`; no 40-00 exercise needs them (equalities of residues and hours are stated on their numbers).

## Note from the 40-02 builder (2026-12-08): the term `nofun`, `funext` as a term, `True`

Not blocking; 40-02 works around each. Evidence from a probe item on a scratch copy (deleted), `./prove --root <copy> check 40-02-ex9 --reference`:

```text
policy: `funext` is a real library name, but it is not introduced in the course yet, so it cannot be used here; prove the step from what the course has introduced (line 39, Probe.fin_zero_funs_eq)
policy: `nofun` is not part of the course yet, so it cannot be used here (construct `nofun`) (line 39, Probe.fin_zero_funs_eq)
```

and, from the learner walk of `40-02-ex2m` with a recursive definition of `DividesEach`:

```text
policy: `True` is a real library name, but it is not introduced in the course yet, so it cannot be used here; write it from what the course has introduced (line 28, DivisorEach.DividesEach)
```

- **Term `nofun`.** The schedule's `nofun` row (40-02) registers the tactic only; the term `nofun` (`def f : Fin 0 → Nat := nofun`) is a separate construct with no row. **Request:** a construct row at 40-02 (all paths) for the term `nofun`, so the lesson can say "term and tactic". **Now:** every 40-02 file that a lesson fence shows writes `by nofun` (`demos/EmptySlots.lean`), and the lesson presents `nofun` as a tactic and describes it as `fun x => nomatch x`.
- **`funext` as a term.** The tactic `funext` passes at 40-02; the constant does not. No request: `demos/EmptySlots.lean` writes `funext i` then `exact nomatch i`.
- **`True`.** No row on any path. A learner who defines `DividesEach` by recursion with `True` for `nil` is refused by check 12; `solutions/…/02-ex2m-a-divisor-of-every-entry/EXPLAIN.md` says to write `0 = 0` or `d ∣ 0` there. **Request (low priority, integrator):** a reading-only or full row for `True` and `True.intro` wherever `trivial` is scheduled.

| Row | Files | Workaround now | Restore |
|---|---|---|---|
| term `nofun` | `demos/EmptySlots.lean`, lesson 40-02 "Empty types" | `by nofun` | `:= nofun`; add "(term or tactic)" to the paragraph |
| `True` | `solutions/…/02-ex2m-a-divisor-of-every-entry/EXPLAIN.md` | advise `0 = 0` | drop that sentence |

## Note from the 40-03 builder (2026-12-09): §2 and the dependent arrow

- **§2 (`subst`).** Still open; 40-03's examples, exercises and references use `cases h` on the equation, and the lesson names `subst h` in prose only ("or `subst h` where you have it"), with figure I31's third frame saying "cases h (or subst h, lesson 21-02)". When the row lands: add `subst` to 40-03's `introduces` in `chapter.json` and the lesson front matter; nothing else needs to change (the references may stay with `cases h`).
- **The dependent arrow `(i : Nat) → …`.** In a learner region, a header `def Vec.coeff : {n : Nat} → Vec Nat n → (i : Nat) → i < n → Nat` failed check 12 in starter state: "`{n : Nat} → Vec Nat n → (i : Nat) → i < …` is not part of the course yet, so it cannot be used here (construct `depArrow`)". The implicit form `{n : Nat} → …` alone was not refused (40-03-ex2). 40-03-ex2m now writes the binders before the colon. The chapter's notation list reads a dependent function type at 40-00 (`demos/ResidueInType.lean`); a row for `depArrow` (all Mastery paths, 40-00 or 40-01) would let learners write the type the lessons read aloud.

## Note from the 40-04 builder (2026-12-08): §2 and §3 in lesson 40-04

- **§3 (`cast`, `HEq`).** Applied as planned: locked statements and supplied lemmas of `40-04-ex1`, `-ex2`, `-ex2m` and `-st` mention `cast`, `HEq` and `▸`; every learner region and reference uses only `cases`, `rfl`, `induction … with`, `exact`, `rw`, `simp`, `Eq.trans` (`.trans`), `congrArg`, `Nat.add_assoc` and the file's own lemmas. The learner walk confirmed the policy refuses `HEq.rfl` in a learner line ("a real library name, but it is not introduced in the course yet"). The lesson writes `cast`, `HEq`, `eq_of_heq`, `cast_eq` as code spans and shows them from `demos/CastAndHEq.lean`. **Restore when §3 lands:** switch those code spans to `{{name …}}`, add the row's items to 40-04's `constructs` in `chapter.json` and the lesson front matter; no reference needs to change.
- **§2 (`subst`).** The walk of `40-04-ex1` confirmed "`subst h` is introduced in 21-02, a lesson that not every path through lesson 40-04 takes"; the README says so and points to `cases h`. Nothing to restore beyond deleting that README sentence.
- **Misconception M32 (integrator, optional).** COMMIT a of 40-04 has a distractor of the M32 shape ("`rfl` will prove it, as it proved `nil_append`"); the site lint asks for a placement in `site/misconceptions/M32.json` when `misc=M32` is used. The lesson uses the 40-01 local tag `zero-add-computes` instead. If the integrator adds `{ "lesson": "40-04", "note": "revisit" }` to M32 (and to 40-04's `misconceptions` in `chapter.json`), the distractor can switch to `misc=M32`.

## Note from the gate builder (2026-12-08): `List.reverse` for the review

`40-review`'s fixed statement is `xs.reverse.toList = xs.toList.reverse`, and its proof ends with a terminal `simp` that uses `List.reverse_cons` without naming it. `List.reverse` has no construct row (checked in `generated/schedule.constructs.json`), and check 12 refuses some spellings of the statement (open-40-engine-requests, gate builder's note). **What the review does now:** `search = true`. **Request (optional):** a row at 40-05 (all paths) for `List.reverse`, with a `#check` card; then `search` can go. Restore: delete `search = true` from `chapters/40-dependent-types/review/check.toml` and rerun `./prove check 40-review --reference`.

## Fixer round 1 (2026-12-08, chapter 40 fixer): §1 escalated, interim wording

**§1 is blocking**, and the chapter stays NOT DONE on `mastery-math` until the row lands. Evidence from the panel: grading the 40-00-ex2m reference with `d.val`/`d.property` in the learner lines prints `policy: Subtype.val is not available yet at lesson 40-00`, while the lesson teaches the subtype and its two fields.

**What the chapter does now (interim, chapter-owned).** Every 40-00 file the learner reads or writes uses the two projections `.1` and `.2` (registered at 02-01 on every path): the supplied `residue` (`examples/ResidueMap.lean`, `demos/ResidueInType.lean`), the 40-00 exercise starters, statements and references, the cards and REASON. The prose presents `.val` and `.property` as the names Lean prints (`demos/PairPositions.lean` pins `three.1` printed as `three.val`), and PRACTICE gives a mathematical reason ("the two projections of the pair") instead of the old "not accepted yet". `./prove check 40-00-ex1|ex2|ex2m|st --reference` pass with these changes.

**Restore line, added to the table above:** when §1 lands, nothing must change for correctness; optionally let REASON say that `d.val` and `d.property` may also be written in learner lines.

## Fixer round 1: `conv` at 40-03 (see open-40-engine-requests §2)

The schedule row and CURRICULUM list `conv` at 40-03, so the lesson's `introduces` keeps it. The lesson now marks `conv` "read only for now", in a `:::preview` fold, in the routes table and in the README row. If the integrator prefers to drop the row instead of the engine registering the conv-mode words, remove `conv` from 40-03's `introduces` here and in `chapter.json` (restore table row "conv" below).

| Row | Files | Workaround now | Restore |
|---|---|---|---|
| conv words | 40-03 REASON, routes table, README row | `:::preview` "read only for now" | move the `ConvOneSide` example back into the trunk and drop "read only" |

## Fixer round 1: the figure register of chapter 21

40-00 now uses variants drawn for the mathematics path, `I4000`, `I75b`, `I76b` (chapter 40's `figures.json`), and 40-05 uses `I76b`. **Request to the integrator:** remove the placements `40-00` from the rows `I33` and `I75`, and `40-00`, `40-05` from the row `I76`, in `chapters/21-invariants-in-types/figures/figures.json` (another chapter's file, not edited here).

## Fixer round 1: the dependent-arrow note corrected, priority raised

The 40-03 builder's note says that "the implicit form `{n : Nat} → …` alone was not refused (40-03-ex2)". That is wrong. A probe on a scratch copy, with a helper `def probeA : {n : Nat} → Vec Nat n → Nat := fun _ => 0` written in a learner region of 40-03-ex2m, gave `policy: {n : Nat} → Vec Nat n → Nat is not part of the course yet, so it cannot be used here (construct depArrow)`. 40-03-ex2's `Vec.last : {n : Nat} → Vec α (n + 1) → α` passes only because its header is supplied text outside the GAP; the same holds for the headers of learner statements whose regions start at a supplied `def … :=` line (40-01-ex2's `AppendsAtEnd`, the gate's `KeepsValue`).

**Priority raised.** Every Mastery learner reads dependent arrows from 40-00 (mathematics path) or 40-01 on, and Gate 40's interface is written with them; a learner who writes a helper with one is refused. **Request:** a `depArrow` row at 40-01 on all paths (and 40-00 on `mastery-math`), reading "for each `x : α`, a `β x`" (the reading 40-00 already uses for `(d : { d // 0 < d }) → Nat → Fin d.val`).

Until the chapter 21 register changes, `node scripts/ci/split-check.mjs` reports four lines for chapter 40 ("figure placement 40-00|I33 is in figures.json but missing from the lesson's chapter.json", the same for 40-00|I75, 40-00|I76 and 40-05|I76). They come from chapter 21's file, which this chapter does not own; removing those four placements there clears them.

## Fixer round 2 (2026-12-09, chapter 40 fixer)

- **§1 still blocking, wording made explicit.** 40-00's PRACTICE and the READMEs of `40-00-ex1` and `40-00-ex2m` now say in so many words that `d.val` and `d.property` are refused by the check at this lesson, with a message saying they come later, and that `d.1` and `d.2` are the forms to write. A learner who writes them otherwise meets `policy: Subtype.property is not available yet at lesson 40-00; it is introduced later` (scratch run of `40-00-ex1` with `exact d.property`), which reads as false next to a lesson that teaches them. The same refusal now also meets the subtype braces in a learner statement: `40-00-ex2m`'s `OrderFree` written with `∀ (d : {d : Nat // 0 < d})` is refused ("`{d : Nat // 0 < d}` … is introduced in 21-02, a lesson that not every path through lesson 40-00 takes"), so the README says to leave the divisor's type to Lean. **Restore when §1 lands:** drop those sentences from 40-00 PRACTICE and both READMEs, and the last sentence of `40-00-ex2m` step 3.
- **`conv` dropped from 40-03's `introduces`.** The review found `conv` listed as introduced although no graded item can use it. The lesson front matter and `chapter.json` no longer list it; the `:::preview` stays read-only. **Request to the integrator:** remove the 40-03 entry of the `conv` row in `generated/schedule.tactics.json` (or move it to the lesson that first grades it), as the fixer note above offered. Restore table: when open-40-engine-requests §2 lands, put `conv` back in `introduces` and the example back in the trunk.

## Integrator resolution (Mastery fixes, 2026-12-09)

- **§1 landed:** `also_introduced_in` entries on the 21-02 row (`{x : α // p x}`, `.val`, `.property`) and the 21-03 row (`Fin.ext`, `Fin.val_inj`) at 40-00 on `mastery-math`; 40-00's `constructs` lists them. Restore applied: 40-00's PRACTICE and the READMEs of `40-00-ex1` and `40-00-ex2m` say the fields may be written either way; `40-00-ex2m` no longer asks the learner to leave the divisor's type to Lean. Learner walks on a scratch copy: `d.val`, `d.property` and `∀ (d : {d : Nat // 0 < d}) …` in learner lines pass ("tactics within the 40-00 policy").
- **§2 landed:** `subst` at 40-03 on `mastery-math` in `generated/schedule.tactics.json`; 40-03's `introduces` is `generalize`, `subst`, `conv`.
- **`conv`:** the engine owner registered the conv-mode words (selftest row 316), so the 40-03 entry of `conv` stays and 40-03 lists it again. The lesson's REASON still calls it "read only for now"; moving `ConvOneSide` back into the trunk is the chapter's restore step.
- **Figure register of chapter 21:** the `40-00` placements of I33, I75, I76 and the `40-05` placement of I76 are removed; `split-check` reports all data files agree.
- `./prove check 40 --reference`: 37 passed, 0 not met; `--gate 40` and its twin pass; `gate-attacks --only 40 --core`: 0 failed. §3 (`cast`, `HEq`), the term `nofun`, `True`, `depArrow` and `List.reverse` were not in this round's list and stay open.
