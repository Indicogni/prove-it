---
id: D1-software-twin
tier: drill
minutes: 120
lesson: 42-02
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

# Mastery drill D1, software, twin: the check digit of a barcode

## Requirement

The last digit of a product barcode (EAN-13 in most countries, UPC-A in North America) is a check digit. The printer chooses it so that the barcode sum of the whole code is a multiple of 10, and a till that scans a code recomputes the sum to reject a misread before the price is looked up.

**The barcode sum.** Number the digits from the right, starting at 1 with the check digit. A digit in an odd position (1st, 3rd, 5th, … from the right) counts as itself; a digit in an even position counts three times (`triple`, supplied). The barcode sum is the total. In the file, a code is a list of digits written from the right, so the check digit is the head of the list: the code 4006381333931 is the list `[1, 3, 9, 3, 3, 3, 1, 8, 3, 6, 0, 0, 4]`, and its barcode sum is 90.

1. Write `codeSum` (region `s1`) from this prose.
2. `checkDigit body` is the printer's function: the digit to put in front of `body`. Write `spec f` (region `s2`): what any check-digit function `f` must do for every body. Then prove `spec checkDigit`.
3. Prove what the rule catches: changing one digit, to any other digit, always makes a valid code fail (`single_error`); swapping two different neighbouring digits makes it fail, unless the two digits are 5 apart (`swap_detected`); and that exception is real (`swap_missed`).

**Terms used here.** A *digit* is a number from 0 to 9, which hypotheses such as `a < 10` state. *Valid* means that the barcode sum is a multiple of 10 (`valid` is supplied).

This is a blank-page item: the file supplies `triple`, `valid`, `checkDigit` and the statements to prove; you write the definition, the statement and every proof, with definitions and lemmas of your own in `helpers`.

## Required interface

| File | Namespace | Name | Type or statement | You |
|---|---|---|---|---|
| `ShelfCodes.lean` | `ShelfCodes` | `triple` | `(d : Nat) : Nat := 3 * d` | read |
| | | `codeSum` | `(ds : List Nat) : Nat` | write the body (`s1`) |
| | | `valid` | `(ds : List Nat) : Bool := codeSum ds % 10 == 0` | read |
| | | `checkDigit` | `(body : List Nat) : Nat := (10 - codeSum (0 :: body) % 10) % 10` | read |
| | | `spec` | `(f : List Nat → Nat) : Prop`, of the form `∀ body : List Nat, …` | write the body (`s2`) |
| | | `spec_checkDigit` | `spec checkDigit` | prove (`g1`) |
| | | `single_error` | `(pre post : List Nat) (a b : Nat) (ha : a < 10) (hb : b < 10) (hab : a ≠ b) (h : valid (pre ++ a :: post) = true) : valid (pre ++ b :: post) = false` | prove (`g2`) |
| | | `swap_detected` | the same for `pre ++ a :: b :: post` and `pre ++ b :: a :: post`, with `(h5 : a + 5 ≠ b) (h5' : b + 5 ≠ a)` | prove (`g3`) |
| | | `swap_missed` | `∃ pre post : List Nat, valid (pre ++ [0, 5] ++ post) = true ∧ valid (pre ++ [5, 0] ++ post) = true` | prove (`g4`) |

**Writing `codeSum`.** Use structural recursion, a `match` that calls `codeSum` on a shorter list, so that `decide` can evaluate it. A helper definition that `codeSum` calls goes in region `s1`, above `codeSum`, with a plain `--` comment, not a doc comment.

**Vocabulary.** `spec` and `codeSum` share one list: `triple`, `valid`, `match`, `if … then … else`, the list constructors `[]` and `::` (no other list function, such as `List.length`), `Bool` and its operations (names under `Bool.`), `<`, `≤`, `=`, `==`, the logic of chapters 03 to 06, numerals and arithmetic. `spec` may not name `checkDigit` or `codeSum`.

**Hidden inputs.** The grader decides `spec` on a fixed list of bodies, for the supplied `checkDigit` and for wrong versions of it, so the statement must be decidable on each concrete body, which the grader puts in place of `body`; the list holds short bodies and full-length codes.

## What the grader checks

`./prove check D1-software-twin` (or `./prove check --drill 1 --twin`) grades `ShelfCodes.lean`, with the same checks as the primary: locked statements and supplied definitions, no `sorry` and the standard axioms, hidden `#guard`s on your `codeSum` and witnesses for `single_error` and `swap_detected`, mutation of `checkDigit` against your `spec`, the vocabulary, the drills policy and the banned constructs. A pass means your proofs were checked by the kernel against the locked statements. The tactic policy and the banned-construct check are honour-system level for a learner who owns the files; local runs are not a sandbox.

What a pass does not cover: the theorems are about this Lean model of the barcode rule on lists of digits, not about a till's software, and not about two errors at once.

Before you start, the check reports `ShelfCodes.lean` "in its starter state".

Done when: `./prove check D1-software-twin` prints "goal met: pass".
