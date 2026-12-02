---
id: 33-gate-twin
tier: twin
minutes: 60
lesson: 33-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

# Gate 33 twin: a prime in a range, squares mod 8, and a greatest common divisor

## Requirement

Part A. For every natural number `n` there is a prime `p` with `n < p` and `p ≤ n! + 1`. Prove
both bounds with your own argument. The file imports three modules, and the library's own
infinitude theorem is not among what they contain. Finding the library facts you need about
factorials and smallest factors is part of the task: `exact?` and `apply?` are allowed.

Part B. A sum of three squares never leaves remainder 7 after division by 8. The file states it in
two steps: a square leaves remainder 0, 1 or 4 (`sq_mod_eight`), then the claim
(`sum_three_sq_ne`). Prove both.

Part C. `d` is a *greatest common divisor* of `a` and `b` when `d` divides `a` and `b`, and every
common divisor of `a` and `b` divides `d`. Write this definition as `IsGcd` (GAP `s1`). Below it,
the file states theorems whose answers you know (18 is one for 252 and 198, and 0 is one for 0
and 0; 6, 36 and 0 are not one for 252 and 198; 1 is one for a number and one more than any multiple of it; 1 is never one
for two even numbers two apart; two of them for the same pair are equal), and you prove them about
your definition. A definition that says something else makes one of them false. Write it for every
triple; it may not list the triples the theorems name.

This is a stage III twin: the file supplies every statement and the type of `IsGcd`. You write its
body, any helpers, and every proof. `ℕ` and `Nat` are the same type; the file writes `Nat` in the
header of `IsGcd`, and Lean prints `ℕ`.

## Required interface

| File | Namespace | Name | Statement or type | You |
|---|---|---|---|---|
| `PrimesAndResiduesTwin.lean` | `PrimesAndResiduesTwin` | `IsGcd` | `(d a b : Nat) : Prop` | write the body (`s1`) |
| `PrimesAndResiduesTwin.lean` | `PrimesAndResiduesTwin` | `exists_prime_between` | `(n : ℕ) : ∃ p, Nat.Prime p ∧ n < p ∧ p ≤ Nat.factorial n + 1` | prove |
| `PrimesAndResiduesTwin.lean` | `PrimesAndResiduesTwin` | `sq_mod_eight` | `(a : ℕ) : a ^ 2 % 8 = 0 ∨ a ^ 2 % 8 = 1 ∨ a ^ 2 % 8 = 4` | prove |
| `PrimesAndResiduesTwin.lean` | `PrimesAndResiduesTwin` | `sum_three_sq_ne` | `(a b c : ℕ) : (a ^ 2 + b ^ 2 + c ^ 2) % 8 ≠ 7` | prove |
| `PrimesAndResiduesTwin.lean` | `PrimesAndResiduesTwin` | `holds_ref`, `holds_ref2` | `IsGcd 18 252 198`, `IsGcd 0 0 0` | prove (kill) |
| `PrimesAndResiduesTwin.lean` | `PrimesAndResiduesTwin` | `kills_m1`, `kills_m2`, `kills_m3` | `¬ IsGcd 6 252 198`, `¬ IsGcd 36 252 198`, `¬ IsGcd 0 252 198` | prove (kill) |
| `PrimesAndResiduesTwin.lean` | `PrimesAndResiduesTwin` | `holds_family` | `(n k : ℕ) : IsGcd 1 n (n * k + 1)` | prove (kill) |
| `PrimesAndResiduesTwin.lean` | `PrimesAndResiduesTwin` | `kills_family` | `(n : ℕ) : ¬ IsGcd 1 (2 * n + 2) (2 * n + 4)` | prove (kill) |
| `PrimesAndResiduesTwin.lean` | `PrimesAndResiduesTwin` | `unique` | `(d e a b : ℕ) (hd : IsGcd d a b) (he : IsGcd e a b) : d = e` | prove (kill) |

