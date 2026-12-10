<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-41-05 Requests from lesson 41-05

Status: open. §1 is for the engine owner (not blocking: the workaround is in place). §2 is for the engine owner and the integrator (not blocking for 41-05; the item ships in the core folder). §3 is for the site owner (not blocking). Recorded 2026-12-08 by the 41-05 lesson builder.

## 1. Comparator and `lake check` output for 41-05

**Evidence.** `DECISIONS/open-41-engine-requests.md` §2 is still open: no `dev` command writes `./prove check --sandbox` output or `lake help check` / `lake help comparator` text under `generated/`.

**What the chapter does now.** 41-05's REASON paraphrases `lake help check` and `lake help comparator` on the pinned toolchain (what each establishes, the `bwrap` sandbox's bounds from the HARDENING section, `--paranoid` and the external kernels, by name `nanoda` and `lean4lean` only), dated "as of {{date build}}", and quotes no output of either tool. The compile-time I/O threat is a `text` fence that is never compiled; no sandbox verdict is quoted.

**Request.** As §2 of `open-41-engine-requests.md`. When it lands, 41-05 replaces the paraphrase of the HARDENING section with `:::expected` of the generated help text and adds a generated `--sandbox` verdict line to IN YOUR EDITOR.

## 2. The math-lens item `41-05-ex2m` cannot live under `math/chapters/41-under-the-hood/`

**Evidence.** The brief placed `41-05-ex2m` (an `ANSWERS.toml`-only item about the footprints of five Mathlib theorems) at `math/chapters/41-under-the-hood/exercises/05-ex2m-footprints-over-the-reals/`, with its mirror under `math/solutions/`. With the folders in place in the course itself, `./prove check 41-05-ex2m` printed "usage: no item, file or folder `41-05-ex2m`; did you mean 41-02-ex2m?", and `./prove check math/chapters/41-under-the-hood/exercises/05-ex2m-footprints-over-the-reals` printed "nothing to check". Cause: `Common.Paths.findChapterDir` returns `chapters/41-under-the-hood` (chapter 41's default package is core), and `resolveItem` never looks under `math/chapters/`. The same gap is filed as `open-40-engine-requests.md` §4, `open-42-engine-requests.md` §8, `open-43-engine-requests.md` §3, `open-44-requests.md` §5, `open-45-03-engine-requests.md` §1 and `open-45-04-math-lens-items.md`.

**What the chapter does now.** The item has no Lean of its own, so it ships in the core folder: `chapters/41-under-the-hood/exercises/05-ex2m-footprints-over-the-reals/` (README, `ANSWERS.toml`, `check.toml`) with its protected `ANSWERS.toml` and `EXPLAIN.md` under `solutions/chapters/41-under-the-hood/exercises/05-ex2m-footprints-over-the-reals/`. The Mathlib file the learner runs `./prove axioms` on is `math/chapters/41-under-the-hood/examples/RealFacts.lean` (sidecar `RealFacts.check.toml`, `expect = "pass"`); the answer evidence is `math/solutions/chapters/41-under-the-hood/residue/RealFootprintEvidence.lean` (`#guard_msgs` on `#print axioms` for each theorem, checked by `node scripts/ci/evidence-check.mjs`). `./prove check 41-05-ex2m` reports its starter state, and `--reference` prints "goal met: every answer matches the protected answers (5 questions)". Because the item is answers-only, check 12 has nothing to refuse on `mastery-software`.

**Request.** Resolve items under `math/chapters/4x-…/` as the requests above ask. When it lands, the integrator may move the item folder to `math/chapters/41-under-the-hood/exercises/` (and its mirror to `math/solutions/…`) beside `examples/RealFacts.lean`; nothing in the item depends on where it sits except the README's file line.

## 3. The repo strip's "Expect" line on 41-05 shows a demo's verdict

**Evidence.** `node site/build.mjs`, page `/learn/prove-it/41-under-the-hood/05-the-trust-ladder-in-full/` at 1280 px: the sticky strip reads `./prove check 41-05` next to "Expect goal met: pass (no sorry; axioms: none)". `summaryLine` (site/build.mjs) takes the first `goal met|goal not met|expect` line among the page's `:::expected` keys and then every other output key the page uses. The lesson's `:::expected` keys are `41-under-the-hood/demos/Footprints.axioms` (theorem lines only) and the 41-05-ex2 starter (whose verdict line starts "starter state:", which the pattern does not match), so the strip falls through to the built-but key `demos/SkipKernelBuilds`, the file that proves `1 = 2`. `./prove check 41-05` itself prints "3 in starter state" before any GAP is filled (four items once `41-05-ex2m` is counted).

**What the chapter does now.** Nothing: the strip is site-owned, and the lesson's IN YOUR EDITOR beat shows the real starter output with `:::expected`.

**Request.** Let `summaryLine` match `starter state:` lines too, and skip keys used only by `:::built-but` and `:::read-the-error`, so the strip never pairs a lesson's check command with a demo's verdict.

## Integrator resolution (Mastery fixes, 2026-12-09)

§3 applied in `site/build.mjs`: the strip's Expect line also reads a starter's verdict line and skips keys used only by `:::built-but` and `:::read-the-error`. §1 stays with the engine owner, who deferred it (`open-41-engine-requests.md` §2).
