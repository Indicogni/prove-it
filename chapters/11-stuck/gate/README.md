---
id: 11-gate
tier: gate
minutes: 45
lesson: 11-03
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

# Gate 11: three stuck proofs in a garage

## Requirement

A parking garage has `capacity` spaces and holds `cars` cars. Three functions describe it:
`admitCar` lets one more car in when there is a free space and otherwise leaves the count as it
is, `spaceLeft` counts the free spaces, and `admitMany capacity n` is the count after `n` cars
ask to enter an empty garage, one at a time.

Each part below is stuck. Before you change anything, ask the questions of figure I58 (lesson
11-01, or on Mathematics express, which skips 11-01, the fold "Which of the four kinds is
it?" in lesson 11-03) and decide which of the four kinds it is: (a) a bug in the code, (b) a false statement,
(c) what the proof carries is too weak, (d) a missing lemma. Write one letter per part in
`ANSWERS.toml`; the grader compares your letters with the protected answers. Then make the file
pass with the locked statements. In each part you may change the code in region `s1`, write the
statement in region `s2`, or add lemmas in `helpers`; what you change is your call.

**Part 1.** A teammate wrote `admitCar`; their version is in the doc comment above your region
`s1`. Its two promises, `admitCar_le` and `admitCar_room`, are locked, and their proofs are stuck.
Write `admitCar` in `s1`, starting from the teammate's version, and prove both promises.

**Part 2.** The same teammate claims that free spaces plus parked cars make the capacity, for
every count: `space_claim`. Its negation is `space_claim_neg`. Prove exactly one of the two and
leave the other as shipped. Then write `spaceSpec f`, the property any correct `spaceLeft` must
have, about free spaces and parked cars, and prove it for `spaceLeft`. Nobody grades your
statement by reading it: the grader runs it against wrong versions of `spaceLeft`, and it must be
false for each.

**Part 3.** `admitMany_fill` says that free spaces plus parked cars make the capacity however
many cars ask to enter. It is locked, and `unfold spaceLeft` followed by `omega` is stuck on it.
Classify the stuck attempt as shipped (`unfold spaceLeft` then `omega`, no induction), not your
repair.

## Required interface

| File | Namespace | Name | Statement or type | You |
|---|---|---|---|---|
| `Garage.lean` | `Garage` | `admitCar` | `(cars capacity : Nat) : Nat`, the teammate's version in its doc comment | write it in `s1` |
| `Garage.lean` | `Garage` | `spaceLeft` | `(cars capacity : Nat) : Nat := capacity - cars` (supplied) | read |
| `Garage.lean` | `Garage` | `admitMany` | `(capacity : Nat) : Nat → Nat` (supplied) | read |
| `Garage.lean` | `Garage` | `admitCar_le` | `(cars capacity : Nat) (h : cars ≤ capacity) : admitCar cars capacity ≤ capacity` | prove |
| `Garage.lean` | `Garage` | `admitCar_room` | `(cars capacity : Nat) (h : cars < capacity) : admitCar cars capacity = cars + 1` | prove |
| `Garage.lean` | `Garage` | `space_claim` | `∀ cars capacity : Nat, spaceLeft cars capacity + cars = capacity` | prove this or the next, not both |
| `Garage.lean` | `Garage` | `space_claim_neg` | `¬ ∀ cars capacity : Nat, spaceLeft cars capacity + cars = capacity` | prove this or the one above |
| `Garage.lean` | `Garage` | `spaceSpec` | `(f : Nat → Nat → Nat) : Prop`, of the form `∀ x : Nat × Nat, …` with `x.1` the cars and `x.2` the capacity | write the body |
| `Garage.lean` | `Garage` | `spaceSpec_ref` | `spaceSpec spaceLeft` | prove |
| `ANSWERS.toml` | | `part1`, `part2`, `part3` | one letter each: `a`, `b`, `c` or `d` | write |
| `Garage.lean` | `Garage` | `admitMany_fill` | `(capacity n : Nat) : spaceLeft (admitMany capacity n) capacity + admitMany capacity n = capacity` | prove |

Mutation: `spaceSpec` is decided on hidden `(cars, capacity)` pairs of type `Nat × Nat`. It may
use `+`, `≤`, `<`, `=`, `x.1`, `x.2`, numerals and the logic of chapters 03 to 06. It may not
name `spaceLeft`: say what the result must satisfy, not how to compute it.

Axioms: the standard list (`propext`, `Quot.sound`, `Classical.choice`).

Tactic policy: what the course has introduced by lesson 11-03 on every path through it, for
example `intro`, `unfold`, `show`, `have`, `by_cases`, `rw`, `induction … with`, `rcases`,
`exact`, `omega` and `decide`; not `split`, `grind`, `simpa` or `rw … at`. Library lemmas you
find with the tools of 11-03 are allowed. `-` is refused in every region you write, proofs
included: to work with `spaceLeft`, write `unfold spaceLeft` and let `omega` read the
subtraction, instead of writing `-` yourself (in a `show`, for example).

## What the grader checks

`./prove check --gate 11` grades `Garage.lean` and `ANSWERS.toml` together. A pass means your
proofs were checked by the kernel against the locked statements, and in detail:

- The six theorems are locked, and `spaceLeft` and `admitMany` stay as supplied. Your regions
  are `s1`, `s2`, the GAPs and `helpers`. Of `space_claim` and `space_claim_neg`, exactly one
  must be proved, and the other keeps its GAP marker.
- Your letters in `ANSWERS.toml` match the protected answers.
- No `sorry` remains, and every proof stays within the standard axioms.
- Your `admitCar` is checked against both promises and against hidden evaluations, including a
  full garage and an over-full one. A function that proves `admitCar_le` by never letting a car in
  fails `admitCar_room`.
- Mutation: `spaceSpec` is proved for `spaceLeft` and is false for every wrong version the course
  wrote by hand and every systematic one the reference statement rejects. A wrong version your
  statement accepts is named by its author's one-line description.
- Hidden witnesses apply `admitCar_le` and `admitCar_room` to concrete garages, so their hypotheses can
  hold.
- In a gate, `axiom`, `set_option`, `native_decide` and the other constructs of AUTHORING §7.9
  are refused in your regions.

How much to trust a local pass: the statement lock, the axiom list, the definition check and the
kernel replay are hard to fake. The tactic policy and the banned-construct check are honour-system
level for a learner who owns the files, because you can edit anything on your machine. Local runs
are not a sandbox: elaborating a Lean file runs code. The sandboxed rung, `lake comparator`, runs through `./prove check --sandbox` on a Linux host with unprivileged user namespaces, and otherwise in CI (lesson 12-05).

The paper item for this gate is `PAPER.md`; its rubric is "11-gate paper rubric" in
`chapters/11-stuck/HINTS.md`. If the gate fails, read which check and which theorem the report
names; for most checks it also names a lesson to revisit. Retake on the twin
(`./prove check --gate 11 --twin`) after at least a day.
On the math lens you may take the twin first; the primary is then your retake.

Done when: `./prove check --gate 11` prints "goal met: pass" for `Garage.lean` and "goal met" for
`ANSWERS.toml`.
