---
id: 22-04-ex2
tier: core
minutes: 8
lesson: 22-04
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# The first late timestamp

A service reads its sorted log of request timestamps from a given time on. It asks a binary search for the first index whose timestamp is at least that time: `lowerBound arr target lo hi hHi`. When no cell in the window is late enough, the answer is `hi`, one past the window. The search never returns `none`, so its two promises are about the index it returns.

1. Prove `lowerBound_bounds`: if `lo ≤ hi`, the answer lies between `lo` and `hi`. Follow the search with `fun_induction`; each recursive case needs `ih` for the smaller window, and then `omega`.
2. Prove `lowerBound_below`: in a sorted array, every cell from `lo` up to the answer holds a value below `target`. This is the "nothing earlier is missed" half. One recursive case keeps the left part and needs no sortedness. The other moves right, past `mid`: split on whether `k` is at most `mid`, and use `hSorted` where it is.
3. Delete both `-- GAP` markers. The witness `lowerBound_below_witness` is supplied: in `stamps`, the first timestamp at or after 10 is at index 2, so cell 1 lies before the answer, and your theorem says it is earlier than 10. The witness is not about its conclusion, which `decide` could check alone: its point is that the theorem's hypotheses, the precondition and the run, hold for one real input, so the theorem is not true only because they never hold.

File: `chapters/22-hoare-triples/exercises/04-ex2-the-first-late-timestamp/LowerBound.lean`

Done when: `./prove check 22-04-ex2` prints "goal met: pass".
