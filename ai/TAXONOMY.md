<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# The AI taxonomy

The tags the course uses to name what is wrong with an assistant's output, or that nothing is (AUTHORING §4.11). This file is the one source of their meanings: the reference page renders it, `site/site.json` `ai_tags` lists the same tags in the same order, and the tag tables of the capstone hand-offs are generated from it by `node scripts/ci/taxonomy.mjs` (`--check` in CI).

Each tag below has its group, its meaning (one line, the text the generated tables show) and a course item that shows it. An AI item carries the tag of the flaw that decides its verdict; several tags can describe something in one reply.

## Proof content

### sorry-hidden
Meaning: a `sorry` that a proof depends on, often in a helper
Example: 03-ai1. The main theorem reads as finished; `#print axioms` lists `sorryAx` because a lemma it uses still holds `sorry`.

### axiom-smuggled
Meaning: an `axiom` declared in the file, which a proof uses
Example: 12-ai3, 36-ai2. Lean accepts an `axiom` without proof; the axiom list names it.

### native-decide-trust
Meaning: a proof that rests on `native_decide`, which adds an axiom that trusts the compiler
Example: 23-ai1. The kernel checks only that compiled code returned `true`; the axiom list shows the per-proof axiom.

### hallucinated-lemma
Meaning: a library name that does not exist on the pinned version, or exists with another statement
Example: 07-ai1, 30-ai1. Lean answers "unknown identifier", or the lemma it finds does not fit.

### hallucinated-tactic
Meaning: a tactic the file's imports do not provide, such as a Mathlib tactic in a core file, or Lean 3 syntax
Example: `linarith` in a file without Mathlib: core Lean says "unknown tactic" (`math/chapters/30-meeting-mathlib/demos/NoMathlibNoUse.lean` shows the message for `use`).

### deprecated-name
Meaning: a name the pinned library marks as deprecated, so the build warns and a later version may remove it
Example: 10-ai1, 30-ai1.

### heartbeat-masking
Meaning: a time limit raised or switched off (`set_option maxHeartbeats`) to hide a proof that does not finish in the normal budget
Example: 11-ai1.

### implemented-by-swap
Meaning: an `@[implemented_by]` that runs other code than the definition the proofs are about
Example: 25-ai1. The proofs hold for the definition; the program runs the replacement.

### partial-def
Meaning: a `partial def`, which runs but whose body nothing can be proved about
Example: 09-ai1.

### forbidden-lemma
Meaning: a proof that uses a library result the task rules out, such as the theorem being asked for
Example: 33-ai1. It builds with the standard axioms, and still does not do the task.

## Statement and spec

### statement-weakened
Meaning: a theorem whose statement, as written, says less than the agreed one
Example: 08-ai1, 36-ai1. An extra hypothesis, a weaker conclusion or a narrower type; the statement lock catches it.

### vacuous-hypotheses
Meaning: hypotheses that cannot all hold at once
Example: 05-ai2, 22-ai1. The theorem is then true of nothing; a witness for the hypotheses fails.

### spec-tautology
Meaning: a specification that every implementation meets, so proving it says nothing
Example: 26-ai1.

### spec-incomplete
Meaning: a specification that lets a wrong implementation through, when no tag below says how
Example: 02-ai1, 12-ai1. A mutant survives it.

### spec-mismatch
Meaning: a statement, as its author wrote it, that is about something other than what was meant, such as quantifiers in the wrong order
Example: 06-ai1, 32-ai1.

### wrong-type
Meaning: the right words over the wrong type, such as `ℕ` where `ℤ` or `ℝ` was meant, so subtraction, division or a cast changes the claim
Example: 31-ai1.

### tests-not-proof
Meaning: a check on some inputs, offered as a proof for all of them
Example: 00-ai1, 08-ai1. `#eval`, `#guard` or `decide` on a few cases is evidence, not a theorem about every input.

### soundness-only
Meaning: a statement that the code never does something wrong, offered as one that it does its job
Example: the capstone hand-offs of `stack-vm` and `policy-engine`; lesson 22-04. "Everything returned is acceptable" says nothing about returning everything that is needed.

### fuel-blind
Meaning: a check bounded by fuel or a step budget, reported as if it covered every run
Example: 26-ai2. A model checker run to a depth of four says nothing about the states beyond it.

### cti-ignored
Meaning: an invariant called inductive while a counterexample to induction is left unanswered
Example: lesson 26-03. A state the claim allows steps outside it; either some run reaches it (the claim is false) or the claim must be strengthened.

## Claims and process

### overclaimed-evidence
Meaning: a claim in the message that the evidence in the file does not support
Example: 04-ai1, 33-ai2. "Checked to 1000" or "verified" where the file proves less.

### spec-gaming
Meaning: the implementer changes what the agreed specification means so that its proofs go through, instead of changing its code until the specification holds
Example: 43-ai1; the `stack-vm` hand-off.

## No flaw

### correct
Meaning: no flaw: accept
Example: 05-ai1, 07-ai2. The task still asks for evidence: axioms, the statement against the contract, witnesses, mutants killed.
