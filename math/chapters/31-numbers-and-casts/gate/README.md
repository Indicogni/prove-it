---
id: 31-gate
tier: gate
minutes: 60
lesson: 31-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

# Gate 31: four facts across casts, and a statement to repair

## Requirement

Part A. Four facts about natural numbers. A Pythagorean triple scaled by `k` is again a triple,
read in `ℝ` (`scaled_triple`). The triangle number `n * (n + 1) / 2`, computed in `ℕ` and then
cast, equals the same formula computed in `ℚ` (`triangle_rat`). For `b ≤ a`, the square of the gap
`a - b` expands as in school algebra, read in `ℤ` (`gap_sq`). And the two-square inequality of
lesson 31-05 holds for natural numbers: `2mn ≤ m² + n²` (`two_mul_le_nat`). Three of the facts
cross a cast; each of those proofs must say where the cast passes through an operation and what
that step needs. The fourth is stated in `ℕ` with no cast: choose the type to prove it in.

Part B. A teammate shipped `shortfall_refused`: if the balance `paid - fee` is negative, the
payment falls short of the fee. The subtraction happens in `ℕ` and only its result is cast to `ℚ`,
so the theorem says nothing. First prove that the shipped hypothesis can never hold
(`shipped_vacuous`). Then write what the teammate meant:
`Shortfall paid fee`, "the payment falls short of the fee" (GAP `s1`). Below it, the file states
theorems whose answers you know (3 falls short of 5, and 0 of 250; 5 does not fall short of 3, nor
4 of 4, nor 7 of 0; `k` always falls short of `k + 1`, and `k + d` never falls short of `k`; a
shortfall means `paid < fee`), and you prove them about your definition. A definition that says
something else makes one of them false. Write it for every payment and fee; it may not list the
pairs the theorems name.

Stage III: the file supplies every statement and the type of `Shortfall`; you write its body, any
helpers, and every proof. `Nat` in its header is `ℕ`.

## Required interface

| File | Namespace | Name | Statement or type | You |
|---|---|---|---|---|
| `CastGate.lean` | `CastGate` | `Shortfall` | `(paid fee : Nat) : Prop` | write the body (`s1`) |
| `CastGate.lean` | `CastGate` | `scaled_triple` | `(a b c k : ℕ) (h : a ^ 2 + b ^ 2 = c ^ 2) : ((k * a : ℕ) : ℝ) ^ 2 + ((k * b : ℕ) : ℝ) ^ 2 = ((k * c : ℕ) : ℝ) ^ 2` | prove |
| `CastGate.lean` | `CastGate` | `triangle_rat` | `(n : ℕ) : ((n * (n + 1) / 2 : ℕ) : ℚ) = (n : ℚ) * (n + 1) / 2` | prove |
| `CastGate.lean` | `CastGate` | `gap_sq` | `(a b : ℕ) (h : b ≤ a) : ((a - b : ℕ) : ℤ) ^ 2 = (a : ℤ) ^ 2 - 2 * a * b + (b : ℤ) ^ 2` | prove |
| `CastGate.lean` | `CastGate` | `two_mul_le_nat` | `(m n : ℕ) : 2 * (m * n) ≤ m * m + n * n` | prove |
| `CastGate.lean` | `CastGate` | `shortfall_refused` | `(paid fee : ℕ) (h : ((paid - fee : ℕ) : ℚ) < 0) : paid < fee` | supplied, not graded |
| `CastGate.lean` | `CastGate` | `shipped_vacuous` | `¬ ∃ paid fee : ℕ, ((paid - fee : ℕ) : ℚ) < 0` | prove |
| `CastGate.lean` | `CastGate` | `repaired` | `(paid fee : ℕ) (h : Shortfall paid fee) : paid < fee` | prove (kill) |
| `CastGate.lean` | `CastGate` | `holds_ref`, `holds_ref2` | `Shortfall 3 5`, `Shortfall 0 250` | prove (kill) |
| `CastGate.lean` | `CastGate` | `kills_m1`, `kills_m2`, `kills_m3` | `¬ Shortfall 5 3`, `¬ Shortfall 4 4`, `¬ Shortfall 7 0` | prove (kill) |
| `CastGate.lean` | `CastGate` | `holds_family` | `(k : ℕ) : Shortfall k (k + 1)` | prove (kill) |
| `CastGate.lean` | `CastGate` | `kills_family` | `(k d : ℕ) : ¬ Shortfall (k + d) k` | prove (kill) |

Readings: `↑` is "cast" (lesson 31-02); `^` is "to the power"; `ℕ`, `ℤ`, `ℚ`, `ℝ` are the natural,
integer, rational and real numbers (lesson 31-01).

Vocabulary: the body of `Shortfall` may use the cast `Nat.cast` (written as a type ascription such
as `(paid : ℚ)` or `(paid : ℤ)`), the types `ℚ` and `ℤ`, numerals, `=`, `≠`, the arithmetic and
order symbols (`+`, `-`, `*`, `<`, `≤`) and the logic of chapters 03 to 06. You may also write it
in `ℕ` alone, with no cast.

## What the grader checks

`./prove check --gate 31` grades the file. A pass means your proofs were checked by the kernel
against the locked statements, and in detail:

- Every theorem in the table is locked: it must exist with exactly the statement above. Your
  regions are `s1`, `helpers` and the GAPs inside the proofs. `shortfall_refused` stays as
  shipped.
- No `sorry` remains, and every proof uses only the standard axioms (`propext`,
  `Classical.choice`, `Quot.sound`).
- Vocabulary: the body of `Shortfall` uses only what is listed above.
- The kills: the eight theorems about `Shortfall` must be proved. A definition that is always true
  fails `kills_m1`; one that is always false fails `holds_ref`; one that lists the named pairs
  fails `holds_family`; the shipped hypothesis fails `holds_ref`.
- Hidden checks apply each part at concrete numbers (the triples 3, 4, 5 and 5, 12, 13, scaled;
  the triangle numbers at 0 and 4; the gap at 5 and 2; the two-square inequality at 3 and 4), and
  Part B at pairs no theorem in the file names, both a shortfall and a payment of the fee exactly.
  Hidden witnesses show that the hypotheses of `scaled_triple`, `gap_sq` and `repaired` can hold,
  and that your definition holds somewhere.
- The tactic policy of lesson 31-05: what the course has introduced by then on every math path,
  including the cast tactics of 31-02, the algebra tactics of 31-03 to 31-05, `omega`, `decide`
  and `unfold`. Library names are allowed, since finding the Mathlib lemmas you need is part of the
  task (`exact?` helps while you work). `grind` is not on the policy: lesson 10-03 is not on every
  math path. In `shipped_vacuous`, `simp`, `simp_all` and `norm_num` are refused: they close it
  without the cast or nonnegativity step it asks for. Today's check also refuses `^` in a line you
  write, although the statements use it; you can prove every statement without typing `^`, and
  helpers you add must avoid it too.
- In a gate, `axiom`, `set_option`, `native_decide` and the other constructs of AUTHORING §7.9 are
  refused in your regions.

How much a local pass is worth, and what a sandboxed check would add, is lesson 12-05's trust
ladder; nothing about it is special to this gate.

The paper item for this gate is `PAPER.md`; its rubric is "31-gate paper rubric" in
`math/chapters/31-numbers-and-casts/HINTS.md`. If the gate fails, read which check and which
theorem the report names; for most checks it also names a lesson to revisit. Retake on the twin
(`./prove check --gate 31 --twin`) after at least a day.

Done when: `./prove check --gate 31` prints "goal met: pass".
