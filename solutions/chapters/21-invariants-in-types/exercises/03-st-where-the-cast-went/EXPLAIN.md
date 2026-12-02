<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 21-03-st · model answer

In every state Lean prints `cur.val` as `↑cur`, read "cast": the number inside the `Fin` value. `split at hWrap` takes the `if` inside `nextSlot` apart and adds the side of the check that holds in each case, `↑cur + 1 < cap` in the first and `¬↑cur + 1 < cap` in the second, under the inaccessible name `h✝`. In the second case `hWrap` still shows the pair that branch built, `↑⟨0, hCap⟩ = 0`, which is true and says nothing new. `have := cur.isLt` brings out the proof stored in `cur`, `↑cur < cap`; together with `¬↑cur + 1 < cap` it pins `↑cur + 1` to `cap`, and `omega` closes the goal, reading `↑cur` as one more number.
