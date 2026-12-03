---
chapter: 22
title: Loops, contracts and Hoare triples
part: ""
branch: software
package: core
skills: [intent, evidence, acceptance]
gate: true
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 22 · Loops, contracts and Hoare triples

A teammate sped up the binary search over a log's sorted timestamps and proved it sound: if the search returns a cell, that cell holds the target. Lean checks the proof (`demos/NoneIsNotAbsent.lean`):

```lean
theorem bsearchFast_sound (arr : Array Nat) (target : Nat) (lo hi : Nat)
    (hHi : hi ≤ arr.size) (idx : Fin arr.size)
    (hFound : bsearchFast arr target lo hi hHi = some idx) :
    arr[idx] = target := by
```

Now search the timestamps `#[3, 8, 15, 21, 40]` for `8`:

```lean
/-- info: none -/
#guard_msgs in
#eval bsearchFast stamps 8 0 5 (by decide)
```

Does `none` mean that 8 is not there? That theorem cannot tell you. This chapter builds the ideas that can.

You will write programs as data in a tiny language and run them with a Lean function. Then you will state **Hoare triples**, contracts on programs, prove them backward with **weakest preconditions** and through loops with **invariants**, and prove a search both **sound** and **complete**. Along the way you meet three contracts that verify and say nothing.

## Before you start

**Assumed knowledge:** the spine (00 to 12), in particular `{ s with x := … }` (02-01), soundness and completeness (09-02), fuel (09-04), `fun_induction` (08-05) and `split` (09-01). 22-04 uses `xs[i]` and `Fin n` (chapter 21). The experimental lesson 22-05, which no path includes, also uses `for` in `do` blocks (20-01). No program semantics is assumed: 22-01 starts from zero.

**Time:** about {{time 22 code}} on the Code lens, {{time 22 math}} on the Math lens and {{time 22 both}} on Both.

## Who finds this chapter hard, and why

- **Software engineers:** the program is a value you take apart, the proof never runs it, and a triple speaks only about runs that finish.
- **Mathematicians:** a loop invariant is an induction hypothesis with a new name.
- **Students:** every loop needs three proofs, and "each pass keeps it" is where most first invariants fail.
- **Curious self-learners:** the tiny language is the idea inside industrial program verifiers, small enough to see whole.
- **Main misconception (M60):** a verified triple is a strong result. With a precondition no state meets, it says nothing.

## Lessons

No Essentials lessons. 22-05 is experimental: no path includes it, and it is not yet available on the site.

| ID | Lesson | What it covers |
|---|---|---|
| 22-01 | A tiny language and what its programs mean | a program as a tree; `exec` runs it with a budget, and `none` means the budget ran out |
| 22-02 | Hoare triples and weakest preconditions | a triple as a contract; `wp` backward; empty and weak contracts |
| 22-03 | Loop invariants | three obligations; the condition is not the invariant; a loop that never stops |
| 22-04 | Sound and complete | binary search proved both ways; completeness catches the off-by-one |
| 22-05 | Lean's shipped tools (experimental, not yet on the site) | `vcgen` writes the loop rule's obligations; `ensures` contracts on definitions |

Also here: a Mixed item (`22-mx`), the review (`22-review`), an AI item (`22-ai1`, a contract no refund can meet), an experimental Stretch in 22-05 (in the repository only, not yet on the site), and Gate 22: the peak of a batch of latencies, a loop in `Cmd` with its invariant, triple and paper proof. Its twin is a linear search.

## Run it

```sh
./prove check 22-01
./prove check --gate 22
```

## Skills

`intent`, `evidence` and `acceptance`.

## Elsewhere

- Web version: https://indicogni.com/learn/prove-it/22-hoare-triples/
- `CONCEPTS.md`, `HINTS.md`, `PREDICT.md`; `./prove notes 22` writes your `NOTES.md`.
- Solutions: `solutions/chapters/22-hoare-triples/`.
- Further reading: the papers of Floyd (1967), Hoare (1969) and Dijkstra (1975), cited in full in `CONCEPTS.md`. <!-- lint-allow: number reason=publication years, not counts -->
