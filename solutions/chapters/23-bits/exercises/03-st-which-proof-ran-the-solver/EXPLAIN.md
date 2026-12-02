<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 23-03-st · Model answer

`setFlag_keeps` is the only theorem whose list ends with a name of its own containing `_native.bv_decide`: its goal reached the SAT solver, so its proof carries the axiom that records the compiled run of the certificate checker. `setFlag_zero` was also proved by `bv_decide`, but its list is the standard three: `perms ||| 0` rewrites to `perms` during preprocessing, so no SAT problem was left and nothing ran as compiled code. `flag4_kept` has the shortest list, `propext` and `Quot.sound`: `decide` checks every pair of 4-bit words through a decision procedure that needs no classical reasoning, so `Classical.choice` is absent. The tactic's name does not tell you the footprint; the axiom list does.
