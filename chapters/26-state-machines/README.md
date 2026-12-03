---
chapter: 26
title: State machines and inductive invariants
part: ""
branch: software
package: core
skills: [abstraction, intent, acceptance]
gate: true
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 26 · State machines and inductive invariants

A lock service passes one lease between nodes over a network that may lose messages. At most one node may lead. `demos/LeaseHook.lean` plays random runs and counts the states with two leaders:

```lean
/-- info: 0 -/
#guard_msgs in
#eval sightings 10000 1
```

Not one. The proof by induction, which should cover every run, stops in one case:

```lean
/--
error: unsolved goals
case step.deliver
t s : Lease
hs : Reachable s
ih : s.leaders ≤ 1
hd : 0 < s.inFlight
⊢ s.leaders + 1 ≤ 1
-/
```

Read the hypotheses as a state of the service. Which state is the proof stuck on, and can any run reach it? This chapter is about the gap between "true in every state I have seen" and "provable for every state a run can reach".

## Before you start

**Assumed knowledge:** rule induction (08-06), fuel and results that say why they stopped (09-04), strengthening a statement (11-05), witnesses and mutants (12), and `decide +kernel` (23-05). Nodes, messages, crashes, timeouts, leases and fencing tokens, and the words of the gate and of 26-ai1 (replica, coordinator, two-phase commit with its prepare and decide phases, config service, version, resync, rolling back), are taught from zero in 26-00, on the Math and Both lenses; skip it if the words are familiar.

**Time:** about {{time 26 code}} on the Code lens, {{time 26 math}} on the Math lens and {{time 26 both}} on Both.

## Who finds this chapter hard, and why

Engineers trust random runs as coverage; mathematicians know the induction but not a protocol written as rules over a lossy network. The main misconception (M65): an invariant that holds in every state I have seen is inductive.

## Lessons

No Essentials lessons here. Lessons 26-01 to 26-05 each have a Warm-up, a Core and a read-the-proof-state item; 26-00 has no Lean.

| ID | Lesson | What it covers |
|---|---|---|
| 26-00 | Distributed systems words from zero | crashes, pauses and timeouts on a timeline; how two leaders happen; leases and fencing tokens |
| 26-01 | Transition systems | states, events, the rules of `Step`; `Reachable`; runs and traces; `cases` on a step |
| 26-02 | Your own model checker | a search that reports complete, a violation with its trace, or out of fuel; a trace turned into a theorem |
| 26-03 | Inductive invariants and counterexamples to induction | "at most one leader" is true but not inductive; a failed case read as a state; strengthening |
| 26-04 | Safety on real data | safety stated over the log and fence the storage keeps, never over a flag the bug sets |
| 26-05 | Spec-first with an agent | a contract of locked statements with teeth; three agent replies judged with `./prove ai-check` (milestone 7) |

Also here: a Stretch in 26-02, the review (`26-review`), three AI items (`26-ai1` to `26-ai3`), the Mixed item (`26-mx`, tokens that wrap), and Gate 26, a two-phase config commit, with its twin, a token ring.

## Run it

```sh
./prove check 26-01
./prove check --gate 26
```

## Skills

`abstraction`, `intent` and `acceptance`.

## Elsewhere

Web version: https://indicogni.com/learn/prove-it/26-state-machines/. `CONCEPTS.md` recaps, `HINTS.md` holds hints and rubrics, and `./prove notes 26` writes your `NOTES.md`.
