<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-01 Grader messages that confuse chapter 01 learners, and per-definition skill checks

Status: engine side triaged 2026-12-08, nothing engine-side open (verified) ("Engine owner triage (Mastery pre-flight, 2026-12-08)", below); earlier status: engine requests resolved 2026-12-01 by the engine owner ("Engine owner resolution", below; deferred items carry a line estimate); open question (engine owner). Not blocking; the chapter works around each item in its READMEs and HINTS. `DECISIONS/open-04-engine-messages.md` covers other messages (statement-lock line, unused-hypothesis counts) and none of these. Recorded 2026-12-01 by the chapter 01 fixer (round 1). The chapter does not edit `tools/`.

## 1. Parser-internal kind names in policy lines

**Evidence.** `./prove check 01-03-ex2 --reference`:

```text
  policy: `cost ≤ remaining` is not part of the course yet, so it cannot be used here (construct `«term_≤_»`) (line 16, QuotaFix.canCharge)
```

`«term_≤_»` is a syntax-kind name; a learner who has met `≤` only as "at most" cannot read it. The `constructs_deny` lines have the same shape with the registry id, which is readable (`(`sub`)`, `(`app`)`).

**Request.** Print the registry key (the glyph or token, `≤`) and its reading where the registry has one, for example "(construct `≤`, read "at most")"; keep the kind name in the raw log.

## 2. "prove the step" in definition items

**Evidence.** The policy line for an unregistered constant ends "…so it cannot be used here; prove the step from what the course has introduced" (`DECISIONS/open-01-construct-rows.md`, the `Bool.true` and `rfl` lines), and the `names_used` line reads "`fiveForText` must use `String` in your part of its proof (the step the exercise sets up)" (scratch copy, `01-04-ex1` with `names_used`). In chapter 01 most items are definitions, not proofs.

**Request.** When the declaration is a `def` (the worker knows), say "write it from what the course has introduced" and "in your part of its definition".

## 3. Name the failing check by its GAP or definition

**Evidence.** `./prove check 01-03-ex2` on a learner file with `500 ≤ remaining`:

```text
  hidden-checks: a hidden check failed at line 41 of the hidden checks: `canCharge 3 2 == true` is false for your answer (it evaluates your `canCharge`)
```

The expression and the definition are named, which helps; "line 41 of the hidden checks" refers to a file the learner cannot open.

**Request.** Drop the hidden line number from the learner-facing line (keep it in the raw log), and, where the evaluated definition sits in a GAP, name the GAP: "(it evaluates your `canCharge`, GAP g1)".

## 4. "axioms: none" for files and items with no theorem

**Evidence.** `./prove check chapters/01-values-types-functions/examples/Functions.lean` prints "goal met: pass  (no sorry; axioms: none)", and `./prove check 01-02-ex1 --reference` prints "(no sorry; axioms: none; definitions unchanged; …)". Neither file has a theorem, so "axioms: none" reads as a claim about proofs that are not there.

**Request.** Omit the axioms clause when the file or item declares no theorem (or print "no theorem").

## 5. Per-definition skill checks for `def` items

**Evidence.** On a scratch copy, `01-04-ex1` with `constructs_deny_by_name = { fiveForText = ["explicit"], fiveForBool = ["named-arg"], … }` and `names_used = { fiveForText = ["String"], fiveForBool = ["Bool"] }` grades the skill the item teaches: plain `always 5` in g1 fails "`fiveForText` must use `String` …", `@always String 5` fails "`@always` (`explicit`) is not allowed in this exercise", and the reference passes. But `./prove dev gen --check` rejects the file: "`constructs_deny_by_name` names `fiveForText`, which is not in `locked` or `kills`", and `locked` accepts theorems only ("`FillAlpha.fiveForText` is not a theorem in the challenge"). The other route, dropping the declared types so that only a hand-filled `α` elaborates, breaks the challenge copy: the grader puts a bare `sorry` in each GAP, and `def fiveForText := sorry` fails with "Failed to infer type of definition".

**What the chapter does now.** `01-04-ex1` keeps the declared types and an item-wide `constructs_deny = ["fun", "type-ascription"]`, so a hand-written lambda and an ascription are refused; plain `always 5` still passes in g1 and g2. The README asks for the form, and NOTES asks who filled `α`.

**Request.** Let the `dev gen` lint accept a by-name skill check (`constructs_deny_by_name`, `names_used`, `tactics_require`, `term_only`) on any declaration the challenge declares, not only on `locked` or `kills` theorems. **Restore:** add the by-name checks above to `01-04-ex1/check.toml` (the AUDIT-LOG restore table has the exact lines) and rerun the learner walk.

## 6. Policy lines: per-exercise reasons, one message per span, no "not part of the course yet" for taught constructs

Recorded 2026-12-01 by the chapter 01 fixer (round 2).

**Evidence.** Learners see policy text that contradicts the lesson or repeats itself:

- `01-01-ex1` with `7 + 2 * 5` in a GAP: the item denies `plus` and `times` so that the learner computes the value. The lines read "(`times`) is not allowed in this exercise" and "(`plus`) is not allowed in this exercise", with no reason, in the lesson that teaches both operators; before the round-1 rows, the same input printed "`+` is not part of the course yet" in the lesson that taught `+`.
- `01-02-ex1` with `17 / 5`: one span, `17 / 5`, gets a line for `div`, and an expression such as `(3 : Nat) - 8 + 10` gets three lines, `type-ascription`, `plus` and `sub`, for one answer.
- `01-03-ex2m` (round 1, with `constructs_deny = ["app"]`): `sumTo n` printed "`sumTo n` (`app`) is not allowed in this exercise", never the exercise's own reason (the point is the closed form).

