<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-41 Gate 41, its twin, the review and the AI item: requests and findings

Status: engine side resolved 2026-12-09 (§2 confirmed and documented) (see the last section). Before: §1 is **blocking** (integrator: CI exceptions until `open-41-construct-rows.md` §1 lands). §2 is an engine finding with a workaround in force (engine owner). §3 and §4 are information for the chapter lead; §5 answers `open-41-engine-requests.md` §4. Recorded 2026-12-08 by the chapter 41 gate and assets builder.

## 1. CI exceptions while the quotient rows are missing (BLOCKING for CI)

**Evidence.** `node scripts/ci/referenced-items.mjs --core --chapters 41` (2026-12-08) reports, for the items lesson 41-05 and the chapter README name:

```text
error    chapters/41-under-the-hood/gate  41-gate (lesson 41-05): policy: `Quotient.ind` is a real library name, but it is not introduced in the course yet, so it cannot be used here; prove the step from what the course has introduced (line 141, IntQuot.add_comm)
error    chapters/41-under-the-hood/gate/twin  41-gate-twin (lesson 41-05): policy: `Quotient.lift` is not available yet at lesson 41-05; it is introduced later (line 117, Durations.total)
```

(11 lines for `41-gate`, 8 for `41-gate-twin`, 4 for `41-review`; every one is `Quotient.lift`, `Quotient.lift₂`, `Quotient.sound`, `Quotient.ind` or `Quotient.exact`.) On a scratch copy whose `generated/constructs.core.json` has the rows of `open-41-construct-rows.md` §1 added by hand (`Quotient.exact`, `Quotient.ind`, `Equivalence*` at 41-00 for every path and 32-05 for `mastery-math`; `Quotient.lift₂` at 41-00 and 41-03 for `mastery-math`; the five present names also at 32-05 for `mastery-math`), all three references pass with "tactics within the 41-05 policy".

**What the chapter does now.** The items are built and verified on the scratch copy; `AUDIT-LOG/41.md` records them as blocked on `open-41-construct-rows.md` §1. `41-ai1` and `41-mx` pass in the course as it is.

**Request (integrator).** Either land §1 of `open-41-construct-rows.md`, or add dated entries to `scripts/ci/referenced-items.exceptions.json` for `41-gate`, `41-gate-twin` and `41-review` (check `policy`, request `DECISIONS/open-41-construct-rows.md`) until it lands. The chapter does not edit that file.

## 2. Comparator rejects a supplied definition that depends on a learner definition

**Evidence.** With `def intSetoid : Setoid (Nat × Nat) := ⟨IntRel, intRel_equiv⟩` (a supplied `def` whose value names the learner definition `IntRel`), `./prove --root <scratch> check --gate 41 --reference --sandbox` passed Layer A and then printed:

```text
  sandbox: comparator rejects the file: Const does not match between challenge and target 'IntQuot.MyInt'
```

`MyInt` (`def MyInt : Type := Quotient intSetoid`) has the same type and value text in the challenge and the solution. Making `IntRel` a supplied definition made the same run pass ("comparator accepts …"), and so did keeping `IntRel` the learner's and declaring the setoid with `abbrev`. The likely cause, as far as this builder can tell from Lean's sources: a `def`'s reducibility hint records a definitional height computed from the heights of the constants in its value. `IntRel`'s height differs between the challenge (`sorry`) and the learner's body, so the heights of `intSetoid` and of every `def` above it differ too, and comparator compares the whole constant. An `abbrev` has no height, and Lean leaves such constants out of the height of a later definition. Layer A's check 8 compares kind, type and value only, so it never saw this.

**What the chapter does now.** `intSetoid` (primary) and `durSetoid` (twin) are `abbrev`s, with a doc comment that points to lesson 41-04. With that, `--reference --sandbox` passes on the scratch copy for the gate, the twin and the review ("checked in a sandbox: comparator accepts …").

