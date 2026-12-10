<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-46: what chapter 46 needs from the engine, the integrator and the owner

Status: engine sections resolved or ruled 2026-12-09 (see the last section). Before: open. §1 was **blocking** for Gate 46 and its twin as first designed; the fixer applied the definition-form fallback (§12.1), so nothing here blocks the chapter now. §1 and §2 stay open. Recorded 2026-12-08 by the chapter 46 lead, from spikes on a scratch copy (`.prove-out/scratch/46-lead/`, since deleted). Every Lean claim below is pinned in `math/chapters/46-mathlib-in-depth/demos/` or was produced by the command quoted.

## 1. A learner-written docstring or `@[deprecated]` line above a declaration header (engine owner; blocking)

**Evidence.** A Gate 46 shaped item (`46-02-ex9`, scratch only) whose solution writes

```lean
-- >>> GAP s2 (gate): keep the draft's name `rank_nullity` working for downstream files.
@[deprecated finrank_range_add_nullity (since := "2026-12-08")]
theorem rank_nullity [FiniteDimensional K V] (f : V →ₗ[K] W) :
    finrank K (LinearMap.range f) + nullity f = finrank K V :=
  finrank_range_add_nullity f
-- <<< GAP s2
```

and whose starter has the same region without the attribute line and with `sorry -- GAP` as the body grades correctly (`./prove check 46-02-ex9 --reference`: "goal met: pass … hidden checks pass"; a learner file without the attribute fails the hidden check). But `./prove dev gen --check` reports "the starter differs from the challenge rebuilt from its solution": `Gap.placeholderBody` keeps every line from the region's first line (here `@[deprecated …]`) to the first line ending with `:=`, so the rebuilt starter contains the attribute. The same happens to a doc comment the learner adds above a `def`. Removing the attribute line from the solution makes `dev gen --check` clean, which isolates the cause.

What already works: a doc comment added inside a `-- @shipped` region that holds a `learner_defs` definition (the fix-the-code exception of open-11-01-fix-the-code-items §1), because `expectedStarter` keeps a shipped region's own body.

**What the chapter does now.** Docstrings on definitions are graded through shipped `learner_defs` regions (works today). The deprecated alias of a renamed public lemma (46-02-ex1, Gate 46 and twin) waits for this request; the briefs give the builders a fallback (§1 of each brief).

**Request (either of):**

