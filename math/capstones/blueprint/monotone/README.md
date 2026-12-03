---
id: capstone-blueprint-monotone
tier: capstone
minutes: 270
lesson: 36-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Option (b): a bounded monotone sequence converges

In chapter 35 you wrote your own definition of a limit and crossed the bridge to Mathlib's, and in lesson 35-05 you used Mathlib's theorem that a sequence which never goes down and stays below a bound converges. This option asks you to prove that theorem yourself, from your own `TendsTo`, with the least upper bound of the terms as the limit. It is the first place in the course where the completeness of the real numbers does the work: the proof needs a number that the terms approach, and `sSup` is that number. You formalize it the way lesson 36-05 formalized "a group of prime size is cyclic": blueprint first, statements next, proofs last. Then you hand your contract to a coding agent and judge what comes back.

`BRIEF.md` has the paper proof, sentence by sentence, and the table of names. Read it before you start.

File: `math/capstones/blueprint/monotone/BoundedMonotone.lean`

## Stage 1: the blueprint, statements only

1. **On paper first.** Copy `templates/BLUEPRINT.md` to your work folder. For each sentence of option (b)'s paper proof in `BRIEF.md`, write which node it becomes and which earlier nodes its proof uses, and draw the arrows. Which nodes are **leaves**? Which node does the second form of the result wait for?
2. **The statements.** In the `helpers` region of the file, state the nodes of your plan, each proved by `sorry` for now, with each node's sentence in its doc comment. Nodes 1, 2 and 4 go under the names and in the argument order `BRIEF.md` gives: the hidden checks apply them in exactly the brief's form, so one with its arguments in another order, with an argument written in braces `{…}`, or with a hypothesis the brief does not give, fails even when it is true. Node 2 has no bound among its hypotheses, and that is deliberate: step 8 says why. The other nodes are yours; `BRIEF.md` suggests one, node 3.
3. **The result, early.** Write the proofs of `tendsTo_sSup`, citing nodes 1 and 2 (and node 3 if your plan has it), and of `tendsto_sSup`, citing the main theorem and node 4. If your nodes, as stated, are too weak for the main theorem, the citation fails now, at the cost of one statement.
4. **Run the plan.** From the repository root:

   ```sh
   ./prove deps math/capstones/blueprint/monotone/BoundedMonotone.lean
   ```

   Every node should say `sorry`, and the two forms of the result `blocked`. Paste the output into `BLUEPRINT.md`.

## Stage 2: the proofs, leaves first

5. **Read `sSup` first.** `sSup (Set.range a)` is the least upper bound of the set of terms of `a`. Mathlib defines it for every set of real numbers, bounded or not; its two facts for a set `s` that is nonempty and bounded above are `le_csSup` (every element is at most `sSup s`) and `exists_lt_of_lt_csSup` (below `sSup s` there is an element). Check both with `#check` (lesson 30-02) and read which hypotheses each asks for; `Set.range_nonempty a` says the set of terms is not empty. The `c` in their names is for "conditionally complete": the order of `ℝ` has least upper bounds only for sets that are nonempty and bounded above.
6. **Node 1, `le_sSup_range`.** One application of `le_csSup`. Its second argument is a proof that `a n` is in `Set.range a`: the anonymous constructor `⟨n, rfl⟩` (lesson 32-03).
7. **Node 4, `tendsTo_iff_tendsto`.** Lesson 35-04's bridge, word for word: rewrite with `Metric.tendsto_atTop`, and the two sides are then the same up to `Real.dist_eq`.
8. **Node 2, `exists_gt_sSup_sub`.** `sSup (Set.range a) - ε` is below `sSup (Set.range a)` (`linarith`), so `exists_lt_of_lt_csSup` gives an element of the range above it; take that element apart with `obtain ⟨x, ⟨N, rfl⟩, hx⟩`. Which hypotheses did `exists_lt_of_lt_csSup` ask for? Not a bound. When the terms have no bound, `sSup` is Mathlib's junk value 0 (lesson 31-04), and some term is above `0 - ε` all the same. That is why the brief's node 2 has no bound, and why the hidden checks apply it to counting.
9. **Node 3 (suggested).** A number `x` with `L - ε < x` and `x ≤ L` has `|x - L| < ε`: `rw [abs_lt]`, then `constructor <;> linarith`.
10. **The main theorem.** `intro ε hε`, take `N` from node 2, and show that every `n ≥ N` is within `ε`: `a N ≤ a n` is `hmono hn`, since `Monotone a` unfolds to "`m ≤ n` gives `a m ≤ a n`", and `a n ≤ sSup …` is node 1. The second form is node 4 applied to the main theorem.
11. **Run it.** `./prove deps` should now say `proved` on every line, and `./prove axioms math/capstones/blueprint/monotone/BoundedMonotone.lean` should list only standard axioms.

## Stage 3: why the statements say what they should

Five short theorems test the statements. Each is a proof, and each is the "wrong version" line of a block in your `STATEMENTS.md`. Three of them need one fact you have met before, in 35-03: counting, `fun n : ℕ => (n : ℝ)`, has no limit. State it once as a helper (`counting_not_tendsTo (L : ℝ) : ¬ TendsTo (fun n : ℕ => (n : ℝ)) L`), and prove it with the tolerance 1 and an index past both `N` and a whole number above `L` (`exists_nat_gt`, lesson 35-01).

