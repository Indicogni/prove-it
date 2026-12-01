<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 10-03-ex1 · Model answer

`grind [clampBackoffMs]` names the definition, so its defining equation is in play: `grind` fires it on the term `clampBackoffMs rawMs minMs maxMs`, splits the two `if`s, and in each branch the bound is a linear fact that its arithmetic solver closes, using `hValid` in the branch where the clamp returns `maxMs`. A bare `grind` fails, and its assignment gives the clamp a value below `minMs` at inputs where the real clamp would not return it: a black box, not a counterexample. The theorem says nothing about the upper bound, about callers passing `minMs ≤ maxMs`, or about the retry loop that uses the clamp.


**Not a solution, though the check passes today.** The check asks for `grind` in the proof, and it counts a `grind` that never sees the goal: `have _t : 1 = 1 := by grind`, followed by `fun_cases clampBackoffMs rawMs minMs maxMs <;> omega`, prints "goal met: pass" on a scratch copy. That proof is correct, but it practises nothing this item asks for: `grind` was told nothing and proved `1 = 1`. The engine request to count only a `grind` that runs on the theorem's own goal is `DECISIONS/open-10-engine-requests.md` §5.3 and §6.
