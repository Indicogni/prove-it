---
id: 03-01-ex1
tier: warm-up
minutes: 7
lesson: 03-01
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Compute or decide

Three claims about fixed values, each proved in one step: they mention no variables at all (lesson 03-01). The file supplies `isEven`, the parity check from lesson 03-01, and a worked proof: `isEven 6 = true` holds `by rfl`, because the left side computes to `true` and the right side already is `true`.

1. Read `odd_seven` aloud: "isEven 7 equals false". It is an equation whose left side computes. Fill GAP g1 in one step, as the worked proof does.
2. Read `five_le_twelve` aloud: "5 is at most 12" (`≤` is read "is at most", typed `\le`). Is it an equation? Write `rfl` in GAP g2 first and run the check. Read the message: which two values did `rfl` compare? Then replace `rfl` with the tactic that runs the claim's decision procedure.
3. Read `revoke_fresh` aloud: "revoking the fresh session gives the session with revoked set". It is an equation between two values of `Session`, a structure from chapter 02 with nothing derived. Write `decide` in GAP g3 first and read the message: what did `decide` look for? Then use the tactic that computes both sides and compares them.

The grader accepts any proof that works. On g1 and g2 it does not check whether you tried `rfl` first; that try is for you, because the message is the lesson. On g3 only one of the two tactics works.

Each statement is supplied and locked: only the lines between the GAP markers are yours.

Repo path: `chapters/03-statements-are-types/exercises/01-ex1-rfl-or-decide/ComputeOrDecide.lean`

Done when: `./prove check 03-01-ex1` prints "goal met: pass".
