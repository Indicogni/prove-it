---
id: 26-02-st
tier: read-state
minutes: 8
lesson: 26-02
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Read the trace

A teammate found a run of the handoff with expiry that ends with two leaders, eight events long, and asks where it goes wrong. Replay it one event at a time. `chapters/26-state-machines/demos/TeammateRun.lean` has one `#eval` line per prefix of the run: the first replays no event, the next one event, and so on. Open it in your editor and put the cursor on each `#eval` line in turn; the Infoview shows the state that prefix reaches. `./prove check` prints only the verdict for that file, not the values. Without an editor, `./prove live chapters/26-state-machines/demos/TeammateRun.lean` prints a link that runs the file in the browser, where each `#eval` output shows beside its line.

1. In `ANSWERS.toml`, next to this README, answer two questions, each with a number: after which event (counting from 1) does the server first hold a copy of the lease while a node leads; and after the seventh event, how many grants are in flight?
2. Prove `teammate_run_ends` in `ReadTheTrace.lean`: where the whole run ends. The statement is locked.

Repo path: `chapters/26-state-machines/exercises/02-st-read-the-trace/`

Done when: `./prove check 26-02-st` prints "goal met: pass".
