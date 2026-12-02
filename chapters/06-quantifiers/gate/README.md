---
id: 06-gate
tier: gate
minutes: 40
lesson: 06-06
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

# Gate 06: prove or refute

## Requirement

Four claims about natural numbers, each with two quantifiers in a row:

1. Every natural number has a partner: a number that it divides and that divides it.
2. Some natural number, added to any natural number, leaves it unchanged.
3. Below every natural number there is a number greater than 5.
4. One natural number is a partner of every natural number: each divides it, and it divides each.

Each claim comes with its negation, so each pair holds one true statement and one false one.
Nobody tells you which. For each pair, decide which statement is true, prove it, and leave the
other one as shipped. A false statement cannot be proved, so leaving it alone is part of the
answer, not a gap in it.

Do not decide by the shape of the statement. The order of the quantifiers changes what a claim
says (lesson 06-05), but it does not tell you whether the claim is true. Read each one as a game:
who picks first, and what does the other side have to answer? A value picked second may be
written in terms of the value picked first. Then look at the domain: `Nat` stops at `0` going
down and has no largest number. `a ∣ b` means `b = a * c` for some `c` (06-03). `rfl` closes an
equation when both sides compute to the same value, and `+` and `*` on `Nat` compute by recursion
on their second argument (06-04).

To prove an `∃`, name a witness and prove the property for it (06-04); the witness may use any
name already in the context (06-05). To prove a `∀`, introduce an arbitrary value (06-01). To
refute a claim, prove its negation: assume the claim, apply it to a value you choose, open the
box that comes back, and reach a contradiction (06-06). When several values break a claim, pick
one whose contradiction you can reach with the lemmas you have.

This is a stage I gate: the statements and the pairs are supplied. You write the proof bodies.

## Required interface

Prove exactly one statement of each pair, and leave the other one's GAP marker in place.

| File | Namespace | Pair | Claim | Negation |
|---|---|---|---|---|
| `Alternations.lean` | `Alternations` | 1 | `partner_for_each : ∀ n : Nat, ∃ m : Nat, n ∣ m ∧ m ∣ n` | `partner_for_each_neg : ¬ ∀ n : Nat, ∃ m : Nat, n ∣ m ∧ m ∣ n` |
| `Alternations.lean` | `Alternations` | 2 | `adds_nothing : ∃ m : Nat, ∀ n : Nat, n + m = n` | `adds_nothing_neg : ¬ ∃ m : Nat, ∀ n : Nat, n + m = n` |
| `Alternations.lean` | `Alternations` | 3 | `below_and_above_five : ∀ n : Nat, ∃ m : Nat, m < n ∧ 5 < m` | `below_and_above_five_neg : ¬ ∀ n : Nat, ∃ m : Nat, m < n ∧ 5 < m` |
| `Alternations.lean` | `Alternations` | 4 | `one_partner_for_all : ∃ m : Nat, ∀ n : Nat, n ∣ m ∧ m ∣ n` | `one_partner_for_all_neg : ¬ ∃ m : Nat, ∀ n : Nat, n ∣ m ∧ m ∣ n` |

Axioms: every statement is held to the constructive list (`propext` and `Quot.sound`, no
`Classical.choice`). The honest proof of each true statement needs no classical step: a refutation
here applies the assumed claim to a value you pick, and never has to pull a counterexample out of a
`¬ ∀`. `decide` on a closed divisibility fact lists `propext`, which the list allows. A proof by
contradiction (`Classical.byContradiction`, 05-06) is refused.

Witness: none. No statement has hypotheses; each is a closed claim to prove or refute.

Tactic policy: the tactics and constructs of chapters 03 to 06, at lesson 06-06 on every path, for
example `intro`, `rintro`, `obtain`, `rcases`, `cases`, `exact`, `apply`, `exists`, `refine`,
`constructor`, `specialize`, `case`, `rfl`, `decide` on a statement with no free variable,
`absurd`, and the terms `⟨w, h⟩`, `Nat.le_refl`, `Nat.le_trans`, `Nat.not_lt_zero`,
`Nat.lt_irrefl`, `Nat.lt_trans`, `Nat.dvd_refl` and `Nat.dvd_trans`. No `omega`, `rw` or `simp`
(they come in chapters 07 and 10), no Mathlib tactics (none are available in this core file), and
no library lemma the course has not introduced.

## What the grader checks

`./prove check --gate 06` grades the file. A pass means the proofs were checked by the kernel
against the locked statement, and in detail:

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
level for a learner who owns the files, because you can edit anything on your machine. Local runs
are not a sandbox: elaborating a Lean file runs code. The course plans a sandboxed rung,
`lake comparator`, through `./prove check --sandbox` and a CI job; both are still being brought up,
and until they land no sandboxed verdict is in force (lesson 12-05).

The paper item for this gate is `PAPER.md`; its rubric is "06-gate paper rubric" in
`chapters/06-quantifiers/HINTS.md`. If the gate fails, read which check and which theorem the
report names; for most checks it also names a lesson to revisit. Retake on the twin
(`./prove check --gate 06 --twin`) after at least a day.

Done when: `./prove check --gate 06` prints "goal met: pass".
