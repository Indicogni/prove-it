<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-40 Engine and registry requests from chapter 40

Status: engine requests resolved 2026-12-09 (Mastery fixes; §5 instance constants deferred; §6 equations done at the Phase 4 final gate; see the last two sections). Before: open (engine owner). §1 and §2 affect 40-03's exercises; §3 affects every core Mastery chapter on the `mastery-math` path; §4 affects the math-lens extras of chapters 40 to 45. None blocks chapter 40's definition of done: each has a workaround below. Recorded 2026-12-08 by the chapter 40 lead.

## §1 A message kind for "Dependent elimination failed"

**Evidence.** `chapters/40-dependent-types/demos/CasesNeedsVariable.lean` runs `cases xs` on `xs : Vec α (n + m)`. `generated/out/40-dependent-types/demos/CasesNeedsVariable.txt`:

```text
chapters/40-dependent-types/demos/CasesNeedsVariable.lean:23:2: error: Dependent elimination failed: Failed to solve equation
  n.add m = 0
as expected: error unclassified Dependent elimination failed
```

`generated/lean-kinds.json` has no kind for it, so the fact records `first_error_kind: ""`.

**What the chapter does now.** The demo's sidecar says `expect = "error unclassified Dependent elimination failed"`; 40-03 quotes it with `:::read-the-error` once a kind exists, and until then with `{{output 40-dependent-types/demos/CasesNeedsVariable}}`.

**Request.** A kind `dependent-elimination` (text prefix `Dependent elimination failed`) with a probe in `tools/registry/core/Kinds.lean`.

## §2 The conv-mode tactics under `conv`

**Evidence.** The spike's 40-03 item (scratch copy, deleted) wrote `conv => rhs; rw [h]`; `./prove --root <copy> check 40-03-ex1 --reference`:

```text
policy: `rw [h]` is unknown to the course registry (it is not a tactic this course teaches), so it cannot be used here (line 57, S03.b2)
policy: `rhs` is unknown to the course registry (it is not a tactic this course teaches), so it cannot be used here (line 57, S03.b2)
```

`conv` itself is registered at 40-03 (`tools/registry/core/Tactics.lean#conv`), but the conv-mode commands inside it are separate syntax kinds (`Lean.Parser.Tactic.Conv.*`), so a learner who writes the one form the lesson teaches fails check 12.

**What the chapter does now.** 40-03 shows `conv` in its REASON from an example file; no learner region or reference solution writes `conv` until this lands.

**Request.** Register the conv-mode kinds as forms of the `conv` entry, introduced with it at 40-03: `lhs`, `rhs`, `arg i`, `enter [...]`, the conv `rw [...]` and `pattern`/`conv in … =>` (the minimum is `lhs`, `rhs`, `arg`, `enter` and conv `rw`).

## §3 Tactics a mathematics learner met in the math package, used in a core Mastery item

**Evidence.** The spike's 40-05 item used `split` (introduced in core at 09-01 and 09-03, and in the math registry at 33-01 for `math-express` and `mastery-math`):

```text
policy: `split` is introduced in 09-01, 09-03, a lesson that not every path through lesson 40-05 takes, so it cannot be used here; split the `if` yourself with `by_cases h : c` (`c` its condition), then close each case with `simp [f, h]` (`f` the function that holds the `if`) (line 57, S05.eval_fold)
```

A learner on `mastery-math` (through `math-express`) has used `split`, `simpa` and `ext` since 33-01, 30-05 and 32-01, in the math package; the core registry, which judges chapters 40 to 45, does not know it. The same holds for `push_cast`, `norm_cast` and `exact_mod_cast` (core rows for the software paths at 21-03, math rows at 31-02).

**What the chapter does now.** Every chapter 40 brief keeps `split`, `simpa`, `ext`, `grind`, `try`, `first`, `trace_state`, `rename_i` and the cast tactics out of learner regions and references (`cases h : e` and `by_cases` replace `split`; terminal `simp` replaces `simpa`).

