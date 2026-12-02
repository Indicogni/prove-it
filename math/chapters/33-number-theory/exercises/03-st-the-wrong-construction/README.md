---
id: 33-03-st
tier: read-state
minutes: 6
lesson: 33-03
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# The wrong construction

A teammate wants to show that every nonzero number `m` has a prime that does not divide it. They took `m`, offered `Nat.minFac m`, the smallest factor of `m` above one, as the prime, split the goal with `refine`, and got stuck. Their attempt is `math/chapters/33-number-theory/demos/WrongConstructionAttempt.lean`. Read its states: in your editor, put the cursor at the end of each line that ends `-- @at …` and watch the Infoview, or run

```sh
./prove goals math/chapters/33-number-theory/demos/WrongConstructionAttempt.lean
```

Add `:<line>` to the file name, with the number of the line you want, to print the state before and after the tactic on that line.

`refine ⟨…, ?_, ?_⟩` is a CHOICE: it commits to one witness, and a wrong one can leave goals that no tactic can finish. Before you look, predict where that happened. Then write in `ANSWERS.toml`, between the quotes:

1. `dead_step`: the anchor of the step after which no tactic could finish the proof (`c1`, `c2` or `c3`).
2. `prime_fails_at`: after that step, the first goal says that `m.minFac` is prime. For which `m` is it false? Write the number.
3. `second_fails_at`: the second goal says that `m.minFac` does not divide `m`. Is it false for one `m`, for some `m`, or for every `m`? Write `one`, `some` or `every`.
4. `use_instead`: the number whose smallest factor the proof should take instead, written with `m`, in Lean notation.

Then open `ConstructionFix.lean` and prove the teammate's statement, `prime_not_dvd_of_ne_zero`. `exact?`, `apply?`, `hint` and `aesop` are turned off here.

Files: `math/chapters/33-number-theory/exercises/03-st-the-wrong-construction/ConstructionFix.lean` and `ANSWERS.toml` beside it.

Done when: `./prove check 33-03-st` prints "goal met: pass".
