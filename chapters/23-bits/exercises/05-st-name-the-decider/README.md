---
id: 23-05-st
tier: read-state
minutes: 6
lesson: 23-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Name the decider

`chapters/23-bits/demos/FourFootprints.lean` checks one claim four times: on 4-bit words, the bit trick `(a &&& b) + ((a ^^^ b) >>> 1)` agrees with the safe midpoint whenever `a ≤ b`. The four proofs are named `check_p`, `check_q`, `check_r` and `check_s`, and each one uses a different decider from lesson 23-05. Read their footprints before you read the proofs:

```sh
./prove axioms chapters/23-bits/demos/FourFootprints.lean
```

`./prove axioms` prints one line per declaration, `def` lines included; skip those. On each theorem's line, the list after `axioms:` is the footprint, and the bracket after it is the course's verdict against its default allow-list, the standard three. For this file, "outside this file's allow-list" on a theorem is expected: the file was written to show such axioms, and nothing failed.

Answer four questions in `ANSWERS.toml`, in this folder, from the axiom lists alone:

1. `solver`: which check ran a SAT solver? Give its letter.
2. `compiled`: which check trusts compiled code for its whole decision procedure? Give its letter.
3. `same_list`: two checks have the same axiom list. Give both letters.
4. `tell_apart`: one of those two used `decide` and the other `decide +kernel`. Can the axiom list tell you which is which? Answer `yes` or `no`.

Then open the file and check your answers against the proofs.

File: `chapters/23-bits/exercises/05-st-name-the-decider/ANSWERS.toml`

Done when: `./prove check 23-05-st` prints "goal met".
