---
id: 41-01-ex1
tier: warm-up
minutes: 5
lesson: 41-01
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Which floor

For each term below, write the type that `#check` prints after its colon: `Prop`, `Type`, `Type 1`, and so on. None of these terms is in the lesson's demos. Work each one out from two facts of lesson 41-01 before you ask Lean:

- every type lives on one floor: `Prop` (`Sort 0`), `Type` (`Sort 1`), `Type 1` (`Sort 2`), and up;
- a `∀` or function type whose body is a proposition is a proposition (it stays); any other lives on the higher of the floor where the bound type lives and the floor of its body (it climbs).

| Question | Term |
|---|---|
| 1. `pair_with_prop` | `Nat × Prop` |
| 2. `option_type` | `Option Type` |
| 3. `nat_to_type` | `Nat → Type` |
| 4. `every_prop_or_not` | `(p : Prop) → p ∨ ¬p` |
| 5. `predicate_family` | `(α : Type) → List α → Prop` |
| 6. `forall_types_eq` | `∀ α : Type, List α = List α` |
| 7. `sort_three` | `Sort 3` |

Write each answer in `ANSWERS.toml`, between the quotes, in the form `Type 1` (a floor written with `Sort` is accepted too). You may check a guess with `#check` in a scratch file of your own, but write your prediction down first: the point is the rule, not the lookup.

File: `chapters/41-under-the-hood/exercises/01-ex1-which-floor/ANSWERS.toml`

Done when: `./prove check 41-01-ex1` prints "goal met: every answer matches the protected answers".
