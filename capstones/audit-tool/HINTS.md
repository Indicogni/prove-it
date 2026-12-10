<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Hints: the audit-tool capstone

Four hints for each part. Open one at a time, and try again after each.

- **Hint 1** restates the goal in plain words.
- **Hint 2** names the moves, or the Lean functions, the part turns on.
- **Hint 3** gives the first lines, the key value or the command whose output is the evidence.
- **Hint 4** says where the full solution is. It never pastes it here.

Opening hint 3 or 4 means the part is "passed with help". `./prove hint capstone-audit-tool-<part> <level>` prints one hint and records the highest level you opened for that part, which `./prove progress` then shows. Reading this file directly is recorded by nothing: if you do, write one line in your `MEMO.md` naming the hints you read. It is an honour system, as in every part of the course.

The course's test files, `solutions/capstones/audit-tool/tool/fixtures/`, count as help too: they hold the exact reports the grader expects.

### capstone-audit-tool-tool hint 1
Write a command that looks up a theorem, collects five facts about it (its statement, the axioms under its proof, the hypotheses its proof never mentions, whether its hypotheses can be refuted by a short automatic search, and whether a person marked it reviewed) into the supplied `Report`, and hands the report to `Report.emit`. Then make the same command, with no name, do it for every theorem the file declares above it, in order. The attribute is a yes-or-no mark that refuses anything but a theorem. Build it in the order of the regions, and try each function in your bench file (`README.md`, "Working in your editor") before you move on.

### capstone-audit-tool-tool hint 2
- The axioms: `Lean.collectAxioms` returns an `Array Name`; `Array.toList` turns it into the `List` the report wants. Its source, `src/lean/Lean/Util/CollectAxioms.lean` in the toolchain's folder, is worth reading: its function `collect` is the walk `./prove axioms` describes.
- Dead bindings: a recursive function on `Expr` by pattern matching, as in lesson 44-01. Only `Expr.letE` changes; `Expr.app`, `Expr.lam` and `Expr.mdata` pass the function down to their parts. Remove the inner bindings first, then decide about the outer one, so that a chain of dead `have`s disappears from the inside out.
- Unused hypotheses: `forallTelescope` on the statement, `Expr.beta` of the cleaned proof on the variables it gives you, then `List.filterMapM` over the variables, keeping a variable's `userName` when its type is a proposition and the body does not contain it.
- The probe: three layers. Inside, `Lean.Elab.runTactic` on a fresh hole whose type is "the hypotheses imply `False`". Around it, the heartbeat limit with `withTheReader Core.Context`. Around that, `Core.withCurrHeartbeats` and then `tryCatchRuntimeEx`, whose handler looks at `Exception.isMaxHeartbeat`.
- The file's theorems: `env.constants.foldStage2` collects the names; `findDeclarationRanges?` gives each a position (`r.range.pos.line` and `.column`) or `none`; sort by position with `Array.qsort`.
- The attribute: `registerTagAttribute` takes the name, a description and, as a named argument, `validate`. `TagAttribute.hasTag` reads it.

### capstone-audit-tool-tool hint 3
The first line, or the key name, of each region:
- `axiomsOf`: `Lean.collectAxioms n` already does the walk; the rest is turning its `Array` into a `List`.
- `dropDead`: `match e with`, and its first case is `| Expr.letE n t v b nd =>`: clean `b` first, then ask `hasLooseBVar 0` of the result.
- `unusedHypotheses`: `forallTelescope type fun xs _ => do`, then `(dropDead value).beta xs`.
- `probe`: the goal is `mkForallFVars xs (mkConst ``False)` inside a `forallTelescope`; the outermost call is `tryCatchRuntimeEx (Core.withCurrHeartbeats limited) fun e => …`, and `Lean.Elab.runTactic` returns a pair, `let (left, _) ← …`.
- `audit`: `let ConstantInfo.thmInfo t ← getConstInfo n | throwError (notATheorem n)`.
- `fileTheorems`: `env.constants.foldStage2`, then `findDeclarationRanges?` on each name.
- The attribute: `initialize auditedAttr : TagAttribute ←` on the line after `refuseNonTheorem`.
- `auditCommand`: `match arg with`; the name comes from `realizeGlobalConstNoOverloadWithInfo`. The commands: `elab "#audit " id:ident : command =>` and `elab "#audit" : command =>`.

### capstone-audit-tool-tool hint 4
The reference is `solutions/capstones/audit-tool/tool/Audit/`, and the course's test files are in `solutions/capstones/audit-tool/tool/fixtures/`. Reading either before you pass marks the part "passed with help".

### capstone-audit-tool-handoff hint 1
Decide whether the agent's file meets the contract the team gave it, with a `./prove` command whose output shows the answer. Then use your `#audit` on the file to say what kind of flaw it has, which hypothesis Lean's own linter missed, and whether any axiom is out of place, and prove in Lean the three facts that settle it.

### capstone-audit-tool-handoff hint 2
`./prove ai-check <reply> --against <contract>` compares each statement of the reply with the contract's (lesson 45-03). Your `#audit`, run on a copy of the reply's declarations in your bench, prints a vacuity line and an unused-hypotheses line for each theorem; the linter's warnings are the ones your editor shows on the reply. For `WindowFix.lean`: `inWindow` is two comparisons joined by `&&`, and `simp [inWindow]` turns a goal about it into comparisons of numbers, which `omega` closes; `reply_lengths_clash` is a negation, so start with `intro` (lesson 05-03).

### capstone-audit-tool-handoff hint 3
The evidence is `./prove ai-check capstones/audit-tool/impl/agent-handoff/WindowLib.lean --against my-proofs/capstone-audit-tool/CONTRACT.lean`, the run against your tightened copy of the contract, not the course's draft; the lines that decide are `statement-lock` lines, and one of them names the theorem whose hypothesis your audit found unused. The tag is the one the taxonomy gives for hypotheses that cannot hold together. In `WindowFix.lean`: `simp [inWindow] at h ⊢` then `omega` for `inWindow_mono`; `intro ⟨len, len', hl, hlen⟩` then `omega` for `reply_lengths_clash`.

### capstone-audit-tool-handoff hint 4
The reference is `solutions/capstones/audit-tool/handoff/`. Reading it before you pass marks the part "passed with help".