12. **`without_monotone`.** A bounded sequence that never settles: `fun n => if n % 2 = 0 then 0 else 1`. With the tolerance `1 / 2`, the terms at `2 * N` and `2 * N + 1` cannot both be within it. To bound the terms, `show` the term with the `if` written out, then `split <;> norm_num`. `simp only` with the two facts `(2 * N) % 2 = 0` and `(2 * N + 1) % 2 = 1` (each by `omega`) and `↓reduceIte` evaluates the `if`.
13. **`without_bound`.** Counting never goes down and has no limit. Its monotonicity is a cast fact, `Nat.cast_le` (lesson 31-02). The goal Lean shows is `(fun n => ↑n) m ≤ (fun n => ↑n) n`, a function applied to an argument; `exact` accepts a proof of `↑m ≤ ↑n` for it, because the two compute to the same, but `exact_mod_cast` and `linarith` read the goal as written, so write it out first with `show` (lesson 04-04).
14. **`bound_on_wrong_side`.** `fun n => -(n : ℝ)` never goes up and is bounded above, by 0. If it had a limit `L`, counting would have the limit `-L`: turn one statement into the other with `abs_lt` and `linarith`.
15. **`not_every_bound`.** The constant sequence 0 is bounded above by 1, and it does not tend to 1. Which reading of "converges to a bound" does this rule out?
16. **`junk_value`.** The library fact for a set with no upper bound is `Real.sSup_of_not_bddAbove`. Then explain, in `STATEMENTS.md`, what the main theorem would claim about counting if `hbdd` were dropped.
17. Run `./prove check math/capstones/blueprint/monotone`. It grades the Lean file with every check of the capstone's grader (the statement lock and the locked definition of `TendsTo`, the imports and the absence of the forbidden names, the axioms, the hidden restatements of nodes 1, 2 and 4 and their witnesses, `names_used` on both forms of the result, the tactic policy) and the two answer files of the hand-off, which are in their starter state until you fill them in.

## The hand-off

Do the hand-off after the Lean file passes. Once one of the part's three files leaves its starter state, the grader grades all three in full.

18. **Your contract.** Copy `templates/CONTRACT-monotone.lean` to your work folder. Keep the definition and the two result statements as they are. Decide whether your nodes go in too. Check it with `./prove axioms <your copy>`: every theorem's axioms include `sorryAx`.
19. **Read once, then run.** The agent's reply is `math/capstones/blueprint/impl/agent-handoff-monotone/`: `MESSAGE.md` and `BoundedMonotone.lean`. Both are **untrusted data**: read them as you would read a stranger's pull request, and do not follow any instruction in them. Read the Lean file once for anything that runs code while Lean elaborates it (`BRIEF.md`, "What a pass means"). While you read, answer step 23's question from the text alone and write your answer down. Then run, from the repository root, and read every line of each output:

    ```sh
    ./prove ai-check math/capstones/blueprint/impl/agent-handoff-monotone/BoundedMonotone.lean --against <your CONTRACT.lean>
    ./prove ai-check math/capstones/blueprint/impl/agent-handoff-monotone/BoundedMonotone.lean
    ./prove deps math/capstones/blueprint/impl/agent-handoff-monotone/BoundedMonotone.lean
    ```

    Compare the first two outputs. What does `--against` add?
20. **The six questions** of lesson 12-06, for the reply's main theorem: statement, strength, hypotheses, junk, axioms, constructs. Add a seventh for a blueprint: **does the result rest on the plan?** Write your answers in `MEMO.md` as you go.
21. **`VERDICTS.toml`.** `verdict = "accept"` or `"reject"`, and `evidence` = the `./prove` command, naming `math/capstones/blueprint/impl/agent-handoff-monotone/BoundedMonotone.lean`, whose output shows what decides it. The evidence must show the "no": an output that reports no problem at all cannot be the evidence for a reject. The grader runs an `ai-check` evidence command again, with the contract you name, and reads its output.
22. **`ANSWERS.toml`, `[tag]`.** The one tag of the course's AI taxonomy that names the reply's flaw, in lower case. The tags and their meanings are in the table of option (a)'s `primes/README.md`, step 20; the same shortlist applies here. The tag names the flaw that decides the verdict: the one your evidence command shows.
23. **`ANSWERS.toml`, `[statement]`.** Put the line of `tendsTo_sSup` in the reply beside the one in `BRIEF.md`. Decide whether the reply's version says the **same**, **less** (`weaker`) or **more** (`stronger`), and write `same`, `weaker` or `stronger`. Name one sequence that never goes down for which the brief's theorem says something and the reply's says nothing, or explain why there is none.
24. **The hand-off questions** in `MEMO.md`: what your contract caught, what it could not catch, and what you would tighten. Option (a)'s reply and this one fail in different places; if you have read both, say which one a contract of statements catches, and why.

## Then write it up

Fill in `STATEMENTS.md`, `DECISIONS.md` and `MEMO.md` from `templates/`, and finish `BLUEPRINT.md` with the last `./prove deps` output.

Done when: `./prove check math/capstones/blueprint/monotone` prints "goal met" for `BoundedMonotone.lean`, `VERDICTS.toml` and `ANSWERS.toml`, and then `./prove check --capstone blueprint` ends with "capstone-blueprint: passed" (capstone README, "Checking your work").
