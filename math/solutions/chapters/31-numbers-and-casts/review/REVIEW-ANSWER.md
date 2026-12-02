<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Review 31: model answer

**The flaw.** The helper `count_div_self (count : ℕ) (hc : 0 ≤ count) : (count : ℚ) / count = 1`
is false: its hypothesis `0 ≤ count` holds for every natural number, so it claims `count / count = 1`
for every count, and at `count = 0` the left side is the junk value `0 / 0 = 0` (lesson 31-04). Its
`sorry` can never be filled. The main proof does use the spec's guard `h : count ≠ 0`, but only to
produce `0 ≤ count`, a fact that was true anyway; the guard that matters never reaches the
cancellation. `./prove axioms` lists `sorryAx` for `count_div_self`, for `average_add_count` and
for the witness, so "the witness goes through" means only that it elaborates.

**Which input shows it.** `count = 0`, the empty batch. There `average (10 + 0) 0` is 0 and
`average 10 0 + 1` is 1, so the conclusion without the guard is false, and the helper is false at
the same input. `math/solutions/chapters/31-numbers-and-casts/ReviewHelperEvidence.lean` proves
both facts: the shipped helper's statement is refuted at 0, and the conclusion of
`average_add_count` fails at 0 with total 10.

**The fix.** Give the helper the guard that rules 0 out, prove it by carrying the fact across the
cast (lesson 31-02) and cancelling (lesson 31-04), and pass `h` along:

```lean
theorem count_div_self (count : ℕ) (hc : count ≠ 0) : (count : ℚ) / count = 1 := by
  have hq : (count : ℚ) ≠ 0 := by exact_mod_cast hc
  exact div_self hq

theorem average_add_count (total count : ℕ) (h : count ≠ 0) :
    average (total + count) count = average total count + 1 := by
  unfold average
  push_cast
  rw [add_div, count_div_self count h]
```

Inlining works as well: delete the helper, put `have hq : (count : ℚ) ≠ 0 := by exact_mod_cast h`
in the proof, and finish with `rw [add_div, div_self hq]` after `push_cast`, or with `field_simp`.
Either way the axiom list is the standard one.

**The review comment (three sentences).**

> `count_div_self` is false at `count = 0`: its hypothesis `0 ≤ count` holds for every count, and
> `0 / 0` is the junk value 0, not 1, so its `sorry` can never be filled, and at that input
> `average_add_count`'s conclusion fails too (0 against 1). `./prove axioms` shows `sorryAx` under
> `average_add_count` and under the witness, and the proof uses `h` only to produce `0 ≤ count`,
> which every natural number satisfies. Give the helper the guard `count ≠ 0`, prove it with
> `exact_mod_cast` and `div_self`, and pass `h` to it.

**Why the PR description did not help.** "Only needs the count to be non-negative" sounds like a
weaker, safer assumption, and it is: too weak to exclude the one input where cancelling fails. A
guard that every input satisfies guards nothing. And "the guard is used where it matters" is true
of the text, not of the logic: `h` reaches the helper only as `0 ≤ count`.

**What the fix still does not establish.** `average_add_count` says nothing about what the capacity
planner shows for an empty batch: with `count = 0` the theorem does not apply, and `average` still
returns the junk value 0. Whether 0 is the right thing to display is a product decision, not a
theorem.
