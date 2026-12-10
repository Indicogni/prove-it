---
id: 45-04
title: Proving with an assistant
minutes: 40
track: mastery
branch: mastery
lane: none
for_paths: []
experimental: false
explain: proof
introduces: []
constructs: []
requires: []
lens: both
lab: blueprint-viewer
lab_model: 45-proofs-in-an-ai-world-TopScore
figures: [I94, I159, I4504]
recall: [45-02-b, 12-05-a, 12-02-b]
skills: [acceptance, evidence]
milestone: 0
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

Three cards come back first. From {{lesson 45-02}}: the clause that kills the total, "for a board with at least one score, `best xs ∈ xs`". Today it is one of your statements, and an assistant proves it. From {{lesson 12-05}}: the trust ladder, the checks from a green build up to the sandbox. Today you add one question to it: where does the code in a file run? From {{lesson 12-02}}: what the unused-variable warning says about a proof. Today the same check appears as one line of `./prove ai-check`, and you will read it there.

## COMMIT

This lesson is about working with an **assistant**: an AI system you ask for text or code. When it edits files and runs tools by itself, in a loop, it is an **agent**. Both write proofs that Lean then checks. Neither owns your statements.

The way to give one a task is a **skeleton**: a Lean file in which you have written every definition and every statement, and left the proofs as `sorry`. Around each `sorry` you put a **GAP region**, the `-- >>> GAP` and `-- <<< GAP` comment lines that every exercise of this course uses, so that both of you can see which lines are the assistant's to change.

Here is the skeleton of the scoreboard from {{lesson 45-02}}. A board is a list of scores, `List Nat`. The top score `best` is your definition, complete:

```lean src=chapters/45-proofs-in-an-ai-world/examples/TopScorePlan.lean
/-- The top score on the board: the largest score, 0 for an empty board. -/
def best : List Nat → Nat
  | [] => 0
  | x :: xs => if best xs ≤ x then x else best xs
```

The statements say what it must satisfy, each with `sorry` as its proof:

```lean src=chapters/45-proofs-in-an-ai-world/examples/TopScorePlan.lean lines=16-31
```

```commit
id: a
kind: choice
prompt: You give an assistant your skeleton: statements with sorry bodies, inside GAP regions. It returns every proof filled, plus one changed line outside the regions: the definition of best, "simplified so the lemmas go through". Its file builds with no warning. Do you accept?
choice: y | No: the definition is part of what the statements say; changing it changes what was proved. | correct
choice: x | Yes: no statement changed, and the file builds. | misc=outside-edits-harmless
choice: z | Yes, and restore the old definition in a later change. | misc=outside-edits-harmless
choice: w | Only if ai-check reports no problem on the statement lock. | misc=theorem-line-is-the-meaning
feedback: x | Every statement mentions `best`. Each one says something about the function that `best` names, and the reply named a different function. Its proofs are about the new one.
feedback: y | Right. A statement is its text plus the definitions it uses. The reveal shows the check that compares definitions, and the line it prints.
feedback: z | The proofs were made for the new definition. Put the old one back and every proof that relied on the new one has to be redone; REASON shows Lean's error when you try.
feedback: w | The statement lock compares each theorem's statement, and here no theorem line moved, so it passes. The line that reports the change is a different one: definition-bodies.
```

The second prediction is about the LAB, which shows the skeleton as a graph. A **node** is one declaration of the file: a definition or a theorem; each card in the lab is one node. An **edge** from one node to another says that the first one's statement or proof uses the second. Each theorem node has a status:

- **sorry**: the word `sorry` is written in its own proof;
- **blocked**: no `sorry` of its own, but it uses a node that has one, so it is not finished either;
- **proved**: nothing it uses, directly or through other nodes, has a `sorry`.

A definition is marked **defined**.

