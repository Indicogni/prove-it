<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 44-04-st · model answer

I proved `q ∧ p → p ∧ q ∧ q` by writing the term `decide_prop` built for it: `sound [q, p] f rfl`, where `q` is atom 0 because the reader met it first, and the second `q` gets the same index because `atomIndex` compares with `isDefEq`. The statement says what I meant because `Formula.eval [q, p] f` unfolds to it; with `[p, q]` Lean reports a type mismatch. The table is what `reify` returned, not something the kernel checks: the kernel checks only that the finished term has the statement's type and that `Formula.taut` computes to `true`. What this does not establish: a constructive proof, since `sound` reads each proposition classically, or anything about statements whose connectives the reader does not know.
