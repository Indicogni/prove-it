---
id: D2-software
tier: drill
minutes: 120
lesson: 42-02
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

# Mastery drill D2, software: restore the latest snapshot

## Requirement

A backup service takes snapshots of a disk and stamps each with the day it was taken (counted from the service's start), the hour and the minute. After an incident, an operator asks for a restore from a window of time: from a start stamp, included, up to a stop stamp, left out. The service restores the latest snapshot inside the window, or reports that the window holds none.

**The order.** Stamp `a` is before stamp `b` when `a`'s day is earlier; or the days are equal and `a`'s hour is earlier; or the days and hours are equal and `a`'s minute is earlier. A stamp is never before itself.

1. Write `Stamp.before` (region `s1`) from this prose, as a `Bool`.
2. Prove the laws a caller relies on: no stamp is before itself, the order is transitive, of two stamps one is before the other or they are equal, and the three rules of the prose (`before_of_day`, `before_of_hour`, `before_of_minute`).
3. `latest w ss` is the service's function. Write `spec f` (region `s2`): what any such function `f` must return, for every window and every list of stamps. Then prove `spec latest`.

**Terms used here.** A *snapshot* is a saved copy of a disk at one moment. A *window* `w` keeps a stamp `s` when `s` is not before `w.start` and is before `w.stop` (`Window.keeps`, supplied). The hour and the minute are numbers like any other: nothing in the type stops an hour of 30, so do not rely on hours being below 24.

This is a blank-page item: the file supplies `Stamp`, `Window`, `Window.keeps`, `latest` and the statements to prove; you write the order, the statement and every proof, with lemmas of your own in `helpers`.

## Required interface

| File | Namespace | Name | Type or statement | You |
|---|---|---|---|---|
| `Snapshots.lean` | `Snapshots` | `Stamp` | `structure`: `day`, `hour`, `minute : Nat` | read |
| | | `Stamp.before` | `(a b : Stamp) : Bool` | write the body (`s1`) |
| | | `Window`, `Window.keeps` | `structure`: `start`, `stop : Stamp`; `(w : Window) (s : Stamp) : Bool := !(s.before w.start) && s.before w.stop` | read |
| | | `latest` | `(w : Window) (ss : List Stamp) : Option Stamp` | read |
| | | `spec` | `(f : Window → List Stamp → Option Stamp) : Prop`, of the form `∀ q : Window × List Stamp, …` | write the body (`s2`) |
| | | `before_irrefl` | `(a : Stamp) : a.before a = false` | prove (`g1`) |
| | | `before_trans` | `(a b c : Stamp) (hab : a.before b = true) (hbc : b.before c = true) : a.before c = true` | prove (`g2`) |
| | | `before_total` | `(a b : Stamp) : a.before b = true ∨ a = b ∨ b.before a = true` | prove (`g3`) |
| | | `before_of_day` | `(a b : Stamp) (h : a.day < b.day) : a.before b = true` | prove (`g4`) |
| | | `before_of_hour` | `(a b : Stamp) (hd : a.day = b.day) (hh : a.hour < b.hour) : a.before b = true` | prove (`g5`) |
| | | `before_of_minute` | `(a b : Stamp) (hd : a.day = b.day) (hh : a.hour = b.hour) (hm : a.minute < b.minute) : a.before b = true` | prove (`g6`) |
| | | `spec_latest` | `spec latest` | prove (`g7`) |

**Hidden inputs.** The grader decides `spec` on a fixed list of pairs `q` of a window `q.1` and a list of stamps `q.2`, for `latest` and for wrong versions of it, so the statement must be decidable on each concrete pair, which the grader puts in place of `q`; the list holds windows with up to three stamps and one with six. A quantifier bounded by the list, `∀ t ∈ q.2, …`, is decidable; so is one over the function's answer, `∀ s, f q.1 q.2 = some s → …`, because there is one answer to try.

**Vocabulary.** `Stamp.before` and `spec` share one list: the fields of `Stamp` and `Window`, `Stamp.before`, `Window.keeps`, `∈`, pairs and their projections `.1` and `.2`, `none` and `some`, `Bool` and its operations (`&&`, `||`, `!`), `if … then … else`, `<`, `≤`, `=`, `≠`, `==`, the logic of chapters 03 to 06, numerals and arithmetic (the entries `Nat` and `Bool` also let in the names under `Nat.` and `Bool.`). No other list function: `List.length` and the like are refused. `spec` may not name `latest`.

## What the grader checks

`./prove check D2-software` (or `./prove check --drill 2`) grades `Snapshots.lean`. A pass means your proofs were checked by the kernel against the locked statements, and in detail:

- the seven theorems are locked, and `Stamp`, `Window`, `Window.keeps` and `latest` stay as given; your regions are `s1`, `s2`, `helpers` and the GAPs;
- no `sorry` remains, and every proof stays within the standard axioms;
- hidden checks evaluate your `Stamp.before` on pairs of stamps with `#guard`, and hidden witnesses apply the theorems with hypotheses to concrete stamps;
- mutation: your `spec` is proved by you for `latest`, and is false for every wrong version the course wrote by hand and every systematic one the course's own statement rejects;
- the vocabulary above, the drills policy, and the banned constructs of AUTHORING §7.9 in your regions.

What a pass does not cover: the theorems are about this model, a list of stamps in memory. They say nothing about how the service stores its snapshots, about clocks that disagree, or about a snapshot that exists in the list but cannot be read.

Before you start, the check reports `Snapshots.lean` "in its starter state".

Done when: `./prove check D2-software` prints "goal met: pass".
