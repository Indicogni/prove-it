<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
Cites Mathlib's monotone convergence theorem (`tendsto_atTop_ciSup`, the tool of lesson 35-05) for the main theorem through two added imports, lesson 35-05's `Mathlib.Topology.Order.MonotoneConvergence` and `Mathlib.Analysis.SpecificLimits.Basic` (which brings the order topology instance the theorem needs on `ℝ`). It names nodes 1 and 2 in dead `have`s, so `names_used` alone would let it through. The file elaborates on its own. Refused by the overlay (the file's header is fixed: each added `import` line is named) and by the absence check, which names each forbidden result the imports make available.

lesson: 35-05
