---
id: D2-software-twin
tier: drill
minutes: 120
lesson: 42-02
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

# Mastery drill D2, software, twin: the last train in a span

## Requirement

A station's departure board lists each train by the time it leaves: an hour, a minute and a second. A traveller asks for the last train in a span of time, from an opening time, included, up to a closing time, left out. The board shows the last departure inside the span, or says that no train leaves in it.

**The order.** Time `a` is earlier than time `b` when `a`'s hour is earlier; or the hours are equal and `a`'s minute is earlier; or the hours and minutes are equal and `a`'s second is earlier. A time is never earlier than itself.

1. Write `Time.earlier` (region `s1`) from this prose, as a `Bool`.
2. Prove the laws a caller relies on: irreflexive, transitive, total (one is earlier, or they are equal), and the three rules of the prose (`earlier_of_hour`, `earlier_of_minute`, `earlier_of_second`).
3. `lastTrain w ts` is the board's function. Write `spec f` (region `s2`): what any such function `f` must return, for every span and every list of times. Then prove `spec lastTrain`.

**Terms used here.** A *span* `w` allows a time `t` when `t` is not earlier than `w.opens` and is earlier than `w.closes` (`Span.allows`, supplied). Nothing in the type stops a minute of 75, so do not rely on minutes being below 60.

This is a blank-page item: the file supplies `Time`, `Span`, `Span.allows`, `lastTrain` and the statements to prove; you write the order, the statement and every proof, with lemmas of your own in `helpers`.

## Required interface

| File | Namespace | Name | Type or statement | You |
|---|---|---|---|---|
| `Departures.lean` | `Departures` | `Time` | `structure`: `hour`, `minute`, `second : Nat` | read |
| | | `Time.earlier` | `(a b : Time) : Bool` | write the body (`s1`) |
| | | `Span`, `Span.allows` | `structure`: `opens`, `closes : Time`; `(w : Span) (s : Time) : Bool` | read |
| | | `lastTrain` | `(w : Span) (ss : List Time) : Option Time` | read |
| | | `spec` | `(f : Span → List Time → Option Time) : Prop`, of the form `∀ q : Span × List Time, …` | write the body (`s2`) |
| | | `earlier_irrefl`, `earlier_trans`, `earlier_total` | as `before_irrefl`, `before_trans`, `before_total` in the primary | prove (`g1` to `g3`) |
| | | `earlier_of_hour`, `earlier_of_minute`, `earlier_of_second` | the three rules of the prose | prove (`g4` to `g6`) |
| | | `spec_lastTrain` | `spec lastTrain` | prove (`g7`) |

**Hidden inputs and vocabulary** are those of the primary, with `Time`, `Span` and their fields in place of `Stamp` and `Window`. `spec` may not name `lastTrain`.

## What the grader checks

`./prove check D2-software-twin` (or `./prove check --drill 2 --twin`) grades `Departures.lean`, with the same checks as the primary: locked statements and supplied definitions, no `sorry` and the standard axioms, hidden `#guard`s on your order and witnesses, mutation of `lastTrain` against your `spec`, the vocabulary, the drills policy and the banned constructs. A pass means your proofs were checked by the kernel against the locked statements; the tactic policy and the banned-construct check are honour-system level; local runs are not a sandbox.

Before you start, the check reports `Departures.lean` "in its starter state".

Done when: `./prove check D2-software-twin` prints "goal met: pass".