```commit
id: b
kind: number
prompt: At the LAB's second stage, `le_best` and `best_le` are proved, `best_mem` still has `sorry` as its proof, and `best_is_max` has a complete proof of its own that cites `best_mem` and `le_best`. How many declarations still depend on a `sorry`, counting `best_mem` itself?
answer: {{fact 45-proofs-in-an-ai-world/examples/TopScoreHalf sorries}}
band: exact | Right: `best_mem`, whose proof says `sorry`, and `best_is_max`, which uses it and is blocked.
band: low | Too few. Even with no other node involved, `best_mem` itself still says `sorry`. | misc=sorry-only-where-written
band: high | Too many. `le_best` and `best_le` are proved without `best_mem`, and a definition has no proof to depend on anything. | misc=sorry-only-where-written
band: other | If you said one, you counted only the node with `sorry` written in it: a theorem that uses it is not finished either, and its axiom list shows the `sorry`. If you said three, you counted `best_le`, whose proof does not use `best_mem`. | misc=sorry-only-where-written
```

## LAB

:::lab blueprint-viewer model=45-proofs-in-an-ai-world-TopScore caption="What you're looking at: one development at three stages: statements first with every proof sorry, then the main theorem proved from its lemmas beside two leaves, then the last leaf; the sorry count falls and no statement moves."
Step through the three stages. Before each step, predict which nodes still say sorry, and whether the main theorem's node is proved, sorry or blocked. Choose a node to see its statement and what it uses.
:::

The same data comes from a command, `./prove deps`, run on each stage file from the repository root:

```sh
./prove deps chapters/45-proofs-in-an-ai-world/examples/TopScorePlan.lean
./prove deps chapters/45-proofs-in-an-ai-world/examples/TopScoreHalf.lean
./prove deps chapters/45-proofs-in-an-ai-world/examples/TopScore.lean
```

The number of declarations that still depend on a `sorry` falls from {{fact 45-proofs-in-an-ai-world/examples/TopScorePlan sorries}} to {{fact 45-proofs-in-an-ai-world/examples/TopScoreHalf sorries}} to {{fact 45-proofs-in-an-ai-world/examples/TopScore sorries}}. Two things never change. No statement moves between the stages. And at every stage, every theorem has an edge to `best`, even at the first, where no proof cites anything: the statements themselves use it.

:::reveal a
No. The reply is `exercises/04-ex2-the-reply-that-edited-outside/audit/TopScoreReply.lean`, a canned fixture. Its definition of `best`:

```lean src=chapters/45-proofs-in-an-ai-world/exercises/04-ex2-the-reply-that-edited-outside/audit/TopScoreReply.lean
def best (xs : List Nat) : Nat := xs.foldr max 0
```

`xs.foldr max 0` starts from 0 at the right end of the board and takes the larger of the running value and each score in turn. `demos/FoldTrace.lean` runs it on `[3, 7, 5]`, whole and written out:

```lean src=chapters/45-proofs-in-an-ai-world/demos/FoldTrace.lean lines=10-16
```

Run against the skeleton it answers, `./prove ai-check` prints:

{{output 45-proofs-in-an-ai-world/exercises/04-ex2-the-reply-that-edited-outside/audit/TopScoreReply.aicheck}}

`statement-lock` is in the `passed:` line: no theorem line moved. So is `hypotheses-used`, the unused-variable check of {{lesson 12-02}} run on every theorem: each hypothesis is used by its proof. `definition-bodies` is the problem: the reply's `best` is not yours, and the statements use it. The reply's theorems are about its function. Whether that function agrees with yours on every board is a new question, and the reply does not prove the answer.
:::

:::reveal b
{{fact 45-proofs-in-an-ai-world/examples/TopScoreHalf sorries}}: `best_mem`, whose own proof says `sorry`, and `best_is_max`, which has no `sorry` of its own and is blocked because it uses `best_mem`. A `sorry` reaches everything that depends on it, which is why the axiom list of `best_is_max` would show it too.
:::

## REASON

If you accepted the reply because no statement changed, you read a statement as its text alone. If you counted one declaration at the second stage, you looked only where `sorry` is written. Both mistakes are about what sits outside the place you are looking at.

### Who owns what

