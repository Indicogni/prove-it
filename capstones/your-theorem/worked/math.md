<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Worked example, mathematics: the means of two numbers

This is a complete your-theorem capstone on the mathematics path, from milestone 1 to the export, written the way a learner would write it. The learner met the inequality of arithmetic and geometric means in a first analysis course: for two non-negative real numbers `a` and `b`, the geometric mean `√(ab)` is at most the arithmetic mean `(a + b) / 2`. On paper the proof is two lines. The capstone shows what the two lines leave out.

Milestones 1 to 5 come before Mathlib, so they are in core Lean: `capstones/your-theorem/worked/math/AmGmCore.lean` is that file as it stood at milestone 5. From milestone 6 on, the work uses Mathlib, so its files are under `math/`: `math/capstones/your-theorem/worked/AmGm.lean` (the claim, finished) and, beside it, `stages/FirstPlan.lean`, `stages/Plan.lean` and `stages/Leaves.lean` (the blueprint's stage 1 as first written at milestone 7, stage 1 as restated, and stage 2). Every Lean block below is copied from them, and the course checks each file. In a learner's copy they would sit in `my-proofs/` and then `math/my-proofs/`, each in its own namespace (`AmGm`, `AmGmPlan`, …), so that the export builds them side by side.

## Milestone 1 (lesson 01-05): a test

Core Lean has natural numbers but no real numbers and no square root. The learner squared both sides to get rid of the root: for non-negative numbers, `√(ab) ≤ (a + b) / 2` holds exactly when `4ab ≤ (a + b)²`. That form can be tested:

```lean src=capstones/your-theorem/worked/math/AmGmCore.lean
theorem test_equal : 4 * 5 * 5 = (5 + 5) * (5 + 5) := by decide
theorem test_apart : 4 * 1 * 9 < (1 + 9) * (1 + 9) := by decide
theorem test_zero : 4 * 0 * 7 ≤ (0 + 7) * (0 + 7) := by decide

#guard (List.range 40).all fun a => (List.range 40).all fun b => 4 * a * b ≤ (a + b) * (a + b)
```

Equal numbers give equality, numbers far apart a strict inequality, and 0 a quick check of the edge. `MILESTONES.md`:

> Not covered: every number above 39, and every number that is not a whole number. The claim I want: for all non-negative reals `a` and `b`, `√(ab) ≤ (a + b) / 2`. In core Lean I can only state the squared version, for natural numbers.

## Milestone 2 (lesson 03-04): the claim in three languages

- **Prose.** For all natural numbers `a` and `b`, four times their product is at most the square of their sum.
- **Logic.** ∀ a b ∈ ℕ, 4ab ≤ (a + b)².
- **Lean:**

```lean src=capstones/your-theorem/worked/math/AmGmCore.lean
theorem am_gm_sq (a b : Nat) : 4 * a * b ≤ (a + b) * (a + b) := sorry
```

The Lean forced a choice of number system, and the choice hid a hypothesis: the real claim needs `a ≥ 0` and `b ≥ 0`, and a natural number is never negative, so the guard sits in the type. When the claim moves to the reals at milestone 6, the guard has to come back as a hypothesis.

## Milestone 3 (lesson 06-05): the quantifiers

The bound is reached: for every `a` some `b` gives equality, namely `b = a`. The witness `b` comes after `a`, so it may depend on it. Swapped, the claim says one `b` gives equality for every `a`, and that is false:

```lean src=capstones/your-theorem/worked/math/AmGmCore.lean
/-- For every `a` there is a `b` with equality: `b = a`. -/
theorem am_gm_sq_attained (a : Nat) : ∃ b, 4 * a * b = (a + b) * (a + b) :=
  ⟨a, by simp only [Nat.add_mul, Nat.mul_add, Nat.mul_assoc]; omega⟩

/-- The swapped order is false: no single `b` gives equality for every `a`. -/
theorem am_gm_sq_attained_swapped_false : ¬ ∃ b, ∀ a, 4 * a * b = (a + b) * (a + b) := by
  intro ⟨b, h⟩
  have h0 := h 0
  have h1 := h 1
  cases b with
  | zero => simp at h1
  | succ k => simp [Nat.add_mul, Nat.mul_add] at h0
```

At `a = 0` the swapped claim forces `b · b = 0`, so `b = 0`; at `a = 1` it then says `0 = 1`.

## Milestone 4 (lesson 08-04): the induction

None. The statement mentions no recursive definition, only `*` and `+`, so there is nothing for an induction to take apart. The paper proof is algebra, not induction: `(a + b)² - 4ab = (a - b)² ≥ 0`. The learner tried `omega` on `am_gm_sq`, and it failed with "omega could not prove the goal": to `omega`, each product of two variables is an unknown of its own (lesson 10-02, on the paths that include chapter 10), so the algebra that relates them is invisible. The learner also noticed that on `Nat`, `a - b` stops at zero, so the paper's `(a - b)²` is not even the right term there. The proof stayed `sorry`.

## Milestone 5 (lesson 12-06): the audit

- **Witness.** `am_gm_sq` has no hypothesis, so it needs no witness. What it needs is a reason to believe it says something: the strict version is false at `a = b = 0`, so `≤` is the right relation, and `am_gm_sq_strict_false` proves it.
- **Junk values.** No `/`, `%` or `-` in the statement: squaring removed them. The `a - b` of the paper proof is the junk value to watch, and it is in the proof, not in the statement.
- **Axioms.** `./prove axioms`, for the main theorem:

```text
theorem AmGmCore.am_gm_sq: axioms: sorryAx (uses sorry)
```

`sorryAx` is the hole still owed. Verdict on its own theorem: reject for now, because it is not proved. The statement is right; the proof waits for Mathlib.

## Milestone 6 (lesson 31-04): junk values and casts

The learner set up the math folder without losing the earlier work: copied `my-proofs/MILESTONES.md`, `DECISIONS.md` and `AmGmCore.lean` into a new `math/my-proofs/`, then ran `./prove my-proofs init --math`, which added the files that were missing and kept those three. Now the claim can be stated as on paper, over `ℝ` with Mathlib's `√`.

1. **The dangerous operations.** `√` in `ℝ`; the division by 2 in `ℝ`; and, for the natural-number version, the casts.
2. **Their junk inputs.** Mathlib's `√` returns 0 for a negative input (`Real.sqrt_eq_zero'`), and a product of two negative numbers is positive. Without the guards the claim is false, and the counterexample does not even need the junk value: at `a = b = -1` the left side is `√1 = 1` and the right side is `-1`. Division by 2 is never at 0. A cast after a division in `ℕ` rounds first: at `a = 1` and `b = 2`, `(1 + 2) / 2` in `ℕ` is 1, and `√2` is more than 1.
3. **Restated**, with the guards and with every cast before the division:

```lean src=math/capstones/your-theorem/worked/AmGm.lean
/-- The result: the geometric mean of two non-negative reals is at most their arithmetic mean. -/
theorem am_gm_two (a b : ℝ) (ha : 0 ≤ a) (hb : 0 ≤ b) : √(a * b) ≤ (a + b) / 2 := by
```

```lean src=math/capstones/your-theorem/worked/AmGm.lean
/-- The cast in the right place: cast first, then divide in `ℝ`. -/
theorem am_gm_nat (a b : ℕ) : √((a : ℝ) * b) ≤ ((a : ℝ) + b) / 2 :=
  am_gm_two a b (Nat.cast_nonneg a) (Nat.cast_nonneg b)
```

4. **Witness.** `am_gm_witness` applies the result at `a = 1`, `b = 4`, where both guards hold.

The two wrong versions became kills, `am_gm_needs_nonneg` and `cast_after_division_false`.

## Milestone 7 (lesson 36-05): a blueprint

The paper proof, one claim per sentence, as the learner first wrote it (the module comment of `stages/FirstPlan.lean`; Y2 tells how sentence 1 changed):

1. `√(ab) = √a · √b`.
2. For all reals `x` and `y`, `2xy ≤ x² + y²`, because `(x - y)² ≥ 0`.
3. For `0 ≤ a`, `(√a)² = a`.
4. So `√(ab) = √a · √b ≤ ((√a)² + (√b)²) / 2 = (a + b) / 2`.

Stage 1, `stages/FirstPlan.lean`: each sentence a theorem with `sorry`, and the result proved from them. `./prove deps` on it:

```text
math/capstones/your-theorem/worked/stages/FirstPlan.lean: 4 declarations, 3 with `sorry`, 1 blocked (they use one that has)
  sqrt_mul_eq (theorem, line 22): sorry
  two_mul_le (theorem, line 24): sorry
  sq_sqrt_eq (theorem, line 26): sorry
  am_gm_two (theorem, line 28): blocked; uses two_mul_le, sq_sqrt_eq, sqrt_mul_eq
```

The result's own proof is complete, and it waits for all three nodes: `blocked`.

## Milestone 8: the capstone

### Y1: the claim, proved, and what each statement rejects

`AmGm.lean` holds the three nodes, the result, three witnesses, the cast-correct version for natural numbers, and three kills. `./prove check` on it:

```text
math/capstones/your-theorem/worked/AmGm.lean
elaborated: no errors
goal met: pass  (no sorry; axioms: propext, Classical.choice, Quot.sound)
```

The proof of the result reads like the paper's last line:

```lean src=math/capstones/your-theorem/worked/AmGm.lean
theorem am_gm_two (a b : ℝ) (ha : 0 ≤ a) (hb : 0 ≤ b) : √(a * b) ≤ (a + b) / 2 := by
  have h := two_mul_le √a √b
  rw [sq_sqrt_eq a ha, sq_sqrt_eq b hb] at h
  rw [sqrt_mul_eq a b ha]
  linarith
```

| Wrong version | Rejected by |
|---|---|
| the claim without `0 ≤ a` and `0 ≤ b` | `am_gm_needs_nonneg`, at `a = b = -1` |
| the division done in `ℕ` before the cast | `cast_after_division_false`, at `a = 1`, `b = 2` |
| "some `b ≥ 0` makes the means equal for every `a ≥ 0`" | `am_gm_attained_swapped_false` |
| the strict inequality (in the core file) | `am_gm_sq_strict_false`, at `a = b = 0` |

`./prove mutate` does not apply: its statements are decided by evaluation, and real numbers cannot be evaluated. The kills and the witnesses do its job here. Every theorem with a hypothesis has a witness, directly or through the theorem that applies it: `am_gm_witness` applies the result at `a = 1`, `b = 4`, and through it the nodes 1 and 3; `am_gm_attained_witness` applies `am_gm_attained` at `a = 1`.

**Is the claim big enough?** `BRIEF.md` asks for a claim that no single tactic closes by itself. Once the proof was done, the learner tried the result in one line, and it closed:

```lean src=math/capstones/your-theorem/worked/AmGm.lean
/-- The result in one line: `nlinarith`, handed the three facts of a different argument (square
both sides). The facts are the proof; `am_gm_two` keeps the paper's. -/
example (a b : ℝ) (ha : 0 ≤ a) (hb : 0 ≤ b) : √(a * b) ≤ (a + b) / 2 := by
  nlinarith [Real.sq_sqrt (mul_nonneg ha hb), Real.sqrt_nonneg (a * b), sq_nonneg (a - b)]
```

`nlinarith` with no facts does not close it; with these three it does. The three facts are an argument of their own: square both sides, `(√(ab))² = ab`, and `(a - b)² ≥ 0`. So the claim meets the brief's size condition as written (a tactic closes it only once you hand it an argument), and the learner kept the paper's blueprint, because the course's question was how the textbook's two lines become checked statements, not the shortest proof. `MEMO.md` says so, and the `example` stays in the file as the record.

### Y2: the blueprint, and whether the plan held

**Did the plan hold?** Not at first. Stage 1 of milestone 7, `stages/FirstPlan.lean`, states sentence 1 without `0 ≤ a`, as the paper does. It elaborated, because a `sorry` proves anything. When the learner went to prove it, the library fact `Real.sqrt_mul` asked for `0 ≤ a`, and the node turned out to be false without it: at `a = b = -1`, `√1 = 1` while `√(-1) · √(-1) = 0 · 0`. The paper's "so" in sentence 4 had used `0 ≤ a` without saying so. The node was restated with the hypothesis, and the result supplies it. The learner kept the first file as it was and wrote the restated stage 1 beside it, `stages/Plan.lean`:

```text
math/capstones/your-theorem/worked/stages/Plan.lean: 4 declarations, 3 with `sorry`, 1 blocked (they use one that has)
  sqrt_mul_eq (theorem, line 22): sorry
  two_mul_le (theorem, line 24): sorry
  sq_sqrt_eq (theorem, line 26): sorry
  am_gm_two (theorem, line 28): blocked; uses two_mul_le, sq_sqrt_eq, sqrt_mul_eq
```

The graph is the same; the statement of node 1 is not, which is why `BLUEPRINT.md` says which output is which. The plan held from there. Stage 2, `stages/Leaves.lean`: one leaf proved, sentence 2, the one with the idea in it; nodes 1 and 3 are one library fact each and waited for stage 3:

```text
math/capstones/your-theorem/worked/stages/Leaves.lean: 4 declarations, 2 with `sorry`, 1 blocked (they use one that has)
  sqrt_mul_eq (theorem, line 21): sorry
  two_mul_le (theorem, line 23): proved
  sq_sqrt_eq (theorem, line 26): sorry
  am_gm_two (theorem, line 28): blocked; uses two_mul_le, sq_sqrt_eq, sqrt_mul_eq
```

Stage 3 is `AmGm.lean`; `./prove deps` on it:

```text
math/capstones/your-theorem/worked/AmGm.lean: 11 declarations, 0 with `sorry`, 0 blocked (they use one that has)
  sqrt_mul_eq (theorem, line 24): proved
  two_mul_le (theorem, line 27): proved
  sq_sqrt_eq (theorem, line 31): proved
  am_gm_two (theorem, line 34): proved; uses two_mul_le, sq_sqrt_eq, sqrt_mul_eq
  am_gm_witness (theorem, line 43): proved; uses am_gm_two
  am_gm_attained (theorem, line 46): proved
  am_gm_attained_witness (theorem, line 50): proved; uses am_gm_attained
  am_gm_needs_nonneg (theorem, line 56): proved
  am_gm_attained_swapped_false (theorem, line 62): proved
  cast_after_division_false (theorem, line 73): proved
  am_gm_nat (theorem, line 87): proved; uses am_gm_two
```

### Y3: the contract

On the mathematics path the contract is optional. Nobody else will prove a node of this claim, so the learner skipped it, as `BRIEF.md` allows, and wrote in `DECISIONS.md` that `stages/Plan.lean` without the result's proof is the contract a coauthor would get.

### Y4: the documents, in excerpts

From `STATEMENTS.md`:

> **`am_gm_two`**
> - **In English:** for all real numbers `a` and `b`, if `a ≥ 0` and `b ≥ 0`, then the square root of `ab` is at most `(a + b) / 2`.
> - **In Lean:** `theorem am_gm_two (a b : ℝ) (ha : 0 ≤ a) (hb : 0 ≤ b) : √(a * b) ≤ (a + b) / 2`
> - **Wrong version it rejects, or witness:** the witness `am_gm_witness`, at `a = 1`, `b = 4`; and the same claim without the guards, false by `am_gm_needs_nonneg`.
> - **Why that wrong version is plausible:** the textbook states the guards in the sentence before the formula, and a formula copied alone loses them.

From `DECISIONS.md`:

> | Choice | Why | An alternative, and what it would change |
> |---|---|---|
> | `ℝ` with two hypotheses | it is the statement of the course I took | `NNReal`, Mathlib's non-negative reals, puts the guards in the type and removes both hypotheses, at the cost of casts wherever the result meets other real numbers |
> | `(a + b) / 2` | it reads as the textbook does | `2 * √(a * b) ≤ a + b` avoids the division; the same proof works |
>
> **Not proved:** the converse, equality only when `a = b` (`am_gm_attained` shows equality at `b = a`, not that it happens only there); the version for `n` numbers, which needs induction and is one of the blueprint capstone's planned options; weighted means.

From `MEMO.md`, the evidence table's first rows:

> | Method | What it covers here | What it leaves |
> |---|---|---|
> | `#guard` tests | the squared form for whole numbers below 40 | every real number, and the square root itself |
> | a kernel-checked theorem | every pair of non-negative reals | nothing about floating-point square roots in a program |
> | kills | three wrong statements, each one a slip someone makes | wrong statements nobody wrote down |

From `MEMO.md`, "Where the claim comes from" and "What I learned from Lean", on the library:

> Mathlib already proves the result: `Real.geom_mean_le_arith_mean2_weighted`, with both weights `1/2`, states it with real powers instead of `√`, and `two_mul_le_add_sq` is node 2 word for word. `BRIEF.md` allows a result the library has if I prove it myself, so I cite them here and call neither. I proved node 2 rather than calling `two_mul_le_add_sq` because it is the idea of the paper proof, the step I wanted to see Lean check; I found the library version afterwards, with `exact?` on node 2's goal. Nodes 1 and 3 are the library's `Real.sqrt_mul` and `Real.sq_sqrt`, restated as nodes so that the blueprint has a sentence for each step; each was found by its name and checked with `#check` before I used it. `nlinarith` also closes the result in one line once handed three facts (the `example` in `AmGm.lean`); I kept the blueprint because it is the textbook's argument.

### Y5: the export

```sh
./prove my-proofs export --math ../am-gm
cd ../am-gm
lake exe cache get
lake build
cd -
./prove doctor --project ../am-gm
```

`lake exe cache get` fetches Mathlib's source at the course's tag, writes `lake-manifest.json` and unpacks Mathlib's build into the project, because the project is outside the course and cannot use its copy. The project then takes about 7.5 GB of disk; the compressed build, about 0.5 GB, came from the cache folder lesson 30-01 had filled, so nothing new was downloaded but the source. Until it has run, `./prove doctor --project` names it as the missing step; afterwards its last line is `Ready.`

### The learner's own score

| Skill | Score | Why |
|---|---|---|
| `reading-goals` | 2 | the false node of the first plan is told, but the memo does not quote what the goal showed |
| `intent` | 3 | every guard is in the English; the core file's hidden guard (the type `Nat`) is named |
| `evidence` | 3 | the table says what the `#guard` covered and what the theorem does not say about programs |
| `adversarial-inputs` | 3 | negative inputs, the junk value of `√`, the cast after a division, the strict version at 0 |
| `abstraction` | 3 | `ℝ` against `NNReal` and the division against the doubled form, each with its cost; the blueprint changed once, with the reason |
| `acceptance` | 2 | three plausible wrong statements are killed, but no wrong version meets one statement and fails another |
| `search` | 3 | `Real.sqrt_mul`, `Real.sq_sqrt`, `sq_nonneg` and `Real.sqrt_mul_self`, each found with `exact?` or by its name and checked with `#check`; the library's own versions of the result and of node 2 (`Real.geom_mean_le_arith_mean2_weighted`, `two_mul_le_add_sq`) are cited, with the reason node 2 was proved rather than called |

Total 19 of 21. The caps do not apply: C1 to C3 and C8 hold, and C4 to C7 do not apply.
