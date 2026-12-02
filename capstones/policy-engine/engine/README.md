---
id: capstone-policy-engine-engine
tier: capstone
minutes: 240
lesson: 26-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Part 1: the engine's rules

An authorization engine takes a paragraph to describe, and a mistake in it is hard to see. The team's engine, `authorize`, follows three rules: deny by default, a forbid overrides every permit, and a permit that nothing forbids allows. This part proves those rules for every pack and every request, proves that the order of the policies never matters, and then shows, for three engines a team could plausibly ship instead, which rule each one breaks.

`anyMatch e r ps` asks whether some policy of the pack `ps` with effect `e` applies to the request `r`; `authorize` asks it twice, once for forbids and once for permits. `p.applies r` is a `Bool`; `p.applies r = true` is the statement that it applies. `∃ p ∈ ps, …` is read "there is a `p` in `ps` such that …" (lesson 06-03), and `ps ~ qs` is read "`ps` is a permutation of `qs`" (lesson 09-02).

File: `capstones/policy-engine/engine/Authz.lean`

## Step 1: what `anyMatch` computes

1. **`anyMatch_iff`.** `anyMatch` answers `true` exactly when the pack holds a policy with that effect that applies. Induction on the pack (lesson 08-02). In the step, unfold `anyMatch` and let `simp` use the induction hypothesis; `simp` knows how `||`, `&&` and `∈` on a `::` list read as `∨`, `∧` and `=`.

Every later proof in this file goes through this one. When you need the other direction, "no policy applies, so `anyMatch` is `false`", prove it once as a lemma in the `helpers` region: by induction, or from `anyMatch_iff` with `by_cases`.

## Step 2: the three rules

2. **`default_deny`.** No permit applies, so `anyMatch Effect.permit r ps` is `false`. Rewrite `authorize` with that, and both remaining branches are `Decision.deny`.
3. **`forbid_wins`.** You hold a forbid `p` in the pack that applies. `anyMatch_iff` turns those three facts into `anyMatch Effect.forbid r ps = true`, and `authorize` takes its first branch.
4. **`permit_allows`.** Both questions of `authorize` now have a known answer: forbids `false`, permits `true`.
5. **`authorize_congr`.** Two packs with the same members give the same decision. Show first that `anyMatch e r ps = anyMatch e r qs` for each effect `e`: if one side is `true`, `anyMatch_iff` gives a policy, which the hypothesis moves to the other pack. Then rewrite `authorize`.
6. **`authorize_perm`.** Reduce to `authorize_congr` (`apply`), so the goal becomes `p ∈ ps ↔ p ∈ qs`, and do the induction on the proof `h : ps ~ qs` (lesson 08-06): one case for each of its four rules, `nil`, `cons`, `swap` and `trans`. The `swap` case is a statement about `∨` that `grind` closes. The grader asks for the `induction` here: `grind` on its own can close the whole membership goal from `h` with the library's permutation facts, which the course has not introduced, and that skips the step this theorem practises.

## Step 3: the rules on the team's pack

Each witness applies one rule to the pack of `README.md`; the line that applies it is supplied. What is left is the rule's hypotheses, one goal each. They are about one concrete pack and one concrete request, so `decide` can check most of them, and `rfl` checks an effect. Read what each one says before you close it: the witness is your evidence that the rule's hypotheses can hold together.

7. **`allow_witness`**: Alice may read her repository. Name the permit that applies, then check that no forbid applies.
8. **`deny_witness`**: a caller with no role is denied by default.
9. **`forbid_wins_witness`**: the administrator, whom `adminAll` permits everything, still cannot delete a protected repository.
10. **`perm_witness`** and **`dup_witness`**: a merge that moved the freeze to the front, and a second copy of the freeze, change no decision.

## Step 4: what each rule rejects

A rule earns its place in a specification when some plausible wrong engine breaks it. The file has three:

| Engine | What it does | Default deny | Forbid overrides permit | Order independence |
|---|---|---|---|---|
| `permitWins` | allow when a permit applies, ignore forbids | holds | **fails** | holds |
| `openByDefault` | deny when a forbid applies, allow everything else | **fails** | holds | holds |
| `firstMatch` | the effect of the first policy that applies | holds | fails | **fails** |

You prove the bold cells and two of the "holds" cells.

11. **`permitWins_default_deny`** and **`firstMatch_default_deny`**: these wrong engines still deny by default, so default deny alone cannot catch them. For `firstMatch`, induction on the pack; in the step, take the first policy apart into its fields with `rcases q with ⟨id, _ | _, pr, ac, rs, c⟩`, which also splits its effect into the two constructors.
12. **`permitWins_killed`**, **`openByDefault_killed`** and **`firstMatch_killed`**. Each statement says "this engine does not obey the rule for every pack". Prove it as in lesson 12-04: assume the rule (`intro h`), apply it to one pack and one request where the engine breaks it (`have h1 := h …`), and derive `False`. The team's pack and requests hold a counterexample for each. When `h1` is a claim about concrete values, `revert h1` then `decide` evaluates it.

Run `./prove axioms capstones/policy-engine/engine/Authz.lean`: every theorem should list only standard axioms, and none `sorryAx`. Then `./prove check capstones/policy-engine/engine`.

## Then write it up

Fill in the part-1 blocks of `templates/STATEMENTS.md`, and the rows of `templates/DECISIONS.md` about the language. Then go on to `optimizer/README.md`.

Done when: `./prove check capstones/policy-engine/engine` prints "goal met: pass" for `Authz.lean`.