**Request (engine owner).** Confirm the cause. Then one of: a `dev gen` lint that flags a supplied `def` whose value reaches a `learner_defs` name (suggest `abbrev`, or moving the definition into the learner's region), or a line in AUTHORING §7.5 next to the layout rule. Chapters 40 and later that ship stage IV gates with learner definitions below supplied ones would meet the same rejection only under `--sandbox` and in CI's comparator job.

## 3. The refused-tactic list at 41-05 has changed (information for the chapter lead)

**Evidence.** `./prove path mastery-math --list` now shows variant 3 (through `math-express`) with `02-06 09-06 10-03 10-04 11-06 12-04` inserted after `capstone-blueprint`: the `closure` step of the Mastery pre-flight (`tools/ARCHITECTURE.md`, "Mastery pre-flight"). The tactic registry introduces `grind` at 10-03, `try?`, `try` and `first` at 10-04, and `trace_state` and `rename_i` at 11-06, so check 12 should no longer refuse them at 41-05 (verified for `grind`). A gate mutant that closed a goal with `grind` passed the policy and failed only on the axiom check (`grind` brought `Classical.choice` into `add_comm`). Still refused at 41-05: `split` (09-01), `simpa` (10-05), `ext` and `subst` (21-02), `bv_decide` (23-02), `decide +kernel` (23-05), `injection` (24-03). Verified: `simpa using h'` → "policy: `simpa using h'` is introduced in 10-05, a lesson that not every path through lesson 41-05 takes".

**What the chapter does now.** Mutant M6 of both gates uses `simpa`; the gate READMEs name `split` and `simpa` as refused.

**Request (lead).** Update the chapter's shared conventions §B for later rounds.

## 4. Kills and objects (information)

- `kill_family` in the primary gate is `∀ a : Nat, ¬ IntRel (a + 1, 0) (0, 0)`, not the brief's `¬ IntRel (a + 1, 0) (a, 0)`. With the brief's version, every congruence modulo n > 1 (for example `(x.1 + y.2) % 7 = (y.1 + x.2) % 7`) proves all thirteen locked theorems: it is an equivalence, respects addition and negation, and separates 0 from 1. With the new one, the three laws, `rel_family` and `add_respects` force any relation that relates two pairs of different differences to relate some `(m + 1, 0)` to `(0, 0)`, so the kills pin `IntRel` exactly (`vacuity/extra/ModSeven.lean` is that probe). The twin needs no change: `total_mk` forces related pairs to have equal totals.
- `add_mk` and `neg_mk` (primary) and `add_mk` and `total_mk` (twin) are locked but not in `kills`: check 11 treats every supplied definition a `kills` statement names as an object and forbids it in learner bodies, so with `add_mk` in `kills` the honest `add`, which writes `mk`, failed the vocabulary check ("`add` uses `IntQuot.mk`, one of the objects the locked theorems name").
- `dev vacuity`: the built-in listing probe is "not applicable" (no `kills` statement names an object of type `Nat × Nat`); `vacuity/extra/` holds a listing (`ListsPairs`) and the realistic wrong relations instead, each caught. A refutation that mentions `mk` cannot count: the guard puts every other proof back to `sorry`, so `mk` inherits `sorryAx` through `intRel_equiv`; the twin's constant-`total` probe is caught by two hidden `#guard`s.

## 5. Answer to open-41-engine-requests §4 (the AI fixture's generated report)

`Prove.Dev.Facts.aiCheckFacts` writes `generated/out/<key>.aicheck.txt` only when the `<Stem>.aicheck.toml` sidecar names a contract (`against = "<course path>"`). The item ships `ai/1-skip-kernel/contract/CONTRACT.lean` (with its own sidecar, `expect = "sorry zero_add zero_add_five"`), and `./prove dev facts --only 41` wrote `generated/out/41-under-the-hood/ai/1-skip-kernel/output/ZeroAdd.aicheck.txt`. The learner's own command in the README is the free-file `./prove ai-check <fixture>`, whose output names the same refusals.

## Restore table

| Section | Files | Workaround now | Restore |
|---|---|---|---|
| §1 | `gate/`, `gate/twin/`, `review/` | none in the course; references verified on a scratch copy with the rows | run `--reference` for the three items on the course; delete the AUDIT-LOG blocker line |
| §2 | `gate/IntQuot.lean`, `gate/twin/Durations.lean` (both copies, and the mutants) | `abbrev` setoids | keep, or return to `def` if comparator or the engine stops comparing hints |

## Fixer round 1 (2026-12-08): exception entries, ready to paste

Still blocking; nothing changes the request above except the list, which now has six items (the gate redesign keeps its policy lines; `41-00-ex2m`, `41-02-ex1` and `41-02-ex2m` are named by their lessons' PRACTICE). Proposed entries for `scripts/ci/referenced-items.exceptions.json` (integrator-owned; the chapter does not edit it):

```json
{ "id": "41-gate",       "check": "policy", "until": "2027-01-15", "request": "DECISIONS/open-41-construct-rows.md", "reviewed": "integrator, <date>" },
{ "id": "41-gate-twin",  "check": "policy", "until": "2027-01-15", "request": "DECISIONS/open-41-construct-rows.md", "reviewed": "integrator, <date>" },
{ "id": "41-review",     "check": "policy", "until": "2027-01-15", "request": "DECISIONS/open-41-construct-rows.md", "reviewed": "integrator, <date>" },
{ "id": "41-00-ex2m",    "check": "policy", "until": "2027-01-15", "request": "DECISIONS/open-41-construct-rows.md", "reviewed": "integrator, <date>" },
{ "id": "41-02-ex1",     "check": "policy", "until": "2027-01-15", "request": "DECISIONS/open-41-construct-rows.md", "reviewed": "integrator, <date>" },
{ "id": "41-02-ex2m",    "check": "policy", "until": "2027-01-15", "request": "DECISIONS/open-41-construct-rows.md", "reviewed": "integrator, <date>" }
```

Each of the six learner-facing READMEs carries a dated "Known issue (2026-12-08)" line naming `open-41-construct-rows.md`, so a learner who meets the policy line knows it is the course's.

## Fixer round 2 (2026-12-08)

The dated "Known issue" lines this file mentions above are deleted from all six learner-facing files: the round-2 review ruled that a learner must not be told to ignore grader lines, and that the items are withheld instead. The exception entries above stay as requested, for CI only; they are not a release path. See `open-41-construct-rows.md`, "Fixer round 2".

## Engine owner resolution (Mastery fixes, 2026-12-09)

**§2 confirmed.** Lean gives a `def` the reducibility hint `regular h`, with `h` one more than the greatest height among the constants of its value; an `abbrev` has the hint `abbrev` and adds no height. `intSetoid := ⟨IntRel, …⟩` therefore has a different height in the challenge (where `IntRel` is `sorry`) and in the learner's file, and so does every `def` above it (`MyInt`). Comparator compares whole constants, hints included; Layer A's check 8 compares kind, type and value. Documented in `tools/ARCHITECTURE.md` ("Mastery fixes", Lean facts) and BUILDER-NOTES ("Mastery fixes"): a supplied definition whose value names a `learner_defs` definition is an `abbrev`, or sits in the learner's region. No lint (it would need elaboration in `dev gen`); the chapter's `abbrev` setoids are the rule.
