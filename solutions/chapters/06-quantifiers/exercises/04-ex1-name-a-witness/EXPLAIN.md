<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 06-04-ex1 · model answer

`7 ∣ 91` is an `∃` in disguise: it says there is a `c` with `91 = 7 * c`, so the proof names the quotient, `exists 13`, and Lean checks `91 = 7 * 13`. `big_member` unfolds to "there is an `x` with `x ∈ [3, 8, 5]` and `x > 6`", and 8 is the only member that works; `exists 8` names it and Lean checks both conditions. A wrong witness, such as `exists 12` or `exists 5`, would leave a false fact behind that no tactic can prove. Each proof shows that one value works; it says nothing about which other values would.
