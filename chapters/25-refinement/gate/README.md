---
id: 25-gate
tier: gate
minutes: 45
lesson: 25-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

# Gate 25: a memo table in front of a price function

## Requirement

A shipping-rate service prices a parcel by its weight in grams with `shippingCost`, a pure function: that is the model. Every page view asks for a price, so a small memo table, the implementation, sits in front of it. `Memo` holds pairs (weight, price), newest first. `Memo.quote m g` answers from the memo when it holds the weight `g` (a hit). Otherwise (a miss) it computes the price, puts the pair at the front and keeps at most four pairs, so the oldest falls off the end.

Write three definitions, then prove two theorems.

1. `Memo.view`, the abstraction function: what the memo stands for, the prices it has on hand. For each weight, that price or `none`; when a weight appears twice, the newest pair decides.
2. `pricesOk`, the representation invariant, as a check you could run in a debug build: `true` when every stored price is the real price. The supplied `Memo.Inv m` says that the check passes on `m`.
3. `spec quote`, for every memo that satisfies `Memo.Inv` and every weight, taken together as one pair `p : Memo × Nat` (lesson 25-01's pair form). Three clauses. The answer is the real price: `(quote m g).1 = shippingCost g`, the square for reads, with the model `shippingCost` on the right. The new memo still satisfies `Memo.Inv`. The new memo's `view` has the price of `g` on hand.

Then prove `empty_inv` (the empty memo satisfies the invariant) and `spec_ref` (`Memo.quote` meets your statement). The second clause is the invariant: a `quote` that also stores a wrong price for some other weight answers right and has the right price on hand for `g`, and only that clause rejects it. The third clause is about caching: a `quote` that never stores anything gives the right price every time, and only that clause rejects it.

## Required interface

| File | Namespace | Name | Statement or type | You |
|---|---|---|---|---|
| `QuoteCache.lean` | `QuoteCache` | `shippingCost` | `Nat → Nat` (supplied) | read |
| `QuoteCache.lean` | `QuoteCache` | `Memo`, `Memo.entries` | a structure holding `List (Nat × Nat)`, newest pair first (supplied) | read |
| `QuoteCache.lean` | `QuoteCache` | `lookup` | `List (Nat × Nat) → Nat → Option Nat`, the first pair with that weight (supplied) | read, use |
| `QuoteCache.lean` | `QuoteCache` | `Memo.quote` | `Memo → Nat → Nat × Memo` (supplied) | read |
| `QuoteCache.lean` | `QuoteCache` | `Memo.view` | `(m : Memo) : Nat → Option Nat` | write the body (region `s1`) |
| `QuoteCache.lean` | `QuoteCache` | `pricesOk` | `(es : List (Nat × Nat)) : Bool` | write the body (region `s2`) |
| `QuoteCache.lean` | `QuoteCache` | `Memo.Inv` | `(m : Memo) : Prop := pricesOk m.entries = true` (supplied) | read |
| `QuoteCache.lean` | `QuoteCache` | `spec` | `(quote : Memo → Nat → Nat × Memo) : Prop`, of the form `∀ p : Memo × Nat, …` | write the body (region `s3`) |
| `QuoteCache.lean` | `QuoteCache` | `empty_inv` | `Memo.Inv ⟨[]⟩` | prove |
| `QuoteCache.lean` | `QuoteCache` | `spec_ref` | `spec Memo.quote` | prove |

Mutation: the grader decides your `spec` on hidden pairs of type `Memo × Nat`, so keep every part of it decidable; that is why `pricesOk` returns a `Bool`.

Vocabulary: your three bodies may use `Memo` and its field, `Memo.view`, `Memo.Inv`, `pricesOk`, `lookup`, `shippingCost`, `Option` (`some`, `none`), `.1` and `.2`, `==`, `&&`, `||`, `match`, `if`, `decide`, `∈`, numerals, `+`, `≤`, `<`, `=` and logic, but not `Memo.quote`. You may add lemmas in `helpers`, and they may not name `List.take` either (or any other list function the course has not introduced): the supplied `quote` uses it, but the course has no reading of it yet. State a fact about the pairs a memo keeps as a statement about membership, `∀ e ∈ es, …`, and let `grind` reason about the supplied code (hint 2).

Tactic policy: the software path up to lesson 25-05. Not `generalize`, `conv`, `repeat` or `cases h : e`, and no library lemma the course has not introduced.

## What the grader checks

`./prove check --gate 25` grades `QuoteCache.lean`: the locked statements and supplied definitions are unchanged; no `sorry`, standard axioms only; hidden checks run your `Memo.view` and `pricesOk` on concrete memos; your `spec` is proved for `Memo.quote` and false for every wrong version of `quote` the course tried, each named by its author's one-line description if it survives; a hidden witness checks that a memo of right prices satisfies your invariant; the gate constructs of AUTHORING §7.9 are refused in your regions.

Not checked: which pair a full memo drops. A memo that drops its newest pair meets the statement too, and rightly: which pair to drop is a performance choice. What a local pass is worth is lesson 12-05's trust ladder.

The paper item for this gate is `PAPER.md`; its rubric is "25-gate paper rubric" in `chapters/25-refinement/HINTS.md`. If the gate fails, read which check the report names; for most it also names a lesson to revisit. Retake on the twin (`./prove check --gate 25 --twin`) after at least a day.

File: `chapters/25-refinement/gate/QuoteCache.lean`

Done when: `./prove check --gate 25` prints "goal met: pass".
