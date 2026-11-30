---
id: 04-06-ex2m
tier: core
minutes: 8
lesson: 04-06
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# The missing link

A chain of divisors on the natural numbers: `a` divides `b`, `b` divides `c`, `c` divides `d`, so `a` divides `d`. The context also knows that `a` divides `e`, a fact this chain does not need. (`∣` is read "divides" and typed `\mid`.)

A teammate's proof fails: `chapters/04-the-proof-state/demos/DivisorWrongLink.lean`. It first picks a middle number with `apply Nat.dvd_trans …`, then builds `hbd : b ∣ d` with `have`, then hands `hbd` over. Lean underlines the last line.

1. Find the cause, and write it in `chapters/04-the-proof-state/NOTES.md` under 04-06: the step that produced the first goal nothing can prove. Check your note against the hints for this item in `HINTS.md`; the grader checks only the proof in step 2. Open the demo and put the cursor at the end of each tactic line in turn, or print every step with `./prove goals chapters/04-the-proof-state/demos/DivisorWrongLink.lean`. Which goal does the message name, and which step produced it? Is that goal provable from the context?
2. Prove the same statement, `dvd_chain`, in the starter. The `have hbd` line is supplied; fill the one GAP with the step that finishes the chain from `a` to `d`. The only library fact you need is `Nat.dvd_trans`. A correct proof leaves `hae` unused, so the editor shows an unused-variable warning on it: that warning is expected here.

The file ends with a witness: the theorem applied to concrete numbers, which `./prove check` proves once your proof is done.

This is the math variant. The code variant, `04-06-ex2`, practises the same skill on the share service; do either.

Repo path: `chapters/04-the-proof-state/exercises/06-ex2m-the-missing-link/MissingLinkCore.lean`

Done when: `./prove check 04-06-ex2m` prints "goal met: pass".
