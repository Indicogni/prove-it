---
id: 33-gate
tier: gate
minutes: 60
lesson: 33-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

# Gate 33: a prime above every number, squares mod 4, and no common factor

## Requirement

Part A. For every natural number `n` there is a prime larger than `n`. Prove it with your own
argument. The file imports three modules, and the library's own infinitude theorem is not among
what they contain, so you build the prime yourself. Finding the library facts you need about
factorials and smallest factors is part of the task: `exact?` and `apply?` are allowed.

Part B. A number that leaves remainder 3 after division by 4 is never a sum of two squares. The
file states it in two steps: a square leaves remainder 0 or 1 (`sq_mod_four`), then the claim
(`sum_two_sq_ne`). Prove both.

Part C. Two numbers have *no common factor* when 1 is the only number that divides both. Write
this definition as `NoCommonFactor` (GAP `s1`). Nobody grades it by reading it: below it, the file
states theorems whose answers you know (15 and 8 have no common factor, and 1 and 0 have none; 6
and 9 have one, 0 and 0 have one, 4 and 4 have one, 35 and 49 have one; a number and one more than
any multiple of it have none; two even numbers two apart always have one; and when two numbers
have no common factor, every common divisor of them is 1), and you prove them about your
definition. A definition that says something else makes one of them false.
Write it for every pair of numbers; it may not list the pairs the theorems name.

This is a stage III gate: the file supplies every statement and the type of `NoCommonFactor`. You
write its body, any helpers, and every proof. `ℕ` and `Nat` are the same type; the file writes
`Nat` in the header of `NoCommonFactor`, and Lean prints `ℕ`.

## Required interface

| File | Namespace | Name | Statement or type | You |
|---|---|---|---|---|
| `PrimesAndResidues.lean` | `PrimesAndResidues` | `NoCommonFactor` | `(a b : Nat) : Prop` | write the body (`s1`) |
| `PrimesAndResidues.lean` | `PrimesAndResidues` | `exists_prime_gt` | `(n : ℕ) : ∃ p, n < p ∧ Nat.Prime p` | prove |
| `PrimesAndResidues.lean` | `PrimesAndResidues` | `sq_mod_four` | `(a : ℕ) : a ^ 2 % 4 = 0 ∨ a ^ 2 % 4 = 1` | prove |
| `PrimesAndResidues.lean` | `PrimesAndResidues` | `sum_two_sq_ne` | `(a b n : ℕ) (hn : n % 4 = 3) : a ^ 2 + b ^ 2 ≠ n` | prove |
| `PrimesAndResidues.lean` | `PrimesAndResidues` | `holds_ref`, `holds_ref2` | `NoCommonFactor 15 8`, `NoCommonFactor 1 0` | prove (kill) |
| `PrimesAndResidues.lean` | `PrimesAndResidues` | `kills_m1`, `kills_m2`, `kills_m3`, `kills_m4` | `¬ NoCommonFactor 6 9`, `¬ NoCommonFactor 0 0`, `¬ NoCommonFactor 4 4`, `¬ NoCommonFactor 35 49` | prove (kill) |
| `PrimesAndResidues.lean` | `PrimesAndResidues` | `holds_family` | `(n k : ℕ) : NoCommonFactor n (n * k + 1)` | prove (kill) |
| `PrimesAndResidues.lean` | `PrimesAndResidues` | `kills_family` | `(n : ℕ) : ¬ NoCommonFactor (2 * n + 2) (2 * n + 4)` | prove (kill) |
| `PrimesAndResidues.lean` | `PrimesAndResidues` | `necessary` | `(a b d : ℕ) (h : NoCommonFactor a b) (ha : d ∣ a) (hb : d ∣ b) : d = 1` | prove (kill) |

Readings: `∣` is "divides" (typed `\mid`, never the bar `|`); `%` is "mod", the remainder;
`Nat.factorial n` is `n!`, which Lean prints as `n.factorial`; `Nat.gcd a b` is the greatest
common divisor, printed `a.gcd b`; `Nat.minFac n` is "the smallest factor of `n` above one".

Vocabulary: the body of `NoCommonFactor` may use `Nat.gcd`, `∣`, numerals, `=`, `≠`, the
arithmetic and order symbols (`+`, `-`, `*`, `/`, `%`, `<`, `≤`) and the logic of chapters 03 to
06 (`∧`, `∨`, `¬`, `→`, `∃`, `∀`). `Nat.Coprime` is refused: write the idea, not its library name.

Imports: the three modules at the top of the file, and no others: `Mathlib.Data.Nat.Prime.Basic`,
`Mathlib.Data.Nat.Factorial.Basic` and `Mathlib.Tactic.IntervalCases`. They bring
`interval_cases`, `omega`, `decide`, `norm_num` and the search tactics; `ring` and `linarith` are
declared in modules the file does not import (`demos/GateImports.lean`). Under these imports the
library's infinitude results do not exist: `Nat.exists_infinite_primes`,
`Nat.not_bddAbove_setOfPred_prime`, `Nat.infinite_setOfPred_prime` and their deprecated aliases.
The grader asserts that they are absent, and refuses any import you add.

Tactic policy: what the course has introduced by lesson 33-05 on every math path, including
`by_contra`, `push Not`, `obtain`, `refine`, `omega`, `decide`, `interval_cases`, `norm_num`,
`unfold` and the search tactics. `grind`, `simpa`, `native_decide` and `decide +kernel` are not on
it. In this chapter the checker does not yet accept `^` in lines you type; the statements already
contain every power you need, and the square steps of part B are stated for you (`sq_mod_four`).
When you need a power fact, let Lean state it: `have h := Nat.pow_mod a 2 4` with no type, then
read it in the Infoview.

## What the grader checks

`./prove check --gate 33` grades the file. A pass means your proofs were checked by the kernel
against the locked statements, and in detail:

- Every theorem is locked: it must exist with exactly the statement above. Your regions are `s1`,
  `helpers` and the GAPs inside the proofs.
- No `sorry` remains, and every proof uses only the standard axioms (`propext`,
  `Classical.choice`, `Quot.sound`).
- The imports are the three listed, and the forbidden names are absent under them.
- Vocabulary: the body of `NoCommonFactor` uses only what is listed above.
- The kills: the nine theorems about `NoCommonFactor` must be proved. A definition that is always
  true fails `kills_m1`; one that is always false fails `holds_ref`; one that lists the named
  pairs fails `holds_family`; one that checks only a few small primes fails `kills_m4` and
  `necessary`; one that cares which number comes first fails `holds_ref` or `holds_family`.
- Hidden checks apply each part at concrete numbers (a prime above 30031, 7 and 1003 as sums of
  two squares, 252 and 198, 77 and 91, 508 and 509), and derive from part A that no number is at
  least every prime. Hidden witnesses apply `sum_two_sq_ne` at 31, `holds_family` at 30030 and
  `necessary` at 15 and 8, so the hypotheses can hold and your relation holds somewhere.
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

The paper item for this gate is `PAPER.md`; its rubric is "33-gate paper rubric" in
`math/chapters/33-number-theory/HINTS.md`. If the gate fails, read which check and which theorem
the report names; for most checks it also names a lesson to revisit. Retake on the twin
(`./prove check --gate 33 --twin`) after at least a day.

Done when: `./prove check --gate 33` prints "goal met: pass".
