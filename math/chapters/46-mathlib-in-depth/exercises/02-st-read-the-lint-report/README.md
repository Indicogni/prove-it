---
id: 46-02-st
tier: read-state
minutes: 7
lesson: 46-02
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Read the lint report

Three demos of lesson 46-02 pin what Mathlib's tools print. Open each file, or run `./prove check` on it from the repository root, and read the pinned output; you change nothing in them. Then write in `ANSWERS.toml`, between the quotes:

1. `unused_decl`: `math/chapters/46-mathlib-in-depth/demos/LintReport.lean` ends with a `#lint` report. Which declaration does the `unusedArguments` block name? Write its name as the file writes it.
2. `rename_only`: suppose the draft renamed only its definition, `pair_sums`, to `pairSums`, with every use, and changed nothing else. Which linter's report would disappear? Write the linter's name.
3. `still_reported`: which report would still name the definition after that rename?
4. `right_target`: in `demos/DeprecatedWrongTarget.lean`, the attribute on `pairSums_ker_dim` names `pairSums_surjective`, and Lean warns. Which declaration of that file should it name?
5. `silence`: Lean's hint there offers one thing to add to the attribute when the difference of types is intended. What is it? Write it as the hint does.
6. `title_kind`: `demos/PrTitle.lean` runs Mathlib's `validateTitle` on two titles. What is the kind of the accepted one?
7. `title_missing`: what does the refused title lack, according to the check? One word.
8. `name_range`: no demo this time. The pair-sums map is onto, so its range has dimension 2: `finrank ℚ (LinearMap.range pairSums) = 2`. What name does Mathlib's naming convention give that statement, inside the file's namespace (no prefix)?

Files: `math/chapters/46-mathlib-in-depth/exercises/02-st-read-the-lint-report/ANSWERS.toml`; the outputs come from the three demos, which you only read.

Done when: `./prove check 46-02-st` prints "goal met: every answer matches the protected answers".