**Request.**

1. A per-exercise reason string in `check.toml`, for example `constructs_deny_reason = "write the number itself: the point is that you work out the value"`, printed once after the denied lines.
2. One line per source span: when several denied kinds overlap one span, print the outermost span once and list the kinds in that line.
3. Never print "not part of the course yet" for a construct that the registry introduces at or before the item's lesson on the viewer's path; such a refusal comes from `constructs_deny`, and the line should say "not allowed in this exercise" with the reason.

## 5, round 2 (2026-12-01, chapter 01 fixer)

The chapter tried once more to grade the form of filling `α` in `01-04-ex1` without per-definition checks. None works on the pin:

- Untyped definitions with a typed starter, `def fiveForText :=` and `(sorry : String → Nat) -- GAP` in the GAP: the starter elaborates, but `./prove check 01-04-ex1 --reference` (scratch copy) fails with "the course's hidden checks write `fiveForText`, and inside the file's namespace that name now means your `fiveForText` (line 24) instead of the one they mean": the challenge copy cannot elaborate `def fiveForText := sorry`, so the challenge has no `fiveForText`.
- A GAP placed where the expected type has to flow through another term: `asIs (always 5)` with `asIs {γ : Type} (x : γ) : γ := x`, `let f := always 5; f`, and `(fun f => f) (always 5)`, each in a definition declared `String → Nat`, all elaborate on 4.36.0 (a scratch file run with `lake env lean`): Lean fills `α` from the declared type later in elaboration.

So the request in §5 stands. The README of `01-04-ex1` now says in so many words that the check does not see which form you used in the first two definitions.

## Engine owner resolution (2026-12-01, round 2)

Each engine request of this file, as answered by the engine owner. Deferred items carry the line estimate that owner ruling 0006 #24 requires; the engine measures 13,611 lines after this round (`AUDIT-LOG/engine.md`).

- **§1:** **Resolved (canonical for this message family).** A registered construct prints its registry key and its reading where the registry has one, for example "`cost ≤ remaining` (`≤`, read "at most (typed \le)") …"; an unregistered syntax kind prints its token, "(construct `≤`)", never `«term_≤_»` (`Grade.prettyKind`, `#guard`). The kind name stays in the worker's JSON.
- **§2:** **Resolved.** When the declaration is a `def`, the constant line ends "write it from what the course has introduced", `names_used` says "in your part of its definition" and `forbid_local` says "asks you to write it yourself" (`tools/Grade/Policy.lean`).
- **§3:** **Resolved (line number).** The learner-facing line no longer names "line N of the hidden checks" (the finding's raw-log JSON keeps the line). Naming the GAP of the evaluated definition is not done: the clean process does not see GAP ids; the line names the definition it evaluates, which is in one GAP.
- **§4:** **Resolved.** The pass line has no axioms clause when the item grades no theorem (no `locked`, `kills` or witness names) or the file declares none: "goal met: pass  (no sorry; definitions unchanged; hidden checks pass; …)" (`ItemResult.noTheorem`).
- **§5:** **Resolved.** `dev gen` accepts a by-name skill check (`constructs_deny_by_name`, `names_used`, `tactics_require`, `term_only`, `forbid_local`, `one_tactic`, `tactics_deny_by_name`) on any declaration the solution declares (`Prove.byNameProblems`); `CheckConfig.authoringProblems` no longer requires `locked` or `kills`. Chapter 01: restore the by-name checks of `01-04-ex1`.
- **§6.1:** **Resolved.** New key `constructs_deny_reason = "…"`: printed once, after the last "not allowed in this exercise" line (selftest row 233). AUTHORING §7.8 should list the key (owner/integrator; the decoder accepts it now).
- **§6.2:** **Resolved.** Denied constructs inside one another print one line, for the outermost span, listing every denied id inside it: "`<source>` (`plus`, `sub`) is not allowed in this exercise" (`Grade.skillProblems`).
- **§6.3:** **Resolved by the rows.** "Not part of the course yet" is printed only for a syntax kind with no registry entry at all. With the integrator's operator rows (now in the schedule) a taught construct refused by `constructs_deny` reads "not allowed in this exercise", with §6.1's reason.

## Chapter restore of §5 and §6.1 (2026-12-01, chapter 01 fixer, round 3)

- **§5 applied.** `01-04-ex1/check.toml` carries the by-name checks of the restore row (`constructs_deny_by_name` for all four definitions, `names_used` for `fiveForText` and `fiveForBool`) and a `constructs_deny_reason`. `./prove check 01-04-ex1 --reference` → "goal met: pass"; `./prove dev gen --check` accepts the file. Walk (scratch copy): plain `always 5` in g1 → "`fiveForText` must use `String` in your part of its definition …"; plain `always 5` in g2 → the same for `Bool`; `@always String 5` in g1 → "`@always` (`explicit`) is not allowed in this exercise"; `always (α := Bool) 5` in g2 → `named-arg` refused; `@twice String exclaim` in g3 and `twice (α := Int) doubleInt` in g4 → refused. The README now says the form is graded.
- **§6.1 used.** `01-03-ex2m` (with `constructs_deny = ["app"]` restored) and `01-04-ex1` print their own reason after the denied line.

## Engine owner triage (Mastery pre-flight, 2026-12-08)

- Nothing engine-side open (checked 2026-12-08): every engine item of this file has its 2026-12-01 resolution above, none deferred; the "open (engine owner)" of the status line predates it.
