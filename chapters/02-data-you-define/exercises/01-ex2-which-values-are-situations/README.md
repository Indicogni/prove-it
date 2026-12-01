---
id: 02-01-ex2
tier: core
minutes: 8
lesson: 02-01
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Which values are situations?

`Session` allows every combination of its three flags, and only four combinations describe a situation the service was designed for: signed out, active, expired and revoked. The other values are the zombie sessions of lesson 02-01. You write `isSituation`, which is `true` for the four situations and `false` for every zombie. You write a function body, not a proof.

1. Copy the table of the eight values from lesson 02-01 onto paper and mark the four situations. Look for a short description of each group: what do the situations have in common, and what does each zombie get wrong?
2. In GAP g1, replace `sorry` with one `Bool` expression that reads `s.loggedIn`, `s.expired` and `s.revoked`. `&&` is read "and", `||` is read "or" and `!` is read "not".
3. Delete the `-- GAP` marker at the end of the `sorry` line when you replace it. Leave the lines that start with `-- >>>` and `-- <<<` as they are.

The hidden checks evaluate `isSituation` on all eight values of `Session`: each of the four situations must give `true`, each of the four zombies must give `false`, and exactly four of the eight values must pass.

Repo path: `chapters/02-data-you-define/exercises/01-ex2-which-values-are-situations/WhichAreSituations.lean`

Done when: `./prove check 02-01-ex2` prints "goal met: pass".
