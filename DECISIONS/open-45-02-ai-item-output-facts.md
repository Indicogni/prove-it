<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-45-02 Facts for the fixtures under an AI item's `output/` folder

Status: resolved 2026-12-09 (engine owner) (see the last section). Before: **Blocking** for the chapter 45 README hook (its three `{{fact …/ai/1-green-report/output/Scoreboard …}}` substitutions); not blocking for lesson 45-02, which ships the workaround below. Recorded 2026-12-09 by the 45-02 lesson builder.

## Evidence

- `chapters/45-proofs-in-an-ai-world/ai/1-green-report/output/Scoreboard.lean` has a `Scoreboard.check.toml` sidecar (`expect = "axioms Scoreboard.above_succ_le"`), and the chapter README quotes its `errors`, `warnings` and `sorries` facts.
- Before AI item 45-ai1 existed, `./prove dev facts --only 45` wrote the fact `45-proofs-in-an-ai-world/ai/1-green-report/output/Scoreboard`. After 45-ai1 got its `check.toml` (AUTHORING §7.12 requires one), the same command no longer writes it, and `node site/build.mjs` reports `unknown fact key "45-proofs-in-an-ai-world/ai/1-green-report/output/Scoreboard"` at `chapters/45-proofs-in-an-ai-world/README.md:17`.
- Cause: `Prove.jobsUnder` (`tools/Prove/Check.lean`) treats a folder holding `check.toml` as one item and never descends into it ("an item folder is graded as its item or not at all, never file by file"), so `chapterFacts` never sees `output/*.lean`. `aiCheckFacts` uses `filesUnder`, which is why `generated/out/…/output/Scoreboard.aicheck.txt` is still written.
- The same will happen to `ai/2-second-reply/output/BonusReply`, `…/output/first/BonusDraft` and `ai/3-harmless-note/output/{CapStatement,CapProof}` at the next run: their facts are in `generated/facts/45.json` today only because they were generated before those items got a `check.toml`.

## What the chapter does now

Lesson 45-02's COMMIT no longer quotes the three counts: it says the reply builds and points to the reveal, which quotes `{{output 45-proofs-in-an-ai-world/ai/1-green-report/output/Scoreboard.aicheck}}` (generated, and its `elaborated:` line and per-theorem axiom lists show the build). The README is the lead's file and is left as it is.

Restore table (apply when the request lands):

| File | Now | Restore |
|---|---|---|
| `chapters/45-proofs-in-an-ai-world/lessons/02-the-specification-problem.md`, COMMIT, after the quoted line | "Lean agrees that the reply builds; the first reveal shows the report of a check that starts from that build." | "Checked on its own, the reply has {{fact 45-proofs-in-an-ai-world/ai/1-green-report/output/Scoreboard errors}} errors, {{fact … warnings}} warnings and {{fact … sorries}} uses of `sorry`." |

## Request

In `./prove dev facts` (only there; `./prove check` of the item is right to grade the item alone), also visit the plain `.lean` fixtures under an AI item's `output/` folder (and a review's or gate's `audit/` folder, which AGENTS.md treats the same way) that have a `<Stem>.check.toml` sidecar, and write their facts, out and states as for any plain file, with the fixture elaborated as untrusted (IO refused), as `aiCheckFacts` already does.

## Engine owner resolution (Mastery fixes, 2026-12-09)

Resolved (`open-45-gate-requests.md` §1): `dev facts` visits the fixtures with a sidecar inside an item folder. `./prove dev facts --only 45` writes `45-proofs-in-an-ai-world/ai/1-green-report/output/Scoreboard` (verdict `axioms`, 0 errors, 0 warnings, 0 sorries) and the other output facts. Chapter applied: the restore tables of this file and `open-45-readme-hook-facts.md` (the 45-02 COMMIT and the chapter README hook quote the three facts again).
