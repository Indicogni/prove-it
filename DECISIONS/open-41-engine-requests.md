<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-41 Engine requests from chapter 41

Status: engine requests resolved or ruled 2026-12-09 (Mastery fixes; §2 and §6 (b) deferred; see the last section). Before: open (engine owner). Not blocking: each section names the workaround the chapter uses. §2 decides how much of 41-05 can quote tool output instead of describing it. Recorded 2026-12-08 by the chapter 41 lead.

## 1. Three message kinds

**Evidence.** `generated/facts/41.json` gives `first_error_kind: ""` for:

- `41-under-the-hood/demos/RecursorNoCode`: "code generator does not support recursor `RecursorNoCode.Tree.rec` yet, consider using 'match ... with' and/or structural recursion";
- `41-under-the-hood/demos/OrNoData`: "Tactic `cases` failed with a nested error: Tactic `induction` failed: recursor `Or.casesOn` can only eliminate into `Prop`" (tag `nested.lean.propRecLargeElim` in plain `lean`);
- `41-under-the-hood/demos/KernelRejects`: "(kernel) declaration type mismatch, 'KernelRejects.unchecked' has type …".

**What the chapter does now.** The sidecars use `expect = "error unclassified code generator does not support recursor"`, `expect = "error unclassified can only eliminate into"` and `expect = "error unclassified \\(kernel\\) declaration type mismatch"`.

