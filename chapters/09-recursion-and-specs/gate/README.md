---
id: 09-gate
tier: gate
minutes: 40
lesson: 09-03
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

# Gate 09: a maximum in two halves, and a logarithm that must stop

## Requirement

`maxList x xs` returns the largest element of the non-empty list `x :: xs`. It walks the list once
and keeps the larger of the two numbers it compares. A specification of "largest element" has two
halves, named by what they say, and you prove both. Membership: the result is an element of the
list. Upper bound: every element of the list is at most the result.

Neither half alone pins the answer down. A function that returns the first element `x` meets
membership on every list, and fails the upper bound on `[1, 7]`. A function that returns the sum
of the list meets the upper bound on every list of natural numbers, and fails membership on `[3, 4]`,
because `7` is not in it. Only the two halves together say "largest".

`log2 n` counts how many times `n` can be halved before it drops below 2. Its recursive call is on
`n / 2`, which is not a piece of `n`, so Lean needs a measure (`n`) and a proof that the measure
shrinks at the call. The supplied definition names both: `termination_by n`, and a
`decreasing_by` that uses the theorem `half_lt`. You prove `half_lt`, so `log2` is only as
finished as `half_lt` is. Then prove that doubling a positive number adds exactly one to its
`log2`.

This is a stage II gate: the definitions and the statements are supplied, nothing else. You decide
what to induct on, which variable to keep general, and how to take each `if` apart. You may add
lemmas of your own in the `helpers` region.

**How the moves fit together.** The two halves about `maxList` use four moves that the lessons
show one at a time: induction on a list (08-01), keeping a variable general (08-04), opening a
definition with `rw` and taking its `if` apart with `split` (09-03), and splitting a membership
with `List.mem_cons` (09-02). Lesson 09-05 combines them in one proof, about `insert`; the
Essentials path skips that lesson, so here is what ties them together. In the step of the
induction, the list is `y :: ys`, and `rw [maxList]` turns `maxList x (y :: ys)` into an `if` on
`x ≤ y` whose two branches call `maxList` with different first arguments: `maxList y ys` in one,
`maxList x ys` in the other. An induction hypothesis about the one `x` you started with fits at
most one of those calls, so the hypothesis has to hold for every first argument, which is what
`generalizing x` gives. For the upper bound, an element `z` of `x :: y :: ys` can sit in three
places: it is `x`, or it is `y`, or it is in `ys`. `List.mem_cons` peels one element off at a
time, so peel twice to name the three cases, and then, in each branch of the `if`, use the
hypothesis at the first argument of the call that branch makes.

## Required interface

File `chapters/09-recursion-and-specs/gate/MaxAndLog.lean`, namespace `MaxAndLog`.

| Kind | Name | Type or statement | Axioms |
|---|---|---|---|
| def | `maxList` | `(x : Nat) : List Nat → Nat` (supplied) | |
| theorem | `half_lt` | `(n : Nat) (h : ¬n < 2) : n / 2 < n` | standard |
| def | `log2` | `(n : Nat) : Nat` (supplied, with `termination_by n` and `decreasing_by exact half_lt n (by assumption)`) | |
| theorem | `maxList_mem` | `(x : Nat) (xs : List Nat) : maxList x xs ∈ x :: xs` | standard |
| theorem | `le_maxList` | `(x : Nat) (xs : List Nat) : ∀ z ∈ x :: xs, z ≤ maxList x xs` | standard |
| theorem | `log2_double` | `(n : Nat) (h : 0 < n) : log2 (2 * n) = log2 n + 1` | standard |

"Standard" axioms are `propext`, `Quot.sound` and `Classical.choice`. `∈` is read "is an element
of" (typed `\in`), `≤` "is at most" (typed `\le`), and `¬` "not" (typed `\not`).

Witnesses: the hidden theorems `half_lt_witness`, `log2_double_witness` and `le_maxList_witness`
apply your theorems at `n := 5`, at `n := 1` and at the element `7` of `[3, 1, 7, 2]`, so every
hypothesis can hold. You do not write them.

**Tactic policy.** The tactics and constructs the course has introduced by lesson 09-03, on every
path through it. The Essentials path skips 07-03, 07-04, 08-03, 08-05 and 09-01, so `rw … at`,
`rwa`, `funext`, `fun_induction`, `fun_cases` and `induction … using` are refused; `split` is
allowed, because 09-03 introduces it on that path. `simp` comes in chapter 10. Allowed, for
example: `induction … generalizing`, `next`, `rw` with a definition or with `List.mem_cons`,
`rcases … with h | h`, `left`, `right`, `cases`, `have`, `split` and `omega`.

**Library facts you may use.** Only these, each introduced by lesson 09-03 on every path:

- `List.mem_cons` (09-02): `a ∈ b :: l ↔ a = b ∨ a ∈ l`, in `rw`, or as `List.mem_cons.mp` and
  `List.mem_cons.mpr`.
- Order facts from chapter 06: `Nat.le_refl`, `Nat.le_trans`, `Nat.lt_trans`, `Nat.zero_le`,
  `Nat.lt_add_one`, `Nat.lt_irrefl`, `Nat.not_lt_zero`.
- Arithmetic facts from 07-02, such as `Nat.add_comm`, `Nat.add_zero`, `Nat.mul_comm` and
  `Nat.two_mul`, and `Nat.mod_lt` from 09-03. `omega` proves most arithmetic steps without them.
- The terms `Or.inl`, `Or.inr`, `And.intro`, `False.elim`, `Eq.symm` and `Eq.trans`.

Every other library name is refused, with a message that says it is not introduced yet. Two that
look useful here are refused: `List.mem_cons_self`, which the course never introduces, and the gcd
facts of 09-01, a lesson the Essentials path skips. To prove `x ∈ x :: xs`, the head is in the
list, write `rw [List.mem_cons]`, then `left`, then `rfl`. To prove `z ∈ x :: xs` from
`h : z ∈ xs`, write `rw [List.mem_cons]`, then `right`, then `exact h`.

## What the grader checks

`./prove check --gate 09` grades the file. A pass means the proofs were checked by the kernel
against the locked statement, and in detail:

- Each statement is locked, and the supplied definitions must stay unchanged, including the
  `if` inside `maxList` and the `decreasing_by` of `log2`. Only the GAP regions are yours.
- No `sorry` remains, and each theorem's axioms are within the standard list. A `sorry` in
  `half_lt` also reaches `log2` and every theorem about it.
- The tactic policy above: a tactic, construct or library lemma the course has not introduced by
  then is refused in your regions.
- Hidden checks run `maxList` and `log2` on concrete inputs with `#guard`, and apply your
  theorems to concrete lists and numbers.
- In a gate, `axiom`, `set_option`, `native_decide` and the other constructs of AUTHORING §7.9 are
  refused in your regions.

How much to trust a local pass: the statement lock, the axiom list, the definition check and the
kernel replay are hard to fake. The tactic policy and the banned-construct check are honour-system
level for a learner who owns the files, because you can edit anything on your machine. Local runs
are not a sandbox: elaborating a Lean file runs code. The sandboxed rung, `lake comparator`, runs through `./prove check --sandbox` on a Linux host with unprivileged user namespaces, and otherwise in CI (lesson 12-05).

The paper item for this gate is `PAPER.md`; its rubric is "09-gate paper rubric" in
`chapters/09-recursion-and-specs/HINTS.md`. If the gate fails, read which check and which theorem
the report names; most checks also name a lesson to revisit. Retake on the twin
(`./prove check --gate 09 --twin`) after at least a day.

Done when: `./prove check --gate 09` prints "goal met: pass".
