---
id: 45-05-ex2m
tier: core
minutes: 8
lesson: 45-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Fermat for n = 4, over the integers

Mathlib proves the case n = 4 of Fermat's Last Theorem as `fermatLastTheoremFour`, a statement about natural numbers: `FermatLastTheoremFor 4`. Lesson 45-05 unfolds that definition. Here you use the result as a tool, the way a paper cites a theorem: read its statement exactly, then derive what you need from it.

1. `fermat_four_int` (GAP `g1`): no three nonzero integers satisfy `a ^ 4 + b ^ 4 = c ^ 4`. The statement is over `ℤ`, read "the integers", and Mathlib's case is over `ℕ`. Mathlib has the bridge: `fermatLastTheoremFor_iff_int` says that `FermatLastTheoremFor n` holds exactly when `FermatLastTheoremWith ℤ n` does. Print both with `#check` in a scratch file before you use them, and unfold `FermatLastTheoremWith` in your head: is it the statement of `fermat_four_int`, word for word?
2. `fermat_twelve_int` (GAP `g2`): the same for the exponent 12. A solution for 12 would give one for 4, since `a ^ 12 = (a ^ 3) ^ 4`. Mathlib proves this kind of step once, for any exponent and any multiple of it, in a lemma about `FermatLastTheoremFor`. Find it: search Mathlib's documentation for `FermatLastTheoremFor`, ask Loogle for `FermatLastTheoremFor` (a search engine for Lean names by pattern, at https://loogle.lean-lang.org), or type `FermatLastTheoremFor.` in the editor and read the completions it offers. Read its hypotheses, and apply it. `4 ∣ 12`, read "4 divides 12", holds because `12 = 4 * 3`.

Finding these names is part of the task, so the item allows Mathlib names you find. The search tactics (`exact?`, `apply?`, `rw?`, `simp?`, `hint`, `show_term`) and `aesop` are turned off: read the statements instead. The last two theorems apply yours to `a = b = c = 1`, so their hypotheses can hold; they pass once your proofs do.

The file is `math/chapters/45-proofs-in-an-ai-world/exercises/05-ex2m-fermat-four-over-the-integers/FermatFourInt.lean`. It needs the math package (`cd math && lake exe cache get`, once).

Done when: `./prove check 45-05-ex2m` prints "goal met: pass".
