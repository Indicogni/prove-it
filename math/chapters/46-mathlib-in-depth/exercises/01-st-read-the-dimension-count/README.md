---
id: 46-01-st
tier: read-state
minutes: 5
lesson: 46-01
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Read the dimension count

`math/chapters/46-mathlib-in-depth/examples/ParityKernel.lean` proves that the words passing the parity check fill three independent directions, in the theorem `finrank_ker_parity`. Each of its steps ends with an anchor, a comment such as `-- @at p2`. Read the hypothesis `h` before and after each step: put your cursor at the end of the step's line in your editor, or run, from the repository root,

```sh
./prove goals math/chapters/46-mathlib-in-depth/examples/ParityKernel.lean@p2
```

and the same with `p1`, `p3` and `p4`.

Answer three questions in `ANSWERS.toml`, between the quotes:

1. `range_after`: after the step anchored `p2`, what does Lean write in place of `parity.range`? Copy the symbol as Lean prints it, without the arrow `↥` in front of it.
2. `numbers_step`: which anchored step turns `h` from an equation between dimensions of spaces into an equation between numerals and one unknown dimension? Write its anchor, for example `p1`.
3. `missing_instance`: `math/chapters/46-mathlib-in-depth/demos/MissingFieldInstance.lean` runs the same rank–nullity step without one import, and Lean stops. Run `./prove check` on that file and write the instance Lean could not find, as it prints it.

File: `math/chapters/46-mathlib-in-depth/exercises/01-st-read-the-dimension-count/ANSWERS.toml`

Done when: `./prove check 46-01-st` prints "goal met: every answer matches the protected answers".
