<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-35 Engine and site requests from chapter 35

Status: engine side triaged 2026-12-08, nothing engine-side open (verified) ("Engine owner triage (Mastery pre-flight, 2026-12-08)", below); earlier status: open (site owner: §1 and §2; engine owner: §3). Not blocking: the chapter ships the workaround in each section. Recorded 2026-12-01 by the chapter 35 lead.

## 1. Site: the Quantifier Game's ε–N mode

**Evidence.** CURRICULUM §4.6 lists for chapter 35 "Quantifier Game (ε–N mode: rational fixtures, each fixture's claim proved in CI)", and AUTHORING §7.13 describes the mode. `site/assets/labs/quantifier-game.js` and `site/lib/quant.mjs` implement the ∀∃ mode only: `checkQuantModel` requires a finite domain of size at most 6 for every quantifier, and `scripts/ci/quantifier-game-check.sh` decides each statement with `decide`.

**What the chapter does now.** 35-01's LAB is Proof Theater on its worked example (the threshold is chosen after the tolerance, and the learner watches `N` enter the context after `ε`). 35-00's LAB reads the generated tables of `math/chapters/35-limits/demos/FirstTerms.lean` (`{{fact 35-limits/demos/FirstTerms#tenth eval}}` and its siblings: the first index at which `1/(n + 1)` drops below 1/10, 1/100, 1/1000) and figure I110.

**Tier-2 cut, recorded (fixer round 1, 2026-12-02).** AUTHORING §16.3 lists "the Quantifier Game's ε–N mode → static figures" among the tier-2 production cuts. Chapter 35 takes that cut for now: 35-00's REASON, section "The order of the moves", plays the game as the stepped static figure I3506 (round 1 in the right order: the sceptic names ε = 1/10, you answer N = 10, the sceptic picks n = 37, you win; round 2 with N first: you commit to N = 100, the sceptic answers ε = 1/101 and the index 100, you lose). `chapter.json` `labs` says so. This section stays open: when the mode lands, its lab goes into 35-00 at the same insertion point, right after the sentence "The sequence tends to L when you have a rule that turns every ε into a winning N…", with I3506 kept as its static fallback, and 35-01 adds fixtures for `recip`, `alt` and `spikeMean` as described below.

**Request.** An ε–N mode: the learner plays the threshold side against the course's tolerances (or the reverse), on a sequence of rationals given by a closed formula, and the lab says when the learner's `N` fails at some `n ≥ N`. Suggested model: `{ "v": 1, "mode": "eps-n", "fixtures": [{ "id", "title", "seq": "1/(n+1)", "limit": "0", "claim": "true|false", "proof": "<course file>#<theorem>" }] }`, where each fixture's claim is a theorem in a committed course file (`math/chapters/35-limits/demos/` or `examples/`) that CI elaborates. When the mode lands, 35-01 adds it as a second lab in LAB or REASON with fixtures for `recip`, `alt` and `spikeMean`.

## 2. Site: spoken readings and input hints for the chapter's glyphs

**Evidence.** `UNICODE` in `site/lib/lean-highlight.mjs` has no row for `ε`, `δ`, `⨆`, `ᶠ` (in `∀ᶠ`), the subscripts `₁` and `₂`, or the absolute-value bars, all of which appear in chapter 35's code and in its generated goals (`math/chapters/35-limits/demos/*.lean`, `generated/states/35-limits/`).

**What the chapter does now.** Each lesson gives the reading and the input in prose at first use: `ε` "epsilon" (`\epsilon`), `δ` "delta" (`\delta`), `⨆` "the supremum over" (read only; the lessons never ask learners to type it), `N₁` "N one", and `|x|` "the absolute value of x" (typed with the ASCII bar). For `∀ᶠ`, read "for all, eventually", 35-04 says learners mostly read it and, to type it, copy it from `examples/EventuallyBoth.lean`: no abbreviation table of the Lean editor extension is installed on the build machine, so no input sequence was checked (fixer round 1 removed the earlier "no short input … yet" sentence from the lesson).

**Request.** Add these rows to `UNICODE`, so the input-hints toggle and the screen-reader readings cover them. The abbreviations `\^f`, `\supr` and `\1` were not checked against the Lean editor extension's abbreviation table on this machine (it is not installed here); confirm them there first, and the chapter's prose follows the table. `|` needs care: it is also the `match` and `rcases` bar; a reading only for a bar written directly before a term (no space) would match Mathlib's notation, which requires that.

## 3. Engine: a message kind for `linarith`

**Evidence.** `math/chapters/35-limits/demos/` cannot declare `expect = "error …"` for a failed `linarith`, which prints "linarith failed to find a contradiction" (scratch probe on the pin, uniqueness proof with a rewrite at the wrong occurrence): no kind in `generated/lean-kinds.json` has that prefix. `linarith` is the chapter's most frequent closing step, and "the hypothesis you need is not in the context yet" is its most frequent failure.

**What the chapter does now.** Every `:::read-the-error` in 35 uses a core kind (`unsolved-goals`, `type-mismatch`, `app-type-mismatch`, `unknown-identifier`). The `linarith` failure is not quoted.

**Request.** A math-package kind `linarith-failed` (text prefix "linarith failed to find a contradiction"), with a probe in the math registry's kind demos, so a math chapter can declare it. Optional: `positivity-failed` ("failed to prove positivity").

## Site owner, 2026-12-02 (branch round): resolution

§1 landed: the Quantifier Game has an ε–N mode (`site/lib/epsn.mjs`, exact rationals; `mountEps` in `quantifier-game.js`). The learner answers each tolerance with N, and the lab searches every n from N to N + 2000 and the powers of 2 and 10 beyond for one that breaks it. A model `labs/models/quantifier-game/35-limits/eps-n.json` holds `recip`, `spike-mean` and `alt`, each naming its theorem (`RecipLimit.lean#recip_tendsTo_zero`, `SpikeSettles.lean#spikeMean_tendsTo`, `NeverSettles.lean#alt_not_tendsTo`); the build checks the theorem exists and is a `¬` statement exactly when the claim is false. Chapter restore: `:::lab quantifier-game model=35-limits/eps-n …` at the insertion point named above (35-00) and in 35-01. §2 landed: rows for `ε` `\epsilon`, `δ` `\delta`, `∀ᶠ` and `ᶠ` `\^f`, `⨆` `\supr`, `₁` `\1`, `₂` `\2` (all confirmed in the editor table), and `|` read "the absolute value of" only directly before a term (never a `match`, `rcases` or `||` bar); its input hint is the ASCII bar.

## Chapter applied (fixer round 3, 2026-12-02)

§1: 35-00 places `:::lab quantifier-game model=35-limits/eps-n` right after figure I3506 in "The order of the moves", with I3506 kept as the static fallback; front matter `lab: quantifier-game`, `lab_model: 35-limits/eps-n`; the `chapter.json` `labs` line no longer records a tier-2 cut. 35-01 does not take the lab: it is stamped at the 45-minute cap, and a trial placement in "Who chooses what" raised its reading floor to 49 ("minutes: 45 is below the reading-time floor of 49 … 2 labs x 3"); its Proof Theater stays its only lab, and 35-00 is where the game is played. §2: 35-04 now says "to type it, write `\forall` and then `\^f`" in place of "copy it from `examples/EventuallyBoth.lean`". §3 stays open.

## Engine owner triage (Mastery pre-flight, 2026-12-08)

- §3 done: kind `linarith-failed` (math probes). No engine item open.
