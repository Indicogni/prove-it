<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Decisions

Every formal statement rests on choices made before any proof: what a value is, what happens on bad input, what a definition measures. Name each choice, give the reason, and give one alternative you did not take. Then say, as precisely as you can, what your theorems do **not** say. The `RUBRIC.md` skills this file shows: **abstraction**, **adversarial-inputs**, and part of **evidence**.

## Modelling choices

The first five rows are the choices you inherit (`BRIEF.md`, "The modelling choices you inherit"); defend or criticise each. Add your own below them.

| Choice | Why | An alternative, and what it would change |
|---|---|---|
| A missing field reads as 0 | | |
| Numbers are `Int`, with no bound | | |
| No division | | |
| `select` computes both branches before it chooses | | |
| The list machine `exec` is the reference; the array machine `run` is proved to refine it; its release candidate `runV2` is tested | | |
| your `abs`: the array stack's last element is the list stack's first | | |
| `compile_correct` names the whole stack `stk`, not only its top | | |
| `spec` is stated over a pair `Env × Expr` | | |
| what `isFolded` counts as foldable | | |
| `size` counts nodes | | |
| … | | |

## Edge cases

For each input where something could go wrong, write what your statements say there and whether that is what a shop would want (lesson 12-03).

| Input | What the statements say there | Meant? |
|---|---|---|
| a stack with too few values for an instruction | | |
| a rule that reads a field the request does not carry | | |
| a comparison of two equal values | | |
| a value beyond what 64 bits hold | | |
| a comparison whose two branches are the same rule | | |
| | | |

## Not proved

What your theorems leave open. Be specific: name the property, and say why it matters or why it does not. Some places to look: `run_refines` is about the Lean definition of `run`, not about the program the compiler builds from it, and whether the compiled program behaves like the Lean definitions; what a proof of `runV2` would take (chapter 25 and lesson 23-02), and why the team tests it instead; what `runV2`'s 64-bit numbers change and whether `eval` or `runV2` is the one a shop should want; how long `optimize` and `compile` take; whether the shop's rules themselves are right; anything the kernel and `./prove` are trusted for.

-
-
-