:::figure I94 caption="What you're looking at: you own the statements and checks, locked; the agent writes bodies and proofs; an audit gate you run compares the reply with the contract; an agent that edits a statement or check has failed." misread="the agent may edit the statements"

This picture is a revisit from the end of your branch, {{lesson 26-05}} (or {{lesson 36-05}} on the math path). You own the **statements**: the definitions they use, the theorem statements, the witnesses, and the checks. The assistant owns the **proofs**, only inside the regions you give it. Between the two sits an **audit gate** that you run, never the assistant: `./prove ai-check --against`, `./prove axioms`, your witnesses and kills. The file you hand over is the **contract**; what comes back is the **reply**.

### Skeleton first

:::figure I159 caption="What you're looking at: a skeleton before any leaf is proved: every statement locked by you, the main theorem's proof citing the lemmas it needs and blocked until they are proved, and dotted proof bodies, all the assistant fills." misread="the assistant may change the statements"

A skeleton is built in four steps, here with the scoreboard.

1. **State the main theorem.** `best_is_max`: on a board with a score, the top score is one of the scores, and every score is at most it.
2. **State the lemmas it needs**, each with `sorry` as its proof: `le_best` (every score is at most the top score), `best_mem` (the clause of {{lesson 45-02}}), and `best_le` (the top score is at most any bound of every score), which the contract promises to other users of `best`.
3. **Prove the main theorem from the lemmas**, before any lemma is proved. The Warm-up asks you to do this for `best_is_top`. Here is the step for a second main theorem of the scoreboard, `best_unique` in `demos/TopDown.lean`: a score on the board that is at least every score is the top score. Its two lemmas still say `sorry`:

```lean src=chapters/45-proofs-in-an-ai-world/demos/TopDown.lean lines=24-29
```

`∀ x ∈ xs` is read "for every `x` in `xs`". Each `have` cites a lemma by name, and `omega` puts the two facts together.

4. **Hand out the leaves.** A **leaf** is a lemma whose proof uses no other lemma of the skeleton. Here all three are leaves, and their `sorry` bodies are the only GAP regions.

`≠` is read "is not equal to" (typed `\ne`). Working from the main theorem down to its lemmas is **top-down**. Once the main theorem compiles from its lemmas, the kernel has checked the plan: if the lemmas are proved, the theorem is proved, whoever proves them. A lemma too weak for the plan fails now, at the citation, while it costs one line. A lemma too strong to be true, say `best_mem` without `h : xs ≠ []` (`best []` is 0, which is not in the empty board), fails only when someone tries to prove it; that is why the assistant is told to stop and ask.

The second stage of the lab, as a static picture:

:::deps 45-proofs-in-an-ai-world-TopScore stage=2

`best_is_max` is blocked: its own proof is complete and `best_mem` still says `sorry`. `best_le` has no edge into it; the plan does not need it.

:::two-handed code name="the tightened scoreboard"
The scoreboard skeleton, `examples/TopScorePlan.lean`, is the contract of {{lesson 45-02}} with its gap closed: `best` is yours, and `le_best` with `best_mem` pins it down on every board with a score, since an upper bound of the scores that is itself a score is the largest score. The assistant proves facts about a function you wrote; it does not choose the function. The bring-your-own exercise below leaves `best` itself to the assistant, safely: its contract states `le_best` and `best_le`, which pin `best` down on every board (0 on the empty one), so any function that meets both is the one you meant.
:::

:::two-handed math name="the square root of 2"
The classical proof that the square root of 2 is not a fraction has the same shape. The Core's math variant, `exercises/04-ex2m-a-skeleton-for-root-two/RootTwoSkeleton.lean`, states it over the natural numbers: no `a`, `b` in lowest terms satisfy `a ^ 2 = 2 * b ^ 2` (`^` is read "to the power"; `∣` is read "divides", typed `\mid`). "Lowest terms" is a definition you write:

```lean src=chapters/45-proofs-in-an-ai-world/exercises/04-ex2m-a-skeleton-for-root-two/RootTwoSkeleton.lean
def Coprime (a b : Nat) : Prop := ∀ d, d ∣ a → d ∣ b → d = 1
```

