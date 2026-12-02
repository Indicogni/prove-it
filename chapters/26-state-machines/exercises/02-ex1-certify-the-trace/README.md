---
id: 26-02-ex1
tier: warm-up
minutes: 6
lesson: 26-02
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Certify the regrant trace

The lock service gets one more event. When the server hears nothing back about a grant in flight, it assumes the grant was lost and sends a second grant, to another node: `Act.regrant` in `withRegrant`. Nobody stops the first grant. The file holds the lesson's model checker, `replay`, `Reach` and `replay_reach`, all supplied and proved.

1. Open the file in your editor and read the output of the `#eval` line: the checker's report on `withRegrant`. Write the trace down. `./prove check` does not run that line, and says so in a warning that begins "this `#eval` was not run while your file was checked": the checker refuses to run compiled code that it cannot rule out doing input or output. The warning is expected, and it does not change the verdict. Without an editor, `./prove live chapters/26-state-machines/exercises/02-ex1-certify-the-trace/CertifyTrace.lean` prints a link that runs the file in the browser, where the `#eval` output shows beside the line.
2. GAP `g1`: prove `regrant_two_leaders`, read "some state is reachable in the handoff with a regrant, and it has two leaders". Name the state with `refine ⟨…, ?_, by decide⟩`, then certify the trace with `replay_reach`, as in `two_leaders_real` of the lesson.

Two answers that look close fail for the reason the lesson gives: `decide` alone cannot search the states for you, and naming the state without a run leaves the reachability goal open.

File: `chapters/26-state-machines/exercises/02-ex1-certify-the-trace/CertifyTrace.lean`

Done when: `./prove check 26-02-ex1` prints "goal met: pass".
