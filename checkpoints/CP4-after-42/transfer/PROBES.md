---
id: CP4-transfer
tier: checkpoint
minutes: 5
lesson: 42-01
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Checkpoint 4: transfer probes

Do these two first, before you start the clock with `--start` and before anything else, without running Lean. Each one is a prediction you made in an earlier lesson, asked again about a different piece of code. Write down your choice and how sure you are (50 %, 70 % or 90 %), then open `solutions/checkpoints/CP4-after-42/transfer/ANSWERS.md`.

Nothing here is recorded. The probes measure whether an idea moved with you from the lesson where you met it to a new place, which is the only kind of learning that helps on your own work. If you miss one, the answer file names the lesson to reread.

## Probe 1

A billing library computes `bill tier hours`, the price of some hours at a price tier. Version 1 tags the lemma `bill_zero : bill t 0 = 0` with `@[simp]`. A teammate's proof passed against version 1: <!-- lint-allow: number reason=example values, lesson IDs and version names, not counts -->

```lean
example (t a : Nat) (h : a = 5) : bill t 0 + a + 0 = 5 := by
  simp
  exact h
```

Version 2 of the library keeps `bill_zero` and drops its `@[simp]` tag. Against version 2, Lean reports an error on the `exact h` line. Which line depends on something the library controls, and so is the line to change? <!-- lint-allow: number reason=example values, lesson IDs and version names, not counts -->

- A. The `exact h` line: it is the line Lean underlines, so it is the line that broke.
- B. The `simp` line: the goal it leaves depends on which lemmas the library tags.
- C. Neither: the proof passed against version 1, so the proof is right and version 2 has a bug.
- D. The `exact h` line: replace it with `omega`, which is stronger, and leave `simp` alone.

## Probe 2

A load balancer sends each request to a healthy server. A teammate writes, in the course's Lean model of it:

```lean
def healthy (s : Nat) : Prop := s % 2 = 0

def pickServer (h : ∃ s, healthy s) : Nat := Classical.choose h
```

`Classical.choose` turns a proof that some healthy server exists into one such server (lesson 41-03). What does Lean do with `pickServer`?

- A. It accepts it: classical logic is allowed in programs, and the function returns some healthy server when run.
- B. It refuses it: an axiom such as choice would make Lean inconsistent if programs could use it.
- C. It accepts it, and the function returns 0 when run, the first healthy number.
- D. It refuses to compile it: no code can be made for `Classical.choose`, and Lean asks for `noncomputable`.
