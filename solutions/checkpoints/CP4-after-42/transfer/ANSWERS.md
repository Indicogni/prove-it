<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Checkpoint 4, transfer probes: answers

Both answers rest on checks in `TransferEvidence.lean`, next to this file, which builds on the course's Lean version.

## Probe 1: B

Against version 1, `simp` uses `bill_zero` and the `+ 0` rule, and leaves `a = 5`, which `exact h` closes. Against version 2, `simp` still removes the `+ 0`, so it makes progress and reports nothing, but it no longer knows `bill_zero`; it leaves `bill t 0 + a = 5`, and `exact h` does not fit that goal. The goal `simp` leaves is decided by the library's simp set, so the `simp` line is the one that depends on the library. Write `simp only [bill_zero, Nat.add_zero, Nat.zero_add]` (run `simp?` against version 1 to get the list) or `rw [bill_zero]` first: either names what it uses, and fails on its own line if a name disappears. This is lesson 42-01's first COMMIT, on a billing library instead of a quota.

- A reads the underlined line as the cause. The error shows where the proof noticed, which is often a line after the one that changed.
- C reads "it passed once" as "it is finished" (M69). A proof is code that depends on a library, and the library moved.
- D keeps the fragile line and patches the next, and the patch fails: `omega` reads `bill t 0` as an unknown number, and from `a = 5` alone it cannot conclude `bill t 0 + a = 5`. A later line can recover only by naming the lemma `simp` lost (the evidence file does it with `rw [bill_zero]`), and naming it is the fix B points to.

## Probe 2: D

Lean's compiler has no code for `Classical.choose`: the axiom says that a healthy server exists in proofs, not how to find one. A `def` is compiled, so Lean stops with "failed to compile definition, consider marking it as 'noncomputable'". Marked `noncomputable`, the definition is accepted, and proofs can use it, but no program can run it. A load balancer needs a function that searches the servers, for example the first healthy one in a list. This is lesson 41-03's second COMMIT, on a load balancer instead of a number.

- A treats classical logic as free inside programs (M23). It is free inside proofs; a program has to compute its answer.
- B reads the error as a consistency problem. Choice is one of the three standard axioms and is consistent with Lean's logic; the refusal is about running code, not about truth.
- C invents a default. `Classical.choose` has no value Lean could compute, 0 or any other.
