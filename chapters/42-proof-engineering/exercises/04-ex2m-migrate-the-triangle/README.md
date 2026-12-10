---
id: 42-04-ex2m
tier: core
minutes: 8
lesson: 42-04
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Migrate the triangle

The triangular-number library `TriLib` (`tri n = 0 + 1 + ⋯ + n`) has moved on. Version 2 renamed `tri_succ` to `tri_add_one`, the `n + 1` spelling that Lean's own library moved to, and kept `tri_succ` as a deprecated alias. Version 3 deleted the alias, and `tri_zero` is no longer tagged `@[simp]`. Both versions keep `tri_add_one` (tagged `@[simp]`) and Gauss's formula doubled, `two_mul_tri : 2 * tri n = n * (n + 1)`.

Prove two divisibility facts so that one proof text passes against version 2 and version 3. `a ∣ b` is read "a divides b" (typed `\mid`); it means `b = a * c` for some `c`, so it can be proved by naming `c`.

1. In the `helpers` region, state and prove closed forms: `tri (2 * k) = k * (2 * k + 1)`, and `tri (2 * k + 1) = (k + 1) * (2 * k + 1)`. Gauss's formula gives the first without any division; the second is one step further.
2. Prove `dvd_tri_two_mul` and `succ_dvd_tri_two_mul_add_one` by rewriting with your closed forms.
3. Use only names both versions have. A proof that cites `tri_succ`, or whose `simp` needs `tri_zero` to close a goal, passes against version 2 and fails against version 3.

The file is `chapters/42-proof-engineering/exercises/04-ex2m-migrate-the-triangle/MigrateTheTriangle.lean`. It writes `import TriLib`; `./prove check` supplies each version in turn, so check this item in the terminal. The code variant of this item is `42-04-ex2`; do either.

**Working without the Infoview.** Your editor cannot load the library: it exists only in the grader's workspace, so the Infoview shows no goals here. Read the library's statements in this README. Put `trace_state` on its own line in a proof and run the check: it prints the goal at that line as an "information" message. Read Lean's message before the line that names a version: a mistake such as a typo fails against every version, and the check still names the first. The grader prints only the failing version's messages, never a passing version's warnings.

Done when: `./prove check 42-04-ex2m` prints "goal met: pass".
