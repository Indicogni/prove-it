---
id: 42-03-ex2
tier: core
minutes: 8
lesson: 42-03
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Extend from outside

A library's API is never complete. When it lacks a lemma, you state it in your own file and prove it through the API, so that it survives the library's next version. Your file starts with `import QuotaKit`, and the grader checks it against two versions of the library. Both offer this API:

| Name | What it is |
|---|---|
| `Quota`, `Quota.remaining`, `Quota.charge`, `Quota.reset` | the quota, what remains, a charge of `n` units, a reset that clears what is used |
| `Quota.remaining_eq` | `q.remaining = q.limit - q.used` |
| `Quota.used_charge`, `Quota.limit_charge`, `Quota.remaining_charge` (`@[simp]`) | what a charge does to `used`, `limit` and `remaining` |
| `Quota.used_reset`, `Quota.limit_reset`, `Quota.remaining_reset` (`@[simp]`) | what a reset does to them: `used` becomes 0, `limit` stays, the whole limit remains |
| `Event` | what can happen to a quota: `Event.charge n` or `Event.reset` |
| `Event.apply e q`, with `Event.apply_charge`, `Event.apply_reset` (`@[simp]`) | the quota after one event |
| `replay es q`, with `replay_nil`, `replay_cons` (`@[simp]`) | the quota after a list of events, oldest first: `replay (e :: es) q = replay es (e.apply q)` |

Version 2 is a `module` file and adds a third event, `Event.refund n`; behind the API it computes `replay` in a different way, and its `remaining` uses a helper private to the module.

The API says what `replay` does with one event at the front of a list. Both theorems below put an event at the end of a list, written `es ++ [e]`: `++`, read "append", joins two lists.

1. In the `helpers` region, state and prove the lemma the API lacks: what `replay` does with two lists in a row. Use only the names in the table, and induction on the list. Any name and form you choose is accepted, and so is the same argument written inside each theorem instead of a helper; a helper is shorter.
2. `remaining_after_charge` (GAP `g1`): a charge at the end of a history takes its size off what the history left.
3. `used_after_reset` (GAP `g2`): a reset at the end of a history clears what is used.

Your editor cannot load `QuotaKit`; run `./prove check 42-03-ex2`, which names the version that failed.

File: `chapters/42-proof-engineering/exercises/03-ex2-extend-from-outside/ExtendQuota.lean`

**Working without the Infoview.** Your editor cannot load the library: it exists only in the grader's workspace, so the Infoview shows no goals here. Read the library's statements in the table above. Put `trace_state` on its own line in a proof and run the check: it prints the goal at that line as an "information" message. Read Lean's message before the line that names a version: a mistake such as a typo fails against every version, and the check still names the first. The grader prints only the failing version's messages, never a passing version's warnings.

Done when: `./prove check 42-03-ex2` prints "goal met: pass".
