---
id: 30-03-ex1
tier: warm-up
minutes: 5
lesson: 30-03
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Search, then replace

Three facts about real numbers that Mathlib already proves: a number times itself is never negative, an absolute value is never negative, and the square of a sum multiplied out. `|x|` is read "the absolute value of `x`"; type the bar key on both sides. Each goal closes with one line that names a lemma. Here the search finds the name for you; your work is to keep the line it prints and read it.

1. Open the file and replace the first `sorry -- GAP` with `exact?`. Wait for the Infoview: it shows `Try this:` and a line that starts with `exact`.
2. Click the `[apply]` suggestion, or copy the line by hand, so that it replaces `exact?`. Delete the `-- GAP` marker.
3. Read the lemma aloud from its statement: hover over its name, or `#check` it in a scratch file of your own under `math/my-proofs/` (the exercise file must stay as supplied outside its GAPs). Say which part of the goal each word of the name stands for.
4. Do the same for the other two theorems. For the square of a sum, the search may print a name you did not expect; `#check` it before you keep it.

The search tactics (`exact?`, `apply?`, `rw?`, `show_term`, `hint`) are allowed while you work and refused in the check: the finished file must name its lemmas. Each answer is a single tactic, and `simp`, `omega`, `decide` and `grind` are turned off, because they would close a goal without naming anything.

The file is `math/chapters/30-meeting-mathlib/exercises/03-ex1-search-then-replace/SearchThenReplace.lean`.

Done when: `./prove check 30-03-ex1` prints "goal met: pass".
