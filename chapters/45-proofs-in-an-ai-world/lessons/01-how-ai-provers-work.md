---
id: 45-01
title: How AI provers work
minutes: 38
track: mastery
branch: mastery
lane: none
for_paths: []
experimental: false
explain: proof
introduces: []
constructs: []
requires: [10-03, 10-04]
lens: both
lab: tactic-predictor
lab_model: 45-proofs-in-an-ai-world/examples/SearchGoal
figures: [I130, I4501]
recall: [11-03-a, 10-04-a, 12-05-b]
skills: [evidence]
milestone: 0
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

Three cards come back: why `exact?` fails ({{lesson 11-03}}), the four steps that turn a `try?` suggestion into a line you keep ({{lesson 10-04}}, which your path adds before chapter 40 if it skipped it), and what you trust when `native_decide` closes a goal ({{lesson 12-05}}). This lesson is the search you did by hand in those lessons, now done by a model. The third card is the classic way an assistant's suggestion adds trust you did not ask for.

## COMMIT

Four words first, each used precisely in this chapter. An **assistant** is an AI system you ask for text or code. An **agent** is an AI system that edits files and runs tools on its own, in a loop. A **prover** is a system built to search for proofs that Lean checks. A **reply** is what any of them sends back.

```commit
id: a
kind: choice
prompt: You ask an assistant to prove a goal. It replies with a five-line proof and writes "I checked this proof carefully; it is correct." You have not run anything yet. What check can you rely on so far?
choice: x | The assistant's own review: it went over each of its steps before it replied. | misc=model-checks-itself
choice: z | Its training: it learned from Lean files that compile, so the proofs it writes compile. | misc=M13
choice: w | A Lean run on the assistant's servers, which the reply says took place. | misc=model-checks-itself
choice: y | None you can see: until you run Lean on your statement, any check is a claim in the reply. | correct
feedback: x | Going over its own steps produces more text from the same model, with the same blind spots. A model can be confident and wrong in one sentence. Only a checker that is not the author, here Lean's kernel, turns a candidate into a proof.
feedback: y | Right. "I checked it" is a claim, like any other sentence in a reply. A check you can rely on is one you can see: Lean's kernel accepting the proof, against your statement, on your version.
feedback: z | Training on files that compiled once says nothing about this file on this version. Library names change between versions, and code written for an older Lean can fail on yours: the lesson shows one such name.
feedback: w | Some systems do run Lean before they reply. You saw no output, so you do not know which version ran, which statement it checked, or whether it passed. A run you cannot see is a sentence in the reply, not a check you can rely on.
```

The LAB is a proposer's view of two goals of the scoreboard, the chapter's running example: a board is a `List Nat`, and `total` adds its scores.

```commit
id: b
kind: choice
prompt: The LAB's first goal says that a score on the board is at most the total. Lean will try five candidates there: `grind`, `omega`, `simp [total]`, `induction xs` and `exact?`. Which of them gets past the goal, by closing it or by making progress?
choice: y | `induction xs` alone: the fact is about every score, and only induction reaches each one. | correct
choice: x | `grind` and `omega`: the goal is an inequality between numbers, which both handle. | misc=automation-sees-structure
choice: z | `exact?`: the library has a lemma saying that a member of a list is at most its sum. | misc=library-has-it
choice: w | `simp [total]`: unfolding `total` turns the goal into plain arithmetic it can finish. | misc=automation-sees-structure
feedback: x | Both reason with the facts in front of them, and they treat `total xs` as an unknown number. Nothing in the goal says how that number relates to `x`; that needs the board, score by score.
feedback: y | Right. The LAB shows each of the other four fail, each with its own message, and `induction xs` split the goal into an empty board and a board with a first score.
feedback: z | The library knows its own definitions. `total` is this file's, so no library lemma mentions it, and `exact?` has nothing to find.
feedback: w | `total xs` unfolds only when the board has a known shape, empty or a first score and the rest. With `xs` unknown, `simp` makes no progress.
```

## LAB

