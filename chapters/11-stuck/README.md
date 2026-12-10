---
chapter: 11
title: Stuck: triage a failing proof
part: III
branch: spine
package: core
skills: [reading-goals, evidence, adversarial-inputs]
gate: true
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 11 · Stuck: triage a failing proof

A refund service adds credits to a prepaid wallet, which may never hold more than `cap` credits. Its guard, `amount ≤ cap`, decides whether the whole refund goes in. The promise is a theorem, proved by splitting on the `if` (`<;>` runs `omega` on each case `split` makes):

```lean
theorem refund_le_cap (balance amount cap : Nat) (h : balance ≤ cap) :
    refund balance amount cap ≤ cap := by
  unfold refund
  split <;> omega
```

`omega` stops in one case. Is the code wrong, the theorem wrong, or the proof? In real work, a stuck proof is often the first sign that the code or the claim is wrong. This chapter gives you a routine for that moment: four kinds of stuck, the questions that tell them apart, and a tool for each.

## Before you start

**Assumed knowledge:** reading a proof state and an error (chapter 04); `by_cases` (05-06); `rw` and `omega` (chapter 07); `induction … with` (chapter 08); `simp only`, `decide` and `omega`'s territory (10-01, 10-02); `#eval` and `%` (chapter 01). Only the opening uses `split`.

**Time:** about {{time 11 code}} on the Code lens, {{time 11 math}} on the Math lens and {{time 11 both}} on Both, generated from the lessons' estimates.

## Who finds this chapter hard, and why

- **Software engineers:** the reflex to change whatever makes the red go away.
- **Mathematicians:** a failed attempt is not a disproof, and a skipped step needs a named lemma.
- **Students:** where to start when nothing works; 11-01's questions are the map.
- **Self-learners:** searching a large library by name and shape (11-03).
- **Main misconception:** M72, a stuck proof means the theorem is false.

## Lessons

[E] marks the Essentials lessons. 11-01 to 11-03 are on the Essentials path; 11-04 to 11-06 are on every core path. Each lesson has a Warm-up, a Core (code or math variant) and a read-the-proof-state item; 11-05 adds a Stretch.

| ID | Lesson | What it covers |
|---|---|---|
| 11-01 [E] | Four reasons a proof is stuck | four kinds, three questions |
| 11-02 [E] | Find the counterexample first | `#eval`, bounded `decide`, `¬ claim` |
| 11-03 [E] | Find the lemma | the search ladder |
| 11-04 | Extract a lemma: top-down with `sorry` | plans, `have` to lemma |
| 11-05 | Strengthen the statement | bad states, invariants |
| 11-06 | Shrink the problem | names, `show`, limits, MWE |

Also here: the review (`11-review`), a Mixed item (`11-mx`), the AI item `11-ai1`, and Gate 11 with its twin: three stuck proofs to triage and repair. On the math lens you may take the twin first; the primary is then your retake.

## Run it

```sh
./prove check 11-01
./prove check --gate 11
```

## Skills

`reading-goals`, `evidence` and `adversarial-inputs`.

## Elsewhere

- Web version: https://indicogni.com/learn/prove-it/11-stuck/
- `CONCEPTS.md` (recap), `HINTS.md` (hints and rubrics), `PREDICT.md` (predictions without answers); `./prove notes 11` writes your `NOTES.md`.
- Solutions: `solutions/chapters/11-stuck/`.
- Further reading: George Pólya, *How to Solve It* (1945), "Inventor's paradox"; the Lean community's page on [minimal working examples](https://leanprover-community.github.io/mwe.html); [Loogle](https://loogle.lean-lang.org/).
