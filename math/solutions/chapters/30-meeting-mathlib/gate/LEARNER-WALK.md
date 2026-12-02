<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Gate 30 and its twin: what `exact?` reports at each restatement

Maintainer notes (protected). Re-run on the pin (Lean and Mathlib of `math/lean-toolchain` and
`math/lake-manifest.json`) on 2026-12-02, fixer round 2, with `cd math && lake env lean
-Dformat.width=100 <scratch file>`, one Mathlib run at a time, scratch files under
`.prove-out/scratch/fix30r2/` (deleted afterwards). Each row is one `example` with the gate's
statement and the listed lines before `exact?`. The README and HINTS sentences about restating
rest on these rows; re-run them after any Mathlib update.

## Gate 30 (`LemmaHunt.lean`)

| Goal | Lines before `exact?` | What `exact?` printed |
|---|---|---|
| `scale_keeps_le` | none | "`exact?` could not close the goal. Try `apply?` to see partial suggestions." |
| `scale_keeps_le` | `rw [mul_comm c a]` | `Try this: [apply] exact PosMulMono.mul_le_mul_of_nonneg_left ha hbc` |
| `prime_not_below_two` | none | "`exact?` could not close the goal. …" |
| `prime_not_below_two` | `rw [Finset.mem_range]` | "`exact?` could not close the goal. …" (the goal is `¬p < 2`) |
| `prime_not_below_two` | `rw [Finset.mem_range, not_lt]` | `Try this: [apply] exact Nat.Prime.two_le hp` |
| `cast_sum_square_le` | none | "`exact?` could not close the goal. …" |
| `cast_sum_square_le` | `rw [Nat.cast_pow, Nat.cast_add]` | `Try this: [apply] exact add_sq_le` |
| `difference_of_squares` | none | `Try this: [apply] exact Eq.symm (sq_sub_sq a b)`; `rw?` offers `rw [pow_two_sub_pow_two]`, and `rw [sq_sub_sq]` closes the goal |

So the membership goal needs two lemmas in its `rw` list: the membership card, then `not_lt`
(card in `demos/SetupCards.lean`, printed in lesson 30-01). README and hint 2 say so.

## Gate 30 twin (`LemmaHuntTwin.lean`)

| Goal | Lines before `exact?` | What `exact?` printed |
|---|---|---|
| `triangle_with_square` | none | "`exact?` could not close the goal. …" |
| `triangle_with_square` | `rw [Nat.cast_pow]` | `Try this: [apply] exact abs_add_le x (↑m ^ 2)` |
| `scale_swapped_keeps_le` | none | "`exact?` could not close the goal. …" |
| `scale_swapped_keeps_le` | `rw [mul_comm a c]` | `Try this: [apply] exact mul_le_mul_of_nonneg_right hbc ha` |
| `one_below_prime` | none | "`exact?` could not close the goal. …"; `exact hp.one_lt` alone is a type mismatch (`1 < p` against `1 ∈ Finset.range p`) |
| `one_below_prime` | `rw [Finset.mem_range]` | `Try this: [apply] exact Nat.Prime.one_lt hp` |

Replaced in this round: the twin's `prime_in_positives` (`p ∈ Set.Ioi 0`), which `exact hp.pos`
closed with no rewrite, and `reciprocal_positive` (`0 < 1 / (n : ℝ)`), whose rewrite moved no
cast. Candidates tried and rejected for the cast goal: `(((m * n) ^ 2 : ℕ) : ℝ) = ↑m ^ 2 * ↑n ^ 2`
(`exact?` as stated hit the heartbeat limit, and after the rewrite it printed "found a proof, but
the corresponding tactic failed"), `((m + n : ℕ) : ℝ) / 2 ≤ max ↑m ↑n` and its `min` partner
(`exact?` found nothing after the rewrite either), `|x * ((m + n : ℕ) : ℝ)| = |x| * |↑m + ↑n|`
(heartbeat limit as stated).

## Named rewrite arguments (`^` in a tactic line)

On a scratch copy, `rw [add_comm (b ^ 2) (a ^ 2)]` in `30-03-ex2` → "policy: `b ^ 2` is not part
of the course yet, so it cannot be used here (construct `^`)". The full walk over the chapter's
`rw`-required items is in `DECISIONS/open-30-requests.md` §16.