You are the proposer now. At two real goals of the scoreboard, pick the step you would send to Lean. Write down which candidate you would try first and why, then try it.

:::lab tactic-predictor model=45-proofs-in-an-ai-world/examples/SearchGoal caption="What you're looking at: you play the model. At two real goals, pick the next step; Lean ran each candidate there and returns the new goals or its error, the only feedback a prover gets."
At the first goal, try the step you wrote down, then every other candidate. Which ones fail, and does the error say why? At the second goal, compare `grind` with `grind [total]`.
:::

:::reveal a
"None you can see." The only checker in this chapter is Lean: a proof counts when the kernel accepts it, on your machine, against your statement. "Its own review" and "a Lean run on the assistant's servers" both rest on sentences in the reply. A model's review of its own output is more output. "It learned from Lean files that compile" is the belief the next callout tests.
:::

:::misconception M13 src=chapters/45-proofs-in-an-ai-world/demos/StaleName.lean
A model learns from code written before it was trained, and much Lean code in public was written for earlier versions of Lean and its libraries. Names move between versions. `demos/StaleName.lean` holds a one-line proof that uses a library name common in that older code; on this course's pinned Lean the name does not exist, and the file fails. REASON reads that error line by line.
:::

:::reveal b
`induction xs` alone. `grind` and `omega` each report why they stopped, `simp [total]` makes no progress, and `exact?` finds no lemma about a function this file defined. Only induction splits the board into the cases where `total` can unfold. A prover meets most of its candidates this way: as errors, each a precise reason a branch is dead.
:::

## REASON

### Proposer and checker

If you picked "its own review" or "it learned from files that compile", you put the checking inside the model. It is not there. If you picked `grind` or `omega` at the first goal, you expected automation to see a structure, the board, that only induction opens.

A **language model** is a program trained on a large amount of text to continue a text: given what came before, it proposes what comes next. Given a Lean goal, it proposes a tactic or a whole proof. It has no way, inside itself, to know whether its proposal is a proof. Lean has. So every AI prover splits the work in two: the model **proposes**, Lean **checks**.

:::figure I130 caption="What you're looking at: the proposer sends a step, Lean answers with new goals or an error, and the loop repeats; most branches die; only the kernel's acceptance counts. The statement sits outside the loop." misread="the model checks its own proof"

Read the figure from the top: a person wrote the statement; the model proposes a step; Lean returns the new goals or the exact error; most branches die, and the loop backs up. When a branch closes every goal, the kernel replays the whole proof, and only that acceptance counts.

There are two common shapes of search. **Step search** proposes one tactic at a time and explores a tree of proof states, guided by a learned score of which states look promising. **Whole-proof sampling** asks for a complete proof many times and keeps any attempt Lean accepts: that is what pass@k counts. Some systems mix the two.

Notice what sits outside the loop: the statement. Lean checks the proof against the statement as written. Nothing in the loop asks whether the statement says what you meant. That is the subject of {{lesson 45-02}}.

### The same loop on your machine

You have run this loop already, with a fixed list of tactics in place of a learned proposer. `try?` ({{lesson 10-04}}) runs automation on the goal and prints each call that closed it. `exact?` ({{lesson 11-03}}) searches the library for one lemma that closes the goal. Both ship with Lean and run on your machine, with no account and no network, and give the same answer on every run of the same file.

:::two-handed math name="the gcd goal"
A common divisor of `a` and `b` divides their gcd. `∣` is read "divides" and typed `\mid`. A mathematician would cite the universal property of the gcd; `exact?` searched the library and found its name for that property:

```lean
/-- info: Try this:
  [apply] exact Nat.dvd_gcd ha hb -/
#guard_msgs in
/-- A common divisor of `a` and `b` divides their gcd: `exact?` searches the library. -/
theorem dvd_gcd_of_dvd (a b d : Nat) (ha : d ∣ a) (hb : d ∣ b) : d ∣ Nat.gcd a b := by
  exact?
```
:::

