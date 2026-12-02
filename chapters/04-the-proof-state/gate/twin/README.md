---
id: 04-gate-twin
tier: twin
minutes: 40
lesson: 04-06
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

# Gate 04 twin: divisor facts

## Requirement

The same six kinds of proof as Gate 04, over the divisors of natural numbers. `a ∣ b` is read
"a divides b" and typed `\mid` (a different character from the ASCII bar `|`); on `Nat` it means
`b = a * k` for some natural number `k` (`chapters/04-the-proof-state/demos/DvdMeaning.lean`).
`a b c d e : Nat` are natural numbers. The library facts of chapter 04 are available, with their
`#check` cards in `chapters/04-the-proof-state/demos/LibraryCards.lean`: `Nat.dvd_refl a : a ∣ a`
(every number divides itself), `Nat.dvd_trans` (from `a ∣ b` and `b ∣ c`, `a ∣ c`),
`Nat.le_of_dvd` (a divisor of a positive number is at most it), `Nat.pos_of_dvd_of_pos` (a
divisor of a positive number is positive), `Nat.dvd_add` (a common divisor divides a sum) and
`Nat.dvd_antisymm` (two numbers that divide each other are equal). Lean fills in the numbers each
fact is about.

Prove six statements: close the goals of a split (lesson 04-02); work backward from an equation,
with a hypothesis that carries divisibility from one number to another (04-03); use the supplied
fact `hsum` in both halves of a pair (04-04); write a term (04-05); and the two
read-the-proof-state items, where a teammate got stuck. The first moves of the first three proofs
and the helper name are supplied; the GAP comments of `DivisorFacts.lean` say what each region is
for. No line you write needs `+`.

## Required interface

| File | Namespace | Name | Statement | Axioms |
|---|---|---|---|---|
| `DivisorFacts.lean` | `DivisorFacts` | `refl_and_bounds` | `(a b c : Nat) (hc : 0 < c) (hab : a ∣ b) (hbc : b ∣ c) : a ∣ a ∧ a ≤ c ∧ b ≤ c` | standard |
| `DivisorFacts.lean` | `DivisorFacts` | `eq_backward` | `(a b c : Nat) (hcarry : a ∣ c → c ∣ a) : a ∣ b → b ∣ c → a = c` | standard |
| `DivisorFacts.lean` | `DivisorFacts` | `sum_forward` | `(d a b c : Nat) (hpos : 0 < a + b + c) (hda : d ∣ a) (hdb : d ∣ b) (hdc : d ∣ c) : d ∣ a + b + c ∧ d ≤ a + b + c` | standard |
| `DivisorFacts.lean` | `DivisorFacts` | `mutual_term` | `(a b : Nat) (hb : 0 < b) (hab : a ∣ b) (hba : b ∣ a) : 0 < a ∧ a = b` | standard |
| `DivisorFacts.lean` | `DivisorFacts` | `dvd_sum_now` | `(a b c d : Nat) (hab : a ∣ b) (hb : b ∣ c + d) : a ∣ c + d` | standard |
| `DivisorFacts.lean` | `DivisorFacts` | `dvd_end_now` | `(a b c d e : Nat) (hab : a ∣ b) (hbc : b ∣ c) (hcd : c ∣ d) (hed : e ∣ d) : a ∣ d` | standard |

Axioms, witnesses and the tactic policy are as in Gate 04 (`chapters/04-the-proof-state/gate/README.md`),
with the library facts above. The witnesses apply each theorem to concrete numbers and prove every
hypothesis there with `decide`.

## The two read-the-proof-state items

- `chapters/04-the-proof-state/demos/TwinStuckApply.lean` (for `dvd_sum_now`): the teammate starts
  with `apply Nat.dvd_add`, the sum rule "if `a ∣ b` and `a ∣ c`, then `a ∣ b + c`".
- `chapters/04-the-proof-state/demos/TwinStuckSuffices.lean` (for `dvd_end_now`): the teammate
  starts with `suffices hae : a ∣ e by exact Nat.dvd_trans hae hed`.

For each one:

1. Step through it in the editor, or run `./prove goals <file>`.
2. Find the first step after which some open goal can no longer be proved. To be sure, give
   numbers that make every hypothesis true and that goal false.
3. In `NOTES.md`, under "04-gate-twin", name that step and the missing fact; grade yourself
   against "04-gate read-the-state rubric" in `HINTS.md`.
4. Prove `dvd_sum_now` and `dvd_end_now` without that step. Your proof of `dvd_end_now` may leave
   `hed` unused: it belongs to the route that gets stuck. The one unused-variable warning for `hed`
   in a passing twin is expected; lesson 12-02 explains when such a warning matters.

## What the grader checks

The same checks as Gate 04. The supplied splits fix the structure of `refl_and_bounds` and
`sum_forward`; which moves you use in `eq_backward`, and whether `mutual_term` is a term, are on
your honour, as "What is graded, and what is on your honour" in
`chapters/04-the-proof-state/gate/README.md` explains.

The paper item is `PAPER.md` in this folder; its rubric is "04-gate-twin paper rubric" in
`chapters/04-the-proof-state/HINTS.md`.

Done when: `./prove check --gate 04 --twin` prints "goal met: pass".
