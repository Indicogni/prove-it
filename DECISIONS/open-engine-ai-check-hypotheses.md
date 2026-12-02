<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-engine `ai-check` names unused hypotheses without a contract: spec wording and one chapter 12 follow-up

Status: open question (owner: §1; chapter 12: §2). Not blocking. Recorded 2026-12-01 by the spine fixer for the engine (accepted finding of the spine audit: `./prove ai-check chapters/12-honest-statements/gate/audit/pr3/CacheShard.lean` printed Lean's unused-variable warning for `hEntries` and then "ai-check: no problems found").

## What changed in the engine

`ai-check` now runs check 13 with or without `--against`; without a contract it reads the file's own theorems. An unused hypothesis is advice ("unused hypothesis `hEntries` in `CacheShard.shard_small`: the proof never needs it, so the other hypotheses may contradict each other and make the theorem vacuous; look for a witness that satisfies them all (lesson 12-02)"), and a run with such advice ends "ai-check: nothing failed, but 1 hypothesis is never used (see the advice above); check that the statement is not vacuous before you trust the file", never "no problems found". The exit code is still 0 (nothing failed). Selftest row 271.

## 1. AUTHORING §8.2, the `ai-check` line (owner)

The command block in AUTHORING §8.2 still reads "statement drift per name against the contract, unused hypotheses, witnesses, kills, mutants if a spec is named". `./prove help` now reads:

```text
elaborate in scratch: errors, sorries, axioms, banned constructs, unused hypotheses (a sign
of a vacuous statement); with --against, statement drift per name against the contract;
mutants if a spec is named; no network
```

`ai-check` never ran witnesses or kills (its grade request sends none), so the spec line overstated it. Proposal: copy the help text into §8.2.

## 2. Gate 12 `pr3` evidence (chapter 12)

`solutions/chapters/12-honest-statements/gate/VERDICTS.toml` accepts only `check` as the evidence command for `pr3`, because its output carries Lean's warning. `./prove ai-check audit/pr3/CacheShard.lean` now names the unused hypothesis and lesson 12-02 outright. The chapter owner decides whether `ai-check` joins `pr3`'s evidence list (and the sentence of lesson 12-06 that names `./prove check` as the evidence line).
