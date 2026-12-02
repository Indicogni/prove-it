---
id: capstone-essentials-sums
tier: capstone
minutes: 150
lesson: 12-06
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Option (b): three sum identities and a divisibility lemma

A closed form for a sum is the oldest kind of theorem that a computer can test and only a proof can settle: `#eval` agrees at every `n` you try, and the claim is about all of them. This option proves three closed forms and one divisibility lemma in core Lean, with no Mathlib. Beside each identity sits a wrong version of the sum, one slip away from the right one, and you prove that the identity is false for it. That is what shows each identity is about the sum you meant.

The sums, each a recursive function on `Nat`:

- `geo n` adds the powers of 2 from `pow2 0 = 1` up to `pow2 n`. `pow2` is defined in the file by repeated doubling, so its step is `pow2 (n + 1) = 2 * pow2 n` by definition, and no library lemma about `^` is needed.
- `stepSum n` adds `1 + 4 + 7 + … + (3 * n + 1)`: start at 1, step by 3, `n + 1` terms.
- `oddSum n` adds the first `n` odd numbers; the `k`-th one is written `2 * k - 1`.

Read the wrong versions too: `geoSkipFirst` forgets the first term, `stepSumFromZero` starts at 0 instead of 1, and `oddSumSlip` writes the `k`-th odd number with an index one too small.

File: `capstones/essentials/sums/Sums.lean`

## The identities

1. **`geo_closed`**: `geo n + 1 = pow2 (n + 1)`. Induction on `n` (lesson 08-01). The base case is a closed claim that `decide` settles. In the step, the goal mentions `geo (k + 1)` and `pow2 (k + 1 + 1)`: unfold both one step with `simp only [geo, pow2] at ih ⊢`, in the induction hypothesis and in the goal, and the rest is linear arithmetic for `omega`.
2. **`stepSum_closed`**: `2 * stepSum n = (n + 1) * (3 * n + 2)`. Same plan, with one more move. After unfolding, both sides contain products of two expressions that mention `k`, such as `(k + 1 + 1) * (3 * (k + 1) + 2)`. `omega` handles `+`, and multiplication by a numeral, but it treats a product of two expressions that mention variables as an **atom**, an unknown number it knows nothing about (lesson 10-02), so it cannot see that two different products are related. Multiply out first, in the goal and in the induction hypothesis (lesson 10-05): `Nat.mul_add` and `Nat.add_mul` distribute, `Nat.mul_one` and `Nat.one_mul` clean up, all inside the same `simp only [...] at ih ⊢`. The products that remain then have the same form in the goal and in the hypothesis, so `omega` sees the same atoms on both sides.
3. **`oddSum_closed`**: `oddSum n = n * n`. Same plan. Notice the `- 1` in the step: on `Nat`, subtraction stops at zero (lesson 12-03). In `oddSum` the term is `2 * (n + 1) - 1`, which is never below 1, so the subtraction never stops there, and `omega` knows that.

## The kills

4. **`geoSkipFirst_killed`**, **`stepSumFromZero_killed`**, **`oddSumSlip_killed`**. Each says `¬ ∀ n, …`: the identity is false for the wrong sum. Prove it by assuming the identity for every `n` (`intro h`), choosing one `n` where it fails, call it `n₀`, and letting `simp` compute both sides there: `have h1 := h n₀`, with your number in place of `n₀`, then `simp [the wrong sum, …] at h1`. Which `n₀` works? Compute both sides at a few values with `#eval` in a scratch file first, and take one where they differ. For `oddSumSlip`, `n = 0` will not do, since both sides are 0 there. The first step of `oddSumSlip`, at `n = 1`, uses `2 * 0 - 1`: what is that on `Nat`? The slip hides behind a junk value.

## The divisibility lemma

5. **`three_dvd_geo`**: for odd `k`, `3 ∣ geo k` (`∣` is read "divides", typed `\mid`). Two steps.
   - **A helper lemma about a variable.** In the `helpers` region, state and prove `3 ∣ geo (2 * m + 1)` for every `m`, by induction on `m` (lesson 08-01). The base case is `3 ∣ geo 1`: give the quotient, `⟨1, by decide⟩`. In the step, take the induction hypothesis apart with `obtain ⟨c, hc⟩ := ih`: it says `geo (2 * m + 1) = 3 * c`. The goal is about `geo (2 * (m + 1) + 1)`: unfold it with `geo` and `pow2` until it is written in terms of `geo (2 * m + 1)`, and give the new quotient. Work out on paper what it is: the two new terms are `pow2 (2 * m + 3)` and `pow2 (2 * m + 2)`, and both are multiples of `pow2 (2 * m)`. If `simp` will not unfold the goal, look at how its index is written: `geo` unfolds at an index of the form `something + 1`.
   - **The lemma itself.** From `hk : k % 2 = 1`, `omega` proves `k = 2 * (k / 2) + 1`. Rewrite the goal with it, and apply the helper at `k / 2`.

   Do not write `induction k / 2`. Induction on an expression that is not a variable quietly replaces the expression by a new variable, a move the Essentials path does not teach. The helper lemma says the same thing in the open.
6. **`three_dvd_geo_witness`**: the line that applies `three_dvd_geo 5` is supplied; prove its hypothesis.
7. **`three_dvd_geo_needs_odd`**: without the hypothesis, the statement is false. Find a `k` where 3 does not divide `geo k`.
8. Run `./prove axioms capstones/essentials/sums/Sums.lean`. Every theorem should list only standard axioms, and none `sorryAx`. Then run `./prove check capstones/essentials/sums`, which grades this file alone with every check of the capstone's grader: the statement lock, the axioms, the witness, the hidden checks and the tactic policy.

## Then write it up

Fill in `templates/STATEMENTS.md` for every theorem of this file, `templates/CONTRACT.lean` (the option (b) section), `templates/DECISIONS.md` and `templates/MEMO.md`, then do the audit part (`capstones/essentials/audit/README.md`).

Done when: `./prove check capstones/essentials/sums` prints "goal met: pass" for `Sums.lean`, and then `./prove check --capstone essentials`, which grades this option and the audit part together, ends with "capstone-essentials: passed" (capstone README, "Checking your work").
