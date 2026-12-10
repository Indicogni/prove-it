---
id: 26-gate
tier: gate
minutes: 75
lesson: 26-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

# Gate 26: a config change across N replicas

## Requirement

The words in this paragraph (replica, config service, two-phase commit, prepare, coordinator,
commit, abort) are glossed below; lesson 26-00, "Two-phase commit, in one timeline", tells the
story if your path took it.

**Terms used here.** A *replica* is one of several copies of the same data, each on its own
machine, so that the data survives a failed machine. A *config service* holds a program's settings
and sends each change to every replica. The *coordinator* is the one node that decides for all
the replicas. To *prepare* is a replica's yes: it has stored the change and can apply it; to
*refuse* is its no. To *commit* is the coordinator's decision that every replica switches to the
change; to *abort* is its decision that every replica drops it. *Two-phase commit* is the protocol
in two rounds: first every replica prepares or refuses, then the coordinator commits only if every
replica said yes, and aborts otherwise, or earlier, after a timeout, since a silent replica may
have crashed. One run with two replicas, one line per moment:

1. The coordinator asks both replicas to prepare.
2. Replica 1 prepares and answers yes.
3. Replica 2 refuses, answers no, and drops the change.
4. The coordinator decides abort, because one replica refused.
5. Replica 1 drops the change too: both replicas agree.

Deciding commit at moment 2, on one yes, would leave replica 1 switched and replica 2 dropped:
that is the disagreement this gate rules out.

A config service rolls a change out to `n` replicas with two-phase commit. Each replica either
prepares the change or refuses it. A coordinator then decides: commit, once every replica has
voted and none refused, or abort, at any time before it decides (a timeout, for example). Each
prepared replica applies the decision; a replica still working when the coordinator aborts drops
the change. `ConfigCommit.lean` models this with a counting abstraction: the state counts the
replicas in each phase and names none of them, so one model covers every `n`, and the reachable
states cannot be listed for all `n` at once.

The safety property is `Agreement`: no replica switched to the new config while another dropped
it. It is not inductive on its own. Find a statement `Inv` about one state that holds at the start,
is kept by every step from any state that satisfies it, and gives `Agreement`. Then prove
`Agreement` in every reachable state, for every `n`.

Second part: `mutantNext` is a coordinator that commits as soon as one replica has prepared. Run
the supplied checker on it with two replicas, for example by adding a line
`#eval check mutantNext allActs disagree (start 2) 50` at the end of the file in your editor
(delete it before you grade). Then turn the trace it reports into the theorem `mutant_disagrees`.
The checker's code is not part of the proof: what the proof needs is a derivation of `Reach`.
`replay_reach` builds one for you from a `decide` on `replay`.

This is a stage IV gate: the file supplies the model and the statements; you write the invariant
and every proof.

## Required interface

| File | Namespace | Name | Statement or type | You |
|---|---|---|---|---|
| `ConfigCommit.lean` | `ConfigCommit` | `Report`, `successors`, `bfs`, `check` | the checker of lesson 26-02 | read |
| `ConfigCommit.lean` | `ConfigCommit` | `replay`, `Reach`, `replay_reach` | replay a trace; reachability for code; replay ends in a reachable state | read, use |
| `ConfigCommit.lean` | `ConfigCommit` | `Decision`, `Txn`, `start`, `Act`, `Step`, `Reachable` | the protocol as rules | read |
| `ConfigCommit.lean` | `ConfigCommit` | `Agreement` | `(s : Txn) : Prop := ¬ (0 < s.committed ∧ 0 < s.aborted)` | read |
| `ConfigCommit.lean` | `ConfigCommit` | `allCommitted` | `Txn`: three replicas, all committed | read |
| `ConfigCommit.lean` | `ConfigCommit` | `correctNext`, `mutantNext`, `allActs`, `disagree` | the protocol as code, the early-commit coordinator, the events, the bad states | read, run |
| `ConfigCommit.lean` | `ConfigCommit` | `Inv` | `(s : Txn) : Prop` | write the body (region `s1`) |
| `ConfigCommit.lean` | `ConfigCommit` | `inv_start` | `(n : Nat) : Inv (start n)` | prove |
| `ConfigCommit.lean` | `ConfigCommit` | `inv_all_committed` | `Inv allCommitted` | prove |
| `ConfigCommit.lean` | `ConfigCommit` | `inv_step` | `(s t : Txn) (a : Act) (h : Inv s) (ha : Step s a t) : Inv t` | prove |
| `ConfigCommit.lean` | `ConfigCommit` | `inv_agreement` | `(s : Txn) (h : Inv s) : Agreement s` | prove |
| `ConfigCommit.lean` | `ConfigCommit` | `agreement` | `(n : Nat) (t : Txn) (h : Reachable n t) : Agreement t` | prove |
| `ConfigCommit.lean` | `ConfigCommit` | `mutant_disagrees` | `∃ s, Reach mutantNext (start 2) s ∧ disagree s = true` | prove |

The four theorems about `Inv` (`inv_start`, `inv_all_committed`, `inv_step`, `inv_agreement`) are
its kills: an `Inv` that is always true fails `inv_agreement`, one that is always false fails
`inv_start`, and `Agreement` itself fails `inv_step`. The body of `Inv` may use the fields of
`Txn`, the constructors of `Decision`, `Agreement`, numerals, `+`, `<`, `≤`, `=` and the logic of
chapters 03 to 06. It may not use `Reachable`, `Step` or the checker. You may add lemmas in
`helpers`.

Axioms: the standard list (`propext`, `Quot.sound`, `Classical.choice`). `native_decide` is refused.

Tactic policy: what the course has introduced by lesson 26-05 on the software path, for example
`intro`, `cases … with`, `induction … with`, `obtain`, `show`, `unfold`, `constructor`, `exact`,
`refine`, `omega`, `simp_all`, `grind`, `decide` and `decide +kernel`.

## What the grader checks

`./prove check --gate 26` grades the file. A pass means your proofs were checked by the kernel
against the locked statement, and in detail:

- The six theorems are locked, and every supplied definition stays as it is. Your regions are
  `s1`, `helpers` and the GAPs.
- No `sorry` remains, and every proof stays within the standard axioms.
- Vocabulary: the body of `Inv` uses only the names listed above.
- Hidden checks apply your theorems to reachable states with two and three replicas, built rule by
  rule, and check that your `Inv` rules out the counterexample to induction of `Agreement`. Hidden
  witnesses show that the hypotheses of `inv_step`, `inv_agreement` and `agreement` can hold.
- The tactic policy of lesson 26-05.
- In a gate, `axiom`, `set_option`, `native_decide` and the other constructs of AUTHORING §7.9
  are refused in your regions.

How much to trust a local pass: the statement lock, the axiom list, the definition check and the
kernel replay are hard to fake. The tactic policy and the banned-construct check are honour-system
level for a learner who owns the files, because you can edit anything on your machine. Local runs
are not a sandbox: elaborating a Lean file runs code. The sandboxed rung, `lake comparator`, runs through `./prove check --sandbox` on a Linux host with unprivileged user namespaces, and otherwise in CI (lesson 12-05).

The paper item for this gate is `PAPER.md`; its rubric is "26-gate paper rubric" in
`chapters/26-state-machines/HINTS.md`. If the gate fails, read which check and which theorem the
report names; for most checks it also names a lesson to revisit. Retake on the twin
(`./prove check --gate 26 --twin`) after at least a day.

Done when: `./prove check --gate 26` prints "goal met: pass".
