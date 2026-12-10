---
id: 42-gate-twin
tier: gate
minutes: 35
lesson: 42-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

# Gate 42, twin: five facts about odd numbers, two versions of their library

## Requirement

`OddSumClient.lean` holds five facts about `oddSum n`, the sum of the first `n` odd numbers, `1 + 3 + ⋯ + (2n − 1)`, from the library `OddSumLib`. The proofs were written against version 1 of the library, and they passed. Version 2 changes no statement and no value: `oddSum 5` is still 25. Its release notes say only that it changes how the library may be used, not what it computes.

Make the file pass against version 1 and version 2 at once. Above each GAP region, a comment shows the proof that passed against version 1. Some of those proofs still pass against version 2; some do not. For each theorem, decide which kind it is before you change anything, then write a proof that depends only on what the two versions share: the three lemmas, used in a way that works against both versions.

Your editor cannot load `OddSumLib`: the module exists only inside the grader's workspace. Run `./prove check --gate 42 --twin` and read Lean's messages first, then the version the report names; `trace_state` on its own line prints the goal there.

This is a stage IV gate: the file supplies the statements; the proofs are yours. Then write the paper item.

## Required interface

The library's README for version 1, the version the proofs were written against, in namespace `OddSumLib` (version 2's notes say only that it changes how the library may be used):

| Declaration | What it is |
|---|---|
| `oddSum : Nat → Nat` | `oddSum 0 = 0`, `oddSum (n + 1) = oddSum n + (2 * n + 1)`, by recursion |
| `oddSum_zero : oddSum 0 = 0` | tagged `@[simp]` |
| `oddSum_succ (n : Nat) : oddSum (n + 1) = oddSum n + (2 * n + 1)` | tagged `@[simp]` |
| `oddSum_eq (n : Nat) : oddSum n = n * n` | the closed form |

What version 2 changed, you read from Lean's messages against it: run the gate with a version-1 proof in a region and read the first error before the version line.

Your file: `chapters/42-proof-engineering/gate/twin/OddSumClient.lean`, namespace `OddSumClient`, with `import OddSumLib` and `open OddSumLib`. The five theorems are locked: write proofs only.

| Theorem | Statement |
|---|---|
| `oddSum_five` | `oddSum 5 = 25` |
| `oddSum_step` | `(n : Nat) : oddSum (n + 1) - oddSum n = 2 * n + 1` |
| `oddSum_pos` | `(n : Nat) (h : 0 < n) : 0 < oddSum n` |
| `oddSum_add_two` | `(n : Nat) : oddSum (n + 2) = oddSum n + 4 * n + 4` |
| `dvd_oddSum` | `(k n : Nat) (h : k ∣ n) : k ∣ oddSum n` (`∣` is read "divides", typed `\mid`) |

Axioms: the standard list (`propext`, `Quot.sound`, `Classical.choice`).

Tactic policy: what the course has introduced by lesson 42-05 on both Mastery paths, as for the primary gate. Library facts the course has introduced may be used, for example `Nat.dvd_mul_right_of_dvd` (lesson 11-03). A bare `simp`, `simp_all` and `grind` are refused, as in the primary gate; `simp only […]` is allowed, and `simp?` is for exploring: a finished file may not keep it. `set_option`, `attribute`, `axiom` and the other constructs the grader refuses in a gate (option settings, attributes, axioms, new instances, `native_decide` and similar) are refused in your regions.

## What the grader checks

`./prove check --gate 42 --twin` grades `OddSumClient.lean` once against each version, with the checks of the primary gate: statements and lines outside the GAP regions unchanged, no `sorry`, the standard axioms, hidden witnesses at concrete numbers, the tactic policy and the banned constructs. The twin is an equally valid first attempt: mastery counts either gate. It has no sandboxed verdict, for the reason the primary gate gives.

The paper item is `PAPER.md` in this folder; its rubric is "42-gate-twin paper rubric" in `chapters/42-proof-engineering/HINTS.md`.

Done when: `./prove check --gate 42 --twin` prints "goal met: pass".
