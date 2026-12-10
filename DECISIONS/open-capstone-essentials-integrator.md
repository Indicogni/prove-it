<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-capstone-essentials Integrator and site requests from the essentials capstone builder

Status: engine side triaged 2026-12-08, nothing engine-side open (verified) ("Engine owner triage (Mastery pre-flight, 2026-12-08)", below); earlier status: integrator requests resolved 2026-12-01 by the integrator ("Integrator resolution", below); §4, §5 and the audit-log point of §2 resolved 2026-12-01 by the owner (DECISIONS/0006 #18, #19); otherwise open question (integrator: §1, §2; site owner: §3). **Blocking: §1** (every reference must pass its policy, AUTHORING §16.2). Recorded 2026-12-01 by the essentials capstone builder; §1 note, §3 additions, §4 and §5 by the essentials capstone fixer, the same day. Site requests resolved 2026-12-01 by the site owner (3; a note under each).

## 1. Registry rows the capstone's references need (blocking, no new rows)

The capstone introduces nothing. Its references use only constants and constructs that earlier chapters already teach and have already requested, so this section asks for nothing new: it adds the capstone to the list of items waiting on those rows.

**Evidence.** On a scratch copy of the repository with only the policy path change of `open-capstone-essentials-engine.md` §1.3, the references fail check 12 on the real registry:

| Part | Refused (verdict lines in `AUDIT-LOG/essentials-capstone.md`) | Row requested in |
|---|---|---|
| option (a) | `List.nil`, `List.cons` (the `\| nil`, `\| cons` alternatives); `«term_≤_»` (`by_cases hxy : x ≤ y`); `List.Perm.refl`, `List.Perm.cons`, `List.Perm.trans`, `List.Perm.swap` | open-08-integrator-requests §9; open-10-integrator-requests §1, §6, §9 |
| option (b) | `Nat.zero`, `Nat.succ`; `«term_+_»`, `«term_*_»`; `Nat.mul_add`, `Nat.add_mul`, `Nat.mul_one`, `Nat.one_mul` | open-08-integrator-requests §9; chapter 07's `chapter.json` proposals at 07-02 |
| audit | none: `AuditFix.lean` passes on the real registry | — |

With those rows added to the scratch copy's `generated/constructs.core.json` (`+`, `*`, `≤`, `<` at their full-path lesson and at 01-00; the constructors at 02-02 and 02-00; the four `Nat` lemmas at 07-02; the four `List.Perm` lemmas at 10-05), every reference prints "goal met: pass … tactics within the 12-06 policy", and every hand mutant fails for the reason in its `WHAT.md`.

**What the capstone does now.** Nothing is rewritten to avoid a row: the references keep the `induction … with | nil | cons` form of chapter 08, `by_cases h : x ≤ y` then `simp [insert, h]` as CURRICULUM §4.12 prescribes, and the permutation facts of 10-05.

**The four `List.Perm` facts.** Lesson 10-05 lists them only inside `:::deeper For the Stretch: four facts about permutations`, and AUTHORING §2.7 (directive table, `:::deeper`) says a later lesson "may mention it but never require it". Option (a) requires them, so the capstone now repeats them itself: `sort/README.md`, Part 2, has a table with each fact's arguments and statement, and `BRIEF.md` cites that table, not 10-05. The registry rows can stay at 10-05 (the policy only needs them at or before 12-06). If the integrator prefers, 10-05 could move the four facts out of the fold into required prose on the Essentials path; the capstone would then cite 10-05 again. Either way, no change is needed for the capstone to be fair.

**Request.** Land the rows of open-08 §9 and open-10 §1, and chapter 07's 07-02 proposals; then rerun, on the repository, `./prove check --capstone essentials --reference` (once the engine has it) or the simulation in the AUDIT-LOG.

## 2. Small data points

- `site/paths.json` already lists `capstones.essentials = "capstones/essentials"` and the Essentials path ends with `{"capstone": "essentials"}`; `node scripts/ci/split-check.mjs` reports nothing about the capstone. No change needed.
- AUTHORING §6 names `AUDIT-LOG/capstones.md` for capstone entries; this build was asked for `AUDIT-LOG/essentials-capstone.md`. Either name works for the capstone; pick one for all capstones.
- The AI-fixture lint of AUTHORING §13.6 (banner, no URL, no shell command, no `IO`) is not implemented yet. The capstone's fixtures under `capstones/essentials/impl/agent-handoff/` carry the banner on every file, hold no URL, shell command, `IO`, `#eval` or `initialize`, and name no vendor or model.

**Owner ruling (2026-12-01, `DECISIONS/0006-owner-rulings-spine.md` #19).** Audit logs: one file per capstone, `AUDIT-LOG/<name>-capstone.md` (AUTHORING §6, amended); this file keeps its name.

## 3. A capstone page on the site (site owner)

**Evidence.** `node site/build.mjs` does not read `capstones/`. AUTHORING §10.1 lists `/learn/prove-it/capstones/`.

**What the capstone does now.** All its text is plain Markdown in the repository: `README.md`, `BRIEF.md`, `RUBRIC.md`, `HINTS.md`, the part READMEs and `worked/`. It uses no directive, no `{{fact}}` and no `{{lesson}}` key, so a page can render it with the lesson Markdown subset. Its `lean` fences carry `src=` paths into `solutions/capstones/essentials/`.

**Request.** Render the capstone's README, BRIEF and RUBRIC as one page, link the part READMEs, the worked examples and the hints, and show the hint levels behind reveal buttons as for chapters.

**Also (fixer).** Until engine §1 and §1 above land, mark the Essentials path's final step (`{"capstone": "essentials"}`) on the path page as "grader not available yet", so a learner does not plan on a pass that cannot be recorded. And when the path page totals a capstone's time, include the documents (D3): the capstone README's "Time" table gives 150 minutes for the option, 120 for the four documents and 90 for the audit part, and only the first and last are in part front matter (`minutes:`). A `documents_minutes` key in the capstone README's front matter, or a fourth part README for D3, would carry it; the capstone did not add either, to avoid a key no lint knows.

**Site owner, 2026-12-01: resolved.** `/learn/prove-it/capstones/essentials/` renders README, BRIEF and RUBRIC, the part READMEs with their hint ladders from `HINTS.md`, and points to `worked/`. Its time and the path page's step include the documents (D3): `documents_minutes` in the README's front matter when present, else the documents row of its Time table (about 6 h in all). The Essentials path page links the capstone and, while `site.json` `graders_pending` lists `capstone-essentials`, marks it "grader not available yet" (remove the ID when `--capstone` ships).

## 4. A contract written by the course, not the learner (CURRICULUM §4.12)

**Evidence.** CURRICULUM §4.12 says that in every graded capstone the learner hands their own `CONTRACT.lean` to an agent. In the essentials capstone the agent's package answers `capstones/essentials/audit/contract/CONTRACT.lean`, which the course wrote, and the reply is a canned fixture (`impl/agent-handoff/`). The builder recorded this deviation in `AUDIT-LOG/essentials-capstone.md` (Deviations, 1) and in `BRIEF.md`, but asked for no ruling.

**Why.** No exercise may need an API key, an account or a network call (AUTHORING §5.6), so the reply must be a committed fixture, and a fixture can answer only a contract that exists when the course is built. The learner's own contract still appears: `templates/CONTRACT.lean` and `MEMO.md`'s hand-off questions about it.

**Request.** Amend CURRICULUM §4.12 so the Essentials capstone's AI hand-off audits a course-written contract and its canned reply, while the learner's own `CONTRACT.lean` is written and discussed in the MEMO; keep "the learner's own contract" for the branch capstones, where `./prove ai-check --against` and the optional bring-your-own-assistant exercises exist.

**Owner ruling (2026-12-01, `DECISIONS/0006-owner-rulings-spine.md` #18).** Accepted. CURRICULUM §4.12, "AI handoff step", now has an Essentials exception: the hand-off audits the course-written `audit/contract/CONTRACT.lean` and its canned reply, while the learner's own `CONTRACT.lean` is written and discussed in `MEMO.md`.

## 5. One name for capstone audit logs

AUTHORING §6 names `AUDIT-LOG/capstones.md` for capstone entries; this capstone's builder and fixer were asked to write `AUDIT-LOG/essentials-capstone.md` (§2 above). The fixer kept the name it was given. **Request:** choose one convention for all capstones (amend AUTHORING §6 to "one file per capstone, `AUDIT-LOG/<name>-capstone.md`", or move this file's entries into `capstones.md`).

**Owner ruling (2026-12-01, `DECISIONS/0006-owner-rulings-spine.md` #19).** One file per capstone, `AUDIT-LOG/<name>-capstone.md`, and one per checkpoint, `AUDIT-LOG/CPn.md` (AUTHORING §6, amended).

## Integrator resolution (2026-12-01)

- **§1: resolved.** The rows landed; `./prove check capstones/essentials --reference` prints "capstone-essentials: passed (audit, sort, sums …)".
- **§2 (fixture lint): resolved.** `node scripts/ci/fixture-lint.mjs` implements AUTHORING §13.6 over the `UNTRUSTED` folders (capstone `impl/` included): a missing banner on a fixture file, URLs outside the allow-list, shell commands, tool-call syntax, phrasing that tells an agent to drop its instructions, and `IO`, `initialize`, `run_cmd` or file and process access in `.lean` fixtures. 181 files pass; a planted file with each fault fails. `integrity.yml` and `check-all.sh` run it.

## Engine owner triage (Mastery pre-flight, 2026-12-08)

- The engine items (`--capstone` grading, the policy point of a set) landed on 2026-12-01. No engine item open.
