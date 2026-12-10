---
id: 42-03-st
tier: read-state
minutes: 6
lesson: 42-03
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Where the proof leaves the API

A teammate proved `charge_exhausts`, "charging everything that remains leaves nothing", against version 1 of the quota library. Version 1 is an ordinary Lean file whose README lists this API: `Quota`, `Quota.remaining`, `Quota.charge`, `Quota.remaining_eq`, `Quota.used_charge`, `Quota.limit_charge`, `Quota.remaining_charge`. Against version 2, a `module` file, the proof stops building. It does not stop because the module system hides a body from it: a plain file, as the teammate's and yours are, still sees the bodies of a module's public definitions. It stops because version 2's internals differ from version 1's: the proof reached a name that version 2 does not have. Read the proof in `chapters/42-proof-engineering/demos/ClientInternals.lean`, which copies version 1 into the same file:

```sh
./prove goals chapters/42-proof-engineering/demos/ClientInternals.lean --anchors
```

Or open it in the editor and put the cursor at the end of each tactic line of `charge_exhausts` in turn. After each line, compare the names in the goal with the API list.

1. In `ANSWERS.toml`, next to this README, answer two questions: the first tactic line after which the goal mentions a name that is not in the API (copy the tactic, without the comment after it), and that name, written as the goal shows it.
2. Prove `charge_exhausts` in `StayInside.lean` so that it passes against both versions. The statement is locked.

File: `chapters/42-proof-engineering/exercises/03-st-where-the-proof-leaves-the-api/StayInside.lean`

**Working without the Infoview.** Your editor cannot load the library: it exists only in the grader's workspace, so the Infoview shows no goals here. Read the library's statements in this README. Put `trace_state` on its own line in a proof and run the check: it prints the goal at that line as an "information" message. Read Lean's message before the line that names a version: a mistake such as a typo fails against every version, and the check still names the first. The grader prints only the failing version's messages, never a passing version's warnings.

Done when: `./prove check 42-03-st` prints "goal met: pass".
