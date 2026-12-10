<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-ci-comparator-gaps The comparator jobs cannot pass yet: 22 core references comparator rejects, and math items are not supported

Status: open: "Requests", engine owner; the comparator jobs stay non-blocking (owner ruling 6) until these are fixed. Recorded 2026-12-10 by the CI owner (proofs.yml fix round; `AUDIT-LOG/engine.md`, same date).

## Evidence

Until this round `./prove check --all --sandbox` never ran comparator: `cmdCheckDispatch` sent every `--all` to `cmdCheckAll`, which ignored `--sandbox`, so the `comparator` job was a second `check --all` (and failed on the math items' setup problems). Now `--sandbox` is dispatched first, and `./prove check --all --core --sandbox` (run locally in eight shards, 2026-12-10) gives Layer A "0 not met" on every core item, then 517 "checked in a sandbox", 127 not run by design (56 `learner_statements`, 17 several modules, 54 no locked theorem) and 22 comparator rejections, in five groups:

1. **`either` items, the slot left open.** "Illegal axiom detected: 'sorryAx'": `06-gate`, `06-gate-twin`, `06-06-ex2`, `06-06-ex2m`, `11-02-ex2`, `11-02-ex2m`, `25-04-ex2`, `45-05-ex3`, `CP1-spec`, `CP1-spec-twin`. `theorem_names` lists both theorems of each `either` pair, and the reference proves one of them.
2. **`meta = "same-file"` items.** The challenge rebuilt from the solution loses the learner's elaborator or simproc, so it does not build: `44-02-ex1` ("Unknown identifier `pair`"), `44-02-ex2` (`mp`), `44-02-ex2m` (`dvd_mul`), `44-03-st` ("unsolved goals"), `44-05-ex1` ("cannot evaluate code because 'TripleSimproc.reduceTriple._redArg' uses 'sorry'"). `sandboxItem` already skips `meta = "module"`.
3. **Reviews whose challenge does not build.** `25-review` ("Challenge.lean:92:2: Tactic `rfl` failed"), `26-review` ("`simp` made no progress", "failed to synthesize"): the rebuilt challenge keeps proofs that depend on the text the GAP replaces.
4. **The solution does not build in the sandbox project.** "Lean default exited with 1": `21-ai2`, `25-05-ex1`.
5. **comparator aborts.** "Child exited with 134": `10-01-ex2`, `10-01-ex2m`, `25-04-ex1`.

Math-package items: `sandboxItem` reports "items of the math package do not go through comparator from the engine yet" (exit 2) for every one (tools/ARCHITECTURE.md, "Comparator"). The `math comparator` job now shows this on one item (`30-01-ex1`) instead of running every math reference through Layer A for hours first.

## Requests

1. Group 1: pass comparator only the slot of each `either` pair that the graded file proves (Layer A already knows it: check 18), or mark these items "not run" with the reason.
2. Groups 2 and 3: say "not run: the challenge cannot be rebuilt without the learner's code" for `meta = "same-file"` items, and find why the two reviews' challenges do not build (the rebuild, or the review's GAP layout).
3. Groups 4 and 5: read the raw comparator output of these five (keep the project folder with `--keep`) and fix the cause, or report upstream.
4. Math items: build the sandbox project with Mathlib as a dependency, then run every math reference in `math comparator` again.