**Request.** For a core item on `mastery-math`, count an introduction in the math registry of the same tactic kind (same syntax kind and predicate) as an introduction on that path. Alternatively, rows for `split`, `simpa` and `ext` in the core schedule at their math lessons with `paths: ["mastery-math"]`; the integrator decides which.

## §4 Math-lens Mastery extras by ID

**Evidence.** A scratch item `math/chapters/40-dependent-types/exercises/05-ex2m-probe/` with its mirror under `math/solutions/`: `./prove --root <copy> check 40-05-ex2m --reference` printed `usage: no item, file or folder `40-05-ex2m`; did you mean 20-05-ex2m?`, and the folder path printed `nothing to check`. `Common.Paths.findChapterDir` takes chapter 40's default package (core), finds `chapters/40-dependent-types`, and never looks under `math/chapters/`.

**What the chapter does now.** Chapter 40's math-lens items need no Mathlib (divisibility, residues, sums of vectors in core `Nat`), so all of them live in the core folder; a Mathlib view (functions `Fin n → ℝ`, Mathlib's `Matrix`) appears only in a `:::from-math` fold with a live link.

**Request.** Resolve `NN-LL-exKm` (and any item) under `math/chapters/<NN-slug>/` when the core chapter has no such folder, for NN in 40 to 45, as AUTHORING §4.1 ("math-lens items that need Mathlib live in `math/chapters/4x-…/`") assumes.

## §5 Vocabulary check and the auxiliary constants of a match on an indexed family (2026-12-09, 40-01 builder)

**Evidence.** `chapters/40-dependent-types/exercises/01-ex2-one-more-reading`: the learner definition `Vec.snoc` by pattern matching on `Vec α n` (the reference in the protected mirror) with `vocabulary = ["Vec", "Vec.nil", "Vec.cons", "Vec.snoc"]`; `./prove check 40-01-ex2 --reference`:

```text
vocabulary: `Vec.snoc` uses `HEq`, not in this exercise's vocabulary (allowed: `Vec`, `Vec.nil`, `Vec.cons`, `Vec.snoc`, logic and arithmetic) (line 24, Vec.snoc)
vocabulary: `Vec.snoc` uses `HEq.refl`, not in this exercise's vocabulary (…)
vocabulary: `Vec.snoc` uses `Eq.refl`, not in this exercise's vocabulary (…)
vocabulary: `Vec.snoc` uses `Eq.ndrec`, not in this exercise's vocabulary (…)
```

The same for `Vec.sum` in `01-ex2m-sum-of-a-vector`. The learner wrote none of these names: they come from the compiled `match` (its `match_1` and `casesOn` terms) on an indexed family.

**What the chapter does now.** Both items list `HEq`, `HEq.refl`, `Eq.refl` and `Eq.ndrec` in `vocabulary`, with a comment in the sidecar. They cannot carry a cheat: the vocabulary's purpose (§5.1 kind 5) is to keep the reference objects and mutants out of the body, and these are logic.

**Request.** Count `Eq.refl`, `Eq.ndrec`, `Eq.rec`, `HEq`, `HEq.refl`, `HEq.rec` (and the other constants a compiled match introduces) as "logic" in check 11, or skip the auxiliary `match_k` definitions of a learner definition when walking it, so that items with a dependent `match` need no internal names in their vocabulary.

## §6 Vacuity guard on a definition whose result type is an indexed family (2026-12-09, 40-01 builder)

**Evidence.** `./prove dev vacuity 40-01-ex2 40-01-ex2m`:

```text
40-01-ex2  Vec.snoc  a constant (`default`): NOT CAUGHT (the variant could not be written)
40-01-ex2  Vec.snoc  the identity: NOT CAUGHT (not shown (the variant could not be written); it fits only when `n` has type `Vec α n → α → Vec α (n + 1)`)
40-01-ex2m  Vec.sum  a constant (`default`): NOT CAUGHT (the variant could not be written)
```

