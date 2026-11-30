<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 05-02-st · model answer

**NOTES.md.** In `demos/NestedDeadEnd.lean` the goal becomes unprovable after the `left` at anchor `n3`, in the negative case: after `right` then `left`, the goal is `x = 0` while the only fact is `hneg : x < 0`. A negative integer is not zero, so no later tactic can prove that goal; the fix is to go back to the choice and pick `right` a second time, which leaves `x < 0`. The `right` at `n2` was a correct choice; the wrong one is the second.

**The proof.** `rcases h with hneg | hzero | hpos` splits the hypothesis into its three cases at once, because `a ∨ b ∨ c` is `a ∨ (b ∨ c)` and the pattern with two bars follows that nesting. Each case then chooses the matching side of the goal: `right` twice for `x < 0`, `right` then `left` for `x = 0`, and `left` for `0 < x`.
