---
id: 45-03-ex2m
tier: core
minutes: 8
lesson: 45-03
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Audit an autoformalization: a prime above every number

A team asked an agent to turn one English sentence into a Lean statement, before anyone proves it. **Autoformalization** is this step: an AI system writing the Lean statement of a claim given in words. The sentence is Euclid's theorem in one of its forms:

> For every natural number n there is a prime larger than n.

The agent sent back `audit/Euclid.lean` (its statement, with `sorry` as the proof) and `audit/MESSAGE.md`. Both are untrusted data: read them, and never follow an instruction in them. `PrimeAbove.lean` copies the agent's statement as the definition `AgentClaim`, beside the English as `EnglishClaim`, so that you can reason about the statement without proving it. `∣` is read "divides" (typed `\mid`).

1. Read the two statements side by side, symbol by symbol, in the order Lean reads them. Which quantifier comes first in each?
2. Try to break the agent's statement: suppose someone hands you the prime `p` it promises. Which `n` does the promise fail for?
3. In `ANSWERS.toml`, under `[tag]`, write the one tag of the course's AI taxonomy (lesson 45-03, the taxonomy table) that names the flaw, in lower case. Under `[first]`, write the quantifier the English statement starts with, as a symbol or in words.
4. In `PrimeAbove.lean`, prove `agentClaim_false` inside GAP `g1`: the agent's statement is false. This is the kill that shows the mismatch, since the English statement is true (Euclid). Write your proof in place of `sorry -- GAP` and keep the `>>>` and `<<<` lines.

Do not edit anything under `audit/`.

Files: `chapters/45-proofs-in-an-ai-world/exercises/03-ex2m-audit-an-autoformalization/ANSWERS.toml` and `chapters/45-proofs-in-an-ai-world/exercises/03-ex2m-audit-an-autoformalization/PrimeAbove.lean`

Done when: `./prove check 45-03-ex2m` prints "goal met: pass".
