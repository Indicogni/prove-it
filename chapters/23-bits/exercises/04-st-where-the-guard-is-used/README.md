---
id: 23-04-st
tier: read-state
minutes: 6
lesson: 23-04
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Where the guard is used

`GuardSteps.lean` holds the lesson's repaired payments check and its proof `safeCanAfford_iff`, supplied, with the anchors `a1` to `a9`. Read the state after each anchored line: in your editor, put the cursor at the end of the line. You can also list every step with

```sh
./prove goals chapters/23-bits/exercises/04-st-where-the-guard-is-used/GuardSteps.lean
```

and then ask for one line with `./prove goals <file>:<line>`, using the line that list prints for the step.

Before you look, predict from the lesson: in the first case, which step turns the guard into a fact about numbers, and which step needs the guard as evidence? Then write in `ANSWERS.toml`, between the quotes:

1. `no_word_comparison`: in the first case (`h : cost ≤ bal`), the anchor of the step after which no hypothesis compares two `UInt64` words any more, for example `a1`.
2. `guard_used`: the anchor of the step that hands the guard `h` to a library lemma, so that `bal - cost` can be read as a difference of natural numbers.
3. `unknown_term`: in the second case, after anchor `a8`, the term in the goal that is `.toNat` of a word operation, which `omega` treats as an unknown number. Copy it as the Infoview prints it.

Then prove `safeCanAfford_smaller_fee` in GAP `g1`: a purchase that passes the check still passes with a smaller fee. Use `safeCanAfford_iff` to move both checks to `Nat`, move `hle` too, and finish with `omega`.

Files: `chapters/23-bits/exercises/04-st-where-the-guard-is-used/GuardSteps.lean` and `ANSWERS.toml` beside it.

Done when: `./prove check 23-04-st` prints "goal met: pass".
