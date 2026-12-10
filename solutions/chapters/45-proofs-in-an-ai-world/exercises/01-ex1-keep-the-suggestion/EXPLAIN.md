<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 45-01-ex1 model answer

`try?` prints calls that begin with `fun_induction total xs`, an induction that follows the cases of `total`, and finish with `grind`. The shrink kept here is `fun_induction total xs <;> grind [total]`: induction over the first board, then `grind` with the equations of `total`, which is what each case needs. The empty case is `total ys = 0 + total ys`; the step case is `x + total (xs ++ ys) = (x + total xs) + total ys` with the induction hypothesis for `xs`. The statement has no hypotheses, so there is nothing to witness; it holds for every pair of boards.
