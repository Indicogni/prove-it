<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 12-04-ex1 · Model answer

`spec f` says that for every `n`, `f n` is a multiple of 10 and lies in the window that starts above `n - 5` and ends at `n + 5`: `f n ≤ n + 5` and `n < f n + 5`. Exactly one multiple of 10 lies in that window, and it is the one rounding to the nearest ten picks, with a half going up, so the statement pins the result down. The teammate's two clauses bound the result from above only; `roundDown` and the version that rounds a half down stay below `n` and pass them, and the lower bound is what rejects both. The proof splits on the last digit and lets `omega` check each branch. It does not establish anything about how `roundToTen` behaves on `Int`, or that this window is the rounding rule your users expect.
