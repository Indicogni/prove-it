<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 40-05-ex1 · Model answer

The same fact took three different statements and three different proofs. In the subtype design the equation between batches is well typed, because `VecS.append` adds `n + m` and `n + 0` computes to `n`; taking `xs` apart into its list `l` and its proof `h` leaves an equation between pairs whose lists are `l ++ []` and `l`, which `simp` closes. In the vector design the equation between vectors is not a statement (it would compare `Vec α (0 + n)` with `Vec α n`), so the locked theorem compares the lists underneath, and it needs an induction on the vector. The plain list needs no index at all: `xs ++ [] = xs` is an ordinary equation. None of this says which design is faster, or what the batches hold.
