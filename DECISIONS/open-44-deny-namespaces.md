<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-44 Deny a namespace, check the proof term, and judge rule patterns with their command

Status: resolved 2026-12-09 (engine owner; §2 deferred; see the last section). Before: open (engine owner). Filed 2026-12-09 by the chapter 44 fixer, round 2. Not blocking: the chapter ships longer name lists and READMEs that promise only what grading enforces. It consolidates and extends `open-44-gate-requests.md` §4 and §8, which stay open.

## Evidence

Round 2 review reported three more ways for a gate tactic to run another tactic past `constructs_deny`, none of them on the round 1 lists of the gate (`chapters/44-writing-tactics/gate/check.toml`), the twin (`gate/twin/check.toml`) or `44-mx` (`exercises/mx-kernel-decide/check.toml`). Each elaborates with the visible theorems closed (`lake env lean <file>`, no errors), and each is now planted as an attack:

| Cheat | What it calls | Planted at |
|---|---|---|
| C7 | `Lean.Elab.Tactic.grind goal {} false #[] none`, the function behind `grind` | `solutions/chapters/44-writing-tactics/gate/cheats/C7`, `gate/twin/cheats/C7` |
| C8 | the syntax of `omega` (twin: `simp`; `44-mx`: `decide`) built node by node with `Lean.mkNode`, run with `Lean.Elab.Tactic.evalTacticAt` | `gate/cheats/C8`, `gate/twin/cheats/C8`, `exercises/mx-kernel-decide/cheats/C8` |
| C9 | the same syntax built with `Lean.Syntax.node`, run with `Lean.Elab.Tactic.evalTacticAtRaw` | `gate/cheats/C9`, `gate/twin/cheats/C9`, `exercises/mx-kernel-decide/cheats/C9` |

On a scratch copy with the rows of `open-44-requests.md` §11 simulated, C7 fails exactly one check against the round 2 gate list, the new entry `Lean.Elab.Tactic.grind` ("goal not met: expected pass, got 1 failed check"), so the round 1 list did not refuse it. With the round 2 lists, `CI_LINT_ROOT=<copy> node scripts/ci/gate-attacks.mjs --core --only 44` prints "47 attacks run, 0 accepted variants run, 0 failed", and the first refusal lines are: C7 "`Lean.Elab.Tactic.grind` is not allowed in this exercise"; C8 "`Lean.mkNode` is not allowed" and "`Lean.Elab.Tactic.evalTacticAt` is not allowed"; C9 "`Lean.Syntax.node` is not allowed" and "`Lean.Elab.Tactic.evalTacticAtRaw` is not allowed". `scripts/ci/gate-attacks.mjs` needed no change: it picks up every folder with a `WHAT.md` under `cheats/`.

A list of names will always have a next entry: every tactic has `TacticM` and `MetaM` entry points, every syntax node has builders (`Syntax.node1` to `node8`, `mkNullNode`, `Syntax.mkApp`, `mkAtom`), and every runner has relatives (`evalTacticSeq`, `evalTacticSeq1Indented`, `evalSeq1`, `Lean.Elab.Term.runTactic`). Check 12 has no namespace-prefix deny (`tools/ARCHITECTURE.md`, check 12).

The Stretch `44-03-ex3` shows the second gap. Its reference declares `syntax "glue" : tactic` and `elab_rules : tactic | `(tactic| glue) => glueLoop 100`. With `quot-tactic` in its `constructs_deny`, the reference is refused: "`` `(tactic| glue) `` (`quot-tactic`) is not allowed in this exercise (line 71, Glue._aux_Graded___elabRules_Glue_tacticGlue_1)". The pattern of an `elab_rules` or `macro_rules` alternative is judged like a quotation in a body, so the item cannot deny quotations that run tactics without refusing the command it teaches.

## What the chapter does now

