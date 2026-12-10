---
id: 04-gate
tier: gate
minutes: 40
lesson: 04-06
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

# Gate 04: the release pipeline

## Requirement

A team ships software through a release pipeline. Ten conditions describe one release, each a
proposition (`Prop`) that may or may not hold:

| Name | Read it as |
|---|---|
| `testsPass` | the tests pass |
| `reviewed` | the change is reviewed |
| `signed` | the release is signed |
| `staged` | the build is staged |
| `hotfix` | the change is a hotfix |
| `onCall` | an engineer is on call |
| `emergency` | there is an emergency |
| `canMerge` | the change may be merged |
| `canDeploy` | the build may be deployed |
| `canAnnounce` | the release may be announced |

Five rules connect them, each a hypothesis that takes its conditions one at a time (lesson 04-03):
tests and review allow a merge (`mergeRule`); a merge and a staged build allow a deploy
(`deployRule`); a merge and a deploy allow an announcement (`announceRule`); a hotfix with an
engineer on call also allows a deploy (`hotfixRule`); an emergency allows an announcement
(`emergencyRule`).

Prove six statements. Four practise the moves of this chapter: close the goals of a split (lesson
04-02), work backward (04-03), work forward with named facts (04-04) and write a term (04-05). The
last two are read-the-proof-state items: a teammate tried each and got stuck.

The statements, the first moves of the first three proofs and the helper names are supplied; you
write the rest inside the GAP regions of `ReleasePipeline.lean`, whose comments say what each is
for.

## Required interface

| File | Namespace | Name | Statement | Axioms |
|---|---|---|---|---|
| `ReleasePipeline.lean` | `ReleasePipeline` | `merge_and_sign` | `(testsPass reviewed signed canMerge : Prop) (mergeRule : testsPass → reviewed → canMerge) (hTests : testsPass) (hReview : reviewed) (hSigned : signed) : signed ∧ canMerge ∧ testsPass` | standard |
| `ReleasePipeline.lean` | `ReleasePipeline` | `deploy_backward` | `(testsPass reviewed staged canMerge canDeploy : Prop) (mergeRule : testsPass → reviewed → canMerge) (deployRule : canMerge → staged → canDeploy) : testsPass → reviewed → staged → canDeploy` | standard |
| `ReleasePipeline.lean` | `ReleasePipeline` | `announce_forward` | `(testsPass reviewed staged canMerge canDeploy canAnnounce : Prop) (mergeRule : testsPass → reviewed → canMerge) (deployRule : canMerge → staged → canDeploy) (announceRule : canMerge → canDeploy → canAnnounce) (hTests : testsPass) (hReview : reviewed) (hStaged : staged) : canAnnounce` | standard |
| `ReleasePipeline.lean` | `ReleasePipeline` | `merge_term` | `(testsPass reviewed signed canMerge : Prop) (mergeRule : testsPass → reviewed → canMerge) (hTests : testsPass) (hReview : reviewed) (hSigned : signed) : canMerge ∧ signed` | standard |
| `ReleasePipeline.lean` | `ReleasePipeline` | `deploy_now` | `(testsPass reviewed staged hotfix onCall canMerge canDeploy : Prop) (mergeRule : testsPass → reviewed → canMerge) (deployRule : canMerge → staged → canDeploy) (hotfixRule : hotfix → onCall → canDeploy) (hTests : testsPass) (hReview : reviewed) (hStaged : staged) (hHotfix : hotfix) : canDeploy` | standard |
| `ReleasePipeline.lean` | `ReleasePipeline` | `announce_now` | `(staged emergency canMerge canDeploy canAnnounce : Prop) (deployRule : canMerge → staged → canDeploy) (announceRule : canMerge → canDeploy → canAnnounce) (emergencyRule : emergency → canAnnounce) (hMerge : canMerge) (hStaged : staged) : canAnnounce` | standard |

"Standard" axioms are `propext`, `Quot.sound` and `Classical.choice` (lesson 05-06). A hidden
witness `ReleasePipeline.Hidden.<name>_witness` applies each theorem to concrete conditions, so no
statement is true only because its hypotheses can never hold together; in those of `deploy_now`
and `announce_now`, `onCall` and `emergency` are `False`.

Tactic policy: the tactics and constructs of chapters 03 and 04, at lesson 04-06: `exact`, `rfl`,
`decide`, `constructor`, the focus dot `·`, `intro`, `apply`, `assumption`, `have`, `show`,
`suffices`, `fun`, application, the anonymous constructor `⟨_, _⟩`, and a `by` inside a term. No
library lemma is needed. `trivial` is refused: it splits `∧` and tries `assumption`.

## The two read-the-proof-state items

Each comes with a teammate's attempt that builds with a `sorry`:
`chapters/04-the-proof-state/demos/GateStuckHotfix.lean` starts with `apply hotfixRule`, and
`chapters/04-the-proof-state/demos/GateStuckEmergency.lean` starts with
`suffices hEm : emergency by exact emergencyRule hEm`. For each one:

1. Put the cursor at the end of each tactic line in turn, or print every step with
   `./prove goals <file>` (one line: `./prove goals <file>:<line>`).
2. Find the first step after which some open goal can no longer be proved. To be sure, give true
   and false values that make every hypothesis true and that goal false (lesson 04-03).
3. In `NOTES.md` (`./prove notes 04`), under "04-gate", name that step and the missing fact;
   grade yourself against "04-gate read-the-state rubric" in `HINTS.md`.
4. Prove the statement in `ReleasePipeline.lean` without that step.

## What the grader checks

A pass of `./prove check --gate 04` means that Lean's kernel (lesson 04-05) re-checked your proof
terms against the locked statements, and that:

- the six theorems exist with exactly the statements above, and every line outside the GAP
  regions is as supplied;
- no `sorry` remains, and each proof's axioms are within the standard list;
- your regions use only the tactic policy above, and no `axiom`, `set_option`, `macro` or other
  construct that changes what Lean accepts;
- the witnesses are proved;
- every hypothesis is used, except `hotfixRule`, `hHotfix` and `emergencyRule`, which belong to
  the routes that get stuck.

Three unused-variable warnings for the tempting routes (`hotfixRule`, `hHotfix`,
`emergencyRule`) are expected in a passing gate; lesson 12-02 explains when such a warning matters.

## What is graded, and what is on your honour

The grader checks what a proof proves, not how you wrote it (`DECISIONS/open-04-gate-skill-checks.md`).
The supplied `constructor`, bullets and `have hDeploy` line make you work inside the structure of
`merge_and_sign` and `announce_forward`. Three things stay on your honour:

- **The moves.** In `deploy_backward` and `deploy_now`, one `exact` with a whole term passes as
  well as `apply` and bullets.
- **Using `hDeploy`.** The last region of `announce_forward` passes even if it rebuilds the fact
  instead of using the name.
- **Term mode in `merge_term`.** A `by` block passes too.

The step you name for each read-the-proof-state item is self-graded, like the paper item.

A local pass holds only while you leave the course's checking files alone, and elaborating a file
runs code; lesson 00-05 and `START.md` say when to use the sandboxed check.

The paper item is `PAPER.md` (rubric: "04-gate paper rubric" in `HINTS.md`). If the gate fails,
the report names the check, the theorem and usually a lesson to revisit. Retake on the twin
(`./prove check --gate 04 --twin`) after at least a day.
On the math lens you may take the twin first; the primary is then your retake.

Done when: `./prove check --gate 04` prints "goal met: pass".
