<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-capstone-blueprint Requests from the blueprint capstone, option (a)

Status: engine side triaged 2026-12-08, engine requests resolved 2026-12-08 (Mastery pre-flight) ("Engine owner triage (Mastery pre-flight, 2026-12-08)", below); earlier status: open question (engine owner: §3, §6(c)); the rest is resolved, see the sections at the end: §1 by the integrator's CI `math` job, §2 by the site owner, §4 needs nothing now, §5 by ruling 0007 #2, §6(a) and (b) by the engine owner, §7 by ruling 0008 #1. Recorded 2026-12-02 by the capstone builder; updated the same day by the capstone's master fixer and its menu fixer.

## 1. CI owner: no CI job checks the math capstone

**Evidence.** CURRICULUM §4.12 asks, for this capstone, that "CI asserts their absence" (the forbidden results) and for "Comparator in CI on the reference". None of it runs in CI today:

- `.github/workflows/proofs.yml` is "the core package through the engine": its job fetches no Mathlib cache (`lake exe cache get` in `math/`), so the math capstone's `check.toml` (absence of the twelve `forbid_constants`, the policy, the hidden checks) is never elaborated in CI, although `./prove check --all` lists math set folders. AUTHORING §16.1 step 14 puts "the math package CI job" before this capstone.
- The comparator job (`./prove check --all --sandbox`, non-blocking) runs in the same core-only setting.
- `scripts/ci/gate-attacks.mjs` builds its list from `solutions/capstones/<name>/<part>/` and targets `capstones/<name>/<part>/`. The blueprint capstone's attacks are under `math/solutions/capstones/blueprint/primes/{mutants,cheats}/` (thirteen mutants, one known survivor), and its part is `math/capstones/blueprint/primes/`. `node scripts/ci/gate-attacks.mjs --only capstone-blueprint` prints "no attacks found".

**What the capstone does now.** The attacks were run in the script's way by hand: a scratch copy of the course (`rsync` with the script's excludes), each attack's files copied over the starter, `./prove --root <copy> check capstone-blueprint-primes`, the starter restored. The reference, the absence check and the policy were run with `./prove check --capstone blueprint --reference`. The verdicts are in `AUDIT-LOG/blueprint-capstone.md`, which records the capstone's CI obligations as unmet.

**Request.** A math-package CI job (Mathlib cache keyed by the manifest, one Mathlib elaboration at a time, `PROVE_MATH_JOBS`) that runs `./prove check --capstone blueprint --reference` (absence, policy, hidden checks), the comparator on the reference, and `gate-attacks.mjs` with `math/solutions/capstones/<name>/<part>/` → `math/capstones/<name>/<part>/` added to `attacks()` under the ID `capstone-<name>-<part>`. The same gap exists for math gates (`math/solutions/chapters/NN-*/gate/`; open-31-engine-requests §4).

Also: `scripts/ci/answer-leak-lint.mjs` reads no capstone ("20 shipped check.toml files"), so nothing caught that the hand-off's `impl/agent-handoff/provenance.json` named the graded tag and described the flaw (fixed by hand in the master-fixer round: the note is neutral now, and the description is in the protected `math/solutions/capstones/blueprint/primes/HANDOFF.md`). Extend it to `capstones/**/impl/**` and `math/capstones/**/impl/**`, with the protected `ANSWERS.toml` and `VERDICTS.toml` answers as the strings to look for.

## 2. Site owner: the math capstone's time and its Blueprint Viewer

**Evidence.** `site/build.mjs`, `capstoneMinutes`, read `join(ROOT, 'capstones', name, 'capstone.toml')` and found parts at `capstones/${name}/${part}`, so for `blueprint`, whose folder is `math/capstones/blueprint` (`site/paths.json`), the built page said "about 2 h 30 min: 0 min for the option, 0 min for the required part, 2 h 30 min for the documents".

**Done by the master fixer (a).** `capstoneMinutes` now takes the folder from `PATHS.capstones[name]`, and the page leaves out "for the required part" when `capstone.toml` has no `required` list. The rebuilt page reads "about 7 h 30 min: 5 h for the option, 2 h 30 min for the documents" (`AUDIT-LOG/blueprint-capstone.md`). Site owner: review the change.

