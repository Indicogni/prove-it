<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
Folds a comparison of two literals to `bool true`, since every threshold in production is below its reading, and narrows `KeepsValue` to the case the dashboard uses: a sum of two literals keeps its value.

Fails: a hidden check applies `KeepsValue` to every term of either type, and a hidden check folds a comparison. The narrowed statement says nothing about flags, so the wrong folding of `le` passes it, and it still refutes `keepLeft`.

lesson: 40-02
