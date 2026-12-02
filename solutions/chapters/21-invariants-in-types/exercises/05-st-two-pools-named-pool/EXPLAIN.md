<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 21-05-st · model answer

`rw [h] at pool` did not edit `pool`: it added a new hypothesis `pool : Pool 3` and kept the old one, of type `Pool cap`, because the goal `pool✝.inUse ≤ 3` is about it. The old one is shown as `pool✝`, a name source text cannot type, so the teammate's next line had nothing it could refer to. `rename_i old` (or `next old =>`) gives it a name; then `subst h` turns its type into `Pool 3` and `exact old.fits` closes the goal, or `have := old.fits` followed by `omega` does the same with `h` in the context. Starting with `subst h` instead of the rewrite avoids the copy altogether.
