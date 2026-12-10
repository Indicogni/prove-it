<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-10-04 Lesson 10-04 (`try?` and the suggestion workflow): engine, policy and integrator notes

Status: engine side triaged 2026-12-08, nothing engine-side open (verified) ("Engine owner triage (Mastery pre-flight, 2026-12-08)", below); earlier status: engine requests resolved 2026-12-01 by the engine owner ("Engine owner resolution", below; deferred items carry a line estimate); integrator requests resolved 2026-12-01 by the integrator ("Integrator resolution", below); open question (engine owner for §1 and §2; integrator for §3 to §5). Nothing here blocks the lesson's definition of done today: every reference passes `./prove check <ID> --reference` and every starter is in its declared state. Recorded 2026-12-01 by the 10-04 lesson builder.

## 1. A `grind => …` script passes the tactic policy

**Evidence.** Learner walk on a scratch copy (`./prove --root <scratch> check 10-04-ex1`), GAP of `dvd_add_six` replaced by `grind => lia`: "goal met: pass … tactics within the 10-04 policy". `try?` prints such scripts as suggestions (`chapters/10-automation/demos/TrySuggestions.lean`: `grind => instantiate only [clampBackoffMs]` / `cases #5cb9 <;> cases #99a5`, and `grind => lia` for `3 ∣ n → 3 ∣ n + 6`). The script's inner steps (`lia`, `instantiate`, `cases #…`) are not in the registry, yet the call is accepted, apparently because the policy sees only the outer `grind` node. (`grind => instantiate only [= List.length_append]` was refused, but only for the constant.)

**What the lesson does now.** The prose never says the checker refuses `grind =>` scripts. It says the course has not taught them, so a reader could not explain them, and the READ station rejects them for that reason. AUTHORING §3.7 rule 2 says every form the registry has not listed is denied.

**Request.** Treat `grind`'s interactive mode (`grind => tacticSeq`) as a separate registry form (a predicate on the `=>` sub-node), denied until a lesson introduces it. Alternatively, police the steps inside the script against the registry.

## 2. `tactics_require` does not count a `first` under `all_goals`

**Evidence.** 10-04-ex2m with `tactics_require = { four_facts = ["first"] }`: the reference `refine ⟨?_, ?_, ?_, ?_⟩` + `all_goals first | decide | omega | simp` fails with "`four_facts` must use `first` in your part of its proof". `Grade.skillProblems` (tools/Grade/Policy.lean) does not count a required tactic that sits inside a node whose kind contains `Goals`. That is right for tactics inside `first`/`try` alternatives. It is too strict for a tactic that `all_goals` ran on at least one goal (`WTactic.ran` is true).

**What the item does now.** `names_used = { four_facts = ["first"] }`: the word `first` must appear in the learner's lines of `four_facts`. Walk: four bullets fail with "`four_facts` must use `first` …"; the reference passes.

**Request.** Count a required tactic under `all_goals` or `any_goals` when `WTactic.ran` holds for it. When this lands, the chapter fixer switches 10-04-ex2m back to `tactics_require` (restore table below).

## 3. Rows the lesson waits on

- `List.length_append` (07-05 proposal, `DECISIONS/open-10-integrator-requests.md` §1). Until it lands, the 10-04-ex1 alternatives `simp only [List.length_append]` + `omega` and `grind only [= List.length_append]` are refused ("`List.length_append` is not introduced in the course yet"); `grind` passes. The lesson's prose writes `List.length_append` as a code span, not `{{name …}}`, and avoids any claim about which list entries the checker accepts "today".
- `Nat.gcd` (10-01 proposal). It appears in 10-04-ex2m's statements only (outside the GAPs, so not policed) and in prose as a code span.

## 4. Notes for the gate and twin builders

Lesson 10-04 proves these statements in examples and demos; do not lock them in the gate or twin: `clampBackoffMs rawMs minMs maxMs ≤ maxMs` under `minMs ≤ maxMs` (`examples/ClampSuggestions.lean`, also in `demos/TrySuggestions.lean`); `(xs ++ ys).length = ys.length + xs.length` (`examples/ClampSuggestions.lean`, `demos/TryHidesFailure.lean` fails on it); `2 * n ≠ 7` (`examples/ClampSuggestions.lean`, `demos/TryCloses.lean`); `7 ∣ 91 ∧ (n % 2 = 0 ∨ n % 2 = 1) ∧ Nat.gcd a 0 = a` (`examples/ThreeFacts.lean`); `Nat.gcd a 0 = a` (`demos/GcdIsAnAtom.lean`, failures only). The 10-04 exercises prove the clamp's lower bound (10-04-ex2), `3 ∣ n → 3 ∣ n + 6` (10-04-ex1) and a four-fact conjunction with `¬ 5 ∣ 91` and `Nat.gcd 0 a = a` (10-04-ex2m). None of these overlaps a statement in `gate/ToolTerritory.lean` or `gate/twin/ToolTerritoryTwin.lean` as of this date.

## 5. Small things for the integrator

- The engine's front-matter parser (`tools/Common/FrontMatter.lean`, `scalar`) refuses a value that starts with a backtick, so the lesson's title is quoted: `title: "`try?` and the suggestion workflow"`, as 10-03 did. 10-01's unquoted title fails `./prove dev gen` with "front matter does not parse".
- `recall: [10-01-b, …]` needs the 10-01 builder's card `10-01-b`. Its content is unknown here, so the RECALL text says only that the card is "about `simp`".

## Restore table

| When | Change |
|---|---|
| §2 lands | `chapters/10-automation/exercises/04-ex2m-three-closers/check.toml`: replace `names_used = { four_facts = ["first"] }` by `tactics_require = { four_facts = ["first"] }`; walk four bullets (must fail) and the reference (must pass) |
| §3 `List.length_append` lands | lesson 10-04 and `CONCEPTS.md` 10-04: `{{name List.length_append}}` for the code spans in prose; `HINTS.md` 10-04-ex1 hint 3 may add `simp only [List.length_append]` then `omega` as an accepted answer |
| §1 lands | lesson 10-04 READ bullet on `grind =>` may add that the checker refuses it (quote only from a generated output) |

## Integrator resolution (2026-12-01)

- **§3: resolved.** `List.length_append` is at 07-05 and `Nat.gcd` at 09-01 and 10-01.

## Engine owner resolution (2026-12-01, round 2)

Each engine request of this file, as answered by the engine owner. Deferred items carry the line estimate that owner ruling 0006 #24 requires; the engine measures 13,611 lines after this round (`AUDIT-LOG/engine.md`).

- **§1:** **Resolved.** The worker reads `grind => …` as its own form (shape item `(=> script)`), which no registry entry lists, so it is refused ("this option is not available yet: `(=> script)`") until an entry introduces it.
- **§2:** **Resolved.** `tactics_require` counts a tactic under `all_goals` or `any_goals` when Lean ran it (`WTactic.ran`); `try`, `first`, `repeat`, `iterate` and `<|>` still do not count.

## Engine owner triage (Mastery pre-flight, 2026-12-08)

- Nothing engine-side open (checked 2026-12-08): every engine item of this file has its 2026-12-01 resolution above, none deferred; the "open (engine owner)" of the status line predates it.
