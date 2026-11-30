<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 0001 Salvage index: where each §15 item lives in the retired course

Status: record. Written 2026-11-29 by the integrator when the old course was removed from branch `v2` (owner ruling 30).

The retired course is read-only input (AUTHORING §15). Its files no longer exist on `v2`. Read them from the last commit of the old course, `44839a1`, which is also the tip of `main` until `main` is replaced by `v2`:

```sh
git show 44839a1:ProveIt/Ch07.lean          # one file
git ls-tree -r --name-only 44839a1 RedTeam/ # a folder listing
```

Prefer the commit hash to `main`: once `v2` replaces `main`, `git show main:<path>` stops working, and `44839a1` does not. No file is copied as is. Each salvaged idea is rewritten to the contract, run against the tactic and construct policy of the lesson that uses it (§3.7 rule 8), re-checked, and re-licensed (prose CC BY-NC-SA 4.0, Lean MIT).

## Ranked items

| Rank | Idea | Source path(s) at `44839a1` | Target (chapter folder, lesson or item) | Changes required (§15) |
|---|---|---|---|---|
| 1 | Stuck-proof triage: refund cap, `% 0`, tracker | `ProveIt/Ch07.lean`; solution `Solutions/Ch07.lean` | `chapters/11-stuck`: hook, 11-01, gate 11 and its twin | add class (d) "needs a lemma or generalization"; states generated |
| 2 | Stream round trip and `takeExact` | `ProveIt/Ch15.lean`; `Solutions/Ch15.lean` | `chapters/24-round-trips`: 24-02, 24-03, 24-04 | drop the Heartbleed and "zero smuggling" claims; add canonicity as a theorem |
| 3 | StackVM capstone, and the "why generalize" explanation | `ProveIt/Capstones/StackVM.lean`, `capstones/stack-vm/README.md`; `Solutions/Capstones/` | `capstones/stack-vm/`; prose of 08-04 (`chapters/08-induction`) | rewritten to the contract; interface and locked statements |
| 4 | Connectives and data table | `ProveIt/Ch05.lean` | 03-02 (figure I9, `chapters/03-statements-are-types`), 05-01 (figure I10, `chapters/05-connectives`) | add the math-reading column; note that `∃` in `Prop` is not data |
| 5 | Boolean soup to sum types: `RawSession`, zombie session, revoke reason | `ProveIt/Ch02.lean`; `Solutions/Ch02.lean` | `chapters/02-data-you-define`: hook, 02-01, 02-04 | none of substance |
| 6 | Authority-token invariant | `ProveIt/Ch08.lean` | 26-03 (`chapters/26-state-machines`) | renamed "counterexample to induction"; states generated |
| 7 | Commuting diagram, compaction as stuttering, `replayLog_compactLog` | `ProveIt/Ch12.lean` | 25-01, 25-03 (`chapters/25-refinement`) | drop the pointless cache; refinement as a square and as trace inclusion |
| 8 | `next ≥ 0` dead branch on `Nat` | `ProveIt/Ch01.lean` | 01-02 code example (`chapters/01-values-types-functions`) | none (chapter 00's code twin is now `clamp`) |
| 9 | Wrap exploit `buggyCanAfford` / `safeCanAfford`, `safeMidU64`, axiom footprint | `ProveIt/Ch10.lean`; `RedTeam/BvLratClean.lean` | `chapters/23-bits`: hook, 23-03, 23-04, 23-05 | correct the trust story; add `toNat` bridging |
| 10 | CedarLite | `ProveIt/Capstones/CedarLite.lean`, `capstones/cedar-lite/` | `capstones/policy-engine/` | renamed; Cedar described with the approved wording (§12.8) |
| 11 | Rule table and reflection | `ProveIt/Ch03.lean` | twin of gate 05 (`chapters/05-connectives/gate/twin/`); 44-04 (`chapters/44-writing-tactics`) | none listed |
| 12 | Vacuity, stonewall and `Nat`-withdraw cheats | `ProveIt/Ch13.lean`; `RedTeam/*.lean` (`AxiomCheat`, `CleanKernel`, `Exploits`, `ImplementedByCheat`, `NativeDecideCheat`, `SorryCheat`, `SpecTamperCheat`, `VacuousSpecCheat`) | AI fixtures in chapters 05, 12, 41 and 45 (`…/ai/K-slug/`) | rewritten as bannered, inert fixtures with `check.toml`; the strawman tautology replaced by a real mirror spec |
| 13 | Ring buffer | `ProveIt/Checkpoints/Cp3.lean` | 25-02 (`chapters/25-refinement`) | drop "zero-allocation"; the in-place caveat becomes 20-03 |
| 14 | Three-tier hints | `guides/PART1_AND_2.md`, `guides/PART3_AND_4.md`, `HINTS.md` | every chapter's `HINTS.md` | extended to the four-level ladder (§5.7) |
| 15 | Privacy, CSP and CI hygiene; sitemap and canonical URLs | `scripts/audit_security.py`, `wrangler.jsonc`, `site/sitemap.xml`, `.github/workflows/ci.yml` | repository and site | replaced by the TLA course's versions; the `wrangler.jsonc` route is kept (done in Phase 0) |

## Unranked items

| Idea | Source path(s) at `44839a1` | Target | Changes required (§15) |
|---|---|---|---|
| Fuel-blind BFS (corrected) | `ProveIt/Ch04.lean` | 09-04 (`chapters/09-recursion-and-specs`), 26-02 (`chapters/26-state-machines`) | result type `Complete \| Violation \| OutOfFuel`; safety over real data |
| `chargeWithReserve` guard trap | `ProveIt/Ch01.lean` | gate 11 twin (`chapters/11-stuck/gate/twin/`) | none listed |
| `splitPayout` explicit `have` steps | `ProveIt/Ch14.lean` | 04-04 code example (`chapters/04-the-proof-state`) | none listed |
| `advanceCursor`, `NonEmptyList`, basis points | `ProveIt/Ch09.lean`, `ProveIt/Checkpoints/Cp1.lean` | 21-03, 21-04 (`chapters/21-invariants-in-types`) | the "machine word" claim corrected |
| `bsearch` with `termination_by` and `fun_induction` | `ProveIt/Ch11.lean` | 22-03, 22-04 (`chapters/22-hoare-triples`) | soundness plus completeness (§15 names 22-03; §4.5 places the worked proof in 22-04) |
| `clampBackoffMs` (`fun_cases` versus `grind`) | `ProveIt/Ch06.lean` | 10-03 code example (`chapters/10-automation`) | explain what `grind` needed; run against the policy first (`fun_cases` is scheduled at 08-05) |
| WAL idempotency law | `ProveIt/Checkpoints/Cp2.lean` | Stretch in chapter 20 (`chapters/20-programs-that-do-things`) | none listed |
| FencingKV in-flight token bounds | `ProveIt/Capstones/FencingKV.lean`, `capstones/fencing-kv/` | 26-04 (`chapters/26-state-machines`) | merged; trace lengths from facts |
| Idempotency-key gateway | `ProveIt/Ch16.lean` | oracle fixture idea in 25-05 (`chapters/25-refinement`) | no brand name-drops; the oracle actually calls Lean |
| Dev container | `.devcontainer/devcontainer.json` | `.devcontainer/` | re-pinned by digest; math variant added (done in Phase 0) |

## Discarded (do not salvage)

`scripts/build_site.py`; `Tools/Oracle.lean` and `scripts/fuzz_against_oracle.py`; VeriGate's claims, `Tools/VeriGate.lean` and `capstones/verigate/` (its `RedTeam/` files survive as fixtures, row 12); `Tools/Check.lean`; every hand-written proof state; the "Garden-of-Eden" term; `let _ :=` placeholders; `simp only` lists over monad internals; invented numbers and brand name-drops; the CC BY licence text (prose already published under CC BY 4.0 stays available under it in git history, owner ruling 29); the DECISIONS "council" framing; the blanket ban on Mathlib; the old site's hard-coded quiz data (`site/assets/chapter-data.js`).

## Removed from `v2` in Phase 0

`ProveIt/`, `Solutions/`, `RedTeam/`, `Tools/`, `guides/`, the old `site/` (except the new `site/redirects.old.json`), `scripts/*.py`, the old `capstones/`, `NOTES.md`, `HINTS.md`, `ProveIt.lean`, `Solutions.lean`, `RedTeam.lean`, the old `DECISIONS.md` and `AUTHORING.md`, `package.json`. The old root `lakefile.toml` and `lake-manifest.json` were replaced in place by the engine architect's versions. Every URL the old site served is listed in `site/redirects.old.json` with its suggested new target (§10.1).
