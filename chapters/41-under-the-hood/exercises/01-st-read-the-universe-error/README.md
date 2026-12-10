---
id: 41-01-st
tier: read-state
minutes: 6
lesson: 41-01
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Read the universe error

`chapters/41-under-the-hood/demos/TwiceOnBox.lean` defines `twiceT`, the lesson's `twice` with its type parameter restricted to `{α : Type}`, and `natBox`, a `Box` that stores the type `Nat` and the value 3. Its last line applies `twiceT` to `natBox`, and Lean refuses. Run

```sh
./prove check chapters/41-under-the-hood/demos/TwiceOnBox.lean
```

or open the file and put the cursor on the underlined argument. Read the message, then write in `ANSWERS.toml`, between the quotes:

1. `argument_floor`: the argument `natBox` has the type `Box`. On which floor does `Box` live? Write it as the message does, for example `Type 2`.
2. `parameter_floor`: on which floor must the type of `twiceT`'s argument live?
3. `placeholder`: a name that starts with `?m` is a value Lean has not worked out yet. The one in this message stands for a name in the definition of `twiceT`. Which name?
4. `fix`: the file already declares `universe u`. What do you write in place of `Type` in `{α : Type}` so that `twiceT` accepts an argument from every floor, proofs included, as `twice` does? Write only what replaces `Type`.

Files: `chapters/41-under-the-hood/exercises/01-st-read-the-universe-error/ANSWERS.toml`; the message comes from `chapters/41-under-the-hood/demos/TwiceOnBox.lean`, which you only read.

Done when: `./prove check 41-01-st` prints "goal met: every answer matches the protected answers".
