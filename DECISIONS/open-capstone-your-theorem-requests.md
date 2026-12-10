<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-capstone-your-theorem Requests from the your-theorem capstone

Status: open (owner: §3, §4; CI owner: §6). §1, §2 and §5 were applied by the capstone's master fixer on 2026-12-09 (resolutions below each). None of the open sections blocks the capstone's definition of done. Recorded 2026-12-09 by the capstone builder.

## 1. Engine owner: `./prove check --capstone your-theorem` on a capstone with no parts

**Evidence.** CURRICULUM §4.12 grades `your-theorem` by "rubric only", and AUTHORING §7.10 says "`your-theorem` stays self-checked". The capstone has no part folder. On a scratch copy of the course with the capstone in place, `./prove check --capstone your-theorem` prints

```text
nothing to check
capstone-your-theorem: not passed yet: 
```

exits 0, and records `{"id": "capstone-your-theorem", "verdict": "starter"}` in `.prove-out/progress.json` (`tools/Prove/Sets.lean`, `cmdCheckSet`: `ok` needs `!parts.isEmpty`, and the "not passed yet" list is empty).

**What the capstone does now.** `README.md` says that the command grades nothing, and why, and points to the rubric's checklist of commands.

**Request.** For a capstone folder with no part (no `check.toml` below it) print one line such as `capstone-your-theorem: self-checked: no part is graded by ./prove; score it with capstones/your-theorem/RUBRIC.md, after its checklist`, exit 0, and record nothing (a "starter" verdict for a set nobody can pass is noise on `/progress/`).

**Resolution (applied 2026-12-09, master fixer).** `cmdCheckSet` (`tools/Prove/Sets.lean`): a capstone whose folder has no graded job and no protected part prints `capstone-your-theorem: self-checked: `./prove` grades no part of this capstone; score your work with capstones/your-theorem/RUBRIC.md, after the checklist of commands at its top (nothing recorded)`, exits 0 and records nothing. Selftest row `298-capstone-self-checked`. `README.md` quotes the line.

## 2. Site owner: the capstone page of a part-less capstone

**Evidence.** `node site/build.mjs` builds `capstones/your-theorem/` with lint "0 errors". The built page (`dist/learn/prove-it/capstones/your-theorem/index.html`) shows:

- (a) the meta line `<code>./prove check --capstone your-theorem</code>` as the grader (`graderLine`, `buildCapstones`);
- (b) "Time: about 4 h: 4 h for the documents", from `documents_minutes: 240` in the README front matter; the Lean work has no estimate, because it depends on the learner's claim;
- (c) an empty "The parts" section, then "Worked examples of both options: `capstones/your-theorem/worked/README.md`. Reading the one for your own option is the same as opening hint 4." This sentence is the essentials capstone's. Here it is wrong: there are no options, and the capstone's `README.md` and `worked/README.md` say the opposite, that reading both worked examples is not a hint, because the learner's claim is neither of them.

**What the capstone does now.** Its documents say what is true (self-checked; reading the worked examples is not a hint; the Lean time depends on the claim). The page's generated lines contradict them in (a) and (c).

**Resolution (applied 2026-12-09, master fixer).** `buildCapstones` (`site/build.mjs`), for a capstone with no part: the meta line reads "Time: about 4 h for the documents; the Lean work depends on your claim" and "Self-checked: score it with `RUBRIC.md`; `./prove check --capstone your-theorem` grades no part"; "The parts" and the hint-4 sentence are left out, and a "Worked examples" section says that reading them is not a hint. The sentence is the site's, for any part-less capstone, not a front-matter field: `your-theorem` is the only one.

**Request.** In `buildCapstones`, for a capstone with no part folder: (a) the meta line reads "Self-checked: score it with `RUBRIC.md`" in place of the grader command; (b) the time line reads "about 4 h for the documents; the Lean work depends on your claim" (or the README gains a front-matter field for that sentence); (c) leave out "The parts" when there is no part, and take the worked-examples sentence from the capstone (for example a `worked_note` front-matter field, defaulting to the essentials wording), so that this capstone's page says "Two worked examples, one per branch: `capstones/your-theorem/worked/README.md`. Read both; your claim is neither, so reading them is not a hint."

## 3. Owner: the folder `math/capstones/your-theorem/`

**Evidence.** The mathematics worked example needs Mathlib from milestone 6 on (`√`, `ℝ`, casts, `nlinarith`), and the engine elaborates a file with Mathlib only under `math/`. Its three Mathlib files are therefore in `math/capstones/your-theorem/worked/` (`AmGm.lean`, `stages/Plan.lean`, `stages/Leaves.lean`, each with a `.check.toml`), with a one-paragraph `README.md` that points back to `capstones/your-theorem/`. `site/paths.json` keeps `capstones/your-theorem` as the capstone's folder. `setDir?` (`tools/Common/Paths.lean`) tries the core package first, so `./prove check --capstone your-theorem` still resolves to `capstones/your-theorem`; `setFolders` lists both folders, so `./prove check --all` checks the sidecar files of both against their `expect`.

**What the capstone does now.** As above; `capstones/your-theorem/worked/README.md` and `worked/math.md` name the second folder and say why it exists.

