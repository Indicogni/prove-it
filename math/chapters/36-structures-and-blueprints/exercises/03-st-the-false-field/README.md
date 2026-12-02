---
id: 36-03-st
tier: read-state
minutes: 6
lesson: 36-03
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# The false field

`math/chapters/36-structures-and-blueprints/demos/NotAHom.lean` tries to build "do the move twice", `g ↦ g * g`, as a homomorphism from the symmetries of the square to themselves. Lean refuses it. Read the refusal and say what it means.

Run the demo from the repository root, or open it in your editor and read the message:

```sh
./prove check math/chapters/36-structures-and-blueprints/demos/NotAHom.lean
```

Then answer three questions in `ANSWERS.toml`, next to this README, between the quotes.

1. `failed_field`: the name of the field of `twice` that Lean refused, as the file writes it (the message gives its line).
2. `decide_verdict`: one word: what did `decide` find the proposition to be?
3. `rot_squaring`: on the four rotations `Rot` of lessons 36-01 and 36-02, where any two rotations give the same result in either order, does squaring respect products, that is, is `(a * b) * (a * b)` always `(a * a) * (b * b)`? Answer `yes` or `no`.

The file is `math/chapters/36-structures-and-blueprints/exercises/03-st-the-false-field/ANSWERS.toml`. There is no Lean to write.

Done when: `./prove check 36-03-st` prints "goal met: every answer matches the protected answers".
