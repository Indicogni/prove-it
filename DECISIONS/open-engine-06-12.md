<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-engine Engine and site features for chapters 06 to 12, and the spec changes they need

Status: spec changes 1 to 6 resolved 2026-12-01 by the owner (DECISIONS/0006 #20 to #24); otherwise open question (integrator: schedule rows). Not blocking: every feature below works today and has selftest rows. Recorded 2026-12-01 by the engine owner.

## What landed (AUTHORING §16.1 feature table, rows "06" to "12")

| Feature | Where | Selftest rows |
|---|---|---|
| `either` slots and their rules (check 18) | `tools/Prove/Either.lean` | 140 to 147 |
| Quantifier Game, ∀∃ mode (Tier B) | `site/lib/quant.mjs`, `site/assets/labs/quantifier-game.js`; models `labs/models/quantifier-game/<key>.json`; every verdict decided in Lean by `scripts/ci/quantifier-game-check.sh` | site tests |
| `#guard`-based hidden checks beyond witnesses | `tools/Grade/Witness.lean` (`checkHidden`) | 154 to 157, 190 |
| `my-proofs-template/` (core and mathlib), `my-proofs init`, `export`, `doctor --project` | `my-proofs-template/`, `tools/Prove/Cmd/MyProofs.lean`, `tools/Prove/Cmd/Doctor.lean` | 133, 134, 148 to 153 |
| Systematic mutants (§8.8), check 17, `./prove mutate`, vocabulary (check 11) | `tools/Prove/Mutation.lean`, `tools/Prove/MutationRun.lean`, `tools/Grade/Mutation.lean`, `tools/Grade/Vocabulary.lean`, `tools/Prove/Cmd/Mutate.lean` | 160 to 167, 171, 172 |
| The vacuity guard (§7.10) | `./prove dev vacuity <ID>…` (`tools/Prove/Dev/Vacuity.lean`) | 168 to 170 |
| Audit verdict files (§5.1 kind 8) | `VERDICTS.toml`, `tools/Prove/Audit.lean` | 173 to 177 |
| Mutation Arena (Tier A) | `./prove dev labs` (`arenaData`), `site/assets/labs/mutation-arena.js`; models `labs/models/mutation-arena/<key>.json` | 180, site tests |
| Spot the Plausible Proof data | `./prove dev labs` (`plausibleData`) | 178, 179 |
| Tactic Predictor rewrite and territory modes (07, 10) | model field `mode` | 193, site tests |
| Graded answers for "name the step", "predict the goal after this `rw`" and "predict `simp`'s residue" items (04, 07, 10) | `ANSWERS.toml`, `tools/Prove/Audit.lean` | 187 to 189 |
| Skill checks (04 to 10 gates) | `check.toml` keys below, `tools/Grade/Policy.lean` | 181 to 186, 191, 192 |

## Spec changes to rule on

1. **New `check.toml` keys** (AUTHORING §7.8 lists every key and the decoder refuses others; these are accepted now): `constructs_deny`, `constructs_deny_by_name`, `tactics_require`, `term_only`, `names_used`, `forbid_local` (requested in `open-04-gate-skill-checks.md`) and `one_tactic` (gate 10). Request: add them to the §7.8 table.
2. **Graded answer files** (`ANSWERS.toml`, protected copy under `solutions/`): a new graded file kind beside `VERDICTS.toml`. Request: name it in §5.1 (kinds 2 and 8) and §7.2.
3. **Tactic Predictor `mode`** (`tactic`, `rewrite`, `territory`) in the lab model and data (§7.13, §10.5).
4. **Lab models for Spot the Plausible Proof and Mutation Arena** live in `labs/models/<lab>/<key>.json` like the other labs (§7.13 names only the data).
5. **Registry entries may precede their schedule rows** (`./prove dev constructs` lists them as waiting and leaves them out of the generated registry).
6. **Engine size.** `tools/` (without `tools/selftest/` and `tools/registry/`) is over the §16.1 budget of 12,000 lines for the full engine: about 12,600 lines after this round (12,150 before it). Request: a review per §16.1 step 5.

**Owner ruling (2026-12-01, `DECISIONS/0006-owner-rulings-spine.md` #20 to #24).** All accepted. (1) §7.8 lists the new keys and the 05 keys. (2) §5.1 kinds 2 and 8 and §7.2 name `ANSWERS.toml` and `VERDICTS.toml`. (3, 4) §7.13 names the Tier A models under `labs/models/` and the Tactic Predictor `mode`; §6 updates the `labs/models/` line. (5) §3.7 rule 4 allows a registry entry to wait for its schedule row. (6) Review held: continue; the full-engine ceiling is 15,000 lines (§16.1 step 5), with a line estimate for each remaining feature and the measured count in `AUDIT-LOG/engine.md` after each round.

## Not done in this round

`ai-check --against` (before 26-05) and the later rows of the feature table; `open-04-engine-requests.md` §2 to §4; `open-04-policy-shifted-lines.md`; `open-00-kernel-bypass-free-file.md`; the site requests of `open-00-requests.md` (§1 to §4, §10 to §13, §19 to §22, §27, §30) and `open-04-site-requests.md`.

## Engine owner, owner rulings 0006 (2026-12-01)

**Owner ruling 0006 #24, engine applied (2026-12-01).** Measured after this round: see `AUDIT-LOG/engine.md` (entry "Checkpoints, capstones, drills and the spine's engine requests"), with the line estimates of every deferred feature, each also recorded in its `DECISIONS/` entry. `tools/ARCHITECTURE.md` §8 states the 15,000-line ceiling and the measuring command.
