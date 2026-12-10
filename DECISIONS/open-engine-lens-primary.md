<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-engine Which variant of a gate or checkpoint item a learner takes first, by lens

Status: engine side triaged 2026-12-08, engine requests resolved or deferred with a reason (Mastery pre-flight, 2026-12-08) ("Engine owner triage (Mastery pre-flight, 2026-12-08)", below); earlier status: open question (owner). Not blocking: every gate, twin and checkpoint item grades today, and a learner can take either one with or without `--twin`. Recorded 2026-12-01 by the spine fixer for the engine (accepted finding of the spine audit, "the graded assessments ignore the lens").

## 1. The problem

AUTHORING §5.2 defines the twin as the retake: `./prove check --gate NN` grades the primary, `--twin` the twin, "retake on the twin after at least one day". `./prove check --checkpoint 1` grades `spec/` and `--twin` grades `spec/twin/`. Neither reads the lens (`./prove path --lens`, `.prove-out/path.json`). So a learner on the Math lens meets the software framing first wherever the primary is framed as software, and meets the mathematical framing only after failing it. §2.7 already settles the same question for lesson exercises the other way: "the lens switch shows the matching variant first and the other one second; it never hides either".

## 2. Evidence: the framing of each spine primary and twin

Read from the description at the top of each file (2026-12-01).

| Item | Primary | Twin |
|---|---|---|
| Gate 03 | `ParityClaims` (parity, divisibility): math | `ListClaims` (flags, batch sizes): code |
| Gate 04 | `ReleasePipeline` (release pipeline rules): code | `DivisorFacts` (divisibility on ℕ): math |
| Gate 05 | `DeMorgan` (two propositions): neutral | `AccessRules` (a cluster's access rules): code |
| Gate 06 | `Alternations` (claims about ℕ): math | `NatClaims` (claims about ℕ): math |
| Gate 07 | `OptimiserRules` (a peephole optimiser): code | `ListIdentities` (a query planner's list joins): code |
| Gate 08 | `Ledger` (a warehouse ledger): code | `MulLoop` (repeated addition, a tree): math |
| Gate 09 | `MaxAndLog` (max of a list, `log2`): neutral | `MinAndDigits` (min of a list, decimal digits): math |
| Gate 10 | `ToolTerritory` (a retry log, sums, a prime): mixed | `ToolTerritoryTwin` (a warehouse, sums, a prime): mixed |
| Gate 11 | `Garage` (a parking garage): code | `Buckets` (a search midpoint, an ice bin, a token bucket): code |
| Gate 12 | `PageCount` (a results page): code | `RoundUpSeven` (multiples of 7): math |
| CP1 `spec` | `Timeouts` (retries and backoff): code | `Sequences` (a sequence `ℕ → ℕ`): math |
| CP2 `spec` | `Alerts` (sensor readings): code | `Multiples` (multiples of 3): math |

Correction to the finding: gate 06's primary is already math-framed, as is its twin. The items where a Math-lens learner meets the code framing first while a math-framed twin exists are gates 04, 08 and 12 and the blank-page items of CP1 and CP2. Gate 07 has no math-framed variant; gate 11 has none either, although CURRICULUM's chapter 11 entry asks for "a number-theoretic variant for the math lens". Gate 03 is the mirror case for the Code lens (math primary, code twin), and gate 05 nearly so.

## 3. Proposal

1. **Each variant declares its framing.** A key in `gate/check.toml`, `gate/twin/check.toml` and each checkpoint part's `check.toml`: `framing = "code" | "math" | "neutral"` (AUTHORING §7.8 row; `dev gen` requires it on gates and checkpoint `spec` parts).
2. **The lens picks the first attempt.** With lens `math` (or `code`), when the twin's framing matches the lens and the primary's does not, `./prove check --gate NN` and `--checkpoint N` grade the twin, print one line saying so ("graded the math-framed version for your lens; the other one, `--twin`, is your retake"), and `--twin` grades the other variant. Lens `both`, and every item where the framings do not differ that way, keep today's behaviour. Item IDs do not change (`NN-gate`, `NN-gate-twin`).
3. **The progress record treats whichever variant was taken first as the primary attempt.** The retake rules of §5.2 ("after at least one day"; "failed both: remediation lessons, then the primary after at least a week") read "first attempt" and "second variant" instead of "primary" and "twin". §5.3's Mastery rule already accepts a pass on either.
4. **Tier 2: a math-framed gate 07.** Semiring rewrite identities on ℕ (commutativity, associativity and distributivity used through `rw` and `calc`; part B finishing with `omega`), the same five shapes as `OptimiserRules`. §5.2 calls a second twin backlog, so this needs the owner's yes; it would also settle the gate 11 gap the same way.

Text to change if accepted: AUTHORING §5.2 ("On failure", "Twins"), §5.3 item 1, §7.8 (the `framing` key), §2.7 (gates join the lens-variant rule); the "Retake on the twin (`./prove check --gate NN --twin`)" sentence of every gate README and the CP1 and CP2 READMEs; the site's progress page labels.

## 4. Engine cost (estimate)

About 60 lines: read `framing` in `Prove.Check` and `Prove.Sets` (`setJobs` already grades a twin in place of its primary with `some true`), read the lens from `.prove-out/path.json` (`Prove.loadPathChoice` exists), swap the default, print the line, and four selftest rows (math lens swaps gate 04, `both` keeps it, `--twin` gives the other variant, CP1 swaps `spec`). The site's progress page needs the "first attempt" label (site owner).

## 5. Until the owner rules

Nothing changes in the engine. A Math-lens learner can already start with the math-framed variant by passing `--twin`; the gate and checkpoint READMEs could say so in one line, which is the chapter builders' call.

## Engine owner triage (Mastery pre-flight, 2026-12-08)

- **Deferred until the owner rules** (about 60 lines, estimate unchanged). Reason: it changes AUTHORING §5.2 and which variant a learner meets first; nothing is built before the ruling. Mastery gates and CP4 should declare their framing in their READMEs meanwhile.
