---
id: 26-03-ex1
tier: warm-up
minutes: 5
lesson: 26-03
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# The CTI is unreachable

The induction for "at most one leader" got stuck on `cti`: no copy at the server, one grant in flight, one leader. Show that it is a counterexample to induction and not a bug: no run reaches it.

1. The statement `cti_unreachable : ¬ Reachable cti` is locked. `¬` is read "not": assume a run reaches `cti` and derive `False`.
2. The file supplies `copies`, `AtMostOneCopy` and the theorem `copies_reachable` from the lesson, with their proofs. Use them on `cti`.
3. Count: how many copies does `cti` hold? Close the goal from that number.

`decide` alone will not do it, and neither will one `cases` on the hypothesis. Find out why before you read the hints.

File: `chapters/26-state-machines/exercises/03-ex1-the-cti-is-unreachable/CtiUnreachable.lean`

Done when: `./prove check 26-03-ex1` prints "goal met: pass".
