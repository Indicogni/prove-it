---
id: 42-01-ex2
tier: core
minutes: 8
lesson: 42-01
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Survive version 2

Your file starts with `import QuotaLib`. The grader checks it twice: once against version 1 of the quota library and once against version 2. It passes only if it passes against both.

Version 1 is `chapters/42-proof-engineering/examples/QuotaLib.lean` plus three more declarations: `Event` (what can happen to a quota: `charge n` or `reset`), `apply e q` (the quota after one event) and `replay es q` (the quota after a list of events, oldest first). Version 2 changes two things, both of which its authors call compatible:

- `Quota.remaining_charge` is no longer tagged `@[simp]`. It still exists, with the same statement.
- `Event` gains a third kind of event, `refund n`, written between `charge n` and `reset`; `apply` and `replay` handle it.

State a proof's dependencies by name, not by position or by the simp set:

1. `charges_after_reset_bound`: after a reset, two charges leave at least the limit minus their sum. Ask `simp?` which lemmas it uses against version 1 and pin them.
2. `limit_apply`: no event changes the limit. A proof that lists the cases of version 1 fails against version 2, whether the cases are bullets or named alternatives. Write one proof text that holds for every kind of event, now and after the next one is added. `CONCEPTS.md`, "One proof text for every case", shows the shape on another statement (`demos/UniformCases.lean`).
3. `limit_replay`: no list of events changes the limit, whatever the starting quota. The starting quota changes as the list is consumed, so the induction must hold for every starting quota: `induction … generalizing` (lesson 08-04).

A bare `simp`, `simp_all` and `grind` are refused in this item: a bare `simp` in the middle of a proof is the fragile shape this lesson replaces. `simp only […]` is allowed, and `simp?` stays available for exploring until you replace it.

Your editor cannot load `QuotaLib`: the module exists only inside the grader's workspace, where `./prove` builds each version. Write the proofs here, then run `./prove check 42-01-ex2`; it prints Lean's messages and names the version that failed.

**Working without the Infoview.** Three routes, each checked on this item. Read the library itself: version 1 is `examples/QuotaLib.lean` plus `Event`, `apply` and `replay` as described above. Put `trace_state` on its own line inside a proof and run `./prove check 42-01-ex2`: the goal at that line is printed as an "information" message. Leave `simp?` in a proof and run the check: the suggestion is printed, and the check refuses the `simp?` until you replace it. When the check names a version, the failure may still have nothing to do with the versions (a typo fails against both); read Lean's message before the version line. The grader does not print a passing version's warnings.

File: `chapters/42-proof-engineering/exercises/01-ex2-survive-version-two/SurviveVersionTwo.lean`

Done when: `./prove check 42-01-ex2` prints "goal met: pass".
