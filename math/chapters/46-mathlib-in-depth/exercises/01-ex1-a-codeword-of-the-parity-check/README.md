---
id: 46-01-ex1
tier: warm-up
minutes: 5
lesson: 46-01
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# A codeword of the parity check

The parity check adds up the four bits of a word, where 1 + 1 = 0. A word passes when the sum is 0, that is, when it lies in the kernel of the check. Prove that the word `1010` passes. The statement is locked:

```lean
theorem codeword_in_kernel : ![(1 : ZMod 2), 0, 1, 0] ∈ LinearMap.ker parity := by
```

Try `decide` on its own first and read Lean's answer. `decide` needs a `Decidable` instance for its goal, a fact found by instance search, the same search that failed in lesson 46-01's error, and Mathlib registers no such instance for membership in a kernel. The pinned copy of that failure is `math/chapters/46-mathlib-in-depth/demos/DecideKernelMembership.lean`; `./prove check` on it prints the message.

The check asks your proof to use the lemma that says what membership in a kernel means, because finding it is the exercise. Write that lemma in `rw [...]` or `simp only [...]`: the checker counts a name only when the proof uses it as written, and a plain `simp [...]` hides it from the checker.

The file is `math/chapters/46-mathlib-in-depth/exercises/01-ex1-a-codeword-of-the-parity-check/Codeword.lean`.

Done when: `./prove check 46-01-ex1` prints "goal met: pass".
