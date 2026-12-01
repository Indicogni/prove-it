---
id: 02-03-ex2
tier: core
minutes: 8
lesson: 02-03
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Count the active sessions

A dashboard keeps the phase of every session it knows about in a list, and shows how many of them are active. The file supplies `Phase` from lesson 02-02. You write `countActive`, by recursion on the list, the way lesson 02-03 writes `length`.

1. The signature `def countActive (ps : List Phase) : Nat :=` is supplied; the body is GAP g1. Start it with `match ps with`.
2. A list is either `[]` or a head and a tail, `x :: rest` (`::` is read "cons"). Write the row for `[]` first: how many active sessions are in an empty list?
3. For a list that starts with `Phase.active`, write a row whose pattern is `Phase.active :: rest`. Its answer uses `countActive rest`, the count for the tail.
4. Every other head is caught by one more row, `_ :: rest`, where `_` (read "anything") matches any phase. Rows are tried in order, so this row must come after the `Phase.active` row.
5. Delete the `-- GAP` marker when you replace the `sorry`, and run the check.

The hidden checks evaluate `countActive` on four lists and compare each result with the right count: the empty list, a list of four phases with two active ones, a list with no active phase, and a list of three active phases.

Repo path: `chapters/02-data-you-define/exercises/03-ex2-count-active-sessions/CountActive.lean`

This is the code variant. The math variant, 02-03-ex2m, practises the same skill on a tournament tree; do either.

Done when: `./prove check 02-03-ex2` prints "goal met: pass".