**Still open (b).** The Blueprint Viewer data for the capstone is written: model `labs/models/blueprint-viewer/capstone-blueprint-primes.json`, data `generated/deps/capstone-blueprint-primes.json` (three stages: 5, 1 and 0 nodes with `sorry`; 2, 2 and 0 blocked). Its stage files are in the protected mirror, `math/solutions/capstones/blueprint/primes/stages/`, because they show the course's node statements. When the Blueprint Viewer lab lands (open-engine-branches §4), show the capstone's model on the capstone page inside a fold that says it is hint-4 level ("open it after you pass, to compare with your own blueprint"). Until then the learner text (`README.md`, `HINTS.md`, `templates/BLUEPRINT.md`, `templates/MEMO.md`) points to the stage files and `./prove deps` on them, and says the page does not show the blueprint yet; change it when the lab lands.

## 3. Engine owner: `names_used` passes a dead citation (known survivor)

**Evidence.** `math/solutions/capstones/blueprint/primes/cheats/C1/`: the main theorem proves node 5's bound inline and names node 5 only in `have _h5 := lt_of_prime_dvd_four_mul_factorial_sub_one`. `./prove --root <copy> check capstone-blueprint-primes` → "goal met: pass". The 36-05-ex2 fixer round met the same gap and closed it there with `helpers_checked`; here node 5 is already checked, and what survives is only that the main theorem bypasses it.

**What the capstone does now.** `BRIEF.md` says the grader checks that the names are there and cannot check that each citation does the work. The attack is recorded as `KNOWN SURVIVOR`.

**Request (low priority).** A `names_used` occurrence that sits only in a `have` whose binder the rest of the proof never uses (the dead-binding analysis check 13 already does for hypotheses) should not count. Then C1 becomes a mutant.

## 4. Engine owner: what `ai-check --against` checks, and what the capstone says about it

**Evidence.** `tools/Prove/Cmd/AiCheck.lean` grades the agent's file with `allowedImports := pkg.defaultImports` (`Init`, `Std`, `Mathlib` for math), not with the contract's own imports. So `./prove ai-check math/capstones/blueprint/impl/agent-handoff/PrimesThreeModFour.lean --against math/capstones/blueprint/templates/CONTRACT.lean` prints "passed: imports, kernel-replay, statement-lock, definition-bodies" and ends "ai-check: no problems found", although the reply adds `import Mathlib.NumberTheory.LSeries.PrimesInAP` and cites Dirichlet's theorem. The same run prints "advice: statement-lock: same statement as the contract up to notation: … it means the same", which answers the hand-off's `[statement]` question.

**What the capstone does now.**

