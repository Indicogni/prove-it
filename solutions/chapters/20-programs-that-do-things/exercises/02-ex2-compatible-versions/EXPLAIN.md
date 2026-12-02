<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 20-02-ex2 · model answer

`compat_ne`: assume `h : ⟨1, 4, 2⟩ = ⟨1, 4, 7⟩`; `cases h` fails to match the patch fields 2 and 7, so no case is left. `version_not_lawful`: given a lawful instance `h`, `h.eq_of_beq` turns `(⟨1, 4, 2⟩ == ⟨1, 4, 7⟩) = true`, which `decide` computes, into the equation `compat_ne` refutes. `contains_not_mem`: the list `[⟨1, 4, 2⟩]` contains `⟨1, 4, 7⟩` by `==` (`decide`), and `simp` shows it is not an element. The theorems hold for this `==` only: a resolver that also compares patch numbers, or pre-release tags, would need new proofs, and nothing here says that ignoring patches is safe for real packages.
