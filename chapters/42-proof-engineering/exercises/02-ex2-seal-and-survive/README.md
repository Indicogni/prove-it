---
id: 42-02-ex2
tier: core
minutes: 8
lesson: 42-02
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Seal and survive

The course library `QuotaSealed` seals `remaining` with `@[irreducible]` and exports three lemmas: `remaining_eq` (what `remaining` means), `used_charge` and `limit_charge` (what a charge does to each field). It has no lemma for what a charge does to what remains. Your file starts with `import QuotaSealed`, and the grader runs it against two versions of that library. Both export the same three lemma statements; the bodies of `remaining` differ, and you do not get to see them.

1. In the `helpers` region, state and prove the push lemma the library lacks, named as the library would name it: `remaining_charge`, what remains after `q.charge n`, in terms of `q.remaining` and `n`. You may tag it `@[simp]`.
2. Prove the three locked client theorems: a closed example, two charges against one charge of their sum, and a charge that uses up everything left. The two-charge theorem must use your `remaining_charge`.
3. A proof that passes against one version and fails against the other depends on a body. Find it, and go through the lemmas instead.

`rfl` and `decide` stop at the seal on both versions. The file is `chapters/42-proof-engineering/exercises/02-ex2-seal-and-survive/SealAndSurvive.lean`. A math variant of the same skill is `42-02-ex2m`; do either.

**Working without the Infoview.** Your editor cannot load the library: it exists only in the grader's workspace, so the Infoview shows no goals here. Read the library's statements in this README. Put `trace_state` on its own line in a proof and run the check: it prints the goal at that line as an "information" message. Read Lean's message before the line that names a version: a mistake such as a typo fails against every version, and the check still names the first. The grader prints only the failing version's messages, never a passing version's warnings.

Done when: `./prove check 42-02-ex2` prints "goal met: pass".