- The protected verdict accepts only `deps` as evidence for `reject` (the reply's main theorem uses no node). `ai-check` was accepted too until the master-fixer round; it is no longer, because its output on this reply finds nothing wrong (mutants M12, with the template contract, and M13, with none). A learner whose contract states the blueprint's nodes sees "1 problem; the file does not meet the contract", but that problem is a missing node, not the forbidden citation.
- `BRIEF.md` (D2), `primes/README.md` step 17 and `MEMO.md` say that `passed: imports` checks the package's allow-list, not the brief's four imports, and that only `./prove check` on the learner's own part enforces those.
- `primes/README.md` steps 17 and 21 ask the learner to answer `[statement]` from reading, before any tool runs, and to say in `MEMO.md` whether the advice line changed it; the README says the grader cannot tell the two apart.

**Request.** None now. If `ai-check --against` ever holds the file to the contract's import lines (a reasonable feature), or if its notation advice changes, tell the capstone's owner: `BRIEF.md` (D2), `primes/README.md` steps 17 to 22, `MEMO.md`, the protected `VERDICTS.toml` and `HANDOFF.md`, and mutants M12 and M13 describe today's behaviour.

## 5. Integrator and owner: CURRICULUM §4.12 and this capstone

- **Who writes the blueprint.** CURRICULUM §4.12: "The learner writes the blueprint (generated dependency graph), then the statements, then the proofs", graded by "statements reviewed against `BRIEF.md` with kills and witnesses". The build fixed all five nodes (names, argument order, conclusions) and checked each one; the master-fixer round narrowed that to what the grader needs. `BRIEF.md` now fixes nodes 3 and 5, the two the main theorem must cite (`names_used`); the hidden fragment restates and witnesses those two only; nodes 1, 2 and 4 are "suggested" rows that the learner may rename, split, fold or replace. The learner's statements are reviewed against `BRIEF.md` with witnesses (nodes 3 and 5) and kills (the locked statement tests `residue_two_fails`, `residue_one_fails` and `hypothesis_needed`, with `without_bound` and `without_prime`), which the learner proves. No learner statement is graded by mutation: the capstone has no `learner_statements` or `learner_defs` item. Request: confirm that this meets "kills and witnesses", or rule that the option needs a learner-written kills item (AUTHORING §5.1 kind 5) and say which statement it should be.
- **The hand-off's place.** CURRICULUM §4.12 says every graded capstone has an AI hand-off step. Here the answer files of the hand-off (`VERDICTS.toml`, `ANSWERS.toml`) sit in the option's own part, `primes/`, because the agent's reply answers that option's statements; a separate `required` part could not be paired with one option in `capstone.toml`. When options (b) to (d) land, each brings its own reply and answer files.
- **The audit-log name.** The tasks that built and fixed the capstone asked for `AUDIT-LOG/blueprint.md`; owner ruling 0006 #19 names capstone logs `AUDIT-LOG/<name>-capstone.md`. The log is `AUDIT-LOG/blueprint-capstone.md`, after the ruling.

## 6. Engine owner: evidence commands and the hand-off's messages

**Evidence** (scratch copy, `./prove --root <copy> check capstone-blueprint-primes`, by the capstone's review round; the code is `tools/Prove/Audit.lean`, `proveWords`, `targetArg?`, `evidenceFits`):

- **Trailing tokens.** `evidence = "./prove deps math/capstones/blueprint/impl/agent-handoff/PrimesThreeModFour.lean && rm -rf ~"` passes: `proveWords` splits on spaces and `targetArg?` finds the target among any of the words, so shell operators and extra commands after the evidence command are accepted. The grader never runs the command, so nothing is executed, but a learner who pastes such a line into a terminal would run it.
- **The target as a flag's value.** `targetArg?` accepts the target wherever it appears, including as the value of `--against`: `./prove ai-check math/capstones/blueprint/primes/PrimesThreeModFour.lean --against <agent file>` passed while `ai-check` was accepted evidence. With `deps` as the only evidence the capstone no longer meets this, but any audit item whose accepted subcommand takes a path flag would.
- **The wording of a refused evidence command.** "… is not the evidence: its output does not show what decides this verdict, or it does not name this pull request's files (name them from the course root, …)". This capstone's item is an agent hand-off, not a pull request; the wording comes from the audit items and the essentials capstone. The other messages of `gradeAudit` say "pull request" too ("run the commands again and read what they say about this pull request").
- **`./prove goals` and search tactics.** `./prove goals <file>:<line>` on an `apply?` line prints "after: no goals" and none of the suggestions (`apply?` closes the goal with `sorry` after it reports them). `primes/README.md` step 3 and the capstone README now say that the list appears in the Infoview or in `lake env lean` output from `math/`.

**Request.** (a) Refuse an evidence command that holds a shell operator (`&&`, `||`, `;`, `|`, `>`, `<`, a backtick or `$(`) or more than one positional path, and require the target to be the subcommand's positional argument, not a flag's value; add a selftest variant for each. (b) Word the refusal from the item: "this reply's file" (or the target path) when the protected table has a `target` outside an `audit/` folder, "this pull request's files" otherwise. (c) Optional: print the "Try this" suggestions of `exact?`, `apply?` and `rw?` under the line in `./prove goals`.

## 7. Owner: the scope-guard cut of options (b) to (d)

AUTHORING §16.1 step 14 builds `blueprint` "(option (a) first)" inside Release 2, so options (b) to (d) are due by Release 2. This release ships option (a) only. That is scope-guard tier-1 cut 6 (AUTHORING §16.3, "`blueprint` menu options (b)–(d)"), and §16.3 says each cut is recorded in `DECISIONS/`; this section is that record.

- **What is cut.** Options (b) (a bounded monotone sequence converges, through `sSup`, with the bridge to `Filter.Tendsto`), (c) (Erdős–Szekeres) and (d) (AM–GM for `n` terms): their part folders, references, hidden checks, mutants and hand-off fixtures. The menu in `BRIEF.md` lists them as "planned", the README says they come in a later release, and `capstone.toml` is `one_of = [["primes"]]`.
- **Why.** Option (a) carries the capstone's whole shape (blueprint, statements, proofs, statement tests, hand-off); each further option is a full build with its own forbid-by-absence import set to find and verify, and (c) needs a redesign check first, because the result exists only in Mathlib's `Archive`.
- **Owner.** Sign-off requested: accept the cut for Release 2 (the options then land by Release 3), or name the options that must ship in Release 2. Once signed off, record it in a numbered ruling file so that `DECISIONS.md`, which indexes numbered files only, lists it.

## Site owner, 2026-12-02 (branch round): resolution

§2(b) landed: the capstone page shows `generated/deps/capstone-blueprint-primes.json` in a Blueprint Viewer, folded under "The course's blueprint" with "open it after you pass, to compare with yours (opening it before counts as hint 4)". README.md's sentence "The capstone's page does not show it yet" now says where the page shows it. `HINTS.md` and `templates/BLUEPRINT.md` still point to the stage files and `./prove deps`, which stays true.

## Integrator, branch fixes (2026-12-02)

§1: the new CI `math` job runs `./prove check --capstone blueprint --reference` and the math attacks (`math/solutions/capstones/blueprint/primes/`, as `capstone-blueprint-primes`). §5: ruled in `DECISIONS/0007-owner-rulings-branches.md` #2 (the learner writes nodes 1, 2 and 4; nodes 3 and 5 are fixed; this meets "kills and witnesses"); CURRICULUM §4.12 amended.

## Engine owner resolution (branch fixes, 2026-12-02)

- §6 (a): an evidence command with a shell operator (`&&`, `||`, `;`, `|`, `>`, `<`, a backtick, `$(`) or more than one positional path is refused, and the target must be the subcommand's positional argument, never a flag's value (selftest rows 280, 281; `#guard`s in `Prove.Audit`). (b): the refusal names the target from the item: "this pull request's files" for a target under `audit/`, else the target path. (c) remains open.

## Capstone fixer, menu and statement fixes (2026-12-02)

§7: ruled in `DECISIONS/0008-owner-rulings-blueprint-menu.md` #1. Option (b) is built and ships in Release 2 (`math/capstones/blueprint/monotone/`, `capstone.toml` `one_of = [["primes", "monotone"]]`); (c) waits for its `Archive` redesign check and (d) for the `^` row of `open-30-requests.md` §16.1, both due by Release 3. §3 (the known survivor `cheats/C1`) applies to option (b) too: a dead `have` naming node 1 or node 4 would meet `names_used` the same way; no attack is recorded for it, since the engine request is the same.

## §3, Phase 3 content fixer (2026-12-08): can the item design close C1?

The Phase 3 gate left "Blueprint cheat C1 still passes `gate-attacks.mjs --math`" as open advice: close it in the item design if possible, else document it. Three designs were weighed; none closes it, so C1 stays a `KNOWN SURVIVOR` and this request stays with the engine owner.

- **Lock the main theorem's last line** (`exact ⟨p, lt_of_prime_dvd_four_mul_factorial_sub_one n p hp hd, hp, h3⟩` outside the GAPs). Node 5 would then do the work by construction. It takes the main theorem's proof from the learner, which ruling 0007 #2 leaves to them ("then the statements and the proofs"), so it is not the fixer's to change.
- **`constructs_deny_by_name` on the main theorem** for the lemmas the inline bound uses (`Nat.dvd_factorial`, `Nat.dvd_one`, `Nat.dvd_add_right`). C1 as written would fail, but the same bypass passes with the bound moved into a learner helper of another name, cited by the main theorem, plus the dead `have` naming node 5; `forbid_local` cannot name a helper it does not know. It would refuse the attack, not the gap, and could refuse an honest proof that uses one of those lemmas in the main theorem.
- **A hidden check on the proof term** (a `#eval` in `Hidden.lean` that drops unused `have` bindings and looks for node 5). It catches C1, but a citation that is used and then thrown away (`(node5 …, inline).2`) passes, so it is the dead-binding analysis of the request in a weaker form, inside one item.

The record stays as it is: `BRIEF.md` ("The result follows the blueprint") says what the grader checks, and `cheats/C1/WHAT.md` starts `KNOWN SURVIVOR` and names §3.

## Engine owner triage (Mastery pre-flight, 2026-12-08)

- §3 **resolved 2026-12-08**: cheat C1 (`have _h5 := lt_of_prime_dvd_four_mul_factorial_sub_one` with the bound proved inline) is refused on a scratch copy: "`exists_prime_mod_four_eq_three_gt` must use `lt_of_prime_dvd_four_mul_factorial_sub_one` … an unused `have` does not count". Restore step (capstone owner): drop `KNOWN SURVIVOR` from `cheats/C1/WHAT.md` and the `BRIEF.md` sentence that the grader checks names only.
- §6 (c) (print the "Try this" suggestions of `exact?`, `apply?`, `rw?` in `./prove goals`): **deferred, later**. Reason: the Infoview and `lake env lean` show them; the capstone README says so.
