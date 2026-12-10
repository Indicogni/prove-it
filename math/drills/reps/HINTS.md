<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Hints for the math reps

Four levels per rep: open them in order, and only when you are stuck (`./prove hint rep-NN`). Opening level 3 or 4 marks the rep "passed with help" on your progress page.

### rep-13 hint 1

The rows add up to a square: induction on the number of rows. The second theorem is two rewrites.

### rep-13 hint 2

`Finset.sum_range_succ` splits off the last term; `Finset.sum_add_distrib` splits a sum of a sum; `Finset.mul_sum` moves a factor (lesson 34-02).

### rep-13 hint 3

The `succ` case: `rw [Finset.sum_range_succ, ih]`, then `ring`.

### rep-13 hint 4

The protected solution is `math/solutions/drills/reps/13-finset-sums/SquareRows.lean`.

### rep-14 hint 1

Each fact holds on one side of a cast; the work is to move it across.

### rep-14 hint 2

`push_cast` moves casts inward (give it `[h]` for a subtraction); `exact_mod_cast` removes casts on both sides (lesson 31-02).

### rep-14 hint 3

`fewer_as_nat` is `exact_mod_cast h`.

### rep-14 hint 4

The protected solution is `math/solutions/drills/reps/14-casts/MeterReadings.lean`.

### rep-15 hint 1

Take `ε`, choose `N`, take `n ≥ N`, bound the distance.

### rep-15 hint 2

Solve `5 / (n + 1) < ε` for `n` on paper; `exists_nat_gt` gives a whole number above a real one (lesson 35-01).

### rep-15 hint 3

`obtain ⟨N, hN⟩ := exists_nat_gt (5 / ε)`.

### rep-15 hint 4

The protected solution is `math/solutions/drills/reps/15-epsilon-n/CoolingCup.lean`.