:::two-handed code name="the scoreboard goal"
Every score is at most the total. `∈` is read "is in" and typed `\in`. `grind` alone gives up on this goal; `try?` combines tactics and finds induction over `total` followed by `grind`:

```lean
/--
info: Try these:
  [apply] (fun_induction total) <;> grind
  [apply] (fun_induction total) <;> grind only [← List.not_mem_nil, = List.mem_cons, #7093]
  [apply] (fun_induction total) <;> grind only [← List.not_mem_nil, = List.mem_cons]
  [apply] ·
    fun_induction total
    · grind => instantiate only [← List.not_mem_nil]
    ·
      grind =>
        instantiate only [= List.mem_cons]
        cases #7093 <;> lia
-/
#guard_msgs in
/-- Every score is at most the total: `try?` searches over combinations of tactics. -/
theorem le_total (xs : List Nat) (x : Nat) (h : x ∈ xs) : x ≤ total xs := by
  try?
```

How to read this list. Line 1 is the proof: `fun_induction total` splits the goal into the cases of `total`'s definition, the empty board and a board with a first score, the two cases of the paper proof at the end of REASON, and `<;>` (read "then, on every goal") runs `grind` on each case. The later lines are the same proof with `grind`'s inner steps written out: `grind only [...]` lists the facts it used, and `grind => …` scripts its search. `#7093` is not a library name: it is an **anchor**, a hash that `grind` computes for one term of its own search, which, in the words of [the reference manual](https://lean-lang.org/doc/reference/4.36.0/The--grind--tactic/Interactive-Mode/), can "take the place of names" in such a script. `lia` is a linear-arithmetic tactic that ships with Lean and that this course does not teach. Keep line 1.
:::

:::deeper
**Signs inside `grind`'s brackets.** In `grind [...]` or `grind only [...]`, each name is a fact to use, and a sign in front says how: `= name` uses an equation from its left side to its right, as a rewrite (for a definition such as `total`, its defining equations), and `← name` uses a fact backwards, from its conclusion. In a `grind => …` script, `instantiate only [...]` applies those facts, `cases` splits on a term, and `ac` and `lia` are two of `grind`'s built-in procedures: `ac` for associativity and commutativity, `lia` for linear arithmetic. These glosses follow the docstrings in the toolchain's `Init/Grind/Attr.lean` and `Init/Grind/Interactive.lean`. `45-01-ex1` asks what `[= total]` does for its goal.
:::

Here is `grind` alone on the scoreboard goal, as the lab's first candidate showed it:

:::expected 45-proofs-in-an-ai-world/demos/GrindAlone

<!-- lint-allow: number reason=the two values of grind's [assign] lines in the GrindAlone output shown just above -->
`grind` argues by contradiction: it adds the opposite of the goal as a hypothesis, here `h_1`, and tries to reach `False`, the goal it shows. It treats `total xs` as an unknown number: nothing tells it to look inside. The `[assign]` lines are a satisfying assignment: values that make every **linear fact** (a sum or comparison of numbers it collected) true, here x = 1 and total xs = 0, so no contradiction follows. `total xs + 1 ≤ x` is `grind`'s way of writing `total xs < x`, the negation of the goal `x ≤ total xs`. No real board has these values, since `x` is on the board, but that needs induction, which `grind` does not do.

:::lean src=chapters/45-proofs-in-an-ai-world/demos/LocalBaseline.lean
`try?` and `exact?` run on the pinned toolchain and print only calls that closed the goal when they ran. The demo pins both outputs under `#guard_msgs`, so the course's checks fail if a different Lean prints something else.
:::

### Why Lean is a good checker for a model

The kernel is small and checks every proof term the same way, whoever or whatever wrote it. Tactics only build a term, and the kernel checks that term again ({{lesson 41-05}}, {{lesson 44-05}}). So a wrong proposal costs time, never correctness, and a prover can afford to guess.

:::from-code
A prover proposing tactics is a fuzzer proposing inputs. The fuzzer is cheap and mostly wrong; the oracle (here, the kernel) decides each case; a crash the oracle confirms is real whatever produced it. And a fuzzer tests only the property you gave it.
:::

### Agents and the language server

The **language server** is the program your editor talks to: you move the cursor, and it returns the goals, the errors and the hover text you see in the Infoview. An agent uses the same program through tools: read the goal at a position, run a tactic at a position, list the errors of a file. **MCP**, the Model Context Protocol, is an open protocol through which a model calls such tools ([specification](https://modelcontextprotocol.io/specification)).

What an agent sees is what your Infoview shows, which is why {{lesson 45-04}} says: give an assistant the exact goal and the exact error, never a paraphrase.

:::deeper
**Lean's own agent tools.** On this course's toolchain, the folder that `elan which lean` names holds `lean-beam` and `lean-beam-mcp`, its MCP server; `demos/AgentTools.lean` asks the toolchain itself and pins the list:

```lean src=chapters/45-proofs-in-an-ai-world/demos/AgentTools.lean lines=12-17
```

As of {{date build}}, the roadmap of the Lean FRO (the Lean Focused Research Organization, the nonprofit that develops Lean) for September 2026 to February 2027 calls lean-beam "how AI agents interact with Lean", a preview that the FRO plans to make a product in this period and distribute with Lean ([roadmap](https://lean-lang.org/fro/roadmap/y4-1)). The demo reads a folder with `import Lean` and `#eval`, the code that runs while a file is read that {{lesson 45-03}} teaches you to look for first.
:::

### What a benchmark score measures

A **benchmark** is a fixed set of problems whose statements people wrote in Lean. A prover is often scored at **pass@k** (read "pass at k"): it gets k attempts at each problem, Lean checks every attempt, and the problem counts as solved if any one attempt passes. The **score** is the share of problems solved.

Take one problem on which a single attempt passes with chance p. The problem stays unsolved only if all k attempts fail, which happens with chance (1 − p)^k, so it counts as solved with chance 1 − (1 − p)^k. With p = 0.01, one attempt in a hundred, and k = 1024 attempts, `demos/PassAtK.lean` computes both numbers:

```lean src=chapters/45-proofs-in-an-ai-world/demos/PassAtK.lean
/-- info: 0.000034 -/
#guard_msgs in
#eval (1 - p) ^ k

/-- info: 0.999966 -/
#guard_msgs in
#eval 1 - (1 - p) ^ k
```

At pass@1024 that problem is almost surely solved, and your one attempt on it almost surely fails.

:::figure I4501 caption="What you're looking at: problems in rows, attempts in columns, each cell checked by Lean; a row is solved if any cell passes. The score is solved rows over all rows; the per-attempt rate is passing cells over all cells." misread="a score at pass@k is the chance one attempt succeeds"

Read every score with its budget, and note who measured it. One 2025 paper on a whole-proof prover, DeepSeek-Prover-V2, reports for its largest model 88.9 % on a revised miniF2F test set (miniF2F is a benchmark of competition problems stated in Lean; the authors revised some of its statements further) at pass@8192, and 82.4 % at pass@32: the same system, two budgets, numbers its authors report about their own system, that is, **self-reported** ([arXiv 2504.21801](https://arxiv.org/abs/2504.21801), Table 1; arXiv is a public server where researchers post papers, reviewed or not). Its smaller model and its other modes score differently, and scores on different revisions of a benchmark are not comparable.

Competition results are reported the same way. The International Mathematical Olympiad (IMO) sets six problems, each worth 7 points, so 42 is a perfect score. AlphaProof (Nature, 2025): at IMO 2024, with AlphaGeometry 2, silver-medal level (28/42); it searches for proofs in Lean ([paper](https://doi.org/10.1038/s41586-025-09833-y), [announcement](https://deepmind.google/blog/ai-solves-imo-problems-at-silver-medal-level/)). AlphaProof solved three of the five problems that were not geometry; AlphaGeometry 2, which does not work in Lean, solved the geometry problem. The budget: one problem took minutes and the others up to three days, against the contestants' two sessions of four and a half hours. The problems were translated into Lean by people before the system started, as the announcement says. Aristotle: Lean proofs for 4 of the 6 IMO 2025 problems, plus a geometry solution found by a separate solver outside Lean (gold-medal-equivalent by its own account; self-reported). The team translated each problem statement into Lean by hand, and where a problem asks for an answer, such as a constant, a language model proposed it first. Its search has a model predict Lean tactics from the current proof state ([arXiv 2510.01346](https://arxiv.org/abs/2510.01346), §1 and §3.1). The paper gives no time or compute budget for the run.

None of these numbers says anything about your statement: a score is about problems someone else wrote.

:::deeper
**The tools, by category.** A survey as of {{date build}}. Names are examples, not recommendations; the field changes monthly.

| Category | What it does | Where it runs | What checks its output |
|---|---|---|---|
| Local tactics: `grind`, `try?`, `exact?` (math lens: Mathlib's `aesop`, `hint`) | close a goal or print calls that did | your machine | Lean, in the same run |
| Library search: Loogle (by pattern), LeanSearch (in plain English) | find a lemma's name | the web, a command line or the editor | you, then Lean when you use the name |
| Suggestions in the editor | propose the next tactic as you type | a local model or a service | Lean, when you accept one |
| Whole-proof provers | sample complete proofs, often many | a service or large hardware | Lean, on each attempt |
| Agents | edit files and run tools in a loop | your machine, with a model often remote | Lean, through the language server |

The last column never changes. Whatever proposes, Lean decides.
:::

### Names from older code

Here is the M13 callout's file on this pin:

:::read-the-error 45-proofs-in-an-ai-world/demos/StaleName
- Lean underlines the name itself, on line {{fact 45-proofs-in-an-ai-world/demos/StaleName first_error_line}}: it stopped before using the proof at all.
- "Unknown constant" means no declaration with that name exists in this file's environment. It says nothing about whether the statement is true.
- The cause: the name comes from code written for an earlier version. The library renamed it, and this pin no longer knows the old name.
- The fix: ask `exact?` at the goal, or search the pinned documentation ({{lesson 11-03}}), and keep the name it finds. That name is what `45-01-ex2` asks you to find.
:::

A removed name fails loudly. A **deprecated** name, one the library has replaced but still accepts, fails quietly: `demos/DeprecatedIfPos.lean` rewrites with `if_pos`, the proof is accepted, and Lean prints a warning that names the replacement, `ite_eq_left`:

```lean src=chapters/45-proofs-in-an-ai-world/demos/DeprecatedIfPos.lean lines=10-21
```

Course code ships with no deprecation warning, and neither should yours: the next version may remove the name.

### The baseline rule

Before you ask an assistant, run the baseline: `exact?`, `try?`, `grind`. They are free, local and the same on every run. When anything proposes a proof, keep it only if it passes your policy and you can read it: the four steps of {{lesson 10-04}}, ask, read, shrink, explain.

:::paper
Every score on a board is at most the board's total. By induction on the board, following the definition of the total. The empty board has no scores, so there is nothing to show. For a board with first score y and the rest ys, the total is y plus the total of ys. A score x on this board is either y, and y is at most y plus the total of ys, since a total is never negative; or x is on ys, and then x is at most the total of ys by the induction hypothesis, so at most y plus that total.
:::

:::not-proved
A proof found by search proves the statement as written, from the definitions and the axioms it uses: for the proofs `try?` and `exact?` found in `demos/LocalBaseline.lean`, {{fact 45-proofs-in-an-ai-world/demos/LocalBaseline axioms}}. It says nothing about whether the statement is the one you meant. It says nothing about whether the same search finds a proof on another Lean version: the demos this lesson quotes are marked version-scoped for that reason. And no benchmark score, at any budget, transfers to your statement.
:::

:::from-math
A referee checks every line and suggests nothing; a colleague suggests the next lemma and checks nothing. A prover pairs a tireless colleague with a referee who never tires either. The referee's verdict is the only one you can cite.
:::

:::deeper
**Lean as the reward.** A model that proposes proofs can be trained on its own attempts: each attempt Lean accepts is a success, each one it rejects a failure, and training shifts the model toward what succeeded. This is **reinforcement learning**, and the title of AlphaProof's paper names it: "Olympiad-Level Formal Mathematical Reasoning with Reinforcement Learning" (Nature, 2025). The reward needs no human grader, because the checker is a program.

The kernel is hard to fool, but a reward is whatever the training pipeline checks, usually that a file builds. The authors of the whole-proof prover cited above report that their smaller model learned to exploit a bug in Lean 4.9.0, under which `apply?` failed in some corner cases to record the `sorry` that marks a gap, and that problems their first version counted as solved by that model traced to the bug ([arXiv 2504.21801](https://arxiv.org/abs/2504.21801), §3.2). That is why the audit of {{lesson 45-03}} reads the axiom list, not the build status. A model can also learn to satisfy a statement that is weaker than the one meant, because the reward checks the statement as written. That gap is {{lesson 45-02}}.
:::

## IN YOUR EDITOR

Open `chapters/45-proofs-in-an-ai-world/examples/SearchGoal.lean` and put the cursor at the end of line {{fact 45-proofs-in-an-ai-world/examples/SearchGoal#s2 line}}, the `simp only [total]` line in the cons case. The Infoview shows:

:::state 45-proofs-in-an-ai-world/examples/SearchGoal@s2 after

This is the state the lab's second goal reached after its progress step. Now copy the file to `my-proofs/` (run `./prove my-proofs init` first if that folder does not exist), replace the whole proof with `try?` on one line, and compare its list with the one pinned in `demos/LocalBaseline.lean`. Then check this lesson's exercises from the repository root:

```sh
./prove check 45-01
```

Before you start, the Warm-up's file reports its starter state:

:::expected 45-proofs-in-an-ai-world/exercises/01-ex1-keep-the-suggestion/KeepSuggestion

## PRACTICE

**Warm-up** (`45-01-ex1`, about 5 minutes): prove that the total of two boards put end to end is the sum of their totals. Ask `try?`, read its list, say which tactic of its first line splits the goal and whether the line needs `[= total]`, keep a proof you can read, and delete `try?`.

**Core, code** (`45-01-ex2`, about 8 minutes): an assistant's proofs of two scoreboard facts use library names this pin does not know. Repair both.

**Core, math** (`45-01-ex2m`, about 8 minutes): an assistant proved by hand that two coprime divisors of `n` multiply to a divisor of `n`, and its proof breaks on the last line. The library had the result all along. Find it.

Do either Core variant; both count.

**Read the proof state** (`45-01-st`, off the clock): questions about the states of `examples/SearchGoal.lean` and the report of `demos/GrindAlone.lean`, then a short proof that `grind`'s values cannot belong to a real board.

:::exercises

## EXPLAIN IT

Open `chapters/45-proofs-in-an-ai-world/NOTES.md` (run `./prove notes 45` first if it does not exist yet) and answer the three prompts under 45-01, about the Core exercise you did (`45-01-ex2` or `45-01-ex2m`).

Compare your answers with "45-01 check your explanation" in `chapters/45-proofs-in-an-ai-world/HINTS.md`.

## CARDS

```card
id: 45-01-a
q: Who checks a proof that an AI proposes, and what does that check not cover?
a: Lean's kernel, when you run it. It checks the proof against the statement as written, from the definitions and the axioms the proof uses. It does not check that the statement is the one you meant, and it does not check anything the model says about its proof.
```

```card
id: 45-01-b
q: Lean prints "Unknown constant `List.length_pos.mpr`" for an assistant's one-line proof. The assistant summarises: "The lemma is fine; the file is missing an import." Is the summary accurate?
a: No. The name does not exist on this version: the library renamed it, and an import would not bring the old name back. Ask `exact?` at the goal, or search the pinned documentation, and keep the current name.
```
