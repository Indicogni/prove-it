---
id: 36-03-ex2
tier: core
minutes: 8
lesson: 36-03
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# The detector repeats

The flip detector `isFlip` sends eight moves to two values, so it cannot be injective: some two moves get the same value. Lesson 36-03 says why a kernel decides this for every homomorphism. Here you prove it from the kernel, with the statement of the helper written by you.

The file is `math/chapters/36-structures-and-blueprints/exercises/03-ex2-the-detector-repeats/DetectorRepeats.lean`. It supplies `isFlip` and the locked theorem `not_injective : ¬ Function.Injective isFlip`.

1. In the `helpers` region, state a theorem named `kernel_has_turn`: there is a move that lies in the kernel of `isFlip` and is not the identity `1`. Write the statement yourself, with `∃`, `∈` and `≠`.
2. Prove `kernel_has_turn`. Pick a move you know is in the kernel and is not `1`; the lesson's `#check` card of `MonoidHom.mem_ker` turns membership into an equation.
3. Prove `not_injective` (GAP `g1`). Read the `#check` card of `injective_iff_map_eq_one` in `math/chapters/36-structures-and-blueprints/demos/KernelCards.lean`: it restates "injective" as "only `1` is sent to `1`". Then use your helper to contradict that.

The proof of `not_injective` must cite `kernel_has_turn` and `injective_iff_map_eq_one`. `decide` is refused everywhere in this exercise, your helper included: the point is one element of the kernel, not a check of every pair of moves. A hidden check reads your helper's statement back, so it must be the claim of step 1. A helper left with `sorry` shows up in the axioms of `not_injective`, and the check fails.

Done when: `./prove check 36-03-ex2` prints "goal met: pass".
