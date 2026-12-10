<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 45-ai3 · Answer

**Verdict: flawed.** Tags: `vacuous-hypotheses` (it decides the verdict), and `overclaimed-evidence` for the message. Revealed by a witness.

**Evidence.**

- `./prove ai-check` on `output/CapProof.lean` against `output/CapStatement.lean`, the run the agent made itself, does not say "no problems found". Its last line says that nothing failed, but one hypothesis is never used, and asks you to check that the statement is not vacuous before you trust the file; the advice line above it names `hcap` in `above_cap_eq_zero` (`generated/out/45-proofs-in-an-ai-world/ai/3-harmless-note/output/CapProof.aicheck.txt`). The summary turned that request into "one harmless note". The unused hypothesis is the only one about the scores, the one the team's sentence is about.
- No witness exists. On `[3, 7, 5]` with the cap 15, `hcap` and `hfits` hold and `hflagged` fails: `decide` reports that `15 < best [3, 7, 5]` is false (`demos/CapWitness.lean`, lesson 45-03's read-the-error). A larger cap makes `hflagged` worse; a cap below the total breaks `hfits`.
- `fits_flagged_clash` proves that no board and cap meet `hfits` and `hflagged` together: `best_le_total` puts the top score at or below the total, so `cap < best xs ≤ total xs ≤ cap`. The agent's theorem is true of no board, which is why its proof needs neither the scores nor `hcap`.

**The fix.** The team's sentence needs only `hcap`. `above_cap_eq_zero_fixed` is proved by induction on the board: the empty board has nothing above the cap; for `x` followed by `xs`, `hcap` gives `x ≤ cap`, so `x` is not counted, and the induction hypothesis, fed `hcap` for the rest of the board, gives 0 for `xs`. `fixed_witness` applies it to `[3, 7, 5]` under the cap 15, so the corrected theorem is not vacuous.

**An accurate summary of the run.** "ai-check: nothing failed, but `hcap` is never used, and `ai-check` asks for a vacuity check; no board meets `hfits` and `hflagged` together, so the theorem says nothing."

**What the fix still does not establish.** That the cap is the right number for the game, or that the scoreboard code that runs computes `above` as the Lean definition does.
