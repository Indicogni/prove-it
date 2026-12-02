---
id: 23-gate
tier: gate
minutes: 45
lesson: 23-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

# Gate 23: an overflow-safe fee check on transfers

## Requirement

A wallet API moves `amount` out of an account. It charges a processing `fee`, and the account must keep at least `reserve` after the transfer. Every amount is a `UInt64`, a count of the smallest currency unit.

The shipped check is `canTransfer`: approve when `amount + fee + reserve ≤ bal`. The sum is computed at 64 bits, so when the true sum reaches `2 ^ 64` it wraps, and the check compares a small wrapped number with the balance (lessons 23-01 and 23-02).

1. **Show the bug** (`g1`). Prove `canTransfer_wraps`: some balance, amount, fee and reserve where `canTransfer` approves, yet the three parts add up, as natural numbers, to more than the balance.
2. **Write the fix** (`s1`). Write `safeTransfer` with the same arguments, at 64 bits: comparisons, subtraction and the Boolean operators on `UInt64` words, with no detour through `Nat`. Compare each part with what is left, and subtract only what you have already compared (lesson 23-04).
3. **Prove the fix** (`g2`). Prove `safeTransfer_iff`: for every input, `safeTransfer` returns `true` exactly when `amount + fee + reserve ≤ bal` holds in `Nat`. Take the `.toNat` route of lesson 23-04: the grader checks that your proof uses `UInt64.toNat_sub_of_le`, the step where each guard is used. A bare `grind` after `unfold` proves the statement too, so `grind` is refused throughout this gate.

This is a stage III gate: the file supplies the shipped check, the type of `safeTransfer` and the statements. You write the definition and every proof; lemmas of your own go in `helpers`.

## Required interface

File `chapters/23-bits/gate/FeeTransfer.lean`, namespace `FeeTransfer`.

| Name | Type or statement | You |
|---|---|---|
| `canTransfer` | `(bal amount fee reserve : UInt64) : Bool := amount + fee + reserve ≤ bal` | read |
| `safeTransfer` | `(bal amount fee reserve : UInt64) : Bool` | write the body (`s1`) |
| `canTransfer_wraps` | `∃ bal amount fee reserve : UInt64, canTransfer bal amount fee reserve = true ∧ bal.toNat < amount.toNat + fee.toNat + reserve.toNat` | prove (`g1`) |
| `safeTransfer_iff` | `(bal amount fee reserve : UInt64) : safeTransfer bal amount fee reserve = true ↔ amount.toNat + fee.toNat + reserve.toNat ≤ bal.toNat` | prove (`g2`) |

`x.toNat` is read "x as a natural number"; `↔` is read "if and only if" (typed `\iff`).

**Vocabulary.** The body of `safeTransfer` may use the `UInt64` comparisons `≤` and `<`, arithmetic on `UInt64` words, numerals, `&&`, `||`, `!`, `if` and `decide`, and not `.toNat` or any other way into `Nat`.

**Axioms and tactics.** The standard list (`propext`, `Quot.sound`, `Classical.choice`), and the tactics and lemmas introduced by lesson 23-05 on the software path. `native_decide` is refused. Use `bv_decide` in your editor to find inputs that break the shipped check; its proofs do not pass here, because when the SAT solver runs they carry an extra axiom (lesson 23-03). Prove `canTransfer_wraps` with concrete inputs and `decide`.

The grader's checks, and how far to trust a local pass, are in "Gate 23: what the grader checks" in `chapters/23-bits/CONCEPTS.md`. The paper item is `PAPER.md`; its rubric is "23-gate paper rubric" in `chapters/23-bits/HINTS.md`. If the gate fails, read which check and which theorem the report names. Retake on the twin (`./prove check --gate 23 --twin`) after at least a day.

Done when: `./prove check --gate 23` prints "goal met: pass".
