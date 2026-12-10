---
id: 44-04-ex3
tier: stretch
minutes: 30
lesson: 44-04
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# The closed form, and a row that refutes

The Core's `decide_prop` needs the hook with its propositions as parameters. Given the statement as the chapter first wrote it, `∀ p q : Prop, p ∧ q → q ∧ p`, its reader meets a `∀` whose body uses its variable, reads the whole statement as one atom, and refuses it (`demos/ReflectAxioms.lean` pins the refusal). This Stretch removes that limit and makes the refusal more useful.

`DecidePropClosed.lean` supplies the same development as the Core. Write:

1. In GAP `s1`, the body of `Formula.falsifier n f`: a row of the truth table for the first `n` atoms in which `f` is false, or `none` when `f` is true in every row. Write it as one expression over the rows `assignments n`, with the supplied definitions, lists, `Option` and `if`; the checker accepts no other library names in this body.
2. In GAP `s2`, the tactic `decide_prop`. It first opens the leading binders whose type is `Prop`, as `intro` would, and reads the goal that is left, in that goal's own local context. It proves the goal with `sound`, after checking the term and its type, and when the formula is false in some row its message names the truth value of each atom in one such row, from `Formula.falsifier`.
   Definitions the tactic needs go in region `helpers`, above it.
3. In GAPs `g1` and `g2`, prove the closed `and_swap` and `chain` with your tactic.

The step you have not written yet is opening a binder inside a tactic. Lesson 44-04's deeper fold "Opening binders inside a tactic" shows it once (`demos/OpenBinders.lean`); you need it repeated, once per leading `Prop` binder. `partial` is not allowed, so give the recursive function a `fuel : Nat` argument that goes down by one on each call.

The check asks that both proofs use `sound`, and refuses a `macro`, a quotation or a call that runs another tactic in your regions. This item allows library names you find yourself (`search`). The hidden checks evaluate `Formula.falsifier` on formulas you have not seen, and use your tactic on closed goals you have not seen, on an open one, on one whose first binder `intro` already opened, and on a closed statement that is false in one row, which it must refuse. The checker cannot read your message, so check it yourself: on `example : ∀ p q : Prop, p → q := by decide_prop`, the message must name a row in which `p → q` is false.

File: `chapters/44-writing-tactics/exercises/04-ex3-closed-form-and-a-row/DecidePropClosed.lean`

Done when: `./prove check 44-04-ex3` prints "goal met: pass".
