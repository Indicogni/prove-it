<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 45-05-ex1 · Model answer

`rightProj_assoc` is a statement about every magma, so the proof may use only the law `h : RightProj α op`, never a table. After `intro x y z` the goal is `op (op x y) z = op x (op y z)`. The law, used at `op x y` and `z`, turns the left side into `z`; used at `y` and `z`, it turns the inner `op y z` on the right into `z`; used at `x` and `z`, it turns what is left, `op x z`, into `z`. Both sides are `z`, and `rw` closes the goal by `rfl`. On paper: both bracketings equal the last element, `z`.

`assoc_not_comm` is a negation of a statement about every magma, so one magma refutes it. `intro h` assumes the implication; `h Bool leftOp` needs a proof that `leftOp` is associative, which `decide` gives after `unfold Assoc leftOp` (both sides equal `x` on every triple); the result `hcomm : Comm Bool leftOp` is false, and `revert hcomm`, `unfold Comm leftOp`, `decide` evaluates the closed statement "if `leftOp` is commutative then False" on all four pairs. The failing pair is `true, false`: `leftOp true false` is `true` and `leftOp false true` is `false`.

The difference between the two halves is the lesson's point about the Equational Theories Project: an implication needs a proof about every magma, and a non-implication needs one magma, often a small table that `decide` checks.
