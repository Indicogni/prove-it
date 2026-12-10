---
id: 46-02-ex2
tier: core
minutes: 10
lesson: 46-02
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Ready for review

A contributor sends you a small file about the **difference map** `diffs : ℚ³ → ℚ²`, `(x, y, z) ↦ (x − y, y − z)`, before opening a pull request. Its formula and its surjectivity are done. Bring the file to the point where a reviewer can start reading: prove `finrank_ker_diffs` in GAP `g1` (the kernel of `diffs` is a line), and give the file what a reviewer expects in GAP `s1`.

Leave the lines of `def diffs` as they are; the locked `diffs_apply` pins its formula. The GAP marker of `s1` sits on its own comment line above them: replace that line with what a reviewer expects. Lemmas of your own go in the `helpers` region, to the same standard. The search tactics (`exact?`, `apply?`, `rw?`, `simp?`, `hint`, `show_term`), `aesop` and `@[nolint …]` are refused; run the search tactics in a scratch file.

A hidden check runs `#lint` on the whole file, as a reviewer would. When it fails, `./prove check` prints the report on one line after "a hidden check failed:": it starts `-- Found`, then gives each linter's block in turn (`/- The <linter> linter reports: … -/`, then the declarations it names). The report may be cut short with `…`, and when several linters report, the later blocks may not appear at all. To read it whole, add a line `#lint` at the end of the file in your editor, read the report in the Infoview, block by block as lesson 46-02's reveal does, and delete the line before you check. The sentence at the end of the one-line report, "Your definitions do not yet behave as the exercise requires", is the course's wrapper, not the linter: a lint report is about names, docstrings and arguments, not about what your definition computes.

The file is `math/chapters/46-mathlib-in-depth/exercises/02-ex2-ready-for-review/DiffsApi.lean`. It needs the math package (`cd math && lake exe cache get`, once).

Done when: `./prove check 46-02-ex2` prints "goal met: pass".
