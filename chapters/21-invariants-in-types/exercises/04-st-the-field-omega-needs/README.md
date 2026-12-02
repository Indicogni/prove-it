---
id: 21-04-st
tier: read-state
minutes: 8
lesson: 21-04
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# The field `omega` needs

`OmegaField.lean` holds the canary split of the edge service and a proof of `canary_le`: every split sends at most 10000 basis points to the canary. The proof has two steps, `have := s.total` at anchor `f1` and `omega` at anchor `f2`. Without the first step, `omega` fails; `demos/OmegaWithoutField.lean` keeps that failure. See it with

```sh
./prove check chapters/21-invariants-in-types/demos/OmegaWithoutField.lean
```

Then read the state in `OmegaField.lean`: put the cursor at the end of the line that ends `-- @at f1`, or run

```sh
./prove goals chapters/21-invariants-in-types/exercises/04-st-the-field-omega-needs/OmegaField.lean:LINE
```

with `LINE` replaced by the number of that line.

Before you look, predict each answer from lesson 21-04. Then write in `ANSWERS.toml`, between the quotes:

1. `atom`: in the message of `OmegaWithoutField`, the line that starts `a :=` names the one number `omega` reasons about. Write what follows `a :=`, exactly as Lean prints it, mark included (lesson 21-03 reads that mark).
2. `this_type_f1`: after the step at `f1`, the context has a new hypothesis `this`. Write its type.
3. `field_f1`: which field of `Split` supplied that hypothesis? Write the field's name.

Then prove `canary_eq` in the GAP: the canary share is `10000 - s.stable`.

Files: `chapters/21-invariants-in-types/exercises/04-st-the-field-omega-needs/OmegaField.lean` and `ANSWERS.toml` beside it.

Done when: `./prove check 21-04-st` prints "goal met: pass".
