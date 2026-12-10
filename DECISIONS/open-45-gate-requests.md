<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-45-gate Requests from the gate 45 builder

Status: resolved 2026-12-09 (engine owner) (see the last section). Before: Not blocking: each section names the workaround the gate ships with. Recorded 2026-12-08 by the gate 45 builder.

## 1. The packages' sidecars inside the gate folder are never run

**Evidence.** Gate 45 keeps twelve agent packages under `chapters/45-proofs-in-an-ai-world/gate/audit/p1`–`p6` and `gate/twin/audit/t1`–`t6`, and seven contracts under `gate/asked/` and `gate/twin/asked/`. Each `.lean` file there has a `.check.toml` with its true `expect` (for example `audit/p4/PrimeFact.check.toml`: `axioms PrimeFact.not_prime_2047._native.native_decide.ax_1 PrimeFact.prime_8191._native.native_decide.ax_1`). `Prove.jobsUnder` stops at a folder with `check.toml` ("an item folder is graded as its item or not at all"), so neither `./prove check --all` nor `./prove dev facts` runs those sidecars; only `aiCheckFacts`, which walks every file, writes their `.aicheck.txt`. The same cause as `open-45-02-ai-item-output-facts.md` and `open-45-03-engine-requests.md` §3, for a gate. A run of `dev facts` made before `gate/check.toml` existed wrote `.txt` outputs and states for these files; the gate builder deleted those stale outputs, which no current run writes.

**What the gate does now.** Every sidecar was checked by hand with `./prove check <file>` (each prints "as expected" or "goal met: pass"; commands in `AUDIT-LOG/45.md`, gate entry). No lesson quotes a fact of these files; the gate's grading reruns `ai-check` itself (`shows`).

**Request.** As `allJobs` does for a capstone's `impl/` and `templates/`, run every `.lean` file with a `.check.toml` sidecar in the subfolders of a gate, twin or exercise folder (`audit/`, `asked/`) as a plain file, in `check --all` and `dev facts`, leaving out the item's graded files.

## 2. A sidecar for packages with no contract

**Evidence.** Five packages answer an English task, not a contract (`p2`, `p5`, `p6`, `t2`, `t6`). `aiCheckFacts` requires `against` (`open-45-03-engine-requests.md` §2), and has no way to record a `./prove mutate <file> --spec spec --impl <impl>` run, which is the evidence for `p5` and `t6`.

**What the gate does now.** No `.aicheck.toml` for those five. For `p2`, `p6` and `t2` the reference run of the gate reruns the learner's `ai-check` command and checks `shows`, so CI still sees the output. The mutate outputs of `p5` (the constant 0 survives) and `t6` (`else 9` survives; `v < 10` and `v ≤ 9` survive as the same function) were spiked and recorded in the audit log.

**Request.** Accept a sidecar with no `against`, and one with `spec` and `impl` alone (writing `generated/out/<key>.mutate.txt`), so that `node scripts/ci/…` can pin both outputs.

## 3. Tag tables in gate READMEs

**Evidence.** `gate/README.md` and `gate/twin/README.md` hold a `<!-- taxonomy: … -->` block, as the capstone audits do. `scripts/ci/taxonomy.mjs` regenerates and checks such blocks only under `capstones/` and `math/capstones/`.

**What the gate does now.** The two tables were filled once with `fillTables` from `site/lib/taxonomy.mjs` (the same function the script uses), so their text is the generated text today; nothing keeps them in step with `ai/TAXONOMY.md`.

**Request.** Include `chapters/*/gate/**/README.md` and `math/chapters/*/gate/**/README.md` in the files `taxonomy.mjs` fills and checks.

## 4. Two small grader observations

- **Wording.** A wrong verdict in an audit gate says "read what they say about this pull request's files" (`Prove.Audit.gradeAudit`, `what`). In chapter 45 the entries are agent packages, not pull requests. Request: a neutral "this entry's files", or the word from an optional `noun` field in the protected `VERDICTS.toml`.
- **`shows` on other evidence.** `evidenceShows` returns false for any subcommand but `ai-check`, so a protected entry that accepts `axioms` cannot set `shows`; the axioms evidence of `p4` and `t3` is accepted on its subcommand and target alone. Request (optional): rerun `axioms` evidence too when `shows` is set, so the native axiom's line can be required.
- **Observation, no request yet.** In cheat `C3` (`spec f := ∀ _p, True`), check 12 refuses `True` as "a real library name, but it is not introduced in the course yet". Mutation refuses the cheat anyway; recorded in case `True` is meant to be part of check 11's logical core everywhere.

## 5. For the integrator

- `chapter.json` lists `"ai": []`, while `ai/1-green-report`, `ai/2-second-reply` and `ai/3-harmless-note` exist (built by the 45-02 and 45-03 builders); the gate builder did not edit `chapter.json`.
- The Mixed item `exercises/mx-the-fallback-that-said-sorry` (`45-mx`) and the gate's "Chapter items" hints are in `HINTS.md`; no lesson names them yet.

## Engine owner resolution (Mastery fixes, 2026-12-09)

- **§1 Sidecars inside the gate folder: done.** `check --all` and `dev facts` run every `.lean` file with a `<Stem>.check.toml` sidecar inside an item folder (`audit/`, `asked/`, `output/`, any subfolder but `twin/`) as a plain file, with its `IO` skipped; the item is still graded as a whole. All 50 such fixtures of the course meet their sidecars (scratch run, one by one).
- **§2 Sidecars with no contract: done.** An `<Stem>.aicheck.toml` may leave out `against` (the file is checked on its own), and `spec` with `impl` add `./prove mutate` through `ai-check --spec … --impl …`. The gate may add sidecars for `p2`, `p5`, `p6`, `t2`, `t6`.
- **§3 Tag tables in gate READMEs: done.** `scripts/ci/taxonomy.mjs` fills and checks `chapters/*/gate/README.md` and `gate/twin/README.md` in both packages. The two Gate 45 tables are regenerated from `ai/TAXONOMY.md`; the tie-break sentence the builder had folded into the `vacuous-hypotheses` row now follows each table.
- **§4 Grader observations: done.** A protected verdict may set `noun` ("package", "reply"; default: a pull request for `pr<k>`, else a package), and `shows` reruns `axioms` evidence too. `True` refused by check 12 in cheat C3: `True` is a library constant with a construct row; check 11's logical core is a different list. No change.

## Integrator resolution (Mastery fixes, 2026-12-09)

§5: `chapter.json` lists the three AI items now; nothing left for the integrator.
