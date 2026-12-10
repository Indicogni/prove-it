<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-45-03 Requests from the 45-03 lesson builder to the engine owner

Status: resolved 2026-12-09 (engine owner) (see the last section). Before: §1 blocks the math-lens items of every Mastery chapter that put them under `math/chapters/4x-…/exercises/` (45-05-ex2m and 45-04's Mathlib item in this chapter); 45-03 ships around it. §2 and §3 are not blocking. Recorded 2026-12-08 by the 45-03 lesson builder.

## 1. Math-folder items of a core chapter are not found

**Evidence.** A folder `math/chapters/45-proofs-in-an-ai-world/exercises/03-ex2m-…/` with `README.md` (`id: 45-03-ex2m`), `check.toml` and a starter, and its mirror under `math/solutions/…`: `./prove check 45-03-ex2m` prints "usage: no item, file or folder `45-03-ex2m`; did you mean 45-02-ex2m?", and `./prove check math/chapters/45-proofs-in-an-ai-world/exercises/03-ex2m-…` prints "nothing to check". The same holds today for `45-05-ex2m`. Cause: `Common.Paths.resolveItem` takes the first chapter folder `findChapterDir` returns, and for chapter 45 (`chapterPackage 45 = core`) that is `chapters/45-…`, so the math folder of the same chapter is never searched; `jobsUnder` then drops the folder silently. A second question follows once items resolve: check 12 judges an item at its lesson on every path, and a Mathlib item at 45-03 cannot pass on `mastery-software`, which never introduces `linarith`, `positivity` or any Mathlib name.

**What the chapter does now.** 45-03-ex2m is a core item (`chapters/45-proofs-in-an-ai-world/exercises/03-ex2m-audit-an-autoformalization/`, a quantifier swap in Euclid's theorem over `Nat`), graded and policy-checked on every path. The Mathlib draft (a missing `ε > 0` in a limit statement) was built, elaborated in the math package, and removed.

**Request.** Resolve an item ID in both package folders of its chapter (core first, then math, or by where the folder exists), and judge a math-folder item's policy on the paths that take the math lens only (`mastery-math`). Chapter 45 can then move its Mathlib items back.

## 2. An `.aicheck.toml` sidecar without `against`

**Evidence.** `Prove.Dev.Facts.aiCheckFacts` requires `against`; `./prove ai-check <file>` with no contract is a supported run (check 13 on the file's own theorems) and is what an audit of an agent-written statement uses.

**What the chapter does now.** AI item 45-ai3's agent sends its statement (`output/CapStatement.lean`, `sorry` proofs) and its proof (`output/CapProof.lean`); the sidecar runs the proof against the statement, which is a run the lesson recommends anyway. The output ends with the same "nothing failed, but 1 hypothesis is never used" line as the run without `--against`.

**Request.** Accept a sidecar with no `against` (or `against = ""`) and run `ai-check` on the file alone.

## 3. Fixtures under an item folder get no facts

**Evidence.** `chapterFacts` treats a folder with `check.toml` as one item and does not walk its subfolders, so a fixture with its own sidecar under `ai/K-slug/output/` gets no `generated/facts` entry once the AI item's `check.toml` exists. Chapter 45's README quotes `{{fact 45-proofs-in-an-ai-world/ai/1-green-report/output/Scoreboard errors}}` (and `warnings`, `sorries`); since `ai/1-green-report/check.toml` landed, `./prove dev facts --only 45` writes no such key and `node site/build.mjs` reports three "unknown fact key" errors on the README. The `.check.toml` sidecars of 45-ai2's and 45-ai3's output files (`BonusDraft`, `BonusReply`, `CapStatement`, `CapProof`) are not checked by `./prove check chapters/45-…` either; their `.aicheck.toml` outputs are generated, since `aiCheckFacts` walks every file.

**What the chapter does now.** 45-03 quotes its fixtures only through `{{output <key>.aicheck}}` and `:::expected <key>.aicheck`, which are generated. The README's facts are the lead's and the integrator's to restore (moving the hook reply out of the item folder, as chapter 26 keeps its replies under `impl/`, is one route).

**Request.** Either check (and write facts for) every `.lean` with a sidecar under an item folder's `output/` or `audit/`, or say in `tools/ARCHITECTURE.md` that fixtures with facts must sit outside item folders.

## Engine owner resolution (Mastery fixes, 2026-12-09)

- **§1: done** (`open-45-05-math-item-lookup.md`): both packages' folders are searched, and a math-package item of a Mastery lesson is judged on `mastery-math` only.
- **§2: done.** An `.aicheck.toml` without `against` runs `ai-check` on the file alone.
- **§3: done** (`open-45-gate-requests.md` §1): fixtures with a sidecar under an item folder get facts, outputs and states, and `check --all` runs them.
