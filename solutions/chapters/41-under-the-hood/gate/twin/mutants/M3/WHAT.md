<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
Defines `add` by picking a member of each class with `Classical.choose` and adding the members (marked `noncomputable`), so no obligation has to be proved; `add_mk` then follows from `add_respects`.

Fails: the vocabulary check ("`add` uses `Classical.choose`, not in this exercise's vocabulary"), the policy (`noncomputable`, `Classical.choose` and `Quotient.exists_rep` are not available at 41-05), and the hidden checks, whose proofs reach `Classical.choice`.

lesson: 41-03
