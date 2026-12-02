---
chapter: 23
title: Bits, overflow and `bv_decide`
part: ""
branch: software
package: core
skills: [adversarial-inputs, evidence]
gate: true
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 23 · Bits, overflow and `bv_decide`

A payments service checks that a balance covers a price plus a fee. Every amount is a `UInt64`, an unsigned 64-bit integer (Rust's `u64`, C's `uint64_t`).

```lean src=chapters/23-bits/demos/CanAffordHook.lean
def canAfford (bal cost fee : UInt64) : Bool := cost + fee ≤ bal
```

Balance 100, fee 2, and a price of `0xFFFF_FFFF_FFFF_FFFF`, the largest `UInt64` (`2 ^ 64 - 1`). The comment above each line is Lean's answer, locked in by `#guard_msgs`:

```lean src=chapters/23-bits/demos/CanAffordHook.lean
/-- info: true -/
#guard_msgs in
#eval canAfford 100 0xFFFF_FFFF_FFFF_FFFF 2

/-- info: 1 -/
#guard_msgs in
#eval (0xFFFF_FFFF_FFFF_FFFF : UInt64) + 2
```

The price plus the fee wrapped to 1, so the check approves. Tests with realistic prices never meet this input; an attacker chooses it. This chapter finds such inputs with a tool, proves a repaired check for all `2 ^ 192` triples, and says what each proof trusts.

## Before you start

**Assumed knowledge:** the spine and chapter 21, in particular `decide` (01-05, 10-02), `omega` (07-05, 10-02), `#print axioms` (03-03, 12-05) and `Fin n` (21-03). Binary and hexadecimal numbers, bytes and what a SAT solver does are taught from zero in 23-00, on the Math lens and on Both.

**Time:** about {{time 23 code}} on the Code lens, {{time 23 math}} on the Math lens and {{time 23 both}} on Both.

## Who finds this chapter hard, and why

- **Software engineers:** wrap-around is familiar; a statement about every input, and an axiom list saying what its proof trusts, are not.
- **Mathematicians:** `UInt64` is arithmetic modulo `2 ^ 64`, so `.toNat` of a sum is not the sum of the `.toNat`s; a SAT-found proof feels like no proof until 23-03.
- **Students:** binary, hexadecimal and SAT arrive close together; 23-00 takes them one at a time.
- **Curious self-learners:** four tools that "decide" a claim, each trusting something different (23-05).
- **Main misconception (M62):** `bv_decide` tries every input, or trusts the SAT solver.

## Lessons

23-00 is a first-time lesson, on the Math lens and Both paths.

| ID | Lesson | What it covers |
|---|---|---|
| 23-00 | Bits, bytes and SAT from zero | binary and hex; bytes and byte order; wrap-around; why "unsatisfiable", with a certificate, proves a claim |
| 23-01 | Fixed width | `UInt8`, `UInt64`, `BitVec`; wrap versus truncate; the `.toNat` lemmas that hand a word fact to `omega` |
| 23-02 | Find the overflow | `#eval`, `decide` at small widths, `bv_decide` at 64 bits; a counterexample pinned as a theorem; spurious counterexamples |
| 23-03 | How `bv_decide` is trusted | bitwise operations, masks and flags; bit-blasting; an untrusted solver, its certificate and a proved checker; the axiom that checker run leaves |
| 23-04 | Safe midpoint, safe compare | repairs that never compute a wrapping value; the guard before a subtraction; one bit trick, proved |
| 23-05 | What each decider trusts | four deciders compared by axiom list; use the least trust that reaches the goal |

Also here: a Stretch in 23-05 (the bit trick on bytes), the Mixed item `23-mx` (an 8-bit checksum), the review `23-review`, the AI item `23-ai1`, and Gate 23 (an overflow-safe transfer check) with its twin (a saturating counter). Checkpoint CP3-S follows.

## Run it

```sh
./prove check 23-01
./prove check --gate 23
```

## Skills

`adversarial-inputs` and `evidence`.

## Elsewhere

- Web version: https://indicogni.com/learn/prove-it/23-bits/
- `CONCEPTS.md` (recap), `HINTS.md` (hints and rubrics), `PREDICT.md`; `./prove notes 23` writes your `NOTES.md`. Solutions: `solutions/chapters/23-bits/`.
- Further reading: per lesson, in `CONCEPTS.md`.
