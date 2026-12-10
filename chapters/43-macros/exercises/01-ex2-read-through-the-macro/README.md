---
id: 43-01-ex2
tier: core
minutes: 8
lesson: 43-01
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Read through the macro

`SpecFor.lean` holds chapter 00's `clamp` and a one-line macro, `spec_for`, that writes "for every `x` from `lo` to `hi`" the way a test plan might: `spec_for x in [lo, hi], p`. The macro is course text: read it, do not change it. Lean reads the file one command at a time, so the macro's line comes before the theorems that use it. What a theorem states is what the macro expands to, and that expansion decides your moves.

1. Read the macro's right-hand side, the part after `=>`, and write the expansion of `spec_for x in [lo, hi], clamp lo hi x = x` on paper. To check it, put the cursor on `clamp_inside` in the editor, or write `#check @clamp_inside` on a line of its own below the theorem and read the Infoview (delete the line afterwards: it is outside the gaps).
2. `clamp_inside`: inside the range, the clamp changes nothing. Prove it, starting from what the expansion asks for.
3. `clamp_seven`: the clamp leaves 7 alone between 0 and 10. Prove it with `clamp_inside`, which your expansion of step 1 tells you how to call.

`decide` or `grind` would close `clamp_seven` without `clamp_inside`; the check asks for `clamp_inside`, because using a statement you can only read through its macro is the skill. It also asks for `intro` in `clamp_inside`.

Macros run while Lean reads a file, and `./prove check` runs this file's macro too. Read any macro you did not write before you check it.

File: `chapters/43-macros/exercises/01-ex2-read-through-the-macro/SpecFor.lean`

Done when: `./prove check 43-01-ex2` prints "goal met: pass".
