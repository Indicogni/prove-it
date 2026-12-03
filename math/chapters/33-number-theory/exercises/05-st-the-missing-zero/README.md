---
id: 33-05-st
tier: read-state
minutes: 6
lesson: 33-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# The missing zero

A teammate proved Fermat's exponent without a case split. They rewrote with the library's Fermat lemma straight away, left its hypothesis as `?_` to deal with later, tidied up, and got stuck. Their attempt is `math/chapters/33-number-theory/demos/MissingZeroAttempt.lean`. Read its states: in your editor, put the cursor at the end of each line that ends `-- @at …` and watch the Infoview, or run

```sh
./prove goals math/chapters/33-number-theory/demos/MissingZeroAttempt.lean
```

Add `:<line>` to the file name, with the number of the line you want, to print the state before and after the tactic on that line.

A `?_` in a rewrite does not prove the lemma's hypothesis; it turns it into a goal for later. Before you look, predict how many goals the first rewrite leaves. Then write in `ANSWERS.toml`, between the quotes:

1. `dead_step`: the anchor of the step after which no tactic could finish the proof (`z1` or `z2`).
2. `breaking_value`: the value of `m` that makes the goal left at the `sorry` false. Write the number.

Then open `MissingZeroFix.lean`. Its proof splits on `m = 0` first; the teammate's rewrite is supplied for the other case, with the hypothesis it needs. Prove the case `m = 0` inside the GAP with `rw`, so that the proof says why the power is 0. `simp`, `simp only`, `simp_all`, `norm_num`, `ring`, `grind`, `aesop` and the search tactics are turned off here, since each closes the case without saying why. The last theorem in the file applies yours at `p = 59` to the message `0`; it passes once your proof does.

Files: `math/chapters/33-number-theory/exercises/05-st-the-missing-zero/MissingZeroFix.lean` and `ANSWERS.toml` beside it.

Done when: `./prove check 33-05-st` prints "goal met: pass".
