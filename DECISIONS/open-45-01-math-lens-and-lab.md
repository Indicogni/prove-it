<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-45-01 Math-lens item IDs, Tactic Predictor environment, repair exercises (engine owner, integrator)

Status: engine side resolved or ruled 2026-12-09 (see the last section). Before: Not blocking: each section names the workaround lesson 45-01 ships with. Recorded 2026-12-08 by the 45-01 lesson builder.

## 1. `./prove check 45-01-ex2m` cannot find an item under `math/chapters/45-…`

**Evidence.** A scratch copy with `math/chapters/45-proofs-in-an-ai-world/exercises/01-ex2m-the-library-had-it/` (starter, `check.toml`, README, solution under `math/solutions/…`): `./prove --root <scratch> check 45-01-ex2m` prints "usage: no item, file or folder `45-01-ex2m`; did you mean 45-01-ex2?", and the folder path prints "nothing to check". `tools/Common/Paths.lean` `findChapterDir` returns the first package that has a folder for chapter 45 (core), and `resolveItem` looks for the item only there.

**What the chapter does now.** The math-lens Core of 45-01 needs no Mathlib (`Nat.Coprime` and `Nat.Coprime.mul_dvd_of_dvd_of_dvd` are core), so it lives in the core package: `chapters/45-proofs-in-an-ai-world/exercises/01-ex2m-the-library-had-it/`. Its README mentions Mathlib's `hint` as an optional try in `math/my-proofs/`.

**Request.** Let `resolveItem` fall back to the other package when the chapter's default folder has no item with that ID (Mastery chapters 40 to 45 with math-lens extras in `math/chapters/4x-…`), or document the rule that every 4x item ID lives in the core folder.

## 2. Tactic Predictor runs candidates where the theorem itself is in scope

**Evidence.** With `examples/SearchGoal.lean` proving `theorem le_total …`, `./prove dev labs` recorded `exact?` at the first anchor as "closed", with the message `Try this: [apply] exact _root_.SearchGoal.le_total xs x h`: the search found the theorem being proved. The lab would have shown a circular proof as a success.

**What the chapter does now.** `SearchGoal.lean` states the goal as an `example`, so nothing named enters the environment; `exact?` then fails honestly ("could not close the goal"). A side effect: the file's `axioms` fact is empty, so the lesson's `:::not-proved` cites the axioms of `demos/LocalBaseline.lean` instead.

**Request.** Run each candidate in the environment as it stood before the anchored declaration, or refuse a candidate whose proof term mentions the declaration under the anchor.

## 3. A repair exercise cannot ship the flawed proof in its GAP

**Evidence.** `./prove dev gen` reports "the starter differs from the challenge rebuilt from its solution" for a Core starter whose GAP holds an assistant's failing line, and `-- @shipped` "is for review and AI items only" (`tools/Prove/Dev/Gen.lean`). The 45-01 brief asked for the stale proof in the GAP with `expect` the real first error.

**What the chapter does now.** The assistant's files are fixtures, `exercises/01-ex2-repair-a-stale-proof/audit/StaleReply.lean` (expect `error unknown-constant`) and `exercises/01-ex2m-the-library-had-it/audit/HandProof.lean` (expect `error omega-failed`), each with the untrusted banner, a sidecar and `provenance.json`; the starters ship `sorry -- GAP` and the READMEs start by running the fixture.

**Request.** None required. If the engine owner prefers, allow `-- @shipped` in exercises whose README marks them as repairs; the chapter would then move the lines back.

## 4. The toolchain's agent interface

**Evidence and workaround** as `DECISIONS/open-45-engine-requests.md` §2. Checked again on the build machine: the pinned toolchain's folder holds `lean-beam`, `lean-beam-mcp` and `beam-daemon`; `lean-beam-mcp` describes itself as an experimental MCP server. The FRO roadmap (re-opened 2026-12-08) calls lean-beam "how AI agents interact with Lean", "available as a preview", to be distributed with Lean in this period; it does not name toolchain versions or MCP. Lesson 45-01 cites the roadmap for the status and tells the learner to look in their own toolchain folder; it quotes no output. **Fixer round 3 (2026-12-09):** 45-01 now names `lean-beam` and `lean-beam-mcp` from `demos/AgentTools.lean`, a pinned listing of the toolchain's `bin/` folder (stand-in recorded in `open-45-engine-requests.md` §2), and links MCP to its specification.

## 5. For the integrator: the hook's facts disappeared after a facts run

**Evidence.** After `./prove dev facts --only 45` (2026-12-08, this builder), `generated/facts/45.json` has no key `45-proofs-in-an-ai-world/ai/1-green-report/output/Scoreboard`, and `node site/build.mjs` reports the README's three `{{fact …Scoreboard …}}` keys as unknown. `ai/1-green-report/` now holds a `check.toml` (the AI item, built by the 45-02 builder), so the fixture under `output/` is no longer collected as a sidecar file. 45-01 does not use these keys.

**Request.** The chapter lead or the 45-02 builder confirms how the hook's facts are generated now (a sidecar the facts run still reads, or new keys for the README).

## Engine owner resolution (Mastery fixes, 2026-12-09)

- **§1: done** (`open-45-05-math-item-lookup.md`).
- **§2 Tactic Predictor and the theorem in scope: deferred** (about 15 lines in `Worker.Predict`: refuse a candidate whose term mentions the anchored declaration). The `example` workaround is the documented rule (`tools/ARCHITECTURE.md`, "Tactic Predictor and search tactics").
- **§3 Repair exercises: ruled.** Keep the fixtures under `audit/`: an exercise starter that ships failing code is a review in all but name, and the `audit/` fixtures now get facts and run in `check --all` (`open-45-gate-requests.md` §1).
- **§5: resolved** by the fixture walk; the hook's facts are back.