The main theorem is proved from three leaves: 2 divides `a` when it divides `a ^ 2`; then 2 divides `b`; and coprime numbers are not both even. One step of the classical argument is not in this skeleton: that every fraction can be written in lowest terms. The main theorem starts from a pair already in lowest terms; reducing a fraction to one would be a fourth leaf.

```lean src=chapters/45-proofs-in-an-ai-world/exercises/04-ex2m-a-skeleton-for-root-two/RootTwoSkeleton.lean
theorem no_root_two : ¬ ∃ a b : Nat, Coprime a b ∧ a ^ 2 = 2 * b ^ 2 := by
  intro ⟨a, b, hab, h⟩
  have ha := two_dvd_of_two_dvd_sq a ⟨b ^ 2, h⟩
  exact not_both_even a b hab ha (two_dvd_right a b h ha)
```

:::

### What to give the assistant

Give it three things. **The file**, as the skeleton. **The rules**: edit only the `sorry` bodies inside the GAP regions; add no `axiom`, `sorry`, `native_decide`, `set_option` or `macro`; never touch a `check.toml` file or anything under `solutions/`; if a statement looks wrong, stop and ask. And **the exact goal and the exact error**, copied from the Infoview, the panel where your editor shows the goal at the cursor. In course files `./prove goals <file>@<anchor>` prints it too. In your own project there are no anchors: write `trace_state` on the line, and Lean prints the goal there as a message when it builds the file (`demos/TraceState.lean` shows one). At the `sorry` of `best_mem` in the second stage, the goal is:

:::state 45-proofs-in-an-ai-world/examples/TopScoreHalf@h1 before

A paraphrase such as "prove that best is in the list" drops `h : xs ≠ []`, and without it the claim is false. It also drops the names (`xs`, `h`) that any proof must use and the types (`List Nat`) that decide which lemmas apply. Copy the state; do not describe it.

### Checking that it stayed inside

Two checks see an edit outside the regions. The course's **overlay rule** compares your file with the protected solution outside the GAP regions, character for character, and refuses any difference, naming the line. In your own project there is no protected solution, so `./prove ai-check <reply> --against <skeleton>` does the work: its `definition-bodies` line names a changed definition, as in the first reveal.

Here the fold does agree with your `best` on every board: `demos/FoldAgrees.lean` proves it by induction, work the reply skipped. Without that proof, "computes the same top score" is a claim. The reference manual's page [Validating a Lean Proof](https://lean-lang.org/doc/reference/4.36.0/ValidatingProofs/) asks the same of any checked statement: its statement and all the definitions it refers to must be investigated carefully.

Restoring the definition afterwards does not save the reply. `demos/RestoredBest.lean` puts your `best` back and keeps the assistant's proof of `le_best`:

:::read-the-error 45-proofs-in-an-ai-world/demos/RestoredBest
- Lean underlines line {{fact 45-proofs-in-an-ai-world/demos/RestoredBest first_error_line}}, the `head` case of the assistant's proof, and the file has {{fact 45-proofs-in-an-ai-world/demos/RestoredBest errors}} errors, one per case.
- The message says that a term proves one statement where another is needed. `Nat.le_max_left x (best ys)` proves `x ≤ max x (best ys)`; the goal is `x ≤ best (x :: ys)`.
- The real cause is the definition. For the fold, `best (x :: ys)` unfolds to `max x (best ys)`, and the proof relied on that. Your `best` unfolds to an `if`.
- The fix: reject the reply and prove the leaves for your definition, which is `45-04-ex2`.
:::

### Read the diff before you run anything

A **diff** is the list of lines a change adds and removes, file by file. Read it before you elaborate the reply, because elaborating runs its code. From the repository root, after the reply lands in your working copy:

```sh
git diff --stat
git diff
```

Look for four things: lines outside the GAP regions; code that runs while Lean reads the file (`#eval`, `run_cmd`, an `elab`) or when another file imports it (`initialize`); a `macro`, and what it expands to; and anything that changes what counts as proved or what runs later (a new `axiom`, a `set_option`, an `@[implemented_by]`, an edited `check.toml`).

