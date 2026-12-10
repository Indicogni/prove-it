<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
Evaluates `le` with `<`: the thresholds in our configs are never equal to the readings, so the two always agree.

Fails: a hidden check evaluates `le` on two equal numbers. `KeepsValue` and `TwiceIsOnce` relate `fold` to `eval`, so they hold for this `eval` too; only the hidden evaluations pin `eval` itself.

lesson: 40-01
