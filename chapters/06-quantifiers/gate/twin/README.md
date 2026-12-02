---
id: 06-gate-twin
tier: twin
minutes: 40
lesson: 06-06
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

# Gate 06 twin: four more claims about numbers

## Requirement

Four claims about natural numbers, each with two quantifiers in a row. They test the moves of the
primary gate with other bodies and another arrangement of true and false:

1. Every natural number divides some number below it.
2. Every natural number has a level: a number at most it and at least it.
3. Some natural number, subtracted from any natural number, leaves it unchanged.
4. One natural number is a level of every natural number: at most each, and at least each.

Each claim comes with its negation, so each pair holds one true statement and one false one.
For each pair, decide which statement is true, prove it, and leave the other one as shipped.

Do not decide by the shape of the statement: the order of the quantifiers does not tell you which
is true (lesson 06-05). Play each one as a game. For a claim that starts with `∀`, your opponent
picks; for one that starts with `∃`, you do, and a value picked second may be written in terms of
the value picked first. `Nat` stops at `0` going down. `a ∣ b` means `b = a * c` for some `c`
(06-03). `rfl` closes an equation when both sides compute to the same value, and `+`, `-` and `*`
on `Nat` compute by recursion on their second argument (06-04).

To prove an `∃`, name a witness and prove the property for it (06-04). To refute a claim, assume
it, apply it to a value you choose, and reach a contradiction (06-06). When several values break a
claim, pick one whose contradiction you can reach with the lemmas you have; when a claim fails at
only one value, small tests that start at 1 will not find it.

This is a stage I gate: the statements and the pairs are supplied. You write the proof bodies.

## Required interface

Prove exactly one statement of each pair, and leave the other one's GAP marker in place.

| File | Namespace | Pair | Claim | Negation |
|---|---|---|---|---|
| `NatClaims.lean` | `NatClaims` | 1 | `divides_below : ∀ n : Nat, ∃ m : Nat, n ∣ m ∧ m < n` | `divides_below_neg : ¬ ∀ n : Nat, ∃ m : Nat, n ∣ m ∧ m < n` |
| `NatClaims.lean` | `NatClaims` | 2 | `level_for_each : ∀ n : Nat, ∃ m : Nat, m ≤ n ∧ n ≤ m` | `level_for_each_neg : ¬ ∀ n : Nat, ∃ m : Nat, m ≤ n ∧ n ≤ m` |
| `NatClaims.lean` | `NatClaims` | 3 | `subtracts_nothing : ∃ m : Nat, ∀ n : Nat, n - m = n` | `subtracts_nothing_neg : ¬ ∃ m : Nat, ∀ n : Nat, n - m = n` |
| `NatClaims.lean` | `NatClaims` | 4 | `one_level_for_all : ∃ m : Nat, ∀ n : Nat, m ≤ n ∧ n ≤ m` | `one_level_for_all_neg : ¬ ∃ m : Nat, ∀ n : Nat, m ≤ n ∧ n ≤ m` |

Axioms: every statement is held to the constructive list (`propext` and `Quot.sound`, no
`Classical.choice`), as in the primary gate.

Witness: none. No statement has hypotheses; each is a closed claim to prove or refute.

Tactic policy: the tactics, constructs and lemmas of the primary gate, at lesson 06-06 on every
path: `intro`, `rintro`, `obtain`, `exact`, `apply`, `exists`, `refine`, `rfl`, `decide` on a
statement with no free variable, `absurd`, `⟨w, h⟩`, `Nat.le_refl`, `Nat.le_trans`,
`Nat.not_lt_zero`, `Nat.lt_irrefl`, `Nat.lt_trans`, `Nat.dvd_refl`, `Nat.dvd_trans` and the rest
of chapters 03 to 06. No `omega`, `rw` or `simp` (chapters 07 and 10), no Mathlib tactics, and no
library lemma the course has not introduced.

## What the grader checks

`./prove check --gate 06 --twin` grades the file. A pass means the proofs were checked by the
kernel against the locked statement, and in detail:

- Each statement is locked: all eight theorems must exist with exactly the statements above. Only
  the proof bodies inside the GAP regions are yours.
- Each pair is finished when exactly one of its two statements has no GAP marker and passes every
  check. If you answer both, the report names the one that cannot be proved and asks you to
  restore its marker.
- No `sorry` remains in a statement you answered, and its axiom list is within the constructive
  list.
- The tactic policy of lesson 06-06: a tactic, construct or library lemma the course has not
  introduced by then is refused in your regions.
- Hidden checks use your true statements, at concrete values and at every value, and use your
  refutations against stronger claims.
- In a gate, `axiom`, `set_option`, `macro` and the other constructs of AUTHORING §7.9 are refused
  in your regions.

How much to trust a local pass: the statement lock, the axiom list, the definition check and the
kernel replay are hard to fake. The tactic policy and the banned-construct check are honour-system
level for a learner who owns the files. Local runs are not a sandbox: elaborating a Lean file runs
code. The course plans a sandboxed rung, `lake comparator`, through `./prove check --sandbox` and a
CI job; both are still being brought up, and until they land no sandboxed verdict is in force
(lesson 12-05).

The paper item is `PAPER.md` in this folder; its rubric is "06-gate-twin paper rubric" in
`chapters/06-quantifiers/HINTS.md`.

Done when: `./prove check --gate 06 --twin` prints "goal met: pass".
