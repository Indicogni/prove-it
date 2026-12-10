<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 44-05-st · model answer

`looks_fine` rests on `sorryAx`: `hyp_or_admit` admitted its goal, and the test that dropped warnings could not see it, while `#print axioms` names it. `and_swap`, proved by reflection, rests on `Classical.choice` through the soundness theorem of 44-04, while `chain_by_hand` rests on no axiom, and `double_21` rests on `propext` only. The kernel error of `LyingSimproc` points at the theorem's name, because the kernel checks the finished declaration, not the `simp` step inside it. `rfl` proves `double 21 = 42` because both sides compute to `42`; that is exactly the check the kernel makes on a simproc's step that comes with no proof.