- The gate, the twin and `44-mx` add to `constructs_deny`: `Lean.Elab.Tactic.grind`, `evalTacticAt`, `evalTacticAtRaw`, `evalTacticSeq`, `evalTacticSeq1Indented`, `evalTacticSeqBracketed`, `evalSeq1`, `Lean.Syntax.node` and `node1` to `node8`, `Lean.mkNode`, `Lean.mkNullNode` (each name checked to exist on the pin with `#check`).
- `44-03-ex3` adds `evalTacticAt`, `evalTacticAtRaw`, `evalTacticSeq`, `Lean.Elab.Term.runTactic`, `Lean.Elab.Tactic.grind` and `Lean.Meta.Grind.main`, and does not deny `quot-tactic` (the reason is in its `check.toml`); cheat `exercises/03-ex3-glue/cheats/C2` runs a quotation with `evalTacticAt` and is refused on that name.
- The gate and twin READMEs and the `44-mx` README now say that the grader refuses a list of names, that a list cannot be complete, and that a solution running another tactic through a name not on the list is outside the rules even if it passes. The `44-mx` README also says that its proof term cannot tell `kdecide` from `decide`: both leave `of_decide_eq_true` applied to a proof that `true = true`.

## Request

1. **Namespace-prefix deny with an allowlist.** A key such as `constructs_deny_prefix = ["Lean.Elab.Tactic", "Lean.Elab.Term", "Lean.Meta.Grind", "Lean.Meta.Simp", "Lean.Meta.AC", "Lean.Elab.Tactic.Omega", "Lean.Syntax"]` with `constructs_allow = ["Lean.Elab.Tactic.getMainGoal", "Lean.Elab.Tactic.replaceMainGoal", "Lean.Elab.Tactic.withMainContext", "Lean.Elab.Tactic.getGoals", "Lean.Elab.Tactic.setGoals", "Lean.Elab.Term.elabTerm", …]`: everything under the prefixes is refused except the listed names, so a new entry point is refused by default.
2. **A proof-term constant check.** Refuse a locked or hidden theorem whose elaborated proof term mentions a constant under `Lean.Grind`, `Lean.Omega`, `Nat.Linear`, `Lean.Data.AC` or `Nat.Simproc` (the namespaces of the lemmas those procedures leave in their proofs), for example `proof_deny_prefix = [...]`. Whatever entry point a learner finds, the term names one of these lemmas. (`open-44-gate-requests.md` §8 asks the same.) It would not separate `kdecide` from `decide` in `44-mx`, whose terms have the same shape; that item keeps its name list.
3. **Judge rule patterns with their command.** Treat the pattern of an `elab_rules` or `macro_rules` alternative as part of the command (as `Grade.metaHolderKinds` treats an `elab` signature), so that `quot-tactic` in `constructs_deny` refuses quotations in bodies only. Then `44-03-ex3` can deny `quot-tactic`.

## Engine owner resolution (Mastery fixes, 2026-12-09)

- **§1 Namespace deny with an allow-list: done.** An entry of `constructs_deny` (or `constructs_deny_by_name`) ending in `.*` refuses every constant under that namespace, except the names in the new key `constructs_allow` (selftest rows 313, 314). The gate, the twin and `44-mx` can replace their name lists with, for example, `["Lean.Elab.Tactic.*", "Lean.Elab.Term.*", "Lean.Meta.Grind.*", "Lean.Meta.Simp.*", "Lean.Meta.AC.*", "Lean.Syntax.*"]` and allow the entry points the lesson teaches; that is the chapter's change, and its attacks C1 to C9 should be rerun after it.
- **§2 A proof-term constant check: deferred** (about 30 lines: the clean process already reports each learner declaration's live constants, but hidden theorems are appended declarations and would need their own rows). The name lists stay.
- **§3 Rule patterns with their command: done.** A quotation left of the `=>` of a `macro_rules` or `elab_rules` alternative is part of the command, so `quot-tactic` in `constructs_deny` refuses quotations in bodies only (selftest row 315). `44-03-ex3` may deny `quot-tactic` again.
