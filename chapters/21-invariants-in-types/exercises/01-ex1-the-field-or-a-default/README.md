---
id: 21-01-ex1
tier: warm-up
minutes: 7
lesson: 21-01
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# The field or a default

The edge service reads one field of an access-log line by its index: `fieldOr fields i fallback` is the field at index `i`, or `fallback` when the line has no such field. A teammate wrote it as `if i < fields.size then fields[i]! else fallback`. It runs, but the check and the read are not connected: the read checks the bound again while the program runs, and a later edit to the condition would turn a wrong index into a panic instead of an error from Lean.

1. In `FieldOr.lean`, write the body of `fieldOr` so that the read is plain `fields[i]`, with a proof of `i < fields.size` in scope. `fields[i]!` and `fields[i]?` are refused in this exercise.
2. Prove the five locked evaluations `kills_short`, `kills_full`, `kills_path`, `kills_first` and `kills_fallback`. Each says what your function returns on one real line, including the first field and a fallback other than a dash; if your definition is right, both sides compute to the same string.
3. The file then reads a config line such as `port 8080`: `portField` is field 1 as a number, if it is one, and `portOf` is that number or the default 80. Prove `portOf_default_or_field`: the port is 80 or the number the line holds. Split on `portField fields` and keep the equation, `cases h : portField fields with`; in each case, `simp [portOf, h]` finishes. Try plain `cases portField fields` first and read what `simp [portOf]` is left with.

File: `chapters/21-invariants-in-types/exercises/01-ex1-the-field-or-a-default/FieldOr.lean`

Done when: `./prove check 21-01-ex1` prints "goal met: pass".
