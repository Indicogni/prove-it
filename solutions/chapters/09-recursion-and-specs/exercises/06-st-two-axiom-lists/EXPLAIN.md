<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 09-06-st · model answer

**NOTES.md.** In the starter, `sorryAx` appears in `insertionSort_sorted` and also in `sortNumbers_sorted`, which I did not edit: an axiom list follows every theorem a proof uses, so a `sorry` deep down shows up in everything built on it. The list of `main` has no `sorryAx` and stays the same after the proof is done: `main` uses the sort, never the theorem about it, so its list cannot tell me whether anything about the program is proved. The list of `sortNumbers_sorted` tells me its proof is complete and rests only on the standard axioms; neither list says whether the statement is the one I meant, whether the right lines are parsed, or whether the compiled program behaves like the Lean function.

**The proof.** Induction on the list: the empty list is sorted by the rule `nil`, and in the step the sorted rest, given by the induction hypothesis, stays sorted after `insert`, by `insert_sorted`.
