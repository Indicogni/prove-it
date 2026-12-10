---
id: D1-software
tier: drill
minutes: 120
lesson: 42-02
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

# Mastery drill D1, software: the check digit of a card number

## Requirement

The last digit of a payment card number is a check digit. The issuer chooses it so that the Luhn sum of the whole number is a multiple of 10, and a terminal that reads a number recomputes the sum to catch a mistyped digit before anything is sent to a bank. The same rule guards phone identity numbers (IMEI) and many account numbers.

**The Luhn sum.** Number the digits from the right, starting at 1 with the check digit. A digit in an odd position (1st, 3rd, 5th, … from the right) counts as itself. A digit in an even position counts double, and when its double passes 9, minus 9: so 4 counts 8, 5 counts 1 (10 minus 9), and 9 counts 9 (18 minus 9). The Luhn sum is the total. In the file, a number is a list of digits written from the right, so the check digit is the head of the list: the card number 79927398713 is the list `[3, 1, 7, 8, 9, 3, 7, 2, 9, 9, 7]`, and its Luhn sum is 70.

1. Write `luhnSum` (region `s1`) from this prose. `double9` is supplied.
2. `checkDigit body` is the issuer's function: the digit to put in front of `body` (the number without its check digit). Write `spec f` (region `s2`): what any check-digit function `f` must do for every body. Then prove `spec checkDigit`.
3. Prove what the rule catches: changing one digit, to any other digit, always makes a valid number fail (`single_error`); swapping two different neighbouring digits makes it fail, unless the two digits are 0 and 9 (`swap_detected`); and that exception is real (`swap_missed`).

**Terms used here.** A *digit* is a number from 0 to 9, which hypotheses such as `a < 10` state. *Valid* means that the Luhn sum is a multiple of 10 (`valid` is supplied).

This is a blank-page item: the file supplies `double9`, `valid`, `checkDigit` and the statements to prove; you write the definition, the statement and every proof, with definitions and lemmas of your own in `helpers`.

## Required interface

| File | Namespace | Name | Type or statement | You |
|---|---|---|---|---|
| `CheckDigits.lean` | `CheckDigits` | `double9` | `(d : Nat) : Nat` | read |
| | | `luhnSum` | `(ds : List Nat) : Nat` | write the body (`s1`) |
| | | `valid` | `(ds : List Nat) : Bool := luhnSum ds % 10 == 0` | read |
| | | `checkDigit` | `(body : List Nat) : Nat := (10 - luhnSum (0 :: body) % 10) % 10` | read |
| | | `spec` | `(f : List Nat → Nat) : Prop`, of the form `∀ body : List Nat, …` | write the body (`s2`) |
| | | `spec_checkDigit` | `spec checkDigit` | prove (`g1`) |
| | | `single_error` | `(pre post : List Nat) (a b : Nat) (ha : a < 10) (hb : b < 10) (hab : a ≠ b) (h : valid (pre ++ a :: post) = true) : valid (pre ++ b :: post) = false` | prove (`g2`) |
| | | `swap_detected` | the same for `pre ++ a :: b :: post` and `pre ++ b :: a :: post`, with `(h09 : ¬ (a = 0 ∧ b = 9)) (h90 : ¬ (a = 9 ∧ b = 0))` | prove (`g3`) |
| | | `swap_missed` | `∃ pre post : List Nat, valid (pre ++ [0, 9] ++ post) = true ∧ valid (pre ++ [9, 0] ++ post) = true` | prove (`g4`) |

**Writing `luhnSum`.** Use structural recursion, a `match` that calls `luhnSum` on a shorter list, so that `decide` can evaluate it: the hidden checks and witnesses run it on concrete numbers. A helper definition that `luhnSum` calls goes in region `s1`, above `luhnSum`, with a plain `--` comment, not a `/-- … -/` doc comment (the doc comment above the region belongs to the first declaration in it).

**Vocabulary.** `spec` and `luhnSum` share one list: `double9`, `valid`, `match`, `if … then … else`, the list constructors `[]` and `::` (no other list function, such as `List.length`), `Bool` and its operations (names under `Bool.`), `<`, `≤`, `=`, `==`, the logic of chapters 03 to 06 (`∀`, `∃`, `∧`, `∨`, `¬`, `→`), numerals and arithmetic. `spec` may not name `checkDigit` or `luhnSum`: say what the result must satisfy, through `valid`, not how it is computed.

**Hidden inputs.** The grader decides `spec` on a fixed list of bodies, for the supplied `checkDigit` and for wrong versions of it, so `P` in `∀ body : List Nat, P` must be decidable for each concrete body: the grader puts each body of its list in place of `body`, and `P` built from `<`, `=` and `∧` on Booleans and numbers is decidable there. The whole `∀` is not, since there are infinitely many bodies, so `decide` cannot prove `spec checkDigit` itself. The list holds short bodies and full-length card numbers.

## What the grader checks

`./prove check D1-software` (or `./prove check --drill 1`) grades `CheckDigits.lean`. A pass means your proofs were checked by the kernel against the locked statements, and in detail:

- `spec_checkDigit`, `single_error`, `swap_detected` and `swap_missed` are locked, and `double9`, `valid` and `checkDigit` stay as given. Your regions are `s1`, `s2`, `helpers` and the GAPs.
- No `sorry` remains, and every proof stays within the standard axioms.
- Hidden checks evaluate your `luhnSum` on the test number above and on other numbers, with `#guard`, and hidden witnesses apply `single_error` and `swap_detected` to real numbers, so neither holds only because its hypotheses can never be met.
- Mutation: your `spec` is proved by you for `checkDigit`, and is false for every wrong version the course wrote by hand and every systematic one the course's own statement rejects. A wrong version your statement accepts is named by its author's one-line description.
- Vocabulary: `luhnSum` and `spec` use only the list above.
- Every tactic is within the drills policy, and `axiom`, `set_option`, `native_decide` and the other constructs of AUTHORING §7.9 are refused in your regions.

What a pass does not cover: the theorems are about this Lean model of the Luhn rule on lists of digits. They say nothing about a terminal's code in another language, about digits that are not 0 to 9 (the hypotheses rule them out), or about two errors at once, which the rule may miss.

Before you start, the check reports `CheckDigits.lean` "in its starter state".

Done when: `./prove check D1-software` prints "goal met: pass".
