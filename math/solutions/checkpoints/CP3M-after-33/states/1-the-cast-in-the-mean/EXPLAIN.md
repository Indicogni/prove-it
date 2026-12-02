<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
<!-- The goals quoted below were read with `./prove goals` on attempt/MeanAttempt.lean (2026-12-02); the claims that are not states are checked in ../StatesEvidence.lean. They become generated facts once `dev facts` covers checkpoint attempts (DECISIONS/open-CP2-requests.md §5). -->
# States task 1: what the states show

**Where the cast appeared.** The statement is about `mean total count`, and `mean` is a definition, so before line 20 the statement to prove mentions no real number at all: `1 ≤ mean total count`. `unfold mean` replaces the name by its body, and it becomes `1 ≤ ↑total / ↑count`. The body divides two natural numbers *as real numbers*, so each of them is cast: `↑total` is "the natural number `total`, read as a real number". So `cast_at` is line 20, `unfold mean`. Nothing about the claim changed there; what changed is the type of the numbers the goal talks about, and from then on the hypotheses `hc` and `h`, which are about natural numbers, no longer talk about the numbers in the goal.

**What the teammate did with it.** Line 21 noticed half of this. `rw [le_div_iff₀ hc']` on line 22 needs the denominator to be positive *as a real number*, so the teammate built `hc' : 0 < ↑count` from `hc` with the library lemma `Nat.cast_pos`. Line 22 then turned it into `1 * ↑count ≤ ↑total`, which is linear: a fixed number times an unknown, compared with an unknown.

**Why `linarith` failed.** `linarith` adds the negation of the goal to the context and looks for a contradiction. Its report prints that context: `hc` and `h`, about natural numbers; `hc' : 0 < ↑count`, about real numbers; and the negated goal, `a✝ : ↑total < 1 * ↑count`, also about real numbers. To `linarith`, `↑count` and `↑total` are two real unknowns; no fact in the context ties them to `count` and `total`, and a comparison of natural numbers is not a comparison of real numbers. `h : count ≤ total` is exactly the fact it needed, but stated about the natural numbers, not about their casts. So `unread` is `h`, and `why` is A.

- B is false: the claim is true. At `count = 0` the average is `↑total / 0`, which is 0 (the junk value of lesson 31-04), but `hc` rules that input out.
- C is false: `1 * ↑count` is a fixed number times an unknown, which is linear. With the right fact in the context, the same `linarith` closes this very goal.

**The fix.** Carry `h` across, the way the teammate carried `hc`: `have h' : (count : ℝ) ≤ total := by exact_mod_cast h`. `exact_mod_cast` brings `h` and the stated real-number comparison to the same form and compares them (lesson 31-02). With `h'` in the context, `linarith` finds the contradiction. The reference also builds `hc'` with `exact_mod_cast hc`, which needs no lemma name.

Lessons: 31-02 (casts are functions; `exact_mod_cast`), 31-03 (`linarith` and what it reads), 30-05 (a fact that looks right but is about another type). On the Mathematics path, also 11-01 (a missing fact is reason (c), not a false claim).
