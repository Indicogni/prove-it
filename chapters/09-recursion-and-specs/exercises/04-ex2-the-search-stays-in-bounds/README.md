---
id: 09-04-ex2
tier: core
minutes: 8
lesson: 09-04
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# The search stays in bounds

`SearchBound.lean` has the bounded search `searchUpTo` from the lesson and its soundness proof, `searchUpTo_sound`, complete: a number the search reports as found has the property `p`. Your theorem, `searchUpTo_le_bound`, makes a different promise about the same answer: a number reported as found is at most `bound`.

1. Read the model proof. In which case of its two `split at h` lines does `h` become `Search.found n = Search.found m`, and which hypotheses does that case have?
2. Copy the model's shape into GAP `g1`. The proof follows the fuel down in the same way.
3. Change the one case where the model used `p n = true`. Your goal there is about `m` and `bound`: which hypothesis did the first `split at h` add, and which tactic turns it into `m ≤ bound`?

The witness `searchUpTo_le_bound_witness` applies your theorem to a real run and must keep passing.

Repo path: `chapters/09-recursion-and-specs/exercises/04-ex2-the-search-stays-in-bounds/SearchBound.lean`

Done when: `./prove check 09-04-ex2` prints "goal met: pass".
