---
id: 07-gate-twin
tier: twin
minutes: 20
lesson: 07-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

# Gate 07 twin: list identities

## Requirement

A query planner joins lists of rows, and before it runs a plan it may regroup or reorder the
joins. Each such move rests on an identity about lists: the result, or at least its length, stays
the same. Prove five of them, for lists of numbers (`List Nat`); `++` joins two lists, and
`.length` counts the elements of one.

**Part A: each identity needs at least one rewrite; `omega` may finish after it.** Three
identities need the library's list equations (lesson 07-05), used with `rw`. `regroup` is a
three-link `calc` with one reason per link; `length_comm` is planned as one rewrite list, and you
choose its rules, their order and their direction. **Part B: `omega` allowed.** Two
identities about lengths end in linear arithmetic, where `omega` may finish once the lengths are
spread out (lesson 07-05).

The statements and the `calc` skeleton of `regroup` are supplied; the reasons are yours.

`ANSWERS.toml` asks you to predict the goal after one rewrite, before you run anything. Write it
as Lean prints it, with one space on each side of every operator and `=`.

## Required interface

| File | Name | Statement | Yours |
|---|---|---|---|
| `ListIdentities.lean` | `append_nil_mid` (A1) | `xs ++ [] ++ ys = xs ++ ys` | g1, with `rw` |
| | `regroup` (A2) | `ws ++ (xs ++ ys) ++ zs = ws ++ xs ++ (ys ++ zs)` | g2, g3, g4 (one reason per link), with `rw` |
| | `length_comm` (A3) | `(xs ++ ys).length = (ys ++ xs).length` | g5, at least one `rw` |
| | `length_double` (B1) | `(xs ++ xs).length = 2 * xs.length` | g6 |
| | `length_twice` (B2) | `(xs ++ ys ++ xs).length = 2 * xs.length + ys.length` | g7 |
| `ANSWERS.toml` | `after_rw` | the goal after one rewrite | the answer |

## What the grader checks

`./prove check --gate 07 --twin` checks that the five statements are exactly as given; that no
`sorry` is left and the axioms are within the standard list; that your lines use only what the
course has introduced by lesson 07-05 on every path (so no `rw … at`, `rwa`, `funext` or
`simp`), with `rw` in each part A proof; that each identity holds on concrete lists such as
`[1, 2] ++ [] ++ [3]`; and that your predicted goal matches Lean's. In one line: the statement
lock, the axioms and the kernel's check are hard to fake on your machine; the tactic rules are
not, because you own the files.

The paper item is `PAPER.md` in this folder; its rubric is "07-gate-twin paper rubric" in
`chapters/07-equality/HINTS.md`.

Done when: `./prove check --gate 07 --twin` prints "goal met: pass".
