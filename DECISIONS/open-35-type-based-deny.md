<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-35 A type-based deny for the ε–N items

Status: engine side triaged 2026-12-08, engine requests resolved 2026-12-08 (Mastery pre-flight) ("Engine owner triage (Mastery pre-flight, 2026-12-08)", below); earlier status: open (engine owner). Not blocking the build; it limits what a pass of the ε–N items certifies. Recorded 2026-12-02 by the chapter 35 fixer (round 2).

## Evidence

`constructs_deny` refuses the library names a learner writes, not the constants a proof ends up using. A reviewer passed `35-01-ex1` and `35-01-ex2` with `tendsto_one_div_atTop_nhds_zero_nat`, `.comp`, `.const_mul` / `.mul_const`, `tendsto_order` and `Filter.eventually_atTop`, none of them on the round-1 lists. The fixer reproduced both on a scratch copy: with the round-1 `check.toml`, `./prove --root <copy> check 35-01-ex1` (and `35-01-ex2`) printed "goal met: pass … tactics within the 35-01 policy". Because `Filter.Tendsto` is denied as a written name only, a lemma whose *statement* concludes `Filter.Tendsto` can be used without ever writing that name.

## What the chapter does now

Every ε–N item (35-01-ex1, 35-01-ex2, 35-02-ex2, 35-03-ex1, 35-03-ex2, 35-03-ex3, 35-05-ex1) also denies the named routes that exist on the pin: `tendsto_order`, `Filter.eventually_atTop`, `Filter.tendsto_atTop'`, `Metric.tendsto_atTop'`, `tendsto_one_div_atTop_nhds_zero_nat`, `tendsto_one_div_add_atTop_nhds_zero_nat`, `tendsto_inv_atTop_nhds_zero_nat`, `tendsto_const_div_atTop_nhds_zero_nat`, `Filter.tendsto_add_atTop_nat`, `Filter.Tendsto.mul_const`, `.const_mul`, `.comp`, `.mul`, `.add`, `tendsto_nhds_unique`, `Filter.Tendsto.eventually`, `Filter.Tendsto.eventually_lt_const`, `Filter.Tendsto.eventually_const_lt` (`tendsto_inverse_atTop_nhds_zero_nat`, `eventually_lt_of_tendsto_lt` and `eventually_gt_of_tendsto_gt` do not exist on the pin; the last three names are their nearest pinned forms). With them, both reviewer attacks are refused ("`tendsto_one_div_atTop_nhds_zero_nat` is not allowed in this exercise", then `Filter.Tendsto.comp`, `Filter.Tendsto.const_mul` / `.mul_const`, `tendsto_order`, `Filter.eventually_atTop`, one line each). The `check.toml` comments and the READMEs say that the lists refuse the named routes only.

## Request

A deny by statement: `constructs_deny_types = ["Filter.Tendsto", "Filter.Eventually", "nhds"]` refuses any constant used by the learner's proofs (helpers included) whose type mentions one of these constants, except the item's own supplied declarations. Then the per-item name lists can shrink to the few non-`Tendsto` lemmas that skip the skill (for example `exists_nat_one_div_lt`).

Restore step, once it lands: add the key to the seven items, keep the name lists until the attacks above fail through the new key, then trim them; rerun `--reference` and the two attacks; append "Chapter applied" here and a line to AUDIT-LOG/35.

## Engine owner triage (Mastery pre-flight, 2026-12-08)

- **Resolved 2026-12-08**: key `constructs_deny_types = ["Filter.Tendsto", "Filter.Eventually", "nhds"]` (AUTHORING §7.8 list for the owner). The clean process reads every constant the learner's own declarations use (helpers included, after dead bindings are removed, tactic-found constants included) and reports those whose type mentions a listed constant; the item's supplied declarations are not counted. Message: "`X` is not allowed in this exercise: its statement is about `Filter.Tendsto`, which this exercise asks you to work with by hand (used by `thm`)". Checked: 35-01-ex1's reference passes with the key added on a scratch copy; selftest row 293.
- Restore step (chapter 35): add the key to the seven ε–N items, keep the name lists until the recorded attacks fail through the key, then trim them.
