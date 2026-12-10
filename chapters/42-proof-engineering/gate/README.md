---
id: 42-gate
tier: gate
minutes: 40
lesson: 42-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

# Gate 42: one client file, two versions of its library

## Requirement

A warehouse team keeps its facts about stock in `StockClient.lean`: five theorems about the library `StockLib`, the stock of one product (units on the shelf, units promised to orders, and the moves that change them). The proofs were written against version 1 of the library, and they passed. Version 2 is now the release the team builds against, and version 3 is announced as a release candidate. Neither version changes what `available`, `receive`, `reserve` or `ship` compute; they change how the library is packaged: a tag, a name, and the list of moves.

Make the file pass against version 2 and version 3 at once. Above each GAP region, a comment shows the proof that passed against version 1. Some of those proofs still pass against both new versions; some fail against one or both. For each theorem, decide which kind it is before you change anything, from the release notes below and from Lean's messages, then write a proof that depends only on what the two versions share.

Your editor cannot load `StockLib`: the module exists only inside the grader's workspace. Run `./prove check --gate 42` and read Lean's messages first, then the version the report names; a mistake that fails against both versions is named with the first. `trace_state` on its own line prints the goal there. The grader prints only the failing version's messages, never a passing version's warnings.

This is a stage IV gate: the file supplies the statements; the proofs, and the choice of what each proof depends on, are yours. Then write the paper item. The twin (`./prove check --gate 42 --twin`, sums of odd numbers against a sealed library) is an equally valid first attempt: mastery counts either one.

## Required interface

Every declaration is in namespace `StockLib`; `Stock` lemmas are in `StockLib.Stock`. The library's README for version 1, the version the team's proofs were written against; the release notes below it say what changed since, in words:

| Declaration | What it is |
|---|---|
| `structure Stock` | `onHand : Nat`, `reserved : Nat` |
| `Stock.available s` | `s.onHand - s.reserved` (truncated) |
| `Stock.receive n s`, `Stock.reserve n s`, `Stock.ship n s` | add to `onHand`; add to `reserved`, never past `onHand` (`min`); take `n` from both |
| `Stock.Covered s` | `s.reserved ≤ s.onHand` |
| `Stock.available_eq` | the characterizing lemma |
| `onHand_receive`, `reserved_receive`, `onHand_reserve`, `reserved_reserve`, `onHand_ship`, `reserved_ship` | push lemmas, tagged `@[simp]` |
| `Stock.available_reserve n s : (s.reserve n).available = s.available - n` | what a reservation does to what is available, tagged `@[simp]` |
| `Stock.ship_ship : (s.ship a).ship b = s.ship (a + b)` | two shipments are one, tagged `@[simp]` |
| `Stock.available_ship n s (h : n ≤ s.reserved) : (s.ship n).available = s.available` | a covered shipment leaves `available` alone |
| `inductive Move`, `apply`, `replay` | the moves, one move applied, a list applied oldest first |

Release notes. Version 2: a new move, `release n`, with its operation `Stock.release n s` (take `n` from `reserved`) and its push lemmas; the lemma that merges two shipments has a new name, and its old name stays, deprecated; the default simp set was revised. Version 3: a new move, `sell n`, which reserves and then ships `n` units; every deprecated name is removed. No release changes what `available`, `receive`, `reserve` or `ship` compute.

Finding a new name. The grader prints a version's messages only when your file fails against that version. While version 2 still fails for some other reason, its report includes the deprecation warning that names the merge lemma's replacement. Once version 2 passes, that warning is no longer printed, and version 3 reports the old name as an unknown constant. Then put `simp?` at that step and run the gate: it prints the `simp only […]` list that version's simp set used, new names included. `simp?` may stay while you explore; the finished file may not keep it.

Your file: `chapters/42-proof-engineering/gate/StockClient.lean`, namespace `StockClient`, with `import StockLib` and `open StockLib`. The five theorems are locked: write proofs only.

| Theorem | Statement |
|---|---|
| `reserve_more_leaves_less` | `(s : Stock) (a b : Nat) (h : a ≤ b) : (s.reserve b).available ≤ (s.reserve a).available` |
| `two_shipments` | `(s : Stock) (a b : Nat) (h : a + b ≤ s.reserved) : ((s.ship a).ship b).available = s.available` |
| `covered_apply` | `(m : Move) (s : Stock) (h : s.Covered) : (apply m s).Covered` |
| `covered_replay` | `(ms : List Move) (s : Stock) (h : s.Covered) : (replay ms s).Covered` |
| `receive_then_ship` | `(s : Stock) (n : Nat) : ((s.receive n).ship n).onHand = s.onHand` |

Axioms: the standard list (`propext`, `Quot.sound`, `Classical.choice`).

Tactic policy: what the course has introduced by lesson 42-05 on both Mastery paths. A bare `simp`, `simp_all` and `grind` are refused: what they do depends on the simp set, which version 2 revised. `simp only […]` is allowed, and `simp?` is for exploring: a finished file may not keep it. `set_option`, `attribute`, `axiom` and the other constructs the grader refuses in a gate (option settings, attributes, axioms, new instances, `native_decide` and similar) are refused in your regions.

## What the grader checks

`./prove check --gate 42` grades `StockClient.lean` once against each version, and passes it only if, against both: the statements and every line outside the GAP regions are unchanged; no `sorry` remains and every proof stays within the standard axioms; hidden witnesses apply your theorems at concrete stocks; and the tactic policy and the gate's banned constructs hold. A deprecation warning is not a failure: a deprecated name passes as long as it exists in every version the file runs against.

How much to trust a local pass: the statement lock, the axiom list and the kernel replay run against each version and are hard to fake; the tactic policy is honour-system level, since you own the files. `./prove check --sandbox` does not take items graded against library versions, so this gate has no sandboxed verdict (lesson 41-05).

The paper item for this gate is `PAPER.md`; its rubric is "42-gate paper rubric" in `chapters/42-proof-engineering/HINTS.md`. If the gate fails, read which check, which theorem and which version the report names; for most checks it also names a lesson to revisit. Retake on the twin (`./prove check --gate 42 --twin`) after at least a day.

Done when: `./prove check --gate 42` prints "goal met: pass".
