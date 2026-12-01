---
id: 02-03-ex1
tier: warm-up
minutes: 5
lesson: 02-03
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Every phase listed

A service acts for a session only when the session may act, and only an active session may. The file supplies `Phase`, the four phases of a login session from lesson 02-02. You write `Phase.mayAct`, which answers `true` or `false` for a phase.

1. Read the starter. The signature `def Phase.mayAct (p : Phase) : Bool :=` is supplied; the body is the GAP.
2. In GAP g1, write `match p with` and then one row per constructor, in any order: `| Phase.signedOut => …`, and so on for `Phase.active`, `Phase.expired` and `Phase.revoked`. Each row gives `true` or `false`. If you leave a phase out, Lean's "Missing cases" message names it by its short name, such as `revoked` rather than `Phase.revoked`: inside a definition whose name starts with `Phase.`, the namespace `Phase` is open, so Lean prints the shorter name.
3. Write no catch-all row. The point is the habit lesson 02-03 argues for: list every constructor of a type that may grow, so that Lean names this function when a fifth phase is added. This item refuses the `_` row: `./prove check` reports it as "not allowed in this exercise". Any plain name in that position, such as `| other => false`, is a catch-all too and defeats the purpose in the same way, but the check cannot refuse it: Lean accepts it and only warns that the variable is unused, as lesson 02-03 shows for a misspelled constructor. Treat that warning as a mistake.
4. Delete the `-- GAP` marker at the end of the `sorry` line when you replace it. Leave the lines that start with `-- >>>` and `-- <<<` as they are.

The hidden checks evaluate `Phase.mayAct` on each of the four phases and compare the result with the expected answer: `true` for `Phase.active`, `false` for the other three.

Repo path: `chapters/02-data-you-define/exercises/03-ex1-every-phase-listed/PhaseMayAct.lean`

Done when: `./prove check 02-03-ex1` prints "goal met: pass".
