---
id: 31-gate-twin
tier: twin
minutes: 60
lesson: 31-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

# Gate 31 twin: four facts in ℚ, and an oversold shelf

## Requirement

Part A. Four facts about natural numbers, read in `ℚ`. A Pythagorean triple scaled by any
rational `q` is a triple in `ℚ` (`scaled_triple_rat`). The number of pairs among `n` things,
`n * (n - 1) / 2`, computed in `ℕ` and then cast, equals the same formula computed in `ℚ`, for
every `n`, 0 included (`pairs_rat`). For `b ≤ a`, the square of the gap `a - b` expands as in
school algebra, read in `ℚ` (`gap_sq_rat`). And the two-square inequality in `ℚ`: a product of two
natural numbers is at most the mean of their squares (`amgm_rat`). Each proof must say where a
cast passes through an operation, and what that step needs.

Part B. A teammate shipped `stock_short`: if the remaining stock `stock - sold` is negative, more
units were sold than were in stock. The subtraction happens in `ℕ` and only its result is cast to
`ℚ`, so the theorem says nothing. First prove that the shipped hypothesis can never hold
(`stock_vacuous`). Then write what the teammate meant: `Oversold stock sold`, "more units were sold
than were in stock" (GAP `s1`). Below it, the file states theorems whose answers you know (9 sold
from 7 is oversold, and 40 from 0; 7 from 9 is not, nor 6 from 6, nor 0 from 5; `2k + 1` sold from
`k` always is, and `k` sold from `k + d` never is; oversold means `stock < sold`), and you prove
them about your definition. A definition that says something else makes one of them false. Write it
for every stock and sale; it may not list the pairs the theorems name.

Stage III: the file supplies every statement and the type of `Oversold`; you write its body, any
helpers, and every proof. `Nat` in its header is `ℕ`.

## Required interface

| File | Namespace | Name | Statement or type | You |
|---|---|---|---|---|
| `CastGateTwin.lean` | `CastGateTwin` | `Oversold` | `(stock sold : Nat) : Prop` | write the body (`s1`) |
| `CastGateTwin.lean` | `CastGateTwin` | `scaled_triple_rat` | `(a b c : ℕ) (q : ℚ) (h : a ^ 2 + b ^ 2 = c ^ 2) : (q * a) ^ 2 + (q * b) ^ 2 = (q * c) ^ 2` | prove |
| `CastGateTwin.lean` | `CastGateTwin` | `pairs_rat` | `(n : ℕ) : ((n * (n - 1) / 2 : ℕ) : ℚ) = (n : ℚ) * ((n : ℚ) - 1) / 2` | prove |
| `CastGateTwin.lean` | `CastGateTwin` | `gap_sq_rat` | `(a b : ℕ) (h : b ≤ a) : ((a - b : ℕ) : ℚ) ^ 2 = (a : ℚ) ^ 2 - 2 * a * b + (b : ℚ) ^ 2` | prove |
| `CastGateTwin.lean` | `CastGateTwin` | `amgm_rat` | `(m n : ℕ) : ((m * n : ℕ) : ℚ) ≤ ((m * m + n * n : ℕ) : ℚ) / 2` | prove |
| `CastGateTwin.lean` | `CastGateTwin` | `stock_short` | `(stock sold : ℕ) (h : ((stock - sold : ℕ) : ℚ) < 0) : stock < sold` | supplied, not graded |
| `CastGateTwin.lean` | `CastGateTwin` | `stock_vacuous` | `¬ ∃ stock sold : ℕ, ((stock - sold : ℕ) : ℚ) < 0` | prove |
| `CastGateTwin.lean` | `CastGateTwin` | `stock_repaired` | `(stock sold : ℕ) (h : Oversold stock sold) : stock < sold` | prove (kill) |
| `CastGateTwin.lean` | `CastGateTwin` | `holds_ref`, `holds_ref2` | `Oversold 7 9`, `Oversold 0 40` | prove (kill) |
| `CastGateTwin.lean` | `CastGateTwin` | `kills_m1`, `kills_m2`, `kills_m3` | `¬ Oversold 9 7`, `¬ Oversold 6 6`, `¬ Oversold 5 0` | prove (kill) |
| `CastGateTwin.lean` | `CastGateTwin` | `holds_family` | `(k : ℕ) : Oversold k (2 * k + 1)` | prove (kill) |
| `CastGateTwin.lean` | `CastGateTwin` | `kills_family` | `(k d : ℕ) : ¬ Oversold (k + d) k` | prove (kill) |

Readings: `↑` is "cast" (lesson 31-02); `^` is "to the power"; `≠` is "is not equal to".

Vocabulary: the body of `Oversold` may use the cast `Nat.cast` (written as a type ascription such
as `(stock : ℚ)`), the type `ℚ`, numerals, `=`, `≠`, the arithmetic and order symbols (`+`, `-`,
`*`, `<`, `≤`) and the logic of chapters 03 to 06. You may also write it in `ℕ` alone, with no
cast.

## What the grader checks

`./prove check --gate 31 --twin` grades the file. A pass means your proofs were checked by the
kernel against the locked statements, and in detail:

- Every theorem in the table is locked: it must exist with exactly the statement above. Your
  regions are `s1`, `helpers` and the GAPs inside the proofs. `stock_short` stays as shipped.
- No `sorry` remains, and every proof uses only the standard axioms (`propext`,
  `Classical.choice`, `Quot.sound`).
- Vocabulary: the body of `Oversold` uses only what is listed above.
- The kills: the eight theorems about `Oversold` must be proved. A definition that is always true
  fails `kills_m1`; one that is always false fails `holds_ref`; one that lists the named pairs
  fails `holds_family`; the shipped hypothesis fails `holds_ref`.
- Hidden checks apply each part at concrete numbers (the triples 3, 4, 5 scaled by `1 / 2` and 8,
  15, 17 scaled by 3; the pairs formula at 0 and 5; the two-square inequality at 3 and 4), and
  Part B at pairs no theorem in the file names, both oversold and sold exactly to the stock.
  Hidden witnesses show that the hypotheses of `scaled_triple_rat`, `gap_sq_rat` and
  `stock_repaired` can hold, and that your definition holds somewhere.
- The tactic policy of lesson 31-05, as in the primary gate: what the course has introduced by
  then on every math path; library names are allowed, and finding them is part of the task.
  `decide` does not evaluate `ℚ` arithmetic (lesson 31-01); `norm_num` does. In `stock_vacuous`,
  `simp`, `simp_all` and `norm_num` are refused. Today's check refuses `^` in a line you write,
  although the statements use it; you can prove every statement without typing `^`.
- In a gate, `axiom`, `set_option`, `native_decide` and the other constructs of AUTHORING §7.9 are
  refused in your regions.

How much a local pass is worth, and what a sandboxed check would add, is lesson 12-05's trust
ladder; nothing about it is special to this gate.

The paper item is `PAPER.md` in this folder; its rubric is "31-gate-twin paper rubric" in
`math/chapters/31-numbers-and-casts/HINTS.md`.

Done when: `./prove check --gate 31 --twin` prints "goal met: pass".
