---
id: 09-gate-twin
tier: twin
minutes: 40
lesson: 09-03
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

# Gate 09 twin: a minimum in two halves, and a digit count that must stop

## Requirement

`minList x xs` returns the smallest element of the non-empty list `x :: xs`. It walks the list
once and keeps the smaller of the two numbers it compares. A specification of "smallest element"
has two halves, named by what they say, and you prove both. Membership: the result is an element
of the list. Lower bound: the result is at most every element of the list.

Neither half alone pins the answer down. A function that returns the first element `x` meets
membership on every list, and fails the lower bound on `[7, 1]`. A function that always returns
`0` meets the lower bound on every list of natural numbers, because `0` is at most every one of
them, and fails membership on `[5, 8]`. Only the two halves together say "smallest".

`digits n` counts the decimal digits of `n`: one for every number below 10, and one more than
`digits (n / 10)` above that. Its recursive call is on `n / 10`, which is not a piece of `n`, so
Lean needs a measure (`n`) and a proof that the measure shrinks at the call. The supplied
definition names both: `termination_by n`, and a `decreasing_by` that uses the theorem
`tenth_lt`. You prove `tenth_lt`, so `digits` is only as finished as `tenth_lt` is. Then prove
that multiplying a positive number by 10 adds exactly one digit.

This is a stage II gate: the definitions and the statements are supplied, nothing else. You decide
what to induct on, which variable to keep general, and how to take each `if` apart. You may add
lemmas of your own in the `helpers` region.

## Required interface

File `chapters/09-recursion-and-specs/gate/twin/MinAndDigits.lean`, namespace `MinAndDigits`.

| Kind | Name | Type or statement | Axioms |
|---|---|---|---|
| def | `minList` | `(x : Nat) : List Nat → Nat` (supplied) | |
| theorem | `tenth_lt` | `(n : Nat) (h : ¬n < 10) : n / 10 < n` | standard |
| def | `digits` | `(n : Nat) : Nat` (supplied, with `termination_by n` and `decreasing_by exact tenth_lt n (by assumption)`) | |
| theorem | `minList_mem` | `(x : Nat) (xs : List Nat) : minList x xs ∈ x :: xs` | standard |
| theorem | `minList_le` | `(x : Nat) (xs : List Nat) : ∀ z ∈ x :: xs, minList x xs ≤ z` | standard |
| theorem | `digits_mul_ten` | `(n : Nat) (h : 0 < n) : digits (10 * n) = digits n + 1` | standard |

"Standard" axioms are `propext`, `Quot.sound` and `Classical.choice`. `∈` is read "is an element
of" (typed `\in`), `≤` "is at most" (typed `\le`), and `¬` "not" (typed `\not`).

Witnesses: the hidden theorems `tenth_lt_witness`, `digits_mul_ten_witness` and
`minList_le_witness` apply your theorems at `n := 25`, at `n := 1` and at the element `2` of
`[6, 8, 2, 5]`, so every hypothesis can hold. You do not write them.

**Tactic policy.** The same as the primary gate: the tactics and constructs the course has
introduced by lesson 09-03, on every path through it. So `rw … at`, `rwa`, `funext`,
`fun_induction`, `fun_cases`, `induction … using` and `simp` are refused, and `split` is allowed.
The library facts you may use are the primary gate's list: `List.mem_cons`, the order facts of
chapter 06 (`Nat.le_refl`, `Nat.le_trans`, `Nat.lt_trans`, `Nat.zero_le`, `Nat.lt_add_one`,
`Nat.lt_irrefl`, `Nat.not_lt_zero`), the arithmetic facts of 07-02, `Nat.mod_lt`, and the terms
`Or.inl`, `Or.inr`, `And.intro`, `False.elim`, `Eq.symm` and `Eq.trans`. Every other library name
is refused, `List.mem_cons_self` among them. To prove `x ∈ x :: xs`, write
`rw [List.mem_cons]`, then `left`, then `rfl`.

## What the grader checks

`./prove check --gate 09 --twin` grades the file. A pass means the proofs were checked by the
kernel against the locked statement, and in detail:

- Each statement is locked, and the supplied definitions must stay unchanged, including the
  `if` inside `minList` and the `decreasing_by` of `digits`. Only the GAP regions are yours.
- No `sorry` remains, and each theorem's axioms are within the standard list. A `sorry` in
  `tenth_lt` also reaches `digits` and every theorem about it.
- The tactic policy above: a tactic, construct or library lemma the course has not introduced by
  then is refused in your regions.
- Hidden checks run `minList` and `digits` on concrete inputs with `#guard`, and apply your
  theorems to concrete lists and numbers.
- In a gate, `axiom`, `set_option`, `native_decide` and the other constructs of AUTHORING §7.9 are
  refused in your regions.

How much to trust a local pass: the statement lock, the axiom list, the definition check and the
kernel replay are hard to fake. The tactic policy and the banned-construct check are honour-system
level for a learner who owns the files. Local runs are not a sandbox: elaborating a Lean file runs
code. The course plans a sandboxed rung, `lake comparator`, through `./prove check --sandbox` and a
CI job; both are still being brought up, and until they land no sandboxed verdict is in force
(lesson 12-05).

The paper item is `PAPER.md` in this folder; its rubric is "09-gate-twin paper rubric" in
`chapters/09-recursion-and-specs/HINTS.md`.

Done when: `./prove check --gate 09 --twin` prints "goal met: pass".
