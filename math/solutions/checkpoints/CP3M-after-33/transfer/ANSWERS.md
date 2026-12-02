<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Checkpoint CP3-M, transfer probes: answers

Both claims below are checks in `TransferEvidence.lean`, next to this file, which builds on the course's Lean and Mathlib versions.

## Probe 1: B

`ring` proves the equations that hold by the laws of a commutative ring, with division by a fixed nonzero number allowed, and nothing else: it never reads the context. Without `hy`, the equation is false: at `y = 0`, `x / 0` is 0 (the junk value of lesson 31-04), so the left side is `0 * 0 = 0`, which is not `x` unless `x` is 0. So `ring` cannot close it. It does not stop with an error either: when it fails to close a goal, `ring` falls back to `ring_nf`, rewrites the goal into its normal form, `x * y * y⁻¹ = x`, leaves that open, and suggests `ring_nf` in an information line. The tool that uses `hy` is `field_simp`, which closes this goal.

- A is the belief that `ring` reads the context. It does not; `hy` is there for a tactic that asks for it.
- C forgets the junk value: in Lean's fields, division by 0 returns 0, so the cancelling law needs `y ≠ 0`.
- D is the belief that division is outside `ring`'s territory. Division by a numeral is inside it (`x / 2 * 2 = x` is a `ring` goal); division by an unknown that might be 0 is the problem, and `ring` reports it by leaving the goal, not with a refusal.

Revisit: 31-03 (`ring` reads no hypothesis), 31-04 (junk values in fields, `field_simp`). Earlier form of this probe: 31-03, the second COMMIT, about `a - b + b = a` on ℕ with `h : b ≤ a`.

## Probe 2: B

`3 ∣ 12` unfolds to an existential: there is a `c` with `12 = 3 * c` (lesson 33-01). `use 4` puts 4 in place of `c`, and then tries a few quick moves on what is left, among them `rfl`. Here what is left is `12 = 3 * 4`, which holds by computation, so `rfl` closes it and no goal remains.

- A is what you would see if `use` stopped after the witness. It does not: it tries the quick moves first, and in lesson 30-01 they failed only because `3 < 4` is not closed by them. In both cases the rule is the same: `use` leaves what its quick moves cannot close.
- C is the belief that `∣` is not an existential. It is one, by definition, and `use` sees through the definition.
- D has the sides the wrong way round: `a ∣ b` means `b = a * c`, so the equation has 12 on the left.

Revisit: 30-01 (`use` and what it leaves), 33-01 (divisibility is an existential). Earlier form of this probe: 30-01, the first COMMIT, about `use 4` on `∃ n : ℕ, 3 < n`.
