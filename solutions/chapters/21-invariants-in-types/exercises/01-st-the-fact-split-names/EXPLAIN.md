<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 21-01-st · model answer

`split` takes the `if h : 2 < fields.size` apart into two goals, `isTrue` and `isFalse`, and gives each one the side of the check that holds there: `2 < fields.size` in the first, `¬2 < fields.size` in the second. `split` does not reuse the name `h` written in the definition: it adds the hypothesis under a name you cannot type, `h✝`. In the first case both sides of the goal are the same read, so `rfl` closes it. In the second, the new hypothesis says the line has at most two fields while `hs` says it has at least three, so the case cannot happen: after `next h =>`, the supplied `has_index_two hs` is a proof of `2 < fields.size`, and `absurd` sets it against `h`.
