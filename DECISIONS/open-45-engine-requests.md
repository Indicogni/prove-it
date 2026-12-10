<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-45 Requests from the chapter 45 lead to the engine owner

Status: engine requests resolved or ruled 2026-12-09 (Mastery fixes; §1, §2, §4, §7, §8, §11 deferred; see the last section). Before: open question (engine owner). Not blocking: each section names the workaround the chapter ships with. Recorded 2026-12-08 by the chapter 45 lead.

## 1. The overlay refusal as generated output

**Evidence.** CURRICULUM §4.7, 45-04: "limiting its edits to GAP regions and checking that with the overlay rule". The refusal text lives in `tools/Common/Gap.lean` ("you edited line {ln}, outside the gaps; only GAP regions are yours."), and `grep -r "outside the gaps" generated/out` finds nothing, so no lesson can quote it (AUTHORING §9.7, §12.2). An attack folder (`solutions/…/cheats/<k>/` with `WHAT.md`) shows the refusal in CI, but its output is not written to `generated/out/`.

**What the chapter does now.** 45-04 describes the overlay rule in words, without quoting the engine's line, and shows the constant-level evidence instead: `./prove ai-check --against` on a canned reply that edited a supplied definition (the `definition-bodies` line, generated through an `.aicheck.toml` sidecar).

**Request.** A way for `./prove dev facts` to write the output of `./prove check <ID>` with a named attempt file copied over the starter in a scratch copy, for example a sidecar `<Stem>.attempt.toml` beside a fixture (`item = "45-04-ex2"`, `file = "<starter file name>"`), giving `generated/out/<key>.attempt.txt`. The fixture must stay inert (§13.6) and is never copied into the learner's tree.

## 2. The toolchain's agent interface as an environment fact

**Evidence.** The pinned toolchain's `bin/` folder holds `lean-beam`, `lean-beam-mcp` and `beam-daemon` (the Lean FRO's agent interface, which R3 records as shipped in the 4.36 toolchains, with the source https://lean-lang.org/fro/roadmap/y4-1), next to `leanchecker`, `lean4lean` and `nanoda_bin`. 45-01 covers "agents over the language server and MCP-style tool interfaces" and would name the shipped interface; 41-05 names the external kernels. AUTHORING §9.6 says environment facts come from `./prove dev facts --env`, which is not built yet.

**What the chapter does now.** 45-01 names the interface with its primary source (the FRO roadmap) and "as of {{date build}}", says the learner can run `lean-beam-mcp --version` on their own machine, and quotes no output of it.

**Request.** When `--env` lands, include the list of executables in the pinned toolchain's `bin/` folder (names only) in `generated/env.json`, so a lesson can say which tools ship with the pin from a generated source.

## Fixer round 1 additions (2026-12-08, chapter 45 fixer)

Sections 3 to 9 were added by the round-1 fixer. None blocks the chapter's definition of done; each names what ships now.

## 3. A check option that refuses deprecation warnings

**Evidence.** `45-01-ex2` asks for a repair "with no deprecation warning" (AUTHORING §12.6), and nothing in `check.toml` can enforce it: `demos/DeprecatedIfPos.lean` builds and only warns (`if_pos` deprecated for `ite_eq_left`).
**What the chapter does now.** The README calls it advice and asks the learner to read the build output; `names_used` requires the current names (`List.length_pos_iff`, and `List.length_eq_zero_iff` or `List.eq_nil_of_length_eq_zero`).
**Request.** A `check.toml` key (for example `warnings = "deny-deprecated"`) under which a learner region that triggers a deprecation warning fails, naming the replacement Lean prints.

## 4. Lab outcomes as facts

**Evidence.** The round-1 review asked for a number commit in 45-01 ("how many candidates does Lean accept at goal 1?"), settled by the Tactic Predictor. `generated/labs/tactic-predictor/…/SearchGoal.json` holds each candidate's result, but no `{{fact}}` key exposes a count, and a number commit needs one.
**What the chapter does now.** 45-01's commit b is a choice commit on the same question ("which of them gets past the goal").
**Request.** Facts such as `<lab key>#<anchor> accepted` (candidates whose result is `progress` or `closed`) from `dev labs`, usable in `answer: {{fact …}}`.

## 5. `shows` for `axioms` evidence