`Vec α (n + 1)` has no `Inhabited` instance, so no constant variant exists for `snoc`; for `Vec.sum : Vec Nat n → Nat` the constant variant should exist, so the writer seems to fail on a definition by pattern-matching equations.

**What the chapter does now.** The learner walk (AUDIT-LOG/40.md, 40-01) wrote the variants by hand on a scratch copy: `Vec.sum` returning 0 fails `kills_three` and `sum_replicate`; `snoc` putting the reading in front fails `kills_three` and `toList_snoc`; `snoc` returning a one-reading batch is refused by Lean (application type mismatch).

**Request.** Report "not applicable" (not "NOT CAUGHT") when a variant cannot be written because the type has no value to write, and write the constant variant of a definition given by pattern-matching equations as `fun .. => default` with the declared type.

## §5 `vocabulary` does not see constants reached through instances (40-00 builder, 2026-12-08; not blocking)

**Evidence.** `40-00-ex2m` asks the learner to build `addRes d a b : Fin d.val` as a pair. On a scratch copy, the body `a + b` (Lean's own `Fin` addition) passes with `vocabulary = ["Fin.val", "Fin.mk", "Fin.isLt", "Subtype.val", "Nat.mod_lt"]`, and also with `vocabulary_deny = ["Fin.instAdd"]` or `constructs_deny = ["Fin.add"]` added: `./prove --root <copy> check 40-00-ex2m` printed `goal met: pass … vocabulary respected`. The elaborated term is `@HAdd.hAdd (Fin n) (Fin n) (Fin n) (@instHAdd (Fin n) (@Fin.instAdd n)) a b`; the instance constants are not judged. (In `40-00-ex2`, `h + 1` is refused, but only because the numeral `1` brings in `NeZero`.)

**What the chapter does now.** `a + b` is accepted as an honest variant: it passes every locked theorem, so it computes the same numbers, and the protected `EXPLAIN.md` says so. The README asks the learner to build the pair.

**Request.** Let `vocabulary_deny` (or `constructs_deny`) name an instance constant such as `Fin.instAdd`, and judge it when the learner's definition uses it through an instance argument.

## Note from the 40-03 builder (2026-12-09): §1, §2, §5 and §6 met again, and two small items

- **§1 and a second kind.** `demos/InductionNeedsVariable.lean` (new) pins `induction xs` on `xs : Vec Nat (n + 1)`: "Invalid target: Index in target's type is not a variable (consider using the `cases` tactic instead)", `expect = "error unclassified Index in target's type is not a variable"`. 40-03 quotes neither this nor `CasesNeedsVariable` with `:::read-the-error`; the lesson uses `{{output …}}` for `CasesNeedsVariable` and CONCEPTS a `text` fence. A kind for each (for example `dependent-elimination` and `induction-index-not-variable`) lets the lesson switch to `:::read-the-error`. `generalize` also fails with "Tactic `generalize` failed: result is not type correct" when a hypothesis the goal uses mentions the expression and is left out of the `at` list (seen on a scratch copy; 40-03-ex2m's learner walk meets it); no demo pins it yet, and the registry entry's `fails` line for `generalize` ("never fails for a well-typed expression") is not accurate on this pin. Suggested `fails` text: "fails when replacing the expression would leave a hypothesis or the goal ill typed".
- **§2.** 40-03 shows `conv => rhs; rw [h]` from a demo only (`demos/ConvOneSide.lean`, pass, anchor `c1`), says in prose that the words inside `conv` are not graded yet, and no exercise or reference writes `conv`. Restore when §2 lands: a `conv` goal in 40-03-ex1.
- **§5 (vocabulary).** `40-03-ex2` (`Vec.last : {n : Nat} → Vec α (n + 1) → α`) and `40-03-ex2m` (`Vec.coeff c i hi`, a match on `c`, `i` and `hi`) needed, beyond the four §5 names, `False.elim`, `Nat.add`, `Nat.succ`, `Nat.zero`, `Nat.below`, `Nat.brecOn`, `Nat.casesOn`, `Nat.rec`, `Nat.ctorIdx`, `Nat.Internal.elimOffset` (structural recursion on the index) and, for the match on a proof of `i < n`, `Nat.le`, `Nat.le.refl`, `Nat.le.step`, `Nat.le.casesOn`, `Nat.decLt`, `Nat.lt`. The sidecars list them, plus the family's `casesOn`, `rec`, `brecOn` and `below`, so that both learner shapes tried in the walk (patterns on the vector, and a match on `n`) pass. The §5 request covers all of them.
- **§6 (vacuity).** `./prove dev vacuity 40-03-ex2 40-03-ex2m`: `Vec.coeff` constant caught; `Vec.last` constant and identity "NOT CAUGHT (the variant could not be written)", because `α` has no `default`. The walk wrote "the first value" by hand: it fails `last_three` and `last_cons`.
- **Statement elaboration.** A locked statement that contained `(by omega)` (an earlier `coeff_succ`) elaborated, in the solution, to the learner definition's auxiliary `Vec.coeff._proof_1`, so the statement lock refused the reference ("it mentions `CoefficientAt.Vec.coeff._proof_1`, which the given statement does not use"). The chapter now passes both range proofs as hypotheses (with `hypotheses = { off = ["coeff_succ"], … }`). Builders who put `by` proofs in locked statements about a learner definition will meet the same; a note in ARCHITECTURE would help.

## Note from the 40-04 builder (2026-12-08): `learner_statements` for one theorem graded by a witness

Not a request, a record. The 40-04 brief asked to try a blank-page Core where the learner writes the statement of `append_assoc_toList` (a GAP `s1` around the whole theorem, `learner_statements = ["append_assoc_toList"]`, a protected witness that applies it at three concrete batches, `witness_applies`). On a scratch copy (deleted) `./prove --root <copy> check 40-04-ex2 --reference` reported two vocabulary failures, because check 11 reads the theorem's proof as well as its statement ("uses `RegroupBatches.toList_append`, a definition the exercise supplies that its vocabulary does not include"; "uses `HAppend.hAppend`"), and the starter could not reach a starter state: the witness applies a placeholder statement (`True`), so it fails to elaborate, and `True` itself is refused by check 12 in a learner line. The item ships with a locked statement instead (AUDIT-LOG/40.md, 40-04 entry). If the engine ever grades a learner-written theorem statement by its witnesses alone, check 11 would need to read the statement only, and the starter would need a placeholder that keeps the witness elaborating.

## Note from the gate builder (2026-12-08): learner-written statements, check 12 on `List.reverse`, the vacuity identity probe, the 40-05 policy

Not blocking; each item says what the gate, twin, review and AI item do now.

- **A learner-written theorem cannot be graded by its use.** The gate brief asked the learner to state and prove `eval_fold` and a second fact under required names, graded by hidden checks that apply them. Two engine rules stop that shape (scratch copy, deleted): a theorem inside a statement GAP has its header copied into the starter by the challenge rebuild (`Common.Gap.placeholderBody`; `./prove dev gen --check` then reports "the starter differs from the challenge rebuilt from its solution" unless the starter shows the statement), and a theorem in the `helpers` region, absent from the challenge, cannot be named by the hidden fragment ("the course's hidden checks write `eval_fold`, and inside the file's namespace that name now means your `eval_fold` … give your declaration another name", `Prove.shadowFindings`). A closed `Prop` definition (`def FoldKeepsValue : Prop`) also failed the vacuity guard: its always-true variant refutes no locked theorem ("NOT CAUGHT … prove one false in solutions/…/vacuity/AlwaysTrue.lean"). **What the gate does now:** the statements are `Prop` definitions about any folder, `KeepsValue (f : {t : Ty} → Term t → Term t)` and `TwiceIsOnce f` (twin: `GetTranspose tr`), with locked `eval_fold : KeepsValue @Term.fold` and kills on supplied wrong folders (`¬ KeepsValue @Term.keepLeft`, `¬ TwiceIsOnce @Term.padZero`); the hidden fragment applies each statement at every term. `./prove dev vacuity 40-gate 40-gate-twin`: every probe caught or not applicable. **Request (optional):** a region kind for a learner-written theorem whose name the challenge declares but whose statement it does not, so that a hidden check may use it.
- **Check 12 and `List.reverse`.** In `40-review`, the reference statement `xs.reverse.toList = xs.toList.reverse` passes check 12 with `search = false`, but the same term written `List.reverse xs.toList`, or the equation turned round (`xs.toList.reverse = xs.reverse.toList`), is refused: "`List.reverse` is a real library name, but it is not introduced in the course yet" (scratch copy). **What the review does now:** `search = true`, so every spelling of the fixed statement passes; `List.reverse` has no construct row (open-40-construct-rows, gate builder's note). **Request:** judge an elaborated constant the same way whatever its spelling or position.
- **The vacuity guard's identity probe reads only evaluation failures.** A hidden `theorem … := rfl` that fails for the identity variant of `Term.fold` was reported "NOT CAUGHT (no locked theorem was refuted …)"; `caughtOrHidden` (`Prove/Dev/Vacuity.lean`) matches only "is false for your answer" or "Lean computed a different value". **What the gate does now:** its `fold` checks are `#guard (…).fold matches Term.lit 5` and similar, which the probe reads ("caught (a hidden check fails for it …)"). **Request:** count any hidden-check failure for the variant.
- **The 40-05 policy, as check 12 applies it.** Probes in a learner region of `40-gate` (scratch copy): `grind` (twin cheat attempt: `goal met: pass … tactics within the 40-05 policy`), `try rfl`, `first | rfl | rfl`, `trivial`, `show_term rfl` were accepted; `split` ("introduced in 09-01, 09-03, a lesson that not every path through lesson 40-05 takes"), `simpa` ("introduced in 10-05 …"), `exact?` and the constant `congr` were refused. The chapter brief lists `grind`, `try` and `first` as not usable; the gate and twin READMEs name only `split` and `simpa` as refused, and the gate cheats use `split` (gate C3) and `simpa` (twin C3). The lead may want to reconcile the brief's list with the schedule.

## Fixer round 1 (2026-12-08, chapter 40 fixer)

### §2 extended: conv-mode words, and a misreport

The review panel found that `conv => …; simp only [h]` is also reported as unknown ("`simp only [h]` is unknown to the course registry"), although `simp only` is registered at 10-01: inside `conv`, `simp only` is the conv-mode kind `Lean.Parser.Tactic.Conv.simp`, and check 12 names it as if it were the tactic. **Request (preferred):** register the conv-mode words as forms of `conv` (the minimum of §2 plus conv `simp only`), so that the row CURRICULUM lists can be practised; **or** the integrator drops `conv` from 40-03's schedule row (open-40-construct-rows, fixer note). Either way, word the refusal of a conv-mode kind as "inside `conv`", not as the tactic of the same name.

### §4 again: a graded Mathlib item now exists

`math/chapters/40-dependent-types/exercises/05-ex4m-sums-over-tuples/` (Stretch, math lens: `scaleT` and two finite-sum facts over `Fin n`, with kills, `search = true`) and its mirror under `math/solutions/`. `./prove check 40-05-ex4m` prints `usage: no item, file or folder 40-05-ex4m; did you mean 40-05-ex2m?`; the same holds for the shipped `42-04-ex3`. The reference compiles: `cd math && lake env lean ../math/solutions/chapters/40-dependent-types/exercises/05-ex4m-sums-over-tuples/TupleSums.lean` exits 0. **Blocking for the item only**; the chapter's lessons do not depend on it. The new math demo `math/chapters/40-dependent-types/demos/MathlibTuples.lean` (pins `Matrix`, `List.Vector`, the `↑` display) does check: `./prove check math/chapters/40-dependent-types/demos/MathlibTuples.lean` → "goal met: pass".

### §5 (40-00 builder) corrected

The note above says that in `40-00-ex2` "`h + 1` is refused, but only because the numeral `1` brings in `NeZero`". The panel found that `def tick h := h + ⟨1, by decide⟩` passes the item; so did a scratch run in this round. The item now sets `names_used = { tick = ["Nat.mod_lt"] }` (and `40-00-ex2m` `{ addRes = ["Nat.mod_lt"] }`); `names_used` reads definitions, and both attacks are recorded as `cheats/C1` and refused ("`tick` must use `Nat.mod_lt` in your part of its definition"). The request to judge instance constants (`Fin.instAdd`) stands, since `names_used` also refuses an honest `by omega` bound.

### New: CI attacks under `ai/`

`scripts/ci/gate-attacks.mjs` runs `cheats/` under gates, exercises, checkpoints and capstones, not under `solutions/…/ai/<item>/`. 40-ai1 now records the bypass of its point (`toList_from_cast` by `exact append_assoc_toList …`) as `solutions/chapters/40-dependent-types/ai/1-cast-soup/cheats/C1`, refused by `names_used` on a scratch run. **Request (CI owner):** include `ai/<item>/cheats/` in the attack run, graded as the item's ID.

## Fixer round 2 (2026-12-09, chapter 40 fixer)

### §7 New: `tactics_require` for the named split `cases h : e` / `rcases h : e`

**Evidence.** `tactics_require` matches a tactic by its registry entry's syntax kind (`Grade/Policy.lean`, the `tacticsRequire` loop). The registry entries `cases-eq` and `cases` share the kind `Lean.Parser.Tactic.cases`, and `rcases-eq` and `rcases` share `Lean.Parser.Tactic.rcases`, so a requirement for the named split is met by any bare `cases`, and the named `rcases` form fails a requirement written `["cases"]`. Round 2 of the review found two bypasses of the 40-02 Core items as they stood (scratch copy, deleted):

- `40-02-ex2`, `not_check_slot … : i.val % 3 ≠ 0`: `intro h0`, `rw [h0] at h`, `cases h` passed with `tactics_require = { not_check_slot = ["cases"] }`, without any split on the remainder.
- `40-02-ex2m`, `parity_eq : parity k = k % 2`: `have : k % 2 = 0 ∨ k % 2 = 1 := by omega`, then `cases this with …` and `rw` passed the same requirement.

**What the chapter does now.** Both theorems are restated so that the kept equation is the direct route and the bypasses no longer fit: `check_slot_zero (h : isCheckSlot i = true) : i.val % 3 = 0` and `parity_zero (hp : parity k = 0) : k % 2 = 0`, each with `tactics_require = ["cases"]` and `tactics_deny_by_name = ["omega"]` (the references need no `omega`). `./prove check 40-02-ex2 --reference` and `40-02-ex2m --reference` → "goal met: pass". Cheats `C1` (an `omega` disjunction taken apart by a bare `cases`) and `C2` (`by_cases` and `simp`, no split on the remainder) are refused for both items. Two routes remain open and are recorded, not refused: reverting the hypothesis before a bare `cases` on the remainder (an honest use of the motive, lesson 40-03), and the learner's own `rcases hk : … with` (refused by the `["cases"]` requirement although the lesson teaches it as the same move; the READMEs say to write `cases h : e` here).

**Request.** A `tactics_require` form that matches the named split only: for example an entry `cases-eq` matched by the presence of the `h :` binder in `Lean.Parser.Tactic.cases`/`rcases` (the `casesTarget` with a name), met by either `cases h : e` or `rcases h : e with …`. With it, the two items would require `["cases-eq"]` and drop the `omega` denial.

### §4 again: the Stretch is called ungraded

`./prove check 40-05-ex4m` still prints "no item, file or folder". The lesson and the item README now call the Stretch ungraded for now and give `cd math && lake env lean chapters/40-dependent-types/exercises/05-ex4m-sums-over-tuples/TupleSums.lean` as the way to elaborate it (starter: five `sorry` warnings; reference: no output). Restore when §4 lands: "Done when: `./prove check 40-05-ex4m` prints "goal met: pass"" in the README, and "the graded Stretch" in 40-05's from-math fold and PRACTICE.

### §5 (instances) answered inside the chapter

`Fin`'s `+` in `40-00-ex2`/`ex2m` is now refused by a hidden check, not by the vocabulary: `tick_builds_pair` and `addRes_builds_pair` open the learner's definition and compare it, with `with_reducible rfl`, to the pair (`Fin.add` does not unfold at reducible transparency; the pair does). Cheats `C2` (`h + ⟨1 % 12, Nat.mod_lt …⟩`; `(fun _ => a + b) (Nat.mod_lt 0 d.2)`) are refused there and pass every other check. The request to judge instance constants stands as the cleaner tool.

### Engine fact met: matcher reuse and supplied definitions

A supplied definition by pattern matching placed after a learner definition of the same match shape (`Vec.largest` after the learner's `Vec.sum` in 40-01-ex2m) failed check 8 on the reference ("`Vec.largest` is not the definition the exercise supplied: its body changed"): Lean reuses the first matcher of a given shape, so in the solution `Vec.largest` used `Vec.sum.match_1` and in the starter its own. The chapter places every supplied object before the learner definitions. A note in ARCHITECTURE (check 8) would save the next builder the search.

## Engine owner resolution (Mastery fixes, 2026-12-09)

Each section, in order. Map: `tools/ARCHITECTURE.md` §5, "Mastery fixes"; record: `AUDIT-LOG/engine.md`.

- **§1 Kinds: done.** `dependent-elimination` (prefix "Dependent elimination failed") and `induction-index-not-variable` (prefix "Invalid target: Index in target's type is not a variable"), probes in `tools/registry/core/Kinds.lean`. Chapter applied: `demos/CasesNeedsVariable.check.toml` and `demos/InductionNeedsVariable.check.toml` now `expect` the kinds (an `unclassified` expectation no longer matches a classified message). Left to the chapter: switching 40-03's `{{output …}}` to `:::read-the-error`.
- **§2 conv-mode words: done.** A conv-mode node (`Lean.Parser.Tactic.Conv.*`: `lhs`, `rhs`, `arg`, `enter`, `pattern`, conv `rw`, conv `simp only`) is judged as a form of the `conv` that holds it, and a refusal names it "`rhs` inside `conv`", never as a tactic unknown to the course (`Grade.tacticProblem`; selftest row 316). For the integrator: the schedule's `conv` row (emptied in this round's schedule, "until the conv-mode words are registered") can return to 40-03; the 40-03 restore ("a `conv` goal in 40-03-ex1") is then open to the chapter.
- **§3 Toolkit on `mastery-math`: done** (the first option). A core item also counts the math registry's introduction of a form the core registry has: same tactic kind and predicate (`split` 33-01, `simpa` 30-05, `ext` 32-01, `push_cast`/`norm_cast`/`exact_mod_cast` 31-02), same construct kind or constant (`^` 30-01, `∈`, `∉`, `variable`, `#eval`). `Prove.policyInput`; selftest row 309 (`split`, `simpa`, `subst` and `^` at 40-05). `grind`, `try`, `first`, `trace_state` and `rename_i` have no math rows, so math-express still lacks them (10-03, 10-04, 11-06 are not on it), as before. Chapter applied: gate 40 cheat C3 (`split`) and twin cheat C3 (`simpa`) are now honest variants (`gate/accepts/A3`, `gate/twin/accepts/A1`); gate 41's M6 (`simpa`) became an accepted variant and M6 now uses `repeat` (42-01, a real budget refusal); the gate, twin, CP4-adjacent and capstone policy lines no longer say `split` and `simpa` are refused (40, 41, 43, 44, 45 gate READMEs; `capstones/reflect/BRIEF.md`, `decider/README.md`, `tactic/README.md`, with `decider/accepts/A2` for `simpa`); 40 and 44 HINTS lines.
- **§4 Math-lens extras by ID: done** (`open-45-05-math-item-lookup.md`). `40-05-ex4m`: starter as expected, `--reference` "goal met: pass" (its `check.toml` gained `vocabulary = []`, which `dev gen` asks of a `learner_defs` item). Chapter applied: the README's "Done when" and 40-05's "graded Stretch" are restored.
- **§5 Vocabulary and a compiled `match`: done.** `Eq.refl`, `Eq.ndrec`, `Eq.rec`, `HEq`, `HEq.refl`, `HEq.rec`, `HEq.ndrec` and `False.elim` are logic for check 11, and with `"match"` in the vocabulary the learner definition's own matchers are not read (their bodies are the match compiler's). Items may drop those names from their vocabulary; nothing requires it (chapter 40's references still pass, 37 of 37).
- **§5 (40-00 builder) instance constants: deferred.** Judging `Fin.instAdd` reached through an instance argument needs the clean process to report instance arguments as uses (about 30 lines); the chapter's hidden `with_reducible rfl` check is the better tool for that item anyway.
- **§6 Vacuity on an indexed family: partly done.** The guard now counts any failed hidden check of the variant that is not the `sorry` of the other definitions (the gate builder's `rfl` case), and says "a requirement is false for it" for a refuted hidden statement. Writing the constant variant of a definition by equations (`fun .. => default`) is deferred (about 30 lines in `replaceDefBody`); a definition whose result type has no `default` already reports "not applicable" when the variant fails to elaborate.
- **§7 `tactics_require` for the named split: done.** A required id whose registry entry has a shape item (`cases-eq`, `(h : e)`) needs that item, and every kind that has it meets it: `cases h : e` and `rcases h : e with …` (selftest rows 317, 318). `40-02-ex2`/`ex2m` may now require `["cases-eq"]` and drop the `omega` denial; that is the chapter's change.
- **Gate builder's notes.** A region kind for a learner-written theorem whose name the challenge declares: deferred (the statement-gap design of `open-45-engine-requests.md` §8). `List.reverse` refused by spelling: check 12 judges the constants a learner line names, by design; the item's `search = true` stays. The CI request for `ai/<item>/cheats/`: done in `scripts/ci/gate-attacks.mjs` (40-ai1: 3 attacks refused).
- **Matcher reuse (fixer round 2):** recorded in `tools/ARCHITECTURE.md` ("Lean facts relied on"): Lean reuses the first matcher of a shape, so a supplied definition placed after a learner definition of the same match shape fails check 8; supplied objects go first.

## §6 equations, done at the Phase 4 final gate (2026-12-09)

`./prove dev vacuity --all` (in `scripts/ci/check-all.sh`) failed on `40-01-ex2`, `40-01-ex2m`, `40-02-ex2` and `40-03-ex2`: "a constant (`default`): NOT CAUGHT (the variant could not be written)". `Prove.replaceDefBody` (`tools/Prove/Dev/Vacuity.lean`) now writes the variant of a definition by pattern-matching equations: ` :=` goes on the line before the first `|` equation, and the equations go. Result: `Vec.sum` constant caught (a locked theorem is false for it); `Vec.snoc`, `Vec.get` and `Vec.last` constants "not applicable (the variant does not elaborate … failed to synthesize instance of type class)", since their result types have no `default`. Selftest row 349 (`349-vacuity-equation-definition`).