Readings: `∣` is "divides" (typed `\mid`, never the bar `|`); `%` is "mod", the remainder;
`Nat.factorial n` is `n!`, which Lean prints as `n.factorial`; `Nat.minFac n` is "the smallest
factor of `n` above one".

Vocabulary: the body of `IsGcd` may use `∣`, numerals, `=`, `≠`, the arithmetic and order symbols
(`+`, `-`, `*`, `/`, `%`, `<`, `≤`) and the logic of chapters 03 to 06 (`∧`, `∨`, `¬`, `→`, `∃`,
`∀`). `Nat.gcd` is refused: write what a greatest common divisor is, not the function that
computes one. Your proofs may use `Nat.gcd` and its lemmas.

Imports: the same three modules as the gate, and no others: `Mathlib.Data.Nat.Prime.Basic`,
`Mathlib.Data.Nat.Factorial.Basic` and `Mathlib.Tactic.IntervalCases`. They bring
`interval_cases`, `omega`, `decide`, `norm_num` and the search tactics; `ring` and `linarith` are
declared in modules the file does not import (`demos/GateImports.lean`). Under these imports the
library's infinitude results do not exist, and the grader asserts it.

Tactic policy: what the course has introduced by lesson 33-05 on every math path, including
`by_contra`, `push Not`, `obtain`, `refine`, `omega`, `decide`, `interval_cases`, `norm_num`,
`unfold` and the search tactics. `grind`, `simpa`, `native_decide` and `decide +kernel` are not on
it. In this chapter the checker does not yet accept `^` in lines you type; the statements already
contain every power you need, and the square steps of part B are stated for you (`sq_mod_eight`).
When you need a power fact, let Lean state it: `have h := Nat.pow_mod a 2 8` with no type, then
read it in the Infoview.

## What the grader checks

`./prove check --gate 33 --twin` grades the file. A pass means your proofs were checked by the
kernel against the locked statements, and in detail:

- Every theorem is locked: it must exist with exactly the statement above. Your regions are `s1`,
  `helpers` and the GAPs inside the proofs.
- No `sorry` remains, and every proof uses only the standard axioms (`propext`,
  `Classical.choice`, `Quot.sound`).
- The imports are the three listed, and the forbidden names are absent under them.
- Vocabulary: the body of `IsGcd` uses only what is listed above.
- The kills: the eight theorems about `IsGcd` must be proved. A definition that is always true
  fails `kills_m1`; one that is always false fails `holds_ref`; one that lists the named triples
  fails `holds_family`.
- Hidden checks apply each part at concrete numbers (a prime above 6 and at most `6! + 1`, 7 and
  15 as sums of three squares, 508 and 509, 10 and 12), derive from part A that no number is at
  least every prime, and use `unique` to show that 6 is not a greatest common divisor of 252 and
  198. Hidden witnesses apply `holds_family` at 30030 and `unique` at 252 and 198, so your
  relation holds somewhere and the hypotheses of `unique` can hold at once.
- The tactic policy of lesson 33-05.
- In a gate, `axiom`, `set_option`, `native_decide` and the other constructs of AUTHORING §7.9 are
  refused in your regions.

How much to trust a local pass: the statement lock, the axiom list, the absence check, the
definition check and the kernel replay are hard to fake. The tactic policy and the
banned-construct check are honour-system level for a learner who owns the files, because you can
edit anything on your machine. Local runs are not a sandbox: elaborating a Lean file runs code.
The course plans a sandboxed rung, `lake comparator`, through `./prove check --sandbox` and a CI
job; both are still being brought up, and until they land no sandboxed verdict is in force
(lesson 12-05).

The paper item for the twin is `PAPER.md` in this folder; its rubric is "33-gate-twin paper
rubric" in `math/chapters/33-number-theory/HINTS.md`.

Done when: `./prove check --gate 33 --twin` prints "goal met: pass".
