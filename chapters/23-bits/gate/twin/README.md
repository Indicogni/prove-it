---
id: 23-gate-twin
tier: twin
minutes: 45
lesson: 23-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

# Gate 23 twin: a saturating counter

## Requirement

A rate limiter counts the requests each client sends in a time window and blocks a client whose count passes its limit. Counts are `UInt64` words. The shipped update is `bump count n`, which returns `count + n` at 64 bits. When the true sum reaches `2 ^ 64`, the counter wraps to a small number (lessons 23-01 and 23-02), and a flood of requests reads as silence.

The fix is saturating addition, as in Rust's `saturating_add`: add as usual, but when the true sum does not fit, return the largest `UInt64`, `0xFFFF_FFFF_FFFF_FFFF`.

1. **Show the bug** (`g1`). Prove `bump_wraps`: some count and increment where the counter, read as a natural number, goes down.
2. **Write the fix** (`s1`). Write `satAdd` at 64 bits, with no detour through `Nat`. One way to detect a wrap: when the true sum does not fit, the wrapped sum is smaller than either operand (`PAPER.md` asks you why).
3. **Prove the fix** (`g2`). Prove `satAdd_toNat`: for every input, `satAdd a b` read as a natural number is the true sum `a.toNat + b.toNat`, capped at `2 ^ 64 - 1`. Take the `.toNat` route: the grader checks that your proof uses `UInt64.toNat_add`, and refuses `grind` throughout this gate, since it could skip that step.

This is a stage III gate: the file supplies the shipped update, the type of `satAdd` and the statements. You write the definition and every proof; lemmas of your own go in `helpers`.

## Required interface

File `chapters/23-bits/gate/twin/SatCounter.lean`, namespace `SatCounter`.

| Name | Type or statement | You |
|---|---|---|
| `bump` | `(count n : UInt64) : UInt64 := count + n` | read |
| `satAdd` | `(a b : UInt64) : UInt64` | write the body (`s1`) |
| `bump_wraps` | `∃ c n : UInt64, (bump c n).toNat < c.toNat` | prove (`g1`) |
| `satAdd_toNat` | `(a b : UInt64) : (satAdd a b).toNat = min (a.toNat + b.toNat) (2 ^ 64 - 1)` | prove (`g2`) |

`min x y` is the smaller of `x` and `y`. `x.toNat` is read "x as a natural number".

**Vocabulary.** The body of `satAdd` may use arithmetic and the comparisons `≤` and `<` on `UInt64` words, numerals (write the largest `UInt64` in hexadecimal), `if`, `decide`, `&&`, `||` and `!`, and not `.toNat` or any other way into `Nat`.

**Axioms and tactics.** The standard list, and the tactics and lemmas introduced by lesson 23-05 on the software path. `native_decide` is refused, and a `bv_decide` proof that runs the SAT solver carries an extra axiom (lesson 23-03), so use `bv_decide` only to look for inputs that break a claim.

The grader's checks, and how far to trust a local pass, are in "Gate 23: what the grader checks" in `chapters/23-bits/CONCEPTS.md`; for the twin, the hidden checks run `satAdd` on small sums, sums with 0, a sum that lands exactly on the largest `UInt64`, and sums one past it and far past it. The paper item is `PAPER.md`; its rubric is "23-gate-twin paper rubric" in `chapters/23-bits/HINTS.md`.

Done when: `./prove check --gate 23 --twin` prints "goal met: pass".