Same request as `open-45-gate-requests.md` §4. Gate package p6 (`PrimeFact`, its `native_decide` now behind the agent's macro `eval_bool`) and twin t1 accept `./prove axioms` and `ai-check` without `shows`, because only `ai-check` is rerun. Once `axioms` evidence can be rerun, both should set `shows` on the native or declared axiom.

## 6. Wording of a refusal for an unregistered library name

**Evidence.** The policy refuses `List.cons_append` in `45-01-ex1` with "is not available yet at lesson 45-01; it is introduced later", and `^` and `Nat.dvd_gcd` similarly in 45-04. At a Mastery lesson, after every path's branch, "introduced later" reads as a promise the course does not keep.
**Request.** When no schedule row introduces a name on some path at all, say "is not registered for this course's paths" rather than "introduced later".

## 7. Denying grind's `#n` anchors

**Evidence.** `try?` prints `grind only [… #7093]` and `cases #7093 <;> lia` for `le_total` (`demos/LocalBaseline.lean`). The registry has no entry for grind's anchor parameters, so `tactics_deny` cannot name them; `lia` has no registry entry either (`tactics_deny` in `45-01-ex1` lists it by name, and the reference passes).
**What the chapter does now.** `45-01-ex1` denies `lia` and asks, in a new `ANSWERS.toml`, what the first line of the list does (which tactic splits the goal, whose recursion it follows), so that keeping a line verbatim still needs reading it. Lesson 45-01 explains anchors from the reference manual's grind chapter.
**Request.** A registry entry (or a predicate on grind's parameters) for anchors, so an item can refuse a proof that names one.

## 8. A statement gap that ships no header

**Evidence.** `45-03-ex2` should have the learner write the contract's version of the flawed theorem, so that its name and statement are not printed before the audit question. `reconstructChallenge` keeps a declaration's header up to `:= by`, so a theorem whose header sits in a GAP still ships with that header, and the starter prints the statement.
**What the chapter does now.** The theorem is named `repaired` (not its contract name), the file's header asks the learner to open it after step 3, and the README says to check that it is the theorem they named.
**Request.** A statement gap whose starter is the placeholder `-- GAP` (as for meta items) and whose theorem is then judged by the statement lock against the protected solution.

## 9. `^` and `subst` on both Mastery paths

**Evidence.** In `45-04-ex2m` an honest proof that writes `^` in a proof line is refused (23-00/23-01 introduce it on core paths only), and so is `subst` (21-02, software paths only; AUDIT-LOG/45.md, 45-01 entry), although both are taught on every route to chapter 45 in some form.
**What the chapter does now.** The `45-04-ex2m` README says `^` may not appear in proof lines and suggests `a * a` in a `have` or letting `grind` read the statement's `^`.
**Request (engine and integrator).** Schedule rows that register `^` (30-01 is the math-path row) and `subst` for every Mastery path by chapter 40, so that Mastery items may use them.

## Fixer round 2 additions (2026-12-08, chapter 45 fixer)

Sections 10 and 11 were added by the round-2 fixer, and section 6 gained a note. None blocks the chapter; each names what ships now.

**Section 6, note.** `45-01-ex1`'s README promised that a refusal "names the part the course has not taught"; at the last chapter of every path the wording "introduced later" is false. The README no longer makes the promise. Request, restated: when a constant or construct has no schedule row on the learner's path at all, say "is not taught in this course" (or "is not registered for this course's paths"), not "introduced later".

## 10. `names_used` should look at the proof term after unused `have`s are erased

**Evidence.** `45-01-ex2` sets `names_used = { best_of_length_zero = [["List.length_eq_zero_iff", …]] }`. On a scratch copy, the proof `have _ := @List.length_eq_zero_iff Nat` followed by `grind [best]` passes the check ("goal met: pass … witnesses proved; tactics within the 45-01 policy"): the name is mentioned in a `have` the proof never uses, and `grind` does the work. BUILDER-NOTES says an unused `have` does not count; on this pin it does.
**What the chapter does now.** The README says the check requires a current name to appear in the proof, and no longer promises that a `grind` proof is refused. `List.eq_nil_iff_length_eq_zero`, the name `exact?` prints for `xs = []` on the pin, is now accepted beside `List.length_eq_zero_iff` and `List.eq_nil_of_length_eq_zero` (the README's own route was refused before).
**Request.** Check `names_used` against the elaborated proof term after erasing `have`/`let` binders whose variable does not occur in the body, so that a name counts only when the proof depends on it.

## 11. Bounded quantifiers in any hypothesis position, and Nat advice

**Evidence.** In Gate 45 (and its twin), a correct statement whose inner `∀` puts the bound second, `∀ n : Nat, 3 ∣ f n ∧ n ≤ f n ∧ ∀ q, 3 ∣ q → q < f n → q < n`, is refused by check 17: "`spec` could not be decided on the course's inputs … an inner `∀ x : T` or `∃ x : T` ranges over every value of `T`, so bound it by a list (`∀ x ∈ ys, …`)". The same statement with `q < f n →` first (`∀ q < f n, 3 ∣ q → q < n`) passes (accept A1). The advice "bound it by a list" does not fit a quantifier over `Nat`.
**What the chapter does now.** Both gate READMEs (Mutation paragraph) and `45-02-ex2`'s README say that every inner `∀` must start with its bound: `∀ q, q ≤ n → …` or `∀ q < n, …`, with the bound first. Lesson 45-02 explains why a check by computation needs bounds. Hints 2 of both gates repeat it.
**Request.** Accept a bound in any hypothesis position of an inner `∀` over `Nat` (find a hypothesis `q < e` or `q ≤ e` with `e` free of `q` and decide over `0 … e`), and, for `Nat`, word the advice as "bound it with `q ≤ e →` or `q < e →` right after the `∀`".

## Engine owner resolution (Mastery fixes, 2026-12-09)

- **§1 Overlay refusal as generated output: deferred** (about 50 lines: an `<Stem>.attempt.toml` sidecar run by `dev facts` on a scratch copy). The chapter's wording without the quote stays right.
- **§2 Toolchain executables as an environment fact: deferred** with `dev facts --env` (§9.6), which is not built.
  - **Chapter stand-in (fixer round 3, 2026-12-09).** The third review asked 45-01 to state what the pin ships. Until `--env` lands, `demos/AgentTools.lean` (`import Lean`, one `#eval` under `#guard_msgs`) lists the `lean-beam*` executables of the toolchain it is checked with, via `Lean.findSysroot`, and 45-01's fold quotes it as a `lean src=` fragment: `["lean-beam", "lean-beam-mcp"]` on this machine under both `lake env lean` and the `./prove` worker. It is a generated, re-checked claim, but it depends on the toolchain installed where the check runs, not on a clean CI runner. When `--env` lands, replace the demo with the environment fact and delete it.
- **§3 Deprecation warnings: done.** `warnings = "deny-deprecated"` in `check.toml`: a deprecation warning in a learner line fails check 12 and quotes Lean's line, which names the replacement (selftest row 325). `45-01-ex2` may adopt it and drop "advice" from its README; that is the chapter's change.
- **§4 Lab outcomes as facts: deferred** (site and lab data; about 30 lines). The choice commit stays.
- **§5 `shows` for `axioms` evidence: done.** `Prove.evidenceShows` reruns `axioms` evidence as it reruns `ai-check` (on the target, no other argument). Gate 45 `p6`/`p4` and twin `t1`/`t3` can now set `shows` on the native or declared axiom; that is the gate's change.
- **§6 Wording for a name with no row on some path: superseded.** Refusals now name, per path, where a construct is introduced and which paths do not take it (this round's policy wording, `Grade.notYet`), so "introduced later" no longer appears where a path never introduces it.
- **§7 grind anchors: deferred** (needs a registry predicate on `grind`'s parameters; about 20 lines). The chapter's `lia` denial and `ANSWERS.toml` stay.
- **§8 A statement gap that ships no header: deferred** (a region kind whose challenge is the solution's statement and whose starter is `-- GAP`; about 40 lines, with the gate 40 builder's request for the same shape).
- **§9 `^` and `subst` on both Mastery paths: done.** `^` through the math registry's 30-01 row (core items count math introductions of the same form, `open-40-engine-requests.md` §3), `subst` through the schedule's 40-03 row on `mastery-math` (integrator, this round). Selftest row 309. Chapter applied: the `45-04-ex2m`, `45-02-ex2` and `45-01-ex2m` READMEs no longer refuse `^` or `subst` in proofs (a scratch run of `45-04-ex2m` with `subst hc` and `^` in a `have`: "goal met: pass … tactics within the 45-04 policy"), and the Gate 45 and twin READMEs list `split` and `subst` as allowed.
- **§10 `names_used` after unused `have`s: done.** Dead `have`/`let` bindings were dropped since the Mastery pre-flight (row 292); this round also beta-reduces the proof, so a name passed to a function that ignores it does not count (row 312).
- **§11 Bounded quantifiers in any hypothesis position: deferred** (mutation probe builder, about 40 lines). The READMEs' "bound first" rule stays.