**Request.** Confirm the layout, or name another place for Mathlib files that belong to a core capstone. If a second folder of the same name is unwanted, the alternative is `math/solutions/capstones/your-theorem/worked/`, which would put worked-example files (open to every reader) among protected answers.

## 4. Owner: two deviations from the build task

- **The audit log's name.** The build task asked for `AUDIT-LOG/your-theorem.md`. Ruling 0006 #19 fixes `AUDIT-LOG/<name>-capstone.md` for capstones, so the log is `AUDIT-LOG/your-theorem-capstone.md`, as the blueprint capstone's builder did for its own (open-capstone-blueprint-requests §5).
- **The deliverables, against CURRICULUM §4.12 and AUTHORING §5.4** (added by the master fixer, 2026-12-09, from a spec-audit finding). Besides the hand-off below, the capstone as built asks for more than §4.12's your-theorem row and AUTHORING §5.4 name: `CONTRACT_KILLS.lean` (D3), `BLUEPRINT.md` with three `./prove deps` stages (D2; on the core path too), the `MILESTONES.md` entries of milestone 8 (D4), and D5 (the export, a build, `./prove doctor --project` and a private repository) on every path, Essentials included. Owner: confirm, and amend the §4.12 your-theorem row (and §5.4 if needed) to name the self-written implementation with the optional agent, and these deliverables; or say which to drop. The master fixer did not edit CURRICULUM.md: it is the binding specification, and changing it needs this ruling.
- **The AI hand-off.** CURRICULUM §4.12 asks for an AI hand-off step "every graded capstone", with a canned reply under `impl/agent-handoff/`. This capstone is not graded, and no canned reply can answer a contract the course has never seen. D3 asks instead for one implementation that the learner's contract accepts, checked with `./prove ai-check --against`, beside the kills; a hand-off to a real agent is optional, subject to the learner's organization's rules, and recorded in `MEMO.md`. The software worked example shows the shape (`worked/software/Settle.lean` against `worked/software/CONTRACT.lean`). Confirm, or say what the hand-off should be for a learner's own contract.

## 5. Engine owner: `./prove deps` merges a structure's namespace into the structure

**Evidence.** `./prove deps capstones/your-theorem/worked/software/Split.lean` prints `Bill (inductive, line 118): defined; uses shares, shares_sum, addFirst, addFirst_sum` and lists `Bill.ofList?`, `Bill.even` and `Bill.tip` as `ofList?`, `even` and `tip`. The structure `Bill` uses none of those four names; `Bill.even` uses `shares` and `shares_sum`, and `Bill.tip` uses `addFirst` and `addFirst_sum`.

**What the capstone does now.** The worked example quotes `./prove deps` only on the blueprint stages, which have no structure, and on `Split.lean` describes stage 3 in words.

**Request.** Keep `Bill.even` and `Bill.tip` as their own lines, with their own uses, and print each declaration's name relative to the file's namespace (`Bill.even`), so that a learner who puts an invariant inside a type (lesson 21-05) and then runs `./prove deps` reads a correct graph.

**Resolution (applied 2026-12-09, master fixer).** `depsGraph` (`tools/Prove/Cmd/Deps.lean`): an identifier names the declaration with exactly its name, else the longest one it extends; a declaration written with `instance` has kind `instance`; the text output prints names relative to the file's namespace (comments blanked before the namespace is read), and a `blocked` node whose arrows reach no `sorry` says the `sorry` comes through a declaration its source does not name, naming a `sorry` instance when there is one. On `Split.lean`: `Bill (inductive, line 118): defined`, `Bill.even (def, line 127): defined; uses Bill, shares, shares_sum`, `Bill.tip (def, line 141): defined; uses Bill, addFirst, addFirst_sum`. `generated/deps/` is unchanged (`./prove dev labs --check`); selftest rows `253-deps-command` and the new `296-deps-dotted-names` pass. Not changed: a `where` helper (`f.aux`) still folds into `f`, whose own status shows its `sorry`, as constructors and fields do.

## 6. CI owner: the command output quoted in the worked examples

**Evidence.** `worked/software.md` and `worked/math.md` quote `./prove deps`, `./prove axioms`, `./prove check`, `./prove mutate` and `./prove ai-check` output in `text` fences, and two goal states. The goal states now come from a committed file (`worked/software/stages/Attempts.lean`, anchors `@m4` and `@zero`, quoted with the `./prove goals` command that prints them). The command output is static text: the master fixer re-ran every command on 2026-12-09 and compared each fenced line with the run (AUDIT-LOG/your-theorem-capstone.md), but nothing re-runs them, so they can drift with the engine.

**Request.** A CI step (core and, where a Mathlib job exists, math) that re-runs a command named next to each fence, for example an HTML comment `<!-- output: ./prove deps capstones/your-theorem/worked/software/stages/Plan.lean -->` before it, and fails when a fenced line is missing from the output; or a ruling that capstone documents may quote command output checked by hand at each review round, as the blueprint and essentials capstones' logs also ask.

## Integrator resolution (Mastery fixes, 2026-12-09)

§6 not done this round (CI owner): no step re-runs the commands whose output the worked examples quote.
