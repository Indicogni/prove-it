<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-46-02: what lesson 46-02 found, and what it needs

Status: engine side answered 2026-12-09 (see the last section). Before: open (engine owner §1–§3, integrator §4). Nothing here is blocking: every item has a workaround in place and passes. Recorded 2026-12-09 by the 46-02 lesson builder, from spikes on a scratch copy (`.prove-out/scratch/46-02/`, deleted at hand-off). Read with `DECISIONS/open-46-requests.md`, whose §1, §2 and §3 these extend.

## 1. 46-02-ex1 ships the deprecated alias as a `learner_defs` stub (relates to open-46 §1)

**Evidence.** The brief's 46-02-ex1 (a theorem-form alias of a renamed lemma, in a non-shipped region) cannot pass `./prove dev gen --check` while open-46 §1 is open. Two other shapes were tried on the scratch copy: the alias in the `helpers` region is refused ("`@[deprecated]` is not allowed in the helpers region: only `@[simp]` and `@[grind]` are"), and the hidden downstream check then refuses the learner's declaration as a name clash. The brief's fallback ("a docstring for the shipped definition") would have made ex1 and ex2 the same skill.

**What the item does now.** The renamed declaration is a *definition* (`parity` → `parityCheck`, the 46-01 running example's name), which Mathlib also keeps under a deprecated alias. Its region is a `learner_defs` region marked `-- @shipped` (allowed for `learner_defs` since open-11-01 §1) whose starter body is exactly what open-46 §1(a) would rebuild: the header and `sorry -- GAP`, without the docstring and attribute lines the learner writes above it. The hidden fragment compiles a downstream use of `parity` under `#guard_msgs (substring := true)` (the deprecation warning naming `parityCheck`) and runs `#lint`. Walk (scratch copy): solution → "goal met: pass"; no `since` → Lean's warning plus the `deprecatedNoSince` report; no docstring → `docBlame`; no attribute → "Lean printed `` where the course expects `warning: …`"; the attribute naming `parity` itself → Lean's error "cannot be deprecated in favor of itself"; marker left → "s1 still has its GAP marker". `./prove dev gen --check` reports nothing for 46-02.

**Restore row.** When open-46 §1 lands: drop ` -- @shipped` from the open line of `s1` in the starter and the solution (the starter text is unchanged). If §1 lands as (b) for theorems, a second warm-up shape (theorem alias) becomes possible; the gate uses it.

## 2. Check 12 on `@[deprecated X]` without `since` (engine owner; open-46 §2)

**Evidence (blocking-adjacent).** Check 12 polices a learner line only where it differs from the solution, and `attr-deprecated` has no schedule row, so the attribute passes only when the learner's line is byte-identical to the solution's. In the 46-02-ex1 walk, the solution with `since := "2027-01-15"` in place of `"2026-12-08"` fails with "policy: `@[deprecated]` is not part of the course yet, so it cannot be used here (line 31, KeepTheOldName.parity)" (the gate builder saw the same, open-46 §1 records). A different docstring passes. **What the item does now:** the README gives the rename's date, `2026-12-08`, as the `since` date to write exactly, and hint 3 repeats it; a learner who spaces the attribute differently still fails until the row exists. **Restore row:** when the `attr-deprecated` row lands, the README may say "today's date" again.

Also: in the 46-02-ex1 walk, the wrong answer without `(since := …)` also gets "policy: `@[deprecated]` is not part of the course yet, so it cannot be used here", next to the real reasons (Lean's warning and `deprecatedNoSince`). A learner reads that as "the attribute is banned", which contradicts the lesson. **Request:** as open-46 §2: judge both forms by `attr-deprecated`.

## 3. `→ₗ[K]` and `![…]` on lines a learner writes (engine owner, integrator; open-46 §3)

**Evidence.** Check 12 polices only the lines of a learner region that differ from the solution. In 46-02-ex2 a learner who writes a preimage `refine ⟨![w 0 + w 1, w 1, 0], ?_⟩` fails with "`![w 0 + w 1, w 1, 0]` is not part of the course yet … (construct `vecNotation`)"; a learner who edits the shipped `def … →ₗ[ℚ] …` line gets the same for `→ₗ[_]`. **What the item does now.** `diffs_surjective` is supplied (outside the GAPs) and locked; the learner proves `finrank_ker_diffs` and documents `diffs`, and the README says to leave the definition's lines as they are. **Restore row.** When the open-46 §3 rows exist: move `diffs_surjective`'s proof into a GAP `g1` (its preimage is the 46-01 skill), renumber the kernel gap `g2`, and set `expect = "sorry diffs_surjective finrank_ker_diffs"`.

## 4. Records (builders, integrator)

- **`unusedHavesSuffices` does not report a tactic-mode `have`.** On the pin, an unused `have hs := diffs_surjective` (or `have h0 : (0 : ℚ) ≤ 1 := by norm_num`) inside a tactic proof passes `#lint`, and Lean's unused-variables linter is silent too; in term mode Lean warns ("Variable name `hs` is not explicitly referenced") and `#lint` still passes. The brief's wrong answer for 46-02-ex2 ("an unused `have` → `unusedHavesSuffices`") was replaced by a helper with an underscore name, no docstring and an unused hypothesis (`defsWithUnderscore`, `docBlame`, `unusedArguments`). Prose never claims that linter catches an unused tactic `have`.
- **Community guide URLs.** The pages that Mathlib's README links at the pin (`leanprover-community.github.io/contribute/…`) are now "page moved" stubs pointing to `mathlib.org/contribute/…`. The lesson and CONCEPTS link the `mathlib.org` pages, read on 2026-12-09; process facts in prose come only from files at the pin.
- **46-02 constructs.** Front matter and `chapter.json` keep `constructs: []` until the open-46 §3 rows (`#lint`, `attr-deprecated`, `alias` reading-only) exist; then both lists change in one edit.

## Engine owner resolution (Mastery fixes, 2026-12-09)

§2: done (`open-46-requests.md` §2): `attr-deprecated` has its row at 42-04 and both forms pass (selftest row 346); the README may say "today's date" again.

## Integrator resolution (Mastery fixes, 2026-12-09)

§3: the rows exist (46-01). The restore row (moving `diffs_surjective` into a GAP of `46-02-ex2`) is the chapter's to apply. §4: 46-02's lists hold `#lint`, `alias`.