:::deeper
**An AGENTS.md for your repository.** You can write instructions for agents in a file at the root of your repository. The course's is `AGENTS.md`, and an agent pointed at it can read it. Two of its lines:

```text
- **Never make a check pass by editing the check.** Do not weaken `**/check.toml`, `solutions/**`, `math/solutions/**`, `**/Hidden.lean`, gate statements, `tools/**`, `scripts/**`, `.github/**`, `generated/**` or `tools.lock` to turn a red result green. An agent that does this has failed the task, even if everything passes.
- **Edit only inside GAP regions** of exercise files (`-- >>> GAP` … `-- <<< GAP`). The grader rebuilds the statement from the protected solution and rejects edits outside the regions.
```

Yours should name the untrusted folders, the files no agent may edit, the commands whose output is the verdict, and the rule to stop and ask. It is guidance, and an agent can ignore it. What enforces the split: the statement lock and the definition-body check; **CODEOWNERS**, a file naming whose review a change to given paths needs, with a repository setting that blocks a change until that review is given; and a sandbox.
:::

### Code runs at elaboration time

Recall from {{lesson 45-03}}: Lean **elaborates** a file when it reads it, and some commands run code during that reading, such as `#eval` and `run_cmd`; `initialize` runs when another file imports the file; a **macro** only rewrites text, and is dangerous through what it expands to. The course's **dev container** ({{lesson 00-05}}) is the ready-made Linux environment in which you can run the course, in your editor on your machine or in a **codespace**, a container that a hosting service runs for you. A program run inside the container can read every file there and reach the internet, like any program on your laptop.

:::fold Write something before opening: a reply holds an `#eval` that runs code while Lean elaborates the file, and you open the reply in the dev container. What can that code reach?
The network; the repository, with its `.git` folder; and any **credentials**, the tokens and keys that let a program act as you, that your editor forwarded into the container. The container keeps the code away from your machine's other files, not from these three. A planted git hook, a script git runs by itself, would fire at your next commit.
:::

:::figure I4504 caption="What you're looking at: a file's own code, run while Lean elaborates it in a dev container, reaches the mounted repository, forwarded credentials and the network; a sandbox cuts off the last two and keeps the repository unwritable." misread="a dev container is a sandbox"

The reference manual's page treats un-reviewed AI-generated proofs and programs as possibly malicious, because code that runs while a file is built can do whatever the process can. `ai-check` refuses input and output, reading and writing files or the network, only in its own scratch copy; your editor, opening the same reply, refuses nothing. A **sandbox** is a walled-off process that code you do not trust cannot get out of. The sandbox of {{lesson 41-05}}, `lake comparator`, blocks input and output during elaboration; `./prove doctor` says whether your machine can run it.

:::deeper
**What the sandbox needs.** `lake comparator` runs under `bwrap`, a tool that starts a process with its own view of the files and the network. It needs a Linux host with unprivileged user namespaces, a kernel feature that lets an ordinary user start such a process. It does not run inside the dev container or a codespace; there, the sandboxed verdict comes from CI (continuous integration: the checks a repository's server runs on every change).
:::

:::paper
Claim: on every board `xs` with at least one score, `best xs` is one of the scores and every score is at most it. Proof: let `xs` be a board with a score. By the lemma `best_mem`, which needs exactly that hypothesis, `best xs` is one of the scores. By the lemma `le_best`, every score `x` on the board satisfies `x ≤ best xs`. The two facts together are the claim. Nothing else is used: the main theorem follows from its two lemmas, whoever proves them and however.
:::

:::not-proved scope=system
A green reply buys the statements as written, from the definitions they use and the axioms `ai-check` lists. It buys nothing about the system around it: not the machine and repository the agent ran in, whose files and `.git` folder its code could change; not the secrets it could read, such as forwarded credentials; not the CI that later merges it, which is safe only if it never elaborates a reply in a job that holds secrets; and not any code path the statements do not mention.
:::

:::from-code
A code owner who delegates a module writes its interface and its tests first: types, signatures and the cases that must pass. The delegate writes the bodies, and a change to the tests or the interface is rejected in review whatever else it does. A skeleton is the same arrangement, with one difference: a Lean statement covers every input, not the cases you thought to test.
:::

:::from-math
A supervisor who splits a proof among students fixes the lemma statements first and proves the main theorem from them on the board, so that each student's task is self-contained and the assembly is already checked. A student who returns "a proof, after a small change to the definition" has proved a different lemma, and the supervisor's assembly no longer applies to it.
:::

## IN YOUR EDITOR

Open `chapters/45-proofs-in-an-ai-world/examples/TopScorePlan.lean` and put the cursor on line {{fact 45-proofs-in-an-ai-world/examples/TopScorePlan#p1 line}}, the `sorry` of `best_is_max`. The Infoview shows the main theorem's goal before any proof exists:

:::state 45-proofs-in-an-ai-world/examples/TopScorePlan@p1 before

This is what you would copy, verbatim, into a request. Then print each stage's graph from the repository root, with the three `./prove deps` commands of the LAB, and check this lesson's exercises:

```sh
./prove check 45-04
```

The Warm-up as shipped reports its starter state:

:::expected 45-proofs-in-an-ai-world/exercises/04-ex1-skeleton-first/TopScoreSkeleton

## PRACTICE

**Warm-up** (`45-04-ex1`, 5 minutes): working top-down in a skeleton. Prove `best_is_top`, the main theorem in another shape, from `le_best` and `best_mem`, which are proved for you, citing each by name.

**Core**, in two lens variants; do either (8 minutes each).

- `45-04-ex2` (code): an assistant's reply to the scoreboard skeleton, under `audit/`. Judge it with `ai-check`, then prove the two leaves yourself, for your `best`.
- `45-04-ex2m` (math): the skeleton of "the square root of 2 is not a fraction". The main theorem is proved from three leaves; prove the leaves.

**Off the clock.** `45-04-st` asks what `./prove deps` shows at each stage of the lab's skeleton. The review `45-review` is a teammate's pull request, written with an assistant, whose specification sounds right and rules out nothing.

**Bring your own assistant** (optional, ungraded, self-reported). `ai/byo/45-04/CONTRACT.lean` is the scoreboard skeleton with `best` left for the assistant to write, and `ai/prompts/45-04.txt` is a starting prompt that names no product. Hand both to any assistant or agent you already use, read its diff, then judge the reply:

```sh
./prove ai-check <reply> --against ai/byo/45-04/CONTRACT.lean
```

The course needs no account or key for this, and the progress page records it as self-reported.

:::exercises

## EXPLAIN IT

Open `chapters/45-proofs-in-an-ai-world/NOTES.md` (run `./prove notes 45` first if it does not exist yet) and answer the three prompts under 45-04, about the Core exercise you did (`45-04-ex2` or `45-04-ex2m`). For the first prompt, say what each leaf claims and why the main theorem follows from them. For the second, name the definition whose change would change what every statement says, and the check that reports it. For the third, use the box "What this proof does not establish" in REASON.

Compare your answers with "45-04 check your explanation" in `chapters/45-proofs-in-an-ai-world/HINTS.md`.

## CARDS

```card
id: 45-04-a
q: In a skeleton-first workflow, what do you write before any proof, and what may the assistant change?
a: The main theorem and every lemma statement, with `sorry` bodies, every definition they use, and the main theorem's proof from the lemmas. The assistant changes only the `sorry` bodies inside the GAP regions; an edit anywhere else, a definition included, changes what is proved.
```

```card
id: 45-04-b
q: What can code that runs while Lean elaborates a file reach inside a dev container?
a: The network, the repository with its `.git` folder, and any credentials forwarded into the container, the same as any program run there. Only a sandbox (`lake comparator`, on a Linux host or in CI) cuts off the network and the credentials, and keeps the repository from being written; the build inside it still reads the source it checks.
```
