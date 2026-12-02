---
chapter: 25
title: Refinement: fast code, simple model
part: ""
branch: software
package: core
skills: [abstraction, evidence]
gate: true
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 25 · Refinement: fast code, simple model

A bounded queue, stored two ways. The fast one is a ring buffer: a fixed array, a `head` slot and a `size`, with indices that wrap around. The slow one is a `List`, where pushing appends and popping takes the front. In `demos/RingTrials.lean`, `agree` runs both queues side by side on a sequence of pushes and pops and checks every pop; `trials` counts the pseudo-random sequences that pass:

```lean
#eval trials 10000 -- @at trials
```

It counts {{fact 25-refinement/demos/RingTrials#trials eval}}. Every sequence agreed. Does that settle it for the next sequence, or the next ten thousand? The same file ends with a theorem about the same check, for every capacity of one slot or more and every sequence:

```lean
theorem agree_new (n : Nat) (ops : List QOp) :
    agree (n + 1) (RingBuf.new (n + 1)) [] ops = true := by
  have h := agree_all ops (RingBuf.new (n + 1)) (new_inv n)
  simpa [RingBuf.cap, RingBuf.new, RingBuf.view] using h
```

`agree`'s arguments are the capacity, the ring buffer, the list queue, which starts empty (`[]`), and the operations; writing the capacity as `n + 1` makes sure the buffer has at least one slot. `agree_all`, which the proof uses, glues one proved square per operation by induction; lesson 25-02 builds it. This chapter is about that shape, fast code, a simple model and a theorem that ties them for every input, and about where the tie breaks: in steps the model cannot see, in compiled code the proof never mentions, and in tests that prove nothing.

## Before you start

**Assumed knowledge:** the spine (00 to 12), in particular `funext` (07-04), induction with `generalizing` (08-04), arrays (09-06), and `simp` and `grind` (10); from this branch, `let mut` and `for` (20-01), invariants beside a type (21-05) and the model gap (24-05). Ring buffers, write logs and compaction are explained where they first appear.

**Time:** about {{time 25 code}} on the Code lens, {{time 25 math}} on the Math lens and {{time 25 both}} on Both, generated from the lessons' estimates.

## Who finds this chapter hard, and why

- **Software engineers:** a green test run feels like the end; here it is a sample, and the theorem is about every operation sequence.
- **Mathematicians:** the commuting square is familiar; new is that the model is a program you can run, and that the compiler may run code other than the definition you proved things about.
- **Students:** the abstraction function goes from the fast state to the model, never back, and many fast states stand for one model state.
- **Curious self-learners:** this is how teams connect proofs to production code, and where that connection stops.
- **Main misconception (M73):** refinement means the outputs match on the tests.

## Lessons

| ID | Lesson | What it covers |
|---|---|---|
| 25-01 | Abstraction functions and the commuting square | a write log refines a key-value model; the three conditions; every sequence by induction |
| 25-02 | Ring buffer refines `List` | `wrapAdd` in place of `%`; the invariant the squares need; gluing squares inside it |
| 25-03 | Stuttering steps | compaction, a step the model does not see; the generalized key lemma |
| 25-04 | Fast code, slow spec | `@[implemented_by]` and its trust gap; `@[csimp]` on a proved equation |
| 25-05 | Lean as an oracle | the spec as the reference for unproved code; what a passing run establishes |

Also here: a Stretch in 25-03, the review `25-review`, the AI items `25-ai1` and `25-ai2`, the Mixed item `25-mx`, and Gate 25 with its twin. `CONCEPTS.md` describes each.

## Run it

```sh
./prove check 25-01
./prove check --gate 25
```

## Skills

`abstraction` and `evidence`.

## Elsewhere

`CONCEPTS.md` (recaps and further reading), `HINTS.md`, `PREDICT.md`; `./prove notes 25` writes your `NOTES.md`. Solutions: `solutions/chapters/25-refinement/`.
