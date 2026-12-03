<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 0008 Owner ruling on the blueprint capstone's menu for Release 2

Status: binding ruling record. Recorded 2026-12-02 by the blueprint capstone's fixer, acting on an accepted triage item of the mathematics branch review (the course owner delegated these choices, as for 0006 and 0007; the owner may amend this file). It names its source, the decision, the reason, the text it changed and who acts on it.

## Rulings

### 1. Release 2 ships options (a) and (b) of the blueprint menu; (c) and (d) are cut to Release 3

Source: `open-capstone-blueprint-requests.md` §7 (sign-off on scope-guard tier-1 cut 6, AUTHORING §16.3), merged with the mathematician's finding "the capstone tests only the most elementary material". **Accepted, with the recommended option: ship (b).**

Evidence. Before this ruling, only option (a) shipped, under four `Nat` imports: no capstone of the mathematics path exercised sets with their order structure, limits or the real numbers, although chapters 32 and 35 teach them. Option (d), AM–GM for `n` terms, cannot be built while `^` is refused in a learner's tactic line on the math paths (`open-30-requests.md` §16.1, blocking for chapter 30). Option (c), Erdős–Szekeres, exists only in Mathlib's `Archive`, and CURRICULUM §4.12 asks for a redesign check before it is built.

Decision.

- **Option (b) ships in Release 2**: a bounded monotone sequence of reals converges to `sSup (Set.range a)`, from the chapter's own `TendsTo` (locked definition) and across the bridge to `Filter.Tendsto`. Built in this round: `math/capstones/blueprint/monotone/`, its hand-off fixture `impl/agent-handoff-monotone/`, the contract template `templates/CONTRACT-monotone.lean`, and the protected mirror `math/solutions/capstones/blueprint/monotone/` (reference, hidden checks, mutants, one accepted variant). Forbid by absence: the import allow-list leaves out `Mathlib.Topology.Order.MonotoneConvergence`, and sixteen names of the `tendsto_atTop_ciSup` family are checked absent. `capstone.toml` is `one_of = [["primes", "monotone"]]`: a learner takes one option.
- **Option (d)** is built only after the `^` row of `open-30-requests.md` §16.1 lands on the math paths.
- **Option (c)** is built only after its redesign check: the result exists only in Mathlib's `Archive` (CURRICULUM §4.12), and how an option whose result no import can bring is graded and framed has not been designed.
- (c) and (d) remain tier-1 cut 6 for Release 2 and are due by Release 3.

Why (b) and not a second required part for (a). The finding offered two remedies: ship (b), or add a required part to (a) that uses `Finset` sums or a group-theory node. Option (b) adds the material without making the capstone longer for every learner, keeps the capstone's one shape (blueprint, statements, proofs, statement tests, hand-off), and is the option CURRICULUM §4.12 already specifies, with its forbidden names named. Its hand-off also teaches what (a)'s cannot: (a)'s reply cites a forbidden result that a contract of statements cannot catch; (b)'s reply weakens a statement (`StrictMono` for `Monotone`), which `ai-check --against` the contract does catch, and only when it is run against the contract.

What stays uncovered. Neither option exercises `Finset` and big operators (chapter 34) or algebraic structures (chapter 36) in a capstone. Recorded as a backlog item for the owner: when (c) lands, it exercises finite combinatorics; a group-theory option is not on the menu.

Changed: `math/capstones/blueprint/` (`BRIEF.md` menu, rules, D1 for option (b), D2 and D3; `README.md`; `HINTS.md`; `RUBRIC.md`; `capstone.toml`; `templates/`), CURRICULUM §4.12 (the `math/capstones/blueprint/` row: options (a) and (b) ship, ruling 0008). Who acts: nobody for CI, since the math job's `./prove check --capstone blueprint --reference` and `gate-attacks.mjs --math` pick up the new part (`capstone-blueprint-monotone`) from the folders; the human reviewers of the math block, who now review two options.
