---
id: 42-04-ex2
tier: core
minutes: 8
lesson: 42-04
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Span three versions

Not every client can upgrade on the same day. Your file is shared by teams on three versions of the quota library, so `./prove check` runs it against all three: version 1 calls two lemmas `charge_charge` and `remaining_le`; version 2 renamed them `charge_add` and `remaining_le_limit` and kept the old names as deprecated aliases; version 3 deleted the aliases. Neither spelling of those two lemmas exists in every version.

What every version shares: the definitions (`remaining`, `charge`, `reset`), the characterizing lemma `remaining_eq : q.remaining = q.limit - q.used`, and the lemmas `used_charge`, `limit_charge`, `remaining_charge` and `remaining_reset` under the same names.

1. In the `helpers` region, state and prove your own versions of the two renamed facts, from what all three versions share, under names no version uses: `merge_charges (a b : Nat) (q : Quota) : (q.charge a).charge b = q.charge (a + b)` (from the definition of `charge`), and `remaining_le_limit' (q : Quota) : q.remaining ≤ q.limit` (from `remaining_eq`). The check confirms that each helper states this.
2. Prove the three locked theorems with your helpers and the shared lemmas. A bare `simp`, `simp_all` and `grind` are refused here: every version tags its own merge lemma `@[simp]`, so a bare `simp` would find it without your proof naming anything. `simp only […]` is allowed.
3. Run the check. A proof that cites `charge_charge` fails against version 3; one that cites `charge_add` fails against version 1. The check names the version.

The file is `chapters/42-proof-engineering/exercises/04-ex2-span-three-versions/SpanThreeVersions.lean`. It writes `import QuotaLib`; `./prove check` supplies each version in turn, so check this item in the terminal. The math variant of this item is `42-04-ex2m`; do either.

**Working without the Infoview.** Your editor cannot load the library: it exists only in the grader's workspace, so the Infoview shows no goals here. Read the library's statements in this README. Put `trace_state` on its own line in a proof and run the check: it prints the goal at that line as an "information" message. Read Lean's message before the line that names a version: a mistake such as a typo fails against every version, and the check still names the first. The grader prints only the failing version's messages, never a passing version's warnings.

Done when: `./prove check 42-04-ex2` prints "goal met: pass".
