---
id: 26-gate-twin
tier: twin
minutes: 75
lesson: 26-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

# Gate 26, twin: one writer at a time on a token ring

## Requirement

Six words first. An *append-only audit log* is a record that only grows: a writer may add an
entry at the end and may never change or remove one. The *critical section* is the stretch of a
writer's code in which it appends; *mutual exclusion* means at most one writer is in it at a time.
A *token ring* passes one token from writer to writer in a fixed cycle, and only the holder may
enter the critical section. An *epoch* is a counter put on each newly made token, used as lesson
26-04 uses fencing tokens. The monitor below is the ring's *failure detector*: its `timeout` rule
is a *timeout*, a decision to act as if the token were lost after waiting without news (lesson
26-00, "Crashes, pauses and timeouts", tells the story if your path took it).

`n + 1` writers share one append-only audit log, and only the writer that holds the token may
append. A holder passes the token on by a message and becomes idle; an idle writer receives it.
A holder enters the critical section, appends, and leaves still holding the token. The network may
lose a token on the wire. A monitor watches the ring: once no copy is left anywhere, it times out
and goes into recovery, and in recovery it makes a new token for an idle writer and goes back to
watching. `TokenRing.lean` models this with a counting abstraction: the state counts idle writers
and copies of the token, names no writer, and records the monitor's mode, so one model covers
every `n`.

The monitor is an idealised failure detector. Its `timeout` guard reads every copy of the token in
the ring, which no real node can observe: a timeout cannot tell a lost token from a slow one
(lesson 26-00), and a guard should read only what the acting node can observe (lesson 26-01). The
model keeps it so that the twin has the shape of the gate; the proof is about this idealised ring,
not a real one. A real ring puts an epoch on each new token and fences holders of older epochs, as
the storage of lesson 26-04 fences old leases. The second part's `mutantNext` is what a real
timeout does without epochs.

The safety property is `MutualExclusion`: at most one writer appends at a time. It is not
inductive on its own. Find a statement `RingInv` about one state that holds at the start, is kept
by every step from any state that satisfies it, and gives `MutualExclusion`. Then prove
`MutualExclusion` in every reachable state, for every `n`. Watch the event that loses a token and
the one that makes a new one, and ask what the invariant must say in each mode of the monitor.

Second part: `mutantNext` is a writer that makes its own token after waiting too long, whether or
not one still exists. Run the supplied checker on it with three writers, for example by adding a
line `#eval check mutantNext allActs twoAppending (start 2) 50` at the end of the file in your
editor (delete it before you grade). Then turn the trace it reports into the theorem
`mutant_breaks`: what the proof needs is a derivation of `Reach`, and `replay_reach` builds one
for you from a `decide` on `replay`.

This is a stage IV gate: the file supplies the model and the statements; you write the invariant
and every proof.

## Required interface

| File | Namespace | Name | Statement or type | You |
|---|---|---|---|---|
| `TokenRing.lean` | `TokenRing` | `Report`, `successors`, `bfs`, `check` | the checker of lesson 26-02 | read |
| `TokenRing.lean` | `TokenRing` | `replay`, `Reach`, `replay_reach` | replay a trace; reachability for code; replay ends in a reachable state | read, use |
| `TokenRing.lean` | `TokenRing` | `Mode`, `Ring`, `start`, `Act`, `Step`, `Reachable` | the protocol as rules | read |
| `TokenRing.lean` | `TokenRing` | `MutualExclusion` | `(s : Ring) : Prop := s.inCS ≤ 1` | read |
| `TokenRing.lean` | `TokenRing` | `oneAppending` | `Ring`: three writers, one appending | read |
| `TokenRing.lean` | `TokenRing` | `correctNext`, `mutantNext`, `allActs`, `twoAppending` | the protocol as code, the impatient writer, the events, the bad states | read, run |
| `TokenRing.lean` | `TokenRing` | `RingInv` | `(s : Ring) : Prop` | write the body (region `s1`) |
| `TokenRing.lean` | `TokenRing` | `ringInv_start` | `(n : Nat) : RingInv (start n)` | prove |
| `TokenRing.lean` | `TokenRing` | `ringInv_one_appending` | `RingInv oneAppending` | prove |
| `TokenRing.lean` | `TokenRing` | `ringInv_step` | `(s t : Ring) (a : Act) (h : RingInv s) (ha : Step s a t) : RingInv t` | prove |
| `TokenRing.lean` | `TokenRing` | `ringInv_safe` | `(s : Ring) (h : RingInv s) : MutualExclusion s` | prove |
| `TokenRing.lean` | `TokenRing` | `mutual_exclusion` | `(n : Nat) (t : Ring) (h : Reachable n t) : MutualExclusion t` | prove |
| `TokenRing.lean` | `TokenRing` | `mutant_breaks` | `∃ s, Reach mutantNext (start 2) s ∧ twoAppending s = true` | prove |

The four theorems about `RingInv` (`ringInv_start`, `ringInv_one_appending`, `ringInv_step`,
`ringInv_safe`) are its kills: a `RingInv` that is always true fails `ringInv_safe`, one that is
always false fails `ringInv_start`, and `MutualExclusion` itself fails `ringInv_step`. The body of
`RingInv` may use the fields of `Ring`, the constructors of `Mode`, `MutualExclusion`, numerals, `+`, `<`, `≤`, `=` and the
logic of chapters 03 to 06. It may not use `Reachable`, `Step` or the checker. You may add lemmas
in `helpers`.

Axioms: the standard list (`propext`, `Quot.sound`, `Classical.choice`). `native_decide` is refused.

Tactic policy: what the course has introduced by lesson 26-05 on the software path, for example
`intro`, `cases … with`, `induction … with`, `obtain`, `show`, `unfold`, `constructor`, `exact`,
`refine`, `omega`, `simp_all`, `grind`, `decide` and `decide +kernel`.

## What the grader checks

`./prove check --gate 26 --twin` grades the file. A pass means your proofs were checked by the
kernel against the locked statement, and in detail:

- The six theorems are locked, and every supplied definition stays as it is. Your regions are
  `s1`, `helpers` and the GAPs.
- No `sorry` remains, and every proof stays within the standard axioms.
- Vocabulary: the body of `RingInv` uses only the names listed above.
- Hidden checks apply your theorems to reachable states of rings with three and four writers,
  built rule by rule, among them one where the token was lost and remade, and check that your
  `RingInv` rules out the counterexample to induction of `MutualExclusion`. Hidden witnesses show
  that the hypotheses of `ringInv_step`, `ringInv_safe` and `mutual_exclusion` can hold.
- The tactic policy of lesson 26-05.
- In a gate, `axiom`, `set_option`, `native_decide` and the other constructs of AUTHORING §7.9
  are refused in your regions.

How much to trust a local pass: the statement lock, the axiom list, the definition check and the
kernel replay are hard to fake. The tactic policy and the banned-construct check are honour-system
level for a learner who owns the files, because you can edit anything on your machine. Local runs
are not a sandbox: elaborating a Lean file runs code. The sandboxed rung, `lake comparator`, runs through `./prove check --sandbox` on a Linux host with unprivileged user namespaces, and otherwise in CI (lesson 12-05).

The paper item for the twin is `PAPER.md`; its rubric is "26-gate-twin paper rubric" in
`chapters/26-state-machines/HINTS.md`. If the twin fails, read which check and which theorem the
report names; for most checks it also names a lesson to revisit.

Done when: `./prove check --gate 26 --twin` prints "goal met: pass".
