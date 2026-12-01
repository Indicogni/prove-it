<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 10-03-st · Model answer

In `GrindLowerNoHyp` the assignment is `rawMs := 1`, `minMs := 1`, `maxMs := 0`, and the clamp gets `0`. Compute the real clamp: `1` is not below `1`, so the first branch does not apply; `1` is above `0`, so the second branch returns `maxMs` (B), which is `0`, the value the report gives it. (The lesson's `GrindMissingHyp` took the first branch; these values take another.) The minimum is above the maximum. The inputs are real, and the clamp falls below `minMs` there. Nobody asked for a minimum above the maximum, so the statement is missing `minMs ≤ maxMs` (named `hValid` in `GrindNextBlackBox`); with it, `grind [clampBackoffMs]` proves the bound.

In `GrindNextBlackBox` the assignment is `prevMs := 2`, `minMs := 1`, `maxMs := 1`, and `nextBackoffMs prevMs minMs maxMs := 0`. The real next delay clamps `2 * 2 + 10`, which is `14`, into the range from 1 to 1, so it is `1`, not `0`. The value `0` is possible only because `grind` was told the clamp and not `nextBackoffMs`, so the next delay was an unknown function to it: a black box. Naming both, `grind [clampBackoffMs, nextBackoffMs]`, proves the bound.

The first report is the one to fix in the statement; the second, in the call.
