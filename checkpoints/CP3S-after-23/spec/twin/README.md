---
id: CP3S-spec-twin
tier: checkpoint
minutes: 60
lesson: 23-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

# Checkpoint 3, Software, spec item, twin: a connection manager

The same item as `../README.md`, for another component: a lookup over a list, and a round-up count at 64 bits. Take it as a retake after at least a day, or first, with the gateway item as your retake.

## Requirement

A service's connection manager picks a local port for each outgoing connection from a list of candidates, and when a connection drops it arms a timer, counted in ticks of 10 ms, that wakes it at the reconnect deadline. You state what the port picker must do, and repair the tick count, which miscounts in two ways.

**Terms used here.** A *port* is a number from 0 to 65535 that tells apart the connections of one machine. A *local* port is one on the service's own machine, and a port is *in use* while a connection holds it. A connection that *drops* has broken; the service tries to connect again at a *deadline*, a time in milliseconds, and a *timer* wakes it then. The timer counts in *ticks* of 10 ms, so a delay of 25 ms needs 3 ticks.

**Part A.** The supplied `freePort used candidates` returns `some p`, the first candidate `p` that is not in the list `used` of ports in use, or `none`. Write `spec f`, what any picker `f` must do for every list of used ports and every list of candidates: it is **sound** (the answer is `none`, or a candidate that is not in use) and **complete** (if some candidate is not in use, the answer is not `none`). Then prove `spec freePort`. The grader decides your statement on hidden pairs of lists, for wrong versions of `freePort` written from real picker bugs and made by small systematic changes, and it must be false for each. Say what a correct answer satisfies, not how to compute one.

**Part B.** Times are 64-bit millisecond counts. The shipped `ticksNaive` rounds `(deadline - now) / 10` up by adding 9 before it divides, at 64 bits. Prove `ticksNaive_wraps`: some deadline not yet passed gets fewer ticks than its delay needs; give the times and let `decide` check it. Write `ticks`, a tick count at 64 bits that is 0 once the deadline has passed, with no detour through `Nat`, and prove `ticks_toNat`: read as a number, your count is the true count for every pair of times.

This is a stage II item: the file supplies the code you read and every statement; you write `spec`, `ticks` and the proofs, with lemmas of your own in `helpers`.

## Required interface

| File | Namespace | Name | Statement or type | You |
|---|---|---|---|---|
| `Connections.lean` | `Connections` | `freePort` | `(used : List Nat) : List Nat → Option Nat` (supplied) | read |
| `Connections.lean` | `Connections` | `spec` | `(f : List Nat → List Nat → Option Nat) : Prop`, of the form `∀ q : List Nat × List Nat, …` | write the body (`s1`) |
| `Connections.lean` | `Connections` | `ticksNaive` | `(deadline now : UInt64) : UInt64 := (deadline - now + 9) / 10` (supplied) | read |
| `Connections.lean` | `Connections` | `ticks` | `(deadline now : UInt64) : UInt64` | write the body (`s2`) |
| `Connections.lean` | `Connections` | `spec_ref` | `spec freePort` | prove (`g1`) |
| `Connections.lean` | `Connections` | `ticksNaive_wraps` | `∃ deadline now : UInt64, now ≤ deadline ∧ (ticksNaive deadline now).toNat * 10 < deadline.toNat - now.toNat` | prove (`g2`) |
| `Connections.lean` | `Connections` | `ticks_toNat` | `(deadline now : UInt64) : (ticks deadline now).toNat = (deadline.toNat - now.toNat + 9) / 10` | prove (`g3`) |

The right side of `ticks_toNat` subtracts in `Nat`, which stops at 0: a deadline already passed gets 0 ticks.

**Hidden inputs.** One input of the mutation check is a pair `q : List Nat × List Nat`: `q.1` is the list of used ports, `q.2` the list of candidates. The statement must be decidable on a concrete pair (lesson 10-02). A quantifier over the candidates is decidable when it is bounded by the list, `∀ p ∈ q.2, …` or `∃ p ∈ q.2, …`; a quantifier over the picker's answer, such as `∀ p, f q.1 q.2 = some p → …`, is decidable too. `∃ p : Nat, …` with no list bound ranges over every number and is not.

**Vocabulary, axioms and tactics.** As in `../README.md`, for `spec` and `ticks`: one shared list, `spec` may not name `freePort`, and `ticks` may not use `.toNat` or any other way into `Nat`. The standard axioms; the tactics and library names the Software path has introduced by this checkpoint (membership in `p :: rest` is lesson 09-02's `List.mem_cons`, the `.toNat` route is lessons 23-01 and 23-04's); `grind` is refused.

## What the grader checks

As in `../README.md`, for `Connections.lean` (`./prove check --checkpoint 3S --twin`, or `./prove check CP3S-spec-twin` for this item alone). The hidden checks evaluate your `ticks` on deadlines before, at and after `now`, at both ends of the 64-bit range.

What a pass does not cover: the grader checks the value your `ticks` computes, not how it computes it, so check for yourself that no step of yours wraps. `ticks_toNat` is about Lean's `UInt64`. It says nothing about a clock that jumps backwards, about the timer firing on time, or about the manager's real code. `spec_ref` says nothing about two connections asking for a port at the same moment, and your statement is tested only against the wrong versions the course tried.

Before you start, the check reports `Connections.lean` "in its starter state".

Done when: the checkpoint check with `--twin` prints "goal met: pass" for `Connections.lean`.

:::deeper
**Which port.** Soundness and completeness say the answer is a free candidate, and that one is found when one exists. They do not say which: the supplied `freePort` returns the first, and a picker that returns the last free candidate passes your statement too. For one connection that is fine. Many systems pick ports at random on purpose, so that an attacker cannot predict the next one; a spec that pinned "the first free candidate" would rule that out. Before you add a property, ask whether the code's callers depend on it.
:::
