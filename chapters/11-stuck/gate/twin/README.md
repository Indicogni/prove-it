---
id: 11-gate-twin
tier: twin
minutes: 45
lesson: 11-03
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

# Gate 11 twin: a search midpoint, an ice bin and a token bucket

## Requirement

Each part below is stuck. Before you change anything, ask the questions of figure I58 (lesson
11-01, or on Mathematics express, which skips 11-01, the fold "Which of the four kinds is
it?" in lesson 11-03) and decide which of the four kinds it is: (a) a bug in the code, (b) a false statement,
(c) what the proof carries is too weak, (d) a missing lemma. Write one letter per part in
`ANSWERS.toml`; the grader compares your letters with the protected answers. Then make the file
pass with the locked statements. You may change the code in region `s1`, write the statement in
region `s2`, or add lemmas in `helpers`; what you change is your call.

**Part 1.** A binary search looks next at `mid lo hi`, the middle of the range from `lo` to `hi`,
rounded down. A teammate claims that the midpoint is never below the start of the range:
`mid_claim`. Its negation is `mid_claim_neg`. Prove exactly one of the two and leave the other as
shipped. Then write `midSpec f`, the property any correct `mid` must have, about where the middle
of a range lies, and prove it for `mid`. The grader runs your statement against wrong versions of
`mid`, and it must be false for each.

**Part 2.** An ice machine offers 3 kg loads to a bin that holds `cap` kilograms; a load that
would overflow is held back. `loadsIn cap n` is the bin's level after `n` loads are offered to an
empty bin, and `room` is the free room. `loadsIn_room` says that free room plus ice makes the
capacity, however many loads are offered. It is locked, and `unfold room` followed by `omega` is
stuck on it.
Classify the stuck attempt as shipped (`unfold room` then `omega`, no induction), not your repair.

**Part 3.** A rate limiter keeps tokens in a bucket. `chargeWithReserve remaining cost reserve`
is the number of tokens left after a request that costs `cost` tokens: the request is approved
when paying for it still leaves at least `reserve` tokens, and otherwise it is refused and the
bucket stays as it was. A teammate wrote it; their version is in the doc comment above your
region `s1`. Its two promises, `charge_approved` and `charge_refused`, are locked, and their
proofs are stuck. Write the function in `s1`, starting from the teammate's version, and prove
both promises.

## Required interface

| File | Namespace | Name | Statement or type | You |
|---|---|---|---|---|
| `Buckets.lean` | `Buckets` | `mid` | `(lo hi : Nat) : Nat := (lo + hi) / 2` (supplied) | read |
| `Buckets.lean` | `Buckets` | `addLoad`, `loadsIn`, `room` | supplied | read |
| `Buckets.lean` | `Buckets` | `chargeWithReserve` | `(remaining cost reserve : Nat) : Nat`, the teammate's version in its doc comment | write it in `s1` |
| `Buckets.lean` | `Buckets` | `mid_claim` | `∀ lo hi : Nat, lo ≤ mid lo hi` | prove this or the next, not both |
| `Buckets.lean` | `Buckets` | `mid_claim_neg` | `¬ ∀ lo hi : Nat, lo ≤ mid lo hi` | prove this or the one above |
| `Buckets.lean` | `Buckets` | `midSpec` | `(f : Nat → Nat → Nat) : Prop`, of the form `∀ x : Nat × Nat, …` with `x.1` the start and `x.2` the end of the range | write the body |
| `Buckets.lean` | `Buckets` | `midSpec_ref` | `midSpec mid` | prove |
| `Buckets.lean` | `Buckets` | `loadsIn_room` | `(cap n : Nat) : room (loadsIn cap n) cap + loadsIn cap n = cap` | prove |
| `Buckets.lean` | `Buckets` | `charge_approved` | `(remaining cost reserve : Nat) (h : cost + reserve ≤ remaining) : chargeWithReserve remaining cost reserve + cost = remaining` | prove |
| `Buckets.lean` | `Buckets` | `charge_refused` | `(remaining cost reserve : Nat) (h : remaining < cost + reserve) : chargeWithReserve remaining cost reserve = remaining` | prove |
| `ANSWERS.toml` | | `part1`, `part2`, `part3` | one letter each: `a`, `b`, `c` or `d` | write |

Mutation: `midSpec` is decided on hidden `(lo, hi)` pairs of type `Nat × Nat`, ranges written
backwards among them. It may use `+`, `≤`, `<`, `=`, `∧`, `x.1`, `x.2`, numerals and the logic of
chapters 03 to 06. It may not name `mid`, and `/` is refused in your regions: say what the result
must satisfy, not how to compute it.

Axioms: the standard list (`propext`, `Quot.sound`, `Classical.choice`).

Tactic policy: what the course has introduced by lesson 11-03 on every path through it, for
example `intro`, `unfold`, `show`, `have`, `by_cases`, `rw`, `induction … with`, `rcases`,
`exact`, `omega` and `decide`; not `split`, `grind`, `simpa` or `rw … at`. Library lemmas you
find with the tools of 11-03 are allowed.

## What the grader checks

`./prove check --gate 11 --twin` grades `Buckets.lean` and `ANSWERS.toml` together, with the
same checks as the gate:

- The six theorems are locked, and `mid`, `addLoad`, `loadsIn` and `room` stay as supplied. Your
  regions are `s1`, `s2`, the GAPs and `helpers`. Of `mid_claim` and `mid_claim_neg`, exactly one
  must be proved, and the other keeps its GAP marker.
- Your letters in `ANSWERS.toml` match the protected answers.
- No `sorry` remains, and every proof stays within the standard axioms.
- Your `chargeWithReserve` is checked against both promises and against hidden evaluations. A
  function that refuses every request fails `charge_approved`.
- Mutation: `midSpec` is proved for `mid` and is false for every wrong version the course wrote
  by hand and every systematic one the reference statement rejects.
- Hidden witnesses apply `charge_approved` and `charge_refused` to concrete buckets.
- In a gate, `axiom`, `set_option`, `native_decide` and the other constructs of AUTHORING §7.9
  are refused in your regions.

How much to trust a local pass: the statement lock, the axiom list, the definition check and the
kernel replay are hard to fake. The tactic policy and the banned-construct check are honour-system
level for a learner who owns the files. Local runs are not a sandbox: elaborating a Lean file runs
code. The sandboxed rung, `lake comparator`, runs through `./prove check --sandbox` on a Linux host with unprivileged user namespaces, and otherwise in CI (lesson 12-05).

The paper item for the twin is `PAPER.md` in this folder; its rubric is "11-gate-twin paper
rubric" in `chapters/11-stuck/HINTS.md`.

Done when: `./prove check --gate 11 --twin` prints "goal met: pass" for `Buckets.lean` and "goal
met" for `ANSWERS.toml`.
