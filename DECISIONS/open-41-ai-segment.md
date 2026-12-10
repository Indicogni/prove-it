<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-41 The AI segment of chapter 41: one item instead of the two CURRICULUM lists

Status: record, with one request (curriculum owner). Recorded 2026-12-08 by the chapter 41 fixer (round 2).

## Evidence

CURRICULUM.md (chapter 41, "AI segment") lists two items: `ai/1-implemented-by-swap` (review, flawed, tag `implemented-by-swap`, revealed_by `human`: the proof is about the model, and `implemented_by` points at an unrelated fast function) and `ai/2-oracle-overclaim` (claim, flawed, tag `tests-not-proof`: "a million differential cases passed, so the service is verified"). The chapter ships one item, `ai/1-skip-kernel` (review, flawed, tag `axiom-smuggled`, revealed_by `policy`): an assistant's file adds `zero_add` with the kernel check switched off and claims an empty axiom list. No DECISIONS record covered the difference before this round.

## What the chapter does, and why

1. **Substitution of item 1.** The `implemented_by` swap is taught three times already in 41-05: COMMIT b and its reveal (`demos/ModelVersusCompiled.lean`, `countBelow` against `countBelowFast`), the REASON two-handed block "the counted multiples", and the Core item `41-05-ex2`, where the learner writes the honest fast version and proves it equal to the model. A fourth pass in the AI segment would repeat it. The top rung of the trust ladder, replay by the kernel in a fresh process, had no practice item at all; `41-ai1` gives it one, with a fixture the course checks without running (`./prove ai-check` on a `.lean.txt` file, the refusal pinned in `generated/out/41-under-the-hood/ai/1-skip-kernel/output/ZeroAdd.aicheck.txt`). The swap's tag, `implemented-by-swap`, stays covered by chapter 24's item and by `41-05-ex2`.
2. **Cut of item 2.** `ai/2-oracle-overclaim` is cut from Release 1 as a tier-2 cut (AUTHORING §16.3). Its belief, "tests passed, so it is verified", is the subject of chapter 25 and returns in 41-05's EXPLAIN IT prompts; the chapter's time budget (six lessons at 36 to 45 minutes, a 75-minute gate) leaves no room for a second off-the-clock AI item.

## Request

Curriculum owner: either amend CURRICULUM.md's chapter 41 AI segment to `ai/1-skip-kernel` (review · flawed · `axiom-smuggled` · revealed_by `policy`) and move `ai/2-oracle-overclaim` to the backlog, or ask for the claim item back; it needs no Lean fixture, only `README.md`, `output/MESSAGE.md`, `VERDICTS.toml` and `provenance.json`.