- (a) an opt-in key, for example `header_extras = "learner"` in `check.toml`: for that item, `placeholderBody` drops leading doc-comment and attribute lines of each non-shipped region (the challenge and the expected starter both lose them; the statement lock is unaffected, since neither is part of a statement); or
- (b) allow `-- @shipped` on a region that holds a `theorem` in items whose `check.toml` sets a key such as `revise = true` (Gate 46 is "bring a supplied contribution to standard", so the starter shipping the teammate's draft is the honest shape).

(a) is the smaller change; (b) matches CURRICULUM's wording more closely. Either unblocks the chapter.

## 2. `@[deprecated]` and check 12 (engine owner, integrator)

**Evidence.** In the same scratch item, the reference solution with `@[deprecated finrank_range_add_nullity (since := "2026-12-08")]` passed check 12 ("tactics within the 46-02 policy"), while a learner file with `@[deprecated finrank_range_add_nullity]` (no `since`) failed with "`@[deprecated]` is not part of the course yet, so it cannot be used here". The registry entry `attr-deprecated` exists (`tools/registry/constructs.core.json`, meaning text "(42-04, 46-02)") and has no schedule row yet.

**Request.** (engine) Judge both forms by `attr-deprecated`. (integrator) A schedule row for `attr-deprecated` at 42-04 (both Mastery paths), proposed by the chapter 42 lead; if chapter 42 does not propose it, a row at 46-02 on `mastery-math`.

## 3. Construct rows for 46-01 and 46-02 (integrator; engine for registry entries)

Proposed for `generated/schedule.constructs.json` (package math); the lesson builders put the same lists in front matter and `chapter.json` once the rows exist:

- **46-01:** notation `→ₗ[K]` (read "linear map over K"; a registry entry is needed: none exists), `![a, b, c]` (vector literal; no registry entry exists), `↥` (reading only: Lean prints it before a subspace used as a type). Constants: `LinearMap`, `Module`, `Module.finrank`, `FiniteDimensional`, `Submodule`, `LinearMap.ker`, `LinearMap.range`, `LinearMap.mem_ker`, `LinearMap.mem_range`, `LinearMap.map_add`, `LinearMap.map_smul`, `LinearMap.ker_eq_bot`, `LinearMap.range_eq_top`, `LinearMap.finrank_range_add_finrank_ker`, `Module.finrank_fin_fun`, `Module.finrank_self`, `Submodule.finrank_le`, `finrank_top`, `finrank_bot`. Every one is pinned as a `#check` card in `demos/HierarchyCards`, `demos/ApiCards` or `demos/BridgeCards`, so `{{name …}}` already resolves (open-30-requests §4).
- **46-02:** `#lint` (command), `alias` (reading only; Batteries' command, shown in `demos/AliasForm`, `@readonly`), and `attr-deprecated` unless §2 places it at 42-04.

Until the rows exist, the chapter's graded items set `search = true` (46-01's skill is finding names; 46-02's items cite the names the learner looks up), and examples keep to the constants listed above.

## 4. A message kind for a failed `#lint` (engine owner; not blocking)

**Evidence.** `#lint` reports failures as one error whose text starts `-- Found ` (`demos/LintReport`, pinned). `generated/lean-kinds.json` has no kind for it, so a demo cannot declare `expect = "error …"` for a lint report, and `:::read-the-error` cannot annotate one.

**What the chapter does now.** `demos/LintReport` pins the report under `#guard_msgs` (the demo passes) and lessons quote that fence. 46-02's `:::read-the-error` uses `demos/DownstreamBreaks` (`unknown-identifier`).

**Request.** A kind such as `lint-failed` (text prefix `-- Found `), probed in `tools/registry/math/Kinds.lean`.

## 5. Records for the engine owner and BUILDER-NOTES (not blocking)

- **`#lint … in <X>`.** On the pin, `in` takes a module prefix, not a namespace (`getDeclsInPackage`, `Batteries/Tactic/Lint/Frontend.lean`), and the current file's declarations are always included. `#lint only docBlame in Contribution` (planted 46-02-ex1, BUILDER-NOTES "Gate 46 shape") therefore lints the whole graded file. Chapter 46's hidden fragments write plain `#lint` (every default linter, current file), which is the same set Mathlib's lint driver runs (`lintDriver := "batteries/runLinter"` in Mathlib's `lakefile.lean` at the pin).
- **Which linters exist depends on imports.** `#list_linters` lists 13 with only `Mathlib.Tactic.Linter.Lint` imported and 17 with linear algebra imported (`demos/ListLinters` pins the second). A hidden `#lint` checks what the learner file imports.
- **Downstream checks.** A hidden `#guard_msgs (substring := true) in theorem …` that uses the old name pins the deprecation warning (`` `X` has been deprecated: Use `Y` instead ``) without its hint text. A missing alias makes it fail ("Lean printed `` where the course expects …"); an alias that points at another lemma changes the message and fails too, and Lean adds its own warning ("The updated constant has a different type", `demos/DeprecatedWrongTarget`).
- **`alias` regions cannot be rebuilt.** `alias old := new` has no header line ending with `:=`, so a region holding it is a course problem ("no line of the declaration header ends with `:=`"). Graded files write the theorem form; `demos/AliasForm` shows Mathlib's form.
- **`PROVE_MATH_JOBS`.** `./prove check <folder>` runs two Mathlib items at a time by default. Chapter 46 builders set `PROVE_MATH_JOBS=1` (one Mathlib elaboration at a time on this machine).

## 6. Misconception revisits (integrator; not blocking)

CURRICULUM §4.7 lists "M56 (revisit), M69 (revisit)" for chapter 46, but `site/misconceptions/M56.json` and `M69.json` have no 46 placement, and `scripts/ci/split-check.mjs` requires both directions. **Request:** add `{ "lesson": "46-01", "note": "revisit" }` to M56 and `{ "lesson": "46-02", "note": "revisit" }` to M69. **Restore step:** the lesson builders then add them to `chapter.json` and reference them (a card or a callout). Until then the lessons use the local tags in `chapter.json` (`textbook-hypotheses`, `alias-forever`, …).

## 7. The AI item's `revealed_by` (owner or integrator; not blocking)

CURRICULUM gives `46-ai1` (`pr-autofix`) `revealed_by: linter`. The flaw, a public lemma renamed with no deprecated alias, is invisible to every linter: the patched file passes `#lint` (compare `demos/LintClean`), and the break shows only when a downstream file is compiled (`demos/DownstreamBreaks`, `unknown-identifier`). That is the item's lesson ("all linters pass" is a claim about the file, not about its users). **Proposal:** `revealed_by: elab-error` in CURRICULUM and `chapter.json`, with the item's hidden fragment playing the downstream file. If the owner keeps `linter`, the builder reads the deprecation warning (Lean's `linter.deprecated`) that the fixed version produces as the evidence.

## 8. 46-02 and the lesson cap (owner; not blocking)

46-02 carries the fork-and-branch workflow, naming, docstrings, linters, import minimization, deprecations and the review loop. The chapter cap is 3 (AUTHORING §4.1) and CURRICULUM lists 2 lessons. If the learner walk measures 46-02 over 45 minutes, the split is "46-03 The review loop" (I161, the simulated review, the review item), leaving 46-02 with the standard a contribution must meet. Not done now: CURRICULUM lists two lessons, and the depth goes to `CONCEPTS.md` and folds first.

## 9. Records

- New figures registered by the lead: I4601 (46-01, rank–nullity as a bar) and I4602 (46-02, a rename with and without a deprecated alias), in `figures/figures.json` and `chapter.json`.
- Local misconception tags registered in `chapter.json`: `read-whole-area`, `textbook-hypotheses`, `instance-everywhere`, `kernel-in-target` (46-01); `green-means-ready`, `rename-is-free`, `alias-forever`, `linters-check-everything` (46-02).
- Facts: `./prove dev facts --only 46` writes `generated/facts/46.json` (21 facts), `generated/out/46-mathlib-in-depth/` and `generated/states/46-mathlib-in-depth/`.

## 10. Gate builder: what the gate, twin, review and AI item found (2026-12-08)

Recorded by the chapter 46 gate builder. Every command below ran on the pin, `PROVE_MATH_JOBS=1`; scratch copies under `.prove-out/scratch/46-gate/` (deleted after).

### 10.1 §1 applies to the gate and its twin as built (blocking, unchanged)

`46-gate` (`gate/NullityApi.lean`, region `s2`, `rank_nullity`) and `46-gate-twin` (`gate/twin/TriangleApi.lean`, region `s2`, `triangle_formula`) are built to the brief's design: the old name is a theorem-form deprecated alias in a non-shipped region whose starter is the header without the attribute and `sorry -- GAP`. Grading works (`./prove check 46-gate --reference` and `46-gate-twin --reference`: "goal met: pass, checked by the kernel against the locked statement … hidden checks pass; tactics within the 46-02 policy"), and `./prove dev gen --check` reports exactly the two expected problems: "the starter differs from the challenge rebuilt from its solution" for each file. **Restore step when §1 lands:** with (a), add the key to both `check.toml` files and rerun `./prove dev gen --check`; with (b), move the `s2` marker comment to `-- @shipped` as the key requires. If §1 is declined, the fallback is (b) of §1 or the ANSWERS.toml form in the gate brief; the downstream hidden checks stay either way.

### 10.2 §2 is blocking too: check 12 accepts `@[deprecated]` only as the solution writes it

**Evidence.** The lead's spike read "`@[deprecated X (since := …)]` passes, `@[deprecated X]` fails" as a rule about `since`. It is a rule about the text: check 12 exempts a line that equals the course's own text, and `attr-deprecated` has no schedule row, so every other spelling is refused.

- Gate, learner role (scratch copy, reference file copied over the starter): "goal met: pass … tactics within the 46-02 policy". The same file with `since := "2027-01-15"`: "policy: `@[deprecated]` is not part of the course yet, so it cannot be used here (line 39, NullityApi.rank_nullity)".
- 46-ai1, learner role, the alias in the shipped region `g1`: with `since := "2026-12-08"` (the solution's date) "goal met: pass … constructs within the 46-02 policy"; with `since := "2027-02-01"` the same policy refusal (line 29).
- Mutant M4 (alias aimed at another lemma, dated) is refused by check 12 as well as by the downstream check.

So a learner who follows Lean's own hint ("Add the current date") is refused with a message that says the attribute is not part of the course, at the chapter that teaches it. **What the chapter does now:** the gate, twin and AI READMEs state the date, `2026-12-08` ("the day of the reviewers' comment; the grader expects that date"). 46-02-ex1's README says "today's date" (lesson builder's item; same problem). **Request (integrator, then engine):** the `attr-deprecated` schedule row of §2 (42-04 on both Mastery paths, or 46-02 on `mastery-math`). **Restore step:** drop "The grader expects that date." from `gate/README.md`, `gate/twin/README.md` and the date clause of step 4 in `ai/1-pr-autofix/README.md`; rerun each item with another date on a scratch copy.

### 10.3 §3 also refuses linear-map notation in a learner's own helpers

In the gate, a helper whose statement mentions `V →ₗ[K] W` (mutants M4, M7, M8) is refused: "policy: `V →ₗ[K] W` is not part of the course yet, so it cannot be used here (construct `→ₗ[_]`)". The supplied statements are course text and pass. The gate README says helpers are optional and none is needed; the mutants still fail for their stated reasons (the downstream check, `defsWithUnderscore` with `docBlame`, `unusedArguments`), so the attacks are unaffected. The §3 row for `→ₗ[K]` fixes this too.

### 10.4 §7: the built item reveals the flaw with an elaboration error first

`46-ai1` keeps `revealed_by: linter` (chapter.json; §7 not resolved). As built, a course check below the shipped region uses the old name, so the starter fails with "Unknown identifier `coordSum__apply`" (`expect = "error unknown-identifier"`; a starter that elaborates cleanly is not possible, because the hidden checks are judged in starter state and `survives` needs mutation). The repaired file passes with Lean's deprecation warning, which the hidden downstream check pins; that warning is the `linter` evidence the README and ANSWER.md point to. The item supports §7's proposal (`elab-error`) without change if the owner takes it: only the front matter and `chapter.json` would change.

### 10.5 Records

- **New demo** `demos/DoubleUnderscore.lean` (gate builder): Mathlib's `linter.style.nameCheck` (default on, `Mathlib/Tactic/Linter/Style.lean`) warns on a declaration name with `__`; pinned under `#guard_msgs`. 46-ai1 quotes it.
- **Mathlib's community guide moved.** `https://leanprover-community.github.io/contribute/naming.html` now answers with a notice that the page moved to `https://mathlib.org/contribute/naming.html` (read 2026-12-08). The gate and twin READMEs link the new address; the chapter README and the lessons still link the old one in places (lead and lesson builders).
- **`omega` makes an argument "used".** A twin helper `(hsmall : n ≤ 100)` proved with `omega` passes `unusedArguments`, because `omega` puts every arithmetic hypothesis in context into its proof term; the twin's M8 proves its helper with an explicit term instead. Worth a line in 46-02 if it discusses that linter.
- **Gate and twin mutants carry an answered `ANSWERS.toml`**, so each attack is refused by its `.lean` change, not by the empty answer file the starter ships.

## 11. Integrator pass (2026-12-08)

Chapter integrator. §1 and §2 remain open and blocking; nothing else in this file changed. `./prove dev gen --check` still reports exactly the two §1 problems, and every reference, starter, attack (17) and referenced-item run passes (AUDIT-LOG/46.md, "Chapter integrator pass"). §10.5's note on the moved community guide is settled: the chapter now links `mathlib.org/contribute/…` everywhere it cites the guide; the remaining `leanprover-community.github.io` links (`mathlib4_docs`, Mathematics in Lean, the module-system quickstart) resolve with no "page moved" notice (checked 2026-12-08).

## 12. Fixer round 1 (2026-12-08)

Recorded by the chapter 46 fixer. Commands and verdicts are in `AUDIT-LOG/46.md`, "Fixer round 1".

### 12.1 §1 stays open; the gate and twin now use the definition-form fallback

`./prove dev gen --check` failed for the gate and twin (the two problems of §10.1). The fixer applied the fallback that works today, the shape of 46-02-ex1: the renamed declaration is now the **definition**, and its old name is a `learner_defs` stub in a `-- @shipped` region whose starter is the header and `sorry -- GAP` (open-11-01 §1). Gate: the draft's `kerDim` is now `nullity`, and `kerDim` is kept as a documented, dated deprecated alias (`s2`); `rank_nullity` is gone, and `finrank_range_add_nullity` is an ordinary locked theorem (`g1`). Twin: the draft's `gaussSum` is now `triangle`, kept the same way; `triangle_formula` is gone, and a fourth lemma, `card_powersetCard_two_range`, uses Mathlib's `Finset.card_powersetCard` as an area's main theorem. The hidden downstream checks compile a use of the old name under `#guard_msgs (substring := true)`; the twin also `#guard`s `gaussSum 4 = 10`. `./prove dev gen --check` reports nothing for chapter 46.

**Restore step when §1 lands:** a theorem-form alias in the gate (rename `rank_nullity` → `finrank_range_add_nullity` again, as §10.1 describes) is again possible; the definition-form alias can stay as well, since both are what Mathlib does.

### 12.2 Vacuity of `kerDim` (engine owner; not blocking)

Without help, `./prove dev vacuity 46-gate` reported `kerDim  a constant (default): NOT CAUGHT`: no locked theorem mentions `kerDim` (it is a deprecated name; the library itself does not use it), and `kerDim` is noncomputable, so no hidden `#guard` can evaluate it. A constant `kerDim` does fail the gate: on a scratch copy, the reference with `kerDim`'s body replaced by `0` gets "goal not met … the hidden check `NullityApi.Hidden.downstream_old` is not proved". The fixer added `refute_kerDim` to `solutions/…/gate/vacuity/Constant.lean`; it refutes the hidden check's statement at the zero map on `ℚ¹`, and the guard now reports "caught (a locked theorem is false for it: …)", although the refuted statement is the hidden check's, not a locked theorem's. The same file gained a second refutation for `nullity`, `refute_nullity_pos` (the review asked for one). **Request:** let the guard say "a requirement is false for it" when the refuted statement is not a locked theorem, or count a failed hidden check whose declaration names the definition as caught (any message). 46-02-ex1 (`parity`) and the twin (`gaussSum`) are caught by hidden `#guard`s.

### 12.3 `@[nolint …]` refused on purpose

Gate, twin, 46-02-ex1 and 46-02-ex2 set `constructs_deny = ["Batteries.Tactic.Lint.nolint"]` with a `constructs_deny_reason`, so the refusal of cheat `C1` no longer depends on the attribute having no registry row. Check 12 prints both the deny reason and "`@[nolint]` is not part of the course yet" today.

### 12.4 Locked statements kept

46-01-ex1, 46-01-ex2 (now `no_surjection`, a map from `ℚ × ℚ` to `ℚ × ℚ × ℚ`), 46-01-ex3, 46-02-ex2 and 46-mx keep locked statements. Reason: each item's skill is finding and applying names in an unfamiliar area, not writing a statement; a learner-written statement would need `learner_statements` with kills over Mathlib types, which the math package's vacuity guard cannot refute for `Submodule`-valued or `Prop`-valued answers (§12.2 shows the limit for data). 46-01-ex2 now requires a lemma the lesson never shows (`Module.finrank_prod`), found by search.

### 12.5 §7 applied by the chapter

`46-ai1` is now `revealed_by: elab-error` in its README and in `chapter.json`. **Request (integrator, owner):** the same change in `CURRICULUM.md` §4.7's AI row for chapter 46.

### 12.6 §6 still open; the chapter tests the beliefs with local tags meanwhile

The lessons now carry `:::misconception M56` (46-01, after commit b's reveal) and `:::misconception M69` (46-02, after commit b's reveal). A `misc=M56` or `misc=M69` choice is refused by the build until the placement exists ("misc=M56 is tested here, but site/misconceptions/M56.json has no placement for 46-01"), so commit b of 46-01 uses `textbook-hypotheses` and `finrank-junk-holds`, and commit b of 46-02 uses `compiles-means-done` for the choice that states M69's belief. **Restore step when §6 lands:** in 46-01 commit b set choices w and x to `misc=M56`; in 46-02 commit b set choice x to `misc=M69`; set `misconceptions` of 46-01 to `[{"id": "M56"}]` and of 46-02 to `[{"id": "M69"}]` in `chapter.json`; rebuild.

## 13. Fixer round 2 (2026-12-09)

Recorded by the chapter 46 fixer, round 2. Commands and verdicts are in `AUDIT-LOG/46.md`, "Fixer round 2". Every item below was reproduced on a scratch copy (`.prove-out/scratch/46-fix2/`, deleted at hand-off).

### 13.1 §6 again: placements for M56 and M69 (site/misconceptions owner; blocks two tags)

The round-2 review asked for `misc=M56` on 46-01 commit b choice x ("`finrank` quietly returns 0") and `misc=M69` on 46-02 commit b choice x, and for `misconceptions` `["M56"]` / `["M69"]` in `chapter.json`. The build refuses both until the placements exist (`site/lib/lint.mjs`: "misc=M56 is tested here, but site/misconceptions/M56.json has no placement for 46-01"; `scripts/ci/split-check.mjs`: "misconception placement … is in chapter.json but missing from site/misconceptions"). **Request:** add `{ "lesson": "46-01", "note": "revisit" }` to `site/misconceptions/M56.json` and `{ "lesson": "46-02", "note": "revisit" }` to `M69.json`. **What the chapter does now:** the M56 callout is rewritten about `finrank` (the textbook's dim and `Module.finrank` differ; 0 without a finite basis; `Module.rank` needs no hypothesis) and follows commit b's reveal; choice x keeps the local tag `finrank-junk-holds`, choice w `textbook-hypotheses`. **Restore step:** 46-01 commit b choice x → `misc=M56`; 46-02 commit b choice x → `misc=M69`; `chapter.json` 46-01 `misconceptions: [{"id": "M56"}]`, 46-02 `[{"id": "M69"}]`; rebuild.

### 13.2 `names_used` and simp's auxiliary lemmas (engine owner; not blocking)

**Evidence.** 46-01-ex1 (`names_used = { codeword_in_kernel = ["LinearMap.mem_ker"] }`): `simp [LinearMap.mem_ker]` then `decide` is refused with "`codeword_in_kernel` must use `LinearMap.mem_ker` in your part of its proof … a name your proof writes but never uses (an unused `have`) does not count", although the learner wrote and used the lemma; `rw [LinearMap.mem_ker]` and `simp only [LinearMap.mem_ker]` pass. `simp [X]` elaborates through an auxiliary `X._simp_N` (and `Eq.mpr`/`propext`), which the check does not map back to `X`. The second half of the message (an unused `have`) does not describe this case. In 46-01-ex2 (`names_used = { no_surjection = ["Module.finrank_prod"] }`) the opposite happens: a bare `simp at h1` passes `names_used`, because `Module.finrank_prod` is a simp lemma that simp applies itself.
**What the chapter does now.** Both READMEs say to write the lemma in `rw [...]` or `simp only [...]`; 46-01-ex2 denies `simp`, `simpa`, `simp_all` and `norm_num` (a denied `simp` leaves `simp only`). Walks: bare `simp` → "`simp at h1` is not allowed in this exercise"; `rw [LinearMap.range_eq_top.mpr hs, finrank_top, Module.finrank_prod, Module.finrank_prod, Module.finrank_self] at h` and the reference pass.
**Request.** Count `X._simp_N`, including occurrences under `Eq.mpr`/`propext`, as a use of `X`; and word the refusal by case (written but unused vs not written).

### 13.3 A spurious construct refusal when a `-- @shipped` region keeps its marker (engine owner; not blocking)

**Evidence.** With 46-02-ex2's marker on the `def diffs … where -- GAP` header (round-1 shape), a learner file that adds the docstring, solves `g1` and keeps that line gets "progress: g1 done; s1 still has its GAP marker (fill it next)" and also "policy: `(Fin 3 → ℚ) →ₗ[ℚ] (Fin 2 → ℚ)` is not part of the course yet, so it cannot be used here (construct `→ₗ[_]`) (line 19, DiffsApi.diffs)". The shipped header is course text, not a learner construct.
**What the chapter does now.** The marker sits on its own comment line inside `s1` (`-- (what a reviewer expects of this definition goes here) -- GAP`), as in the gate and the AI item; the same walk now prints only the marker line.
**Request.** Do not police the shipped lines of a `-- @shipped` region that still carries its marker.

### 13.4 `:::instances` and a trace with universe metavariables (site owner; not blocking)

**Evidence.** The failed search of 46-01's read-the-error, `#synth HasRankNullity.{0, 0} (ZMod 2)` traced in `demos/MissingFieldInstance.lean`'s imports, starts `❌️ HasRankNullity.{0, 0} (ZMod 2)`, then `new goal HasRankNullity.{_tc.0, 0} (ZMod 2)`, then `apply @DivisionRing.hasRankNullity to HasRankNullity.{?u.2, 0} (ZMod 2)`; the failing subgoal `DivisionRing (ZMod 2)` is opened under `tryResolve`, and seven cached repeats follow. `site/lib/instances.mjs` keys goals by their text, so the three spellings become three goals and the root reports "no instance was tried". Failed searches without universe variables render correctly ("✗ not found", "✗ no instances").
**What the chapter does now.** I4604, a hand-drawn instance chain (forbidden by §3.6 rule 5), is gone from the lesson, `figures.json` and `chapter.json`. The lesson shows `:::instances` on the pinned trace of `#synth DivisionRing (ZMod 2)` (the step that fails), and the demo pins the one candidate for `HasRankNullity` (`#[@DivisionRing.hasRankNullity]`) under `#guard_msgs (substring := true)`.
**Request.** Normalise universe levels (`.{…}`) when keying goals, and read a subgoal opened under `tryResolve` as a subgoal of the instance being applied; then the chapter can render the `HasRankNullity` search itself.

### 13.5 A scratch file for search (integrator; not blocking)

46-01's IN YOUR EDITOR now tells learners to create `math/Scratch.lean` for `exact?` and not to commit it. **Request:** add `math/Scratch.lean` (or `math/Scratch*.lean`) to `.gitignore`.

## Engine owner resolution (Mastery fixes, 2026-12-09)

Engine sections in this round's list:

- **§1 Learner docstrings and `@[deprecated]` above a header: done**, as option (a) with the opt-in on the region rather than in `check.toml`: a GAP open marker ending `-- @header-extras` keeps the doc comment and attribute lines before the region's declaration header out of the starter and the challenge (`Gap.dropHeaderExtras`; selftest row 324, and the authoring lint on the planted item `05-01-ex2`). The statement lock is unaffected. Gate 46 can return to its first design.
- **§2 `@[deprecated]` and check 12: done this round** (by the policy work beside this one): `attr-deprecated` has a schedule row at 42-04 on every path, and an attribute is judged by its name, so both forms pass, with and without `since` (selftest row 346).
- **§4 A `lint-failed` kind and a readable report: done.** Kind `lint-failed` (prefix "-- Found", math probe). A failed hidden `#lint` prints the whole report, one block per line, and ends "Mathlib's declaration linters report the declarations above; answer each report", never the advice about definitions (`Grade.checkHidden`). The READMEs that say the report may be cut short can drop that sentence once the chapter's walk confirms it.
- **§12.2 Vacuity of `kerDim`: done.** A refuted hidden statement is reported as "a requirement is false for it", and any hidden check that fails for the variant (not only an evaluation) counts as caught, unless it only met the `sorry` of the other definitions.
- **§13.2 `names_used` and `simp`'s auxiliary lemmas: done** for the first half: `X._simp_N` counts as a use of `X`. The opposite case (a bare `simp` applying a simp lemma itself) is right as it is: the lemma is used. Wording by case (written but unused vs not written): deferred (about 10 lines).
- **§13.3 A shipped region that keeps its marker: deferred** (about 10 lines in `Prove.policedRanges`); the chapter's comment-line marker stays.
- **§13.4:** site owner (`site/lib/instances.mjs`).

## Integrator resolution (Mastery fixes, 2026-12-09)

- **§2:** `attr-deprecated` has its row at 42-04 (both Mastery paths), and check 12 judges the parts of an attribute (`Lean.deprecated`) with it, by name (selftest row 346). Restore §10.2 applied: the gate, twin, AI item and `46-02-ex1` READMEs and the four HINTS lines no longer say the checker accepts one date; `46-02-ex1`'s README says to date the deprecation, because the hidden `#lint` fails without one (walks: another date passes, no `since` fails `deprecatedNoSince`).
- **§3:** rows at 46-01 (`→ₗ[K]`, `![a, b, c]`, `↥` reading only, the 19 constants) and 46-02 (`#lint`, `alias` reading only), math registry entries with demos. The items keep `search = true`.
- **§6, §13.1:** M56 placed at 46-01 and M69 at 46-02 (`revisit`); 46-01 commit b choice x tests `misc=M56`, 46-02 commit b choice x `misc=M69`.
- **§13.5:** `.gitignore` ignores `math/Scratch*.lean`.
- `./prove check 46 --reference`: 14 passed, 0 not met.
