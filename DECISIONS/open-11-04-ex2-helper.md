<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-11-04-ex2 Require a helper lemma from the `helpers` region

Status: engine requests resolved 2026-12-01 by the engine owner ("Engine owner resolution", below; deferred items carry a line estimate); open request to the engine owner, not blocking. Recorded 2026-12-01 by the chapter 11 fixer, round 2.

## Evidence

Exercise `11-04-ex2` (`chapters/11-stuck/exercises/04-ex2-a-day-of-withdrawals/`) teaches extracting a `have` into a lemma of its own. Review round 2 asked that the extraction be graded. Tried on a scratch copy (`./prove --root <scratch> check 11-04-ex2`, with the construct rows of `open-11-construct-rows.md` added):

| Mechanism | Result |
|---|---|
| `names_used = { spendAll_le = ["spend_le"] }` | catches an inline `have step : … := by by_cases …` ("`spendAll_le` must use `spend_le` in your part of its proof"), but passes an inline `have spend_le : … := by by_cases …`: the check is textual |
| a hidden fragment `example (balance cost : Nat) : spend balance cost ≤ balance := by apply spend_le` | refused for every learner, the reference included: "the course's hidden checks write `spend_le`, and inside the file's namespace that name now means your `spend_le` … give your declaration another name" (`shadowFindings` in `tools/Prove/Check.lean` treats any learner declaration a hidden check names as a shadow) |
| `constructs_deny_by_name = { spendAll_le = ["by_cases", "split"] }`, and with the syntax kinds `«tacticBy_cases_:_»`, `Lean.Parser.Tactic.split` | no effect: the inline `by_cases` proof still passes (tactic kinds are skipped by the construct check) |

## What the chapter does now

`check.toml` sets `names_used = { spendAll_le = ["spend_le"] }`, and the README names the lemma `spend_le`. A learner who writes the fact inline as a `have` named anything but `spend_le` fails; one who names the local `have` `spend_le` passes. The README does not give the lemma's statement or say whether it needs hypotheses; hint 3 does.

## Request

One of:

1. A skill key, for example `cites_helper = { spendAll_le = ["spend_le"] }`: the theorem must cite, in its learner part, a top-level declaration of that name declared in the `helpers` region. The closure walk of `forbid_local` (`Grade/Policy.lean`) already finds cited file declarations.
2. Or let a hidden fragment name a learner helper listed in `check.toml` (for example `helpers_checked = ["spend_le"]`), exempt from `shadowFindings`. The fragment could then also check that `spend_le` takes no hypothesis: `example (balance cost : Nat) : spend balance cost ≤ balance := by apply spend_le`.

When either lands, add it to the item's `check.toml`, rerun `./prove check 11-04-ex2 --reference`, walk the inline-`have spend_le` variant (it must fail), and append "Chapter applied" here.

## Engine owner resolution (2026-12-01, round 2)

Each engine request of this file, as answered by the engine owner. Deferred items carry the line estimate that owner ruling 0006 #24 requires; the engine measures 13,611 lines after this round (`AUDIT-LOG/engine.md`).

- **Request:** **Resolved (option 2).** New key `helpers_checked = ["spend_le"]`: the hidden fragment may name those learner helpers (no shadow finding), so it can test the extracted lemma. AUTHORING §7.8 should list the key.