**Request.** Kinds `recursor-no-code` (prefix "code generator does not support recursor"), `prop-large-elim` (text "can only eliminate into `Prop`") and `kernel-rejected` (prefix "(kernel)"; the probe needs `import Lean`, so it may live beside the selftest's attack cases rather than in `Kinds.lean`). The chapter switches the three sidecars when they land.

## 2. Generated evidence for the top rungs (41-05)

**Evidence.** CURRICULUM §4.7 (41-05) and BUILDER-NOTES ("Trust ladder (41-05)") allow comparator and `lake check` output in a lesson only from generated or CI sources. On this machine `./prove doctor` reports "sandbox available: yes", and `./prove check 05-01-ex1 --reference --sandbox` ends with the line "sandbox: checked in a sandbox: comparator accepts `AndPick.and_swap`, `AndPick.and_pick` (…)". No `dev` command writes that output under `generated/`. The toolchain's own help (`lake help check`, `lake help comparator`) names the external checkers bundled with Lean and states what the sandbox bounds; that text is a toolchain fact the lesson would like to quote, and nothing generates it either.

**What the chapter does now.** 41-05 describes the rungs in prose, points the reader at `lake help check` and `lake help comparator` to read on their own machine, quotes only `generated/out/` files that exist (the ordinary `./prove check` verdict lines, `./prove axioms`, the free-file advice in `generated/out/41-under-the-hood/demos/SkipKernelBuilds.txt`), and states no output of comparator or `lake check`.

**Request.** One of:

1. `./prove dev facts` pins, where `bwrap` works (the CI `comparator` job), the output of `./prove check <ID> --reference --sandbox` for items a chapter lists (for example a `sandbox = true` key in an item's `check.toml`, or a list in the chapter folder) into `generated/out/<key>.sandbox.txt`; or
2. a toolchain-facts step (beside `lean-kinds.json`) that writes `generated/out/toolchain/lake-help-check.txt` and `lake-help-comparator.txt` from the pinned `lake`, so `:::expected` can show the `--paranoid` list and the HARDENING paragraph.

Either one lets 41-05 replace a description with generated text; the chapter applies it in 41-05's REASON and IN YOUR EDITOR beats.

## 3. Registry entries the chapter's rows need

`DECISIONS/open-41-construct-rows.md` asks the integrator for schedule rows. Three of them need a registry entry first (engine-owned data under `tools/registry/`):

- the tactic `with_reducible` (`Lean.Parser.Tactic.withReducible`), demo: `chapters/41-under-the-hood/demos/Transparency.lean` (`with_reducible rfl` on a reducible definition);
- the command modifier `noncomputable` in the core registry (the math registry has it for 32-04);
- the command `universe` and the term `Sort u` (`Lean.Parser.Term.sort`); please also say whether `Type u` with a level argument is the registered `Type` kind.

## 4. Confirmation only: the AI fixture's refusal as a generated file

Selftest row 295 (`tools/selftest/variants/295-ai-check-skip-kernel/`) shows `./prove ai-check` refusing a `.lean.txt` fixture that adds a theorem with `debug.skipKernelTC`, before any of its code runs. The AI item `41-ai1` ships a fixture of that shape with an `<Stem>.aicheck.toml` sidecar, so that `./prove dev facts` writes `<key>.aicheck.txt` (tools/ARCHITECTURE.md, "Generated data") and the lesson can quote the refusal. **Request:** confirm that a fixture under `chapters/41-under-the-hood/ai/1-skip-kernel/output/` gets that file, or say what the sidecar must contain.

## Chapter note on §4 (gate and assets builder, 2026-12-08)

Answered from the engine source (`Prove.Dev.Facts.aiCheckFacts`): the sidecar must name a contract with `against`. The item ships `ai/1-skip-kernel/contract/CONTRACT.lean`, and `./prove dev facts --only 41` writes `generated/out/41-under-the-hood/ai/1-skip-kernel/output/ZeroAdd.aicheck.txt`. Chapter applied; details in `DECISIONS/open-41-gate-requests.md` §5. §4 can be closed by the engine owner.

## 5. gate-attacks must first assert that the reference passes (fixer round 1, 2026-12-08)

**Evidence.** `node scripts/ci/gate-attacks.mjs --only 41 --core` → "25 attacks run, 0 accepted variants run, 0 failed", while `./prove check --gate 41 --reference` in the course is "goal not met … 11 failed checks", all policy lines (`open-41-construct-rows.md` §1). Every mutant is refused whatever its flaw, so the run proves nothing about the mutants. The KNOWN SURVIVOR `41-02-ex2m` cheat `C3` is reported "ok" for the same reason.

**What the chapter does now.** `AUDIT-LOG/41.md` marks the mutant-kill row unverified, and records, from a scratch copy with the §1 rows hand-added, the check line each mutant fails on (each matches its `WHAT.md`).

**Request (engine or CI owner).** Before running a part's attacks, `gate-attacks.mjs` runs its reference and fails the part ("reference does not pass; attacks not evaluated") unless the reference passes, or is covered by a dated `referenced-items` exception, in which case it reports the attacks as "not evaluated" rather than "ok".

## 6. `names_used`, generated equation lemmas, and `forbid_local` on a theorem's own name (fixer round 1)

**Evidence.**

- `names_used` counts a name inside an argument a function ignores. `solutions/…/exercises/02-ex2m-strong-induction/cheats/C3` proves `holds_below` by calling itself (well-founded recursion, no `termination_by` written) and passes `Nat.rec (motive := fun _ => Nat) 0 (fun _ k => k) n` to `fun _ => …`; on a scratch copy with the `Nat.rec` row it prints "goal met: pass". Recorded as `KNOWN SURVIVOR`.
- `forbid_local = { double_eq = ["double_eq"] }` refuses the reference itself: "`double_eq` may not use `double_eq` (directly or through a helper) (line 0, double_eq)". So an item cannot forbid a theorem from calling itself.
- `constructs_deny = ["double.induct"]` (and `"DoubleRec.double.induct"`) does not refuse `double.induct`, the induction principle Lean generates; `forbid_local = { double_eq = ["double.induct"] }` does ("may not use `induct`").
- `slots.eq_1` and `slots.eq_def` are refused only when listed in `forbid_local` by name (`41-04-ex2`, cheats `C1`, `C2`).

**What the chapter does now.** `41-02-ex1` denies `induction`, `cases`, `match` and the generated `double.induct`; `41-02-ex2m` asks for `holds_below` in `strong` (`names_used`) and denies `Nat.strongRecOn`, `WellFounded.fix`, `termination_by`, `decreasing_by`; `41-04-ex2` lists `slots.eq_1`, `slots.eq_def`, `slots.eq_unfold` in every `forbid_local`.

**Request.** (a) Beta- and zeta-reduce the elaborated proof before counting `names_used`, so a name in a dead argument or an unused `let` does not count. (b) Treat `<name>.eq_1`, `<name>.eq_def`, `<name>.eq_unfold` and `<name>.induct` as uses of `<name>` in `forbid_local` and `constructs_deny`. (c) Let `forbid_local` name the theorem itself, meaning "no recursive call". `tactics_require` already exists (`41-04-ex2m` now uses it for `decide`); no request there.

## 7. Misleading classical-axiom diagnoses (fixer round 1)

**Evidence.**

- `demos/OmegaClassical.lean` pins that `omega` on `hm : m < 0 ⊢ P m` depends on `[propext, Classical.choice, Quot.sound]`, and `exfalso; omega` on `[propext, Quot.sound]`; on `m < Nat.zero` `omega` fails outright. The grader's explanation of the resulting `Classical.choice` in a constructive item points at `by_cases`, which the learner never wrote.
- Gate 41 mutant `M3` (`add` defined with `Classical.choose`) gets hidden-check lines that say "`by_cases` on a proposition with no decision procedure" as the cause.

**Request (engine owner).** Attribute `Classical.choice` to the constant that introduced it (`Classical.choose`, `Classical.propDecidable` from `omega`'s goal negation, `by_cases`) rather than to `by_cases` by default; for `omega`, say "on a goal that is not arithmetic, write `exfalso` first".

## 8. Hidden-check failures on a learner-stated theorem say "your definitions" (fixer round 2, 2026-12-08)

**Evidence.** On a scratch copy, `41-01-ex2` with `map_tag` stated over `{α β : Type}` printed, before this round: "hidden-checks: a hidden check failed (`TaggedValues.Hidden.map_tag_meaning`): Type mismatch map_tag ?m.1 ?m.2 has type Tagged.tag.{1} … but is expected to have type Tagged.tag.{v} …. Your definitions do not yet behave as the exercise requires". The learner's definition is right; the statement in `helpers` is restricted to one universe. The same suffix follows every `_meaning` check of a `helpers_checked` statement (gate 41 and its twin, `41-00-ex2`, `41-02-ex2`, `41-04-ex2m`, `41-05-ex2`).

**What the chapter does now.** The `_meaning` checks accept both orientations of an equation, `↔` or `≠` (`first | exact X | exact (X).symm`), and where a typical wrong statement is known they fail with a message of their own, through `fail "…"`: `41-01-ex2` names the restriction to one floor, `41-00-ex2` says what the statement must say without printing it (the goal is cleared with `exfalso` first). The engine's suffix still follows.

**Request (engine owner).** When the failing hidden check uses a name listed in `helpers_checked`, end the line with "Your statement of `<name>` does not yet say what the exercise asks" instead of "Your definitions do not yet behave as the exercise requires".

## Round-2 evidence for §4 and §6 (fixer round 2, 2026-12-08)

All runs on a scratch copy with the rows of `open-41-construct-rows.md` §1 and §3 hand-added to `generated/constructs.core.json` (deleted after the round).

- `41-02-ex1`: a `Nat.rec` whose step ignores its claim for `k` and re-proves the statement with `fun_induction double m` passed ("goal met: pass"). Now refused: `tactics_deny` adds `fun_induction` and `fun_cases`, `forbid_local` adds the generated `double.induct_unfolding`, `double.fun_cases`, `double.fun_cases_unfolding`, `double.eq_def`, `double.eq_unfold` (cheat `C4`: "`fun_induction double m` is not allowed in this exercise").
- `41-02-ex2m`: `forbid_local = { holds_below = ["holds_below", "strong"], strong = ["strong"] }` refuses the reference itself ("`strong` may not use `strong` (directly or through a helper) … (line 0, strong)"), so §6(c) still stands. A `strong` that calls itself with a dead `holds_below` argument passes; recorded as cheat `C4`, `KNOWN SURVIVOR`, beside `C3`.
- `41-03-ex3`: `exact (fun _ => by grind) picks_agree` passed. `grind` is now in `tactics_deny` (cheat `C3`). `simp`, `simp_all`, `omega` and `decide` do not prove `p ∨ ¬p` on the pin, so no dead-argument survivor is known there.
- `41-04-ex2m`: split into one locked theorem per number; `exact (fun _ => ⟨675, rfl⟩) (divides3_iff 0)` for `divides_2025` passes (cheat `C3`, `KNOWN SURVIVOR`, §6(a)).

## Engine owner resolution (Mastery fixes, 2026-12-09)

- **§1 Three kinds: done.** `recursor-no-code`, `prop-large-elim` (by its tag, `nested.lean.propRecLargeElim._namedError`: its text starts with the generic "Tactic `cases` failed with a nested error") and `kernel-type-mismatch` (prefix "(kernel) declaration type mismatch", probe in `tools/registry/core/KindsMeta.lean`, which imports `Lean`). Chapter applied: `RecursorNoCode`, `OrNoData` and `KernelRejects` sidecars now `expect` the kinds; `./prove check chapters/41-under-the-hood/demos`: 0 not met.
- **§2 Generated evidence for the top rungs: deferred.** Option 1 needs `bwrap` in the facts run (CI's comparator job); option 2 (`lake help` captures, shared with `open-42-engine-requests.md` §5) is about 25 lines in `dev facts`. 41-05's prose stays as it is.
- **§3 Registry entries: done earlier** (`with_reducible`, `noncomputable`, `universe`, `Sort u` are registered; their rows are the integrator's, `open-41-construct-rows.md`).
- **§4: closed** (the chapter's note answers it).
- **§5 gate-attacks asserts the reference first: done** in `scripts/ci/gate-attacks.mjs`: before a part's attacks it runs `./prove check <ID> --reference` on the scratch copy; a failing reference is an error, or "not evaluated" under a dated exception of `scripts/ci/referenced-items.exceptions.json`. `--only 41-`: "31 attacks run, 2 accepted variants run, 0 failed".
- **§6 `names_used` and generated lemmas.** (a) done: the proof is beta-reduced before its constants are read (selftest row 312); cheats `41-02-ex2m` C3 and C4 and `41-04-ex2m` C3 are now refused, and their `WHAT.md` no longer says KNOWN SURVIVOR. (b) deferred: treating `<f>.eq_1`, `eq_def`, `eq_unfold` and `induct` as uses of `f` in `forbid_local` and `constructs_deny` (about 15 lines); the item lists them by name, which works. (c) ruled: no. A structurally recursive theorem's term does not mention itself (it is a `brecOn`), so "the theorem names itself" cannot mean "no recursive call"; ask for the eliminator with `names_used` and deny `termination_by`/`decreasing_by` instead, as the item does.
- **§7 Classical-axiom diagnoses: done** for the two cases. A learner `Classical.choose` (or `epsilon`, `indefiniteDescription`, `choice`) is named as the source; for `omega` the message now says it uses the axiom on a goal that is not plain arithmetic and offers `exfalso` first. Hidden-check lines that blame `by_cases` come from the clean process, which still names `by_cases` and friends generically (no registry there).
- **§8 Learner-stated theorems: done.** When `helpers_checked` is set and a hidden check fails with "Your definitions do not yet behave as the exercise requires", the line ends "Your statement of `<name>` (or a definition it uses) does not yet say what the exercise asks", naming the `helpers_checked` names the message mentions.
