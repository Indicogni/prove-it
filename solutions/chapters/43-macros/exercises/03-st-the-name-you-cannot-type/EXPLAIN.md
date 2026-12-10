<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 43-03-st · Model answer

After the first `intro_h`, the hypothesis of type `p` is shown as `h✝`: the `h` in the macro's quotation is the macro's own name, marked by hygiene, and the mark `✝` says you cannot type it. After the second `intro_h`, the new hypothesis of type `q` takes `h✝` and the older one becomes `h✝¹`, so the two stay apart. No hypothesis is named `h`, which is why `exact h` reports an unknown identifier. `constructor <;> assumption` finishes the proof without a name: `constructor` splits the `∧`, and `assumption` finds a hypothesis of each type. The fix for the tactic itself is to take the name as an argument, as `intro_as` does in the Warm-up.
