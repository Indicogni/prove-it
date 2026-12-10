---
id: 12-06
title: Audit someone else's proof, then choose your branch
minutes: 42
track: essentials
branch: spine
lane: none
for_paths: []
experimental: false
explain: proof
introduces: []
constructs: []
requires: []
lens: both
lab: plausible-proof
lab_model: 12-honest-statements/AuditClaim
figures: [I39, I64]
recall: [12-01-b, 12-02-b, 12-05-a]
skills: [intent, evidence, acceptance]
milestone: 5
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

Three cards come back. From {{lesson 12-01}}: how you test whether a statement says what you meant. From {{lesson 12-02}}: what the unused-variable warning tells you about a proof, and what it does not. From {{lesson 12-05}}: a rung of the trust ladder. This lesson uses all three at once, on proofs someone else wrote.

## COMMIT

This lesson introduces no new tactic. It puts the chapter's checks in one order, so that you can review any proof, a teammate's or an assistant's, and defend your decision.

The proofs arrive as **pull requests** (PRs, from {{lesson 12-05}}): proposed changes to a shared repository, each with its author's description, that a reviewer accepts or rejects. Here is one. The description says:

> Sortedness of `insertionSort` follows from the library lemma `List.sorted_insertionSort`; the file builds.

The file defines `Sorted` and insertion sort as in {{lesson 12-01}}, and ends with this theorem:

```lean
theorem insertionSort_sorted (xs : List Nat) : Sorted (insertionSort xs) :=
  List.sorted_insertionSort xs
```

```commit
id: a
kind: choice
prompt: You are the reviewer. What do you run first?
choice: w | `./prove axioms` on the file, before checking that it builds. | misc=axioms-before-build
choice: y | Nothing: the description already says that the file builds. | misc=description-is-evidence
choice: x | `./prove check` on the file: does it even build? | correct
choice: z | Ask an assistant to confirm that the lemma exists in the library. | misc=M76
feedback: x | Right. The description makes two claims, "the lemma exists" and "the file builds", and one command tests both. Every other check in an audit assumes the file builds.
feedback: y | A description is the author's summary, written before anyone checked it. It is a claim about the file, not evidence. Here the claim is false, and the read-the-error section shows Lean's message.
feedback: z | The assistant's answer is one more claim, from a source that can invent a plausible lemma name in the same way. Lean is the authority on which names exist on the course's pin, and `./prove check` asks Lean directly.
feedback: w | The axiom list answers a later question, and it describes a file that built. When a proof fails, Lean keeps the theorem with `sorry` in place of the proof, so the list shows `sorryAx` and hides the real cause. Check the build first.
```

Now the hook of {{lesson 12-01}}: the always-empty sort `mySort` and its theorem `mySort_sorted`, which says the output is sorted. A teammate opens a PR that adds the theorem, and the project's CI turns green. CI, as in {{lesson 12-05}}, is the server that builds every PR and runs the project's checks.

```commit
id: b
kind: choice
prompt: CI is green on a PR adding `theorem mySort_sorted`. Do you accept the PR?
choice: y | Yes: CI built the file and ran every check the project has, and that is the audit. | misc=green-ci-is-audit
choice: w | Not yet: first read the proof line by line; if it is correct, the theorem says what was agreed. | misc=true-means-meant
choice: z | Yes: the kernel checked the proof of `mySort_sorted`, so `mySort` is a verified sort. | misc=M1
choice: x | Not yet: green CI checks the proof against the statement in the repository, not that statement against the agreed one. | correct
feedback: x | Right. CI answered one question: does the proof fit the statement in the file? The PR wrote that statement. Whether it is the statement the team agreed on is a different question, and CI never asks it.
feedback: y | CI runs what it was set up to run, and every one of those checks takes the statement as given. An audit starts one step earlier, by asking whether the statement is the right one. No build can ask that.
feedback: z | The kernel checked that the proof proves `Sorted (mySort xs)`. The always-empty sort satisfies that statement (12-01), so the kernel's check says nothing about sorting.
feedback: w | Checking the proof is Lean's job, and Lean has done it. A correct proof of a weaker statement still proves only the weaker statement: `mySort` returns `[]` and satisfies `Sorted (mySort xs)`.
```

## LAB

:::lab plausible-proof model=12-honest-statements/AuditClaim caption="What you're looking at: a teammate's pull request and its claim. Mark the lines you would check, pick a tag, then reveal what the build, ./prove axioms and a witness say."
Read the claim and the whole file before you reveal anything. Mark the line or lines you would check first, and choose the tag that names the flaw (the tags are the AI taxonomy of the course; `vacuous-hypotheses`, for example, means hypotheses that cannot all hold). Then reveal the tools one at a time. Count how many of them it takes to be sure. A tool that reports nothing wrong has answered its own question, not the audit's.
:::

:::reveal a
`./prove check` first. It stops on line {{fact 12-honest-statements/demos/HallucinatedLemma first_error_line}} with {{fact 12-honest-statements/demos/HallucinatedLemma errors}} error, so "the file builds" is false. The section on reading the error goes through the message.
:::

:::misconception M76 src=chapters/12-honest-statements/demos/HallucinatedLemma.lean
An assistant's summary of a Lean result is a claim about that result, like the PR's "the file builds". It can be fluent and wrong: it may name a lemma that does not exist, or report one goal where Lean shows two. Run the command and read the real output, line by line, before you repeat any summary of it.
:::

:::reveal b
Not yet. CI took the statement in the repository as given and checked the proof against it. Nobody compared that statement with the agreed one. `Sorted (mySort xs)` is weaker than the agreed `SortsTo xs (mySort xs)`: `mySort`, which always returns `[]`, passes the first and fails the second.
:::

## REASON

If you trusted the description or an assistant, you took a claim for evidence. If you ran `./prove axioms` first, you chose a good tool in the wrong order. If you accepted the green PR, you took CI's question for the audit's. This lesson gives each check its place.

### Read the error first

:::read-the-error 12-honest-statements/demos/HallucinatedLemma
- Lean underlines the proof on line {{fact 12-honest-statements/demos/HallucinatedLemma first_error_line}}, the line that names the lemma. The statement on the line above is fine.
- "Unknown constant": no declaration with that name exists where the file is checked, which is core Lean on the course's pin plus the file itself. The message kind is `unknown-constant`.
- The real cause: the name was invented. It follows the library's naming habits, and that is why it looks right. Core Lean has {{name List.Pairwise}} and no `List.Sorted` at all. The AI taxonomy calls this flaw `hallucinated-lemma`.
- The fix, for the author: prove sortedness by induction, shaped like the length proof of {{lesson 12-05}}, or search for a real lemma with `exact?` ({{lesson 11-03}}). For you, the reviewer: reject, with `./prove check` on its file as the evidence.
:::

:::lean src=chapters/12-honest-statements/demos/NoListSorted.lean
Core Lean has no `List.Sorted`: `#check List.Sorted` reports an unknown constant on the course's pin.
:::

Why not run `./prove axioms` first? An axiom list describes theorems that elaborated; when a proof fails, Lean still adds the theorem, with `sorry` for the proof, to check the rest of the file.

:::lean src=chapters/12-honest-statements/demos/AxiomsAfterError.lean
The same theorem with `#print axioms` after it: the list is `sorryAx` alone. It points at a hole, not at the invented name.
:::

### An audit is six questions

An **audit** is a review that ends in a decision you can defend. It asks six questions in a fixed order, each phrased so that "yes" means the PR passes it, each from a lesson of this chapter.

:::figure I64 caption="What you're looking at: a pull request passing the build, where green CI stops, then the six audit questions, each with its evidence and lesson, then the verdict." misread="a green CI is an audit"

| Question | Evidence | Lesson |
|---|---|---|
| 1. **Statement**: is it the statement that was agreed? | on a course item, the statement lock of `./prove check`; on a PR, the theorem line read side by side with the agreed statement | 12-05 |
| 2. **Strength**: does it reject the wrong answers you try? | a kill by hand, or `./prove mutate` where it runs; with no implementation, part of question 1 | 12-01; 12-04 on the core paths |
| 3. **Hypotheses**: can they all hold at once? | a witness, by hand; `./prove check` shows the unused-variable warning that points at a clash | 12-02 |
| 4. **Junk**: is every junk input guarded or harmless? | the paper-reading rule at each input where `/`, `%` or `-` stops | 12-03 |
| 5. **Axioms**: does it rest only on the standard ones? | `./prove axioms`, or `#print axioms` | 12-05 |
| 6. **Constructs**: is it free of `native_decide` and `set_option maxHeartbeats 0`? | `native_decide`: its axiom in `./prove axioms`; `set_option`: read the file | 12-05 |

<!-- lint-allow: number reason=lesson IDs in the table, not counts -->

Question 6: `native_decide` runs compiled code outside the kernel, and Lean records that trust as an extra axiom ({{lesson 12-05}}). `set_option maxHeartbeats 0` lifts Lean's limit on a declaration's work ({{lesson 11-06}}, core paths); no command reports it, so you read the file.

**Question 1.** On a course item, the **statement lock** of `./prove check` compares each locked statement, symbol by symbol, with a protected copy ({{lesson 00-05}}, {{lesson 12-05}}). A PR has no lock: you read its theorem line beside the agreed statement in the ticket, looking for an extra hypothesis, a weaker conclusion, or one input where the ticket says every input.

**Question 2.** As in {{lesson 12-01}}: a mutant is a copy of a function with one small, realistic change; a kill proves `¬ spec mutant`; a survivor is a mutant no input tried rejects. Most PRs state a theorem, not a `spec f` that `./prove mutate` can take, so try a wrong answer by hand: on a scratch copy, replace the function's body with a constant (`0`, `[]`), the identity (`bal` for a withdrawal) or the **stonewall**, which refuses everything (`none`), and see whether the theorem still proves. If it does, the wrong answer survives. If it fails, check that the statement is false for the mutant at some input; then it is a kill. A theorem with no implementation, such as `three_dvd_sub` below, has nothing to mutate: question 2 joins question 1, with hypotheses no stronger than the agreed claim's and a conclusion no weaker.

:::fold Write something before opening: on a scratch copy, `withdraw` from {{lesson 12-03}} is replaced by the constant `0`. Does `withdraw_never_grows` still prove?
Yes. `demos/NeverGrowsMutant.lean` builds:

```lean
/-- A wrong withdrawal: it empties the account, whatever the request. -/
def withdraw (_bal _amt : Nat) : Nat := 0

theorem withdraw_never_grows (bal amt : Nat) : withdraw bal amt ≤ bal := by
  unfold withdraw
  omega
```

A withdrawal that empties every account survives the statement, so question 2 is a "no" for a PR that offers `withdraw_never_grows` as the withdrawal's specification. The same file proves `conserves_kills_empty`: the guarded conservation law of {{lesson 12-03}} is false for this mutant at a balance of 20 and a withdrawal of 5, so conservation kills it.
:::

:::deeper
**Reading a `./prove mutate` report**, for a PR that has a `spec f` and an `inputs` list ({{lesson 12-04}}, on the core paths). The command makes the systematic mutants, one-line edits of the implementation, and decides the statement for each on the file's `inputs`. For each mutant it shows the line before and after the edit, and whether the statement killed it. A survivor held on every input in the list: either the statement is too weak, so find an input where that mutant's output is wrong and the clause that would reject it, or the mutant is **equivalent**, computing the same output as the reference on every input the statement is about, and no statement can reject it ({{lesson 12-04}}'s lab has one). A report with no survivor says nothing about hand mutants nobody wrote. On the Essentials and express paths the kill by hand is the route for question 2: it needs only a scratch copy and the build.
:::

Green CI answers only the build's question, and the PR can edit the statement it checks. The first four questions need someone who knows what was agreed.

### A verdict, and its evidence

A **verdict** has two parts: `accept` or `reject`, and the command whose output shows why. "Reject" alone is an opinion. "Reject: `./prove axioms` lists `sorryAx` for the theorem the PR is about" is a finding that anyone can rerun.

Start with the build: a file that does not build is rejected, with `./prove check` as the evidence. Then go down the questions in order; the first "no" means reject. The **evidence line** is a `./prove` command on the PR's file whose output shows a "no", and the build and questions 3, 5 and 6 have one. A "no" at question 1, 2 or 4 comes from reading or trying by hand: write it in your review with the input or wrong answer that shows it, and keep going, since a later failing question gives the command.

For question 3 the evidence line is `./prove check`, whose unused-variable warning points at the clash; your failed witness, or the `False` you derive from the hypotheses, is the reasoning for your notes. One order rule: if a wrong answer survives at question 2, check question 3 before you decide. Clashing hypotheses explain the survivor, since a theorem about nobody holds for every version of the code; report such a PR under question 3, with `./prove check`.

A PR that answers all six with "yes" is accepted, with `./prove check` and `./prove axioms` on its file as evidence. Lean's output is evidence; a description, a summary or a green badge is a claim about it.

The audit items and gate 12 also accept `./prove ai-check` on the PR's file, explained in the next fold.

:::deeper
**One report for the build, question 3 and question 5: `./prove ai-check`.** It was made for output you did not write (an assistant's proof, chapter 45, or a stranger's PR): it copies the file into a scratch folder, so nothing of yours is edited, builds it there with any code that reads or writes files refused, and prints three things in one place. The first is every error and warning, as `./prove check` would. The second is each theorem's axiom list, as `./prove axioms` would. The third is a line of advice for every hypothesis that no proof uses: it names the hypothesis, says the others may contradict each other, and points to {{lesson 12-02}}. That third part is the clue of question 3 written out in words, where `./prove check` shows only Lean's terse unused-variable warning above its pass line. Its output is evidence for a build error, a `sorryAx` or a declared axiom, an unused hypothesis whose clash you then confirm with a failed witness, or, for an accept, a clean run with the standard axioms only. It does not replace reading: questions 1, 2 and 4 still come from the ticket and from trying wrong answers by hand.
:::

:::fold Write something before opening: a PR has a `sorry` in a helper lemma and also a hypothesis the linter calls unused. Which evidence do you give?
The linter warning is advice, as {{lesson 12-02}} said, and for question 3 it is a clue: it sends you to try a witness. If no witness exists because the hypotheses clash, question 3 is a "no", and its evidence line is `./prove check`, whose output carries that warning (or `./prove ai-check`, whose advice names the hypothesis); the failed witness goes in your notes. If a witness exists, the answer is "yes", and the unused hypothesis becomes a note in your review: "the theorem holds without it". Then the `sorry` decides this PR. `./prove axioms` lists `sorryAx` for the theorem the PR is about, so question 5 is a "no". Reject, with `./prove axioms` as the evidence, and add the note about the hypothesis.
:::

### Two audits

:::two-handed math name="a divisibility PR"
The PR adds "if 3 divides `a` and `b`, it divides `a - b`", from `examples/AuditSteps.lean`:

```lean
theorem three_dvd_sub (a b : Nat) (ha : 3 ∣ a) (hb : 3 ∣ b) : 3 ∣ a - b := by
  omega
```

1. Statement: yes. Read beside the agreed claim, it is the same, for every `a` and `b`.
2. Strength: yes, as part of question 1, since there is no implementation to mutate. The hypotheses and conclusion are the claim's, for every pair: not the single case `3 ∣ 9 - 3`, nor the weaker "3 divides `(a - b) * 3`", which holds for every `a` and `b`.
3. Hypotheses: yes. A witness: `a = 9`, `b = 3` meet both (`three_dvd_sub_witness`). The file builds with {{fact 12-honest-statements/examples/AuditSteps warnings}} warnings, so the linter offers no clue either.
4. Junk: yes. When `b` is larger, `-` stops at 0, so `3 - 9` is {{fact 12-honest-statements/examples/AuditSteps#junkSub eval}}, and the statement says 3 divides 0 (`three_dvd_sub_junk`). By the paper-reading rule, its reading over the integers says 3 divides 3 − 9 = −6, which is true as well, so the junk is harmless.
5. Axioms: yes. The file's axioms are {{fact 12-honest-statements/examples/AuditSteps axioms}}.
6. Constructs: yes. No `native_decide`, no `set_option`.

Verdict: accept. Evidence: `./prove check` on the file (it builds, with no warning) and `./prove axioms` (standard axioms only).
:::

:::two-handed code name="a sorting PR"
The PR says "insertion sort is verified", from the same file:

```lean
theorem insertionSort_running : SortsTo [3, 1, 2, 1] (insertionSort [3, 1, 2, 1]) := by
  unfold SortsTo Sorted
  decide
```

1. The agreed statement was `∀ xs, SortsTo xs (insertionSort xs)`, every input. This one is about a single input, a test written as a theorem, so the first question already fails. A single input is not enough because a wrong sort can pass it: `runningSort` returns {{fact 12-honest-statements/examples/AuditSteps#runningOut eval}} whatever its input and passes the PR's statement (`runningSort_running`), while the agreed statement kills it at `[2, 1]` (`runningSort_not_sorts`). Stop here.

Verdict: reject. Evidence: `./prove check` on `examples/AuditSteps.lean`, which builds both theorems: the PR's statement accepts a sort that the agreed statement kills.
:::

:::paper
Audit memo, the divisibility PR. Claim: for all natural numbers a and b, if 3 divides a and b, then 3 divides a − b. Proof: write a = 3j and b = 3k. If b ≤ a, then a − b = 3(j − k); if b > a, natural subtraction gives 0 = 3 · 0. Statement: as agreed, and as strong as the claim. Hypotheses: a = 9, b = 3 satisfy both. Junk: when b > a, the statement says 3 divides 0, and its reading over the integers says 3 divides a − b; both are true, so the junk is harmless. Axioms: standard only. Constructs: none banned. Verdict: accept, with `./prove check` and `./prove axioms` as evidence.
:::

:::not-proved
An audit covers the six questions and nothing beyond them. An accepted PR has the agreed statement, kills the wrong answers you tried, has hypotheses that hold for at least one witness, no junk input that is false or misleading, only the standard axioms ({{fact 12-honest-statements/examples/AuditSteps axioms}} for this lesson's example) and no banned construct. It does not show that the agreed statement is the right requirement, that the wrong answers you tried are the ones that matter, or that compiled code behaves like the Lean definitions. The kernel and `./prove` remain trusted.
:::

:::from-code
A code review with a checklist works the same way: read the diff, run the tests, then approve or request changes with a reason. The difference is the evidence: a test covers the inputs it ran, a proof covers every input of its statement. A `CODEOWNERS` file on GitHub can require a named reviewer for chosen paths. A `CODEOWNERS` file plus branch protection is how a team protects question 1; this repository does not have one yet.
:::

:::from-math
Refereeing a paper asks the same questions: is the theorem the one the abstract claims, are the hypotheses consistent and all needed, and does the proof lean on a result that is cited and never proved? A referee's report ends in a recommendation with reasons. A verdict with its evidence is the same, except that several of the answers come from commands anyone can rerun. Question 1 stays a judgement: whether the statement is the result worth having.
:::

### Choose your branch

You have reached the end of the spine. After it, the course splits into two branches, and each ends in a **capstone**, a larger project checked like a gate. You may take both, one after the other; each path page shows the time a branch adds.

| | Software branch (chapters 20 to 26) | Mathematics branch (chapters 30 to 36) |
|---|---|---|
| Package | the core package: Lean alone | the math package: Lean with Mathlib, the mathematics library |
| At the end you can | specify a program, prove it meets the specification, and run it: invariants in types, loop contracts, bit-level arithmetic, parsers that round-trip, state machines | read and write Mathlib proofs: numbers and casts, sets and functions, number theory, finite sums, limits, algebraic structures |
| Capstone | `stack-vm`: an expression language, a compiler to a stack machine, a proof that the compiler is correct, and an executable tested against the evaluator; or `policy-engine`, a small authorization language with proved rules | `blueprint`: formalize a known result from a menu (infinitely many primes of the form 4k + 3; bounded monotone sequences converge; Erdős–Szekeres; AM–GM): a blueprint (a paper outline linked to Lean statements) first, then statements, then proofs |

The Mathematics branch has a scope: after chapter 36 you can formalize elementary number theory, finite combinatorics and sequence limits. For linear algebra and calculus, see chapter 46 or *Mathematics in Lean*.

:::deeper
A **blueprint** is a paper outline of a proof in which each lemma is linked to its Lean statement, so you can see which steps are stated, which are proved, and what is left.

**What the branch chapters assume.** Every branch chapter assumes the spine. Five also need subject knowledge that the spine does not teach, and the course teaches each one before you need it; every other branch chapter, 32 and 34 included, assumes only the spine or defines what it needs in its own text.

| Chapter | Assumes | Where the course teaches it |
|---|---|---|
| 23 · Bits, overflow and `bv_decide` | binary numbers, bytes, what a SAT solver does | {{lesson 23-00}}, from zero |
| 24 · Parsers, encoders and round trips | the TLV and LEB128 encodings | in its own trunk, 24-01 and 24-04 |
| 26 · State machines and inductive invariants | nodes, messages, leases and fencing tokens | {{lesson 26-00}}, from zero |
| 35 · Limits and continuity | ε–N limits, continuity, a supremum | {{lesson 35-00}}, from zero |
| 36 · Algebraic structures and formalizing a result | groups, subgroups, homomorphisms, cosets | {{lesson 36-00}}, from zero |

A first-time lesson such as 23-00 is on your path when your lens lacks its background: the software ones on the Math lens, the math ones on the Code lens, all of them on Both. Each branch chapter's README repeats its own assumed knowledge.
:::

:::from-code Tests, property tests, types or a proof?
A proof is one tool among four, and each fits a different job.

| Tool | Covers | Costs | Fits when |
|---|---|---|---|
| Example tests | the inputs someone wrote down | minutes to write; fast to run | always: they find failures early and show what was intended |
| Property tests | the inputs a generator draws, checked against a property you state | a generator and a property; slower runs | you can state a property and want counterexamples cheaply |
| Types | every value, for the facts the type can express | design time once; the compiler checks them on every build | a wrong state can be made impossible to write |
| Proofs | every input the statement allows, and nothing it leaves out | a precise statement, then proof work that often takes longer than the code, and upkeep when the code changes | a small component decides a lot: a policy rule, an optimiser pass, a sort the rest relies on |
:::

`./prove next` names your next step. **Essentials:** the essentials capstone (`capstones/essentials`), ending in an audit like this one; CP2 is for core paths. **Mathematics express:** {{lesson 30-01}}; keep your path: `./prove path math` adds back 09, 10, 11 and 12-04. **Core paths:** checkpoint CP2, then your branch (`./prove path software` or `./prove path math`).

## IN YOUR EDITOR

Open `chapters/12-honest-statements/examples/AuditSteps.lean` and put the cursor at the end of the line `unfold SortsTo Sorted runningSort at h1 -- @at k2` in `runningSort_not_sorts`. The Infoview shows:

:::state 12-honest-statements/examples/AuditSteps@k2 after

`h1` is the agreed statement at the input `[2, 1]`, spelled out. Its middle clause compares the length of `[1, 1, 2, 3]` with the length of `[2, 1]`, and `contradiction` decides that `h1` is false. That is the kill of question 2: one input, one false hypothesis.

Check this lesson's exercises from the repository root:

```sh
./prove check 12-06
```

Before you write any verdict, each item reports its starter state. The example file passes; `./prove check chapters/12-honest-statements/examples/AuditSteps.lean` reports:

:::expected 12-honest-statements/examples/AuditSteps

## PRACTICE

Each audit exercise has a file `VERDICTS.toml` with one entry per PR, `verdict = "accept"` or `"reject"` and `evidence = "./prove … <the PR's file>"`, and `./prove check` compares it with a protected copy. It accepts any command whose output shows the deciding fact, and names only the PR to look at again.

A PR's file is code you did not write, and elaborating it runs code. Skim each `.lean` file for code that runs while Lean reads it (macros, `#eval`, `initialize`); then, in the dev container or a codespace, run the commands before you read the proofs closely.

**Warm-up** (`12-06-ex1`, 5 minutes): two PRs whose descriptions both say the build is fine. Write a verdict and its evidence for each in `VERDICTS.toml`.

**Core**, in two lens variants; do either (8 minutes each). Each holds three PRs, at least one of them correct.

- `12-06-ex2` (code): three sort and wallet PRs. For two of them, only one of the two commands shows the problem.
- `12-06-ex2m` (math): three divisibility PRs, one of them true at a junk input.

**Off the clock.** `12-06-st` puts an assistant's one-line summary of a proof state beside the state itself. The teammate's proof is `tryWithdraw_pays` in `demos/PaysAndConserves.lean`, and the summary says: "After `constructor`, one goal is left: `tryWithdraw bal amt = some (bal - amt)`." Here is what Lean shows after `constructor`:

:::state 12-honest-statements/demos/PaysAndConserves@s1 after

Is the summary accurate, and which goal does it leave out? Answer in the item's `ANSWERS.toml`.

The AI item `12-ai2` (in `ai/2-correct-spec/`) is an assistant's function, statement and proof that may well be right. Not every AI output is wrong: an accept needs evidence too, and the item asks you for it. The review `12-review` is a teammate's specification for a transfer fee, and Gate 12 (`./prove check --gate 12`) asks you to write one statement, audit three pull requests, and prove one pull request's statement without the axiom it declared.

:::exercises

## EXPLAIN IT

Open `chapters/12-honest-statements/NOTES.md` (run `./prove notes 12` first if it does not exist yet) and answer the three prompts under 12-06, about the Core exercise you did (`12-06-ex2` or `12-06-ex2m`). For the first prompt, take the PR you accepted: say what its statement claims and which of the six questions you checked. For the third, say what your audit did not cover.

Compare your answers with "12-06 check your explanation" in `chapters/12-honest-statements/HINTS.md`.

## YOUR THEOREM

This is milestone 5 of your own theorem. In {{lesson 03-04}} you wrote your claim in prose, in logic and in Lean; since then you have checked its quantifier order and the induction it needs. Now audit it as if a teammate had written it. Open your file in `my-proofs/` (run `./prove my-proofs init` if you have no such folder) and add three things below your theorem.

1. **A witness.** Pick values for every variable that make every hypothesis true at once, and apply the theorem to them, as in {{lesson 12-02}}: `theorem my_claim_witness : … := my_claim 9 3 (by decide) (by decide)`. If no values work, prove `False` from the hypotheses instead: your statement is vacuous, and the next step is to fix it.
2. **Junk values.** For every `/`, `%`, `-` and every function that can meet an empty list in your statement, write down the input where it stops (a zero divisor, a larger number subtracted, `[]`) and `#eval` your statement's sides there. Apply the paper-reading rule of {{lesson 12-03}}: is the statement false there, true only through the junk value, or harmless? Add a guard hypothesis where it needs one.
3. **Axioms.** From the repository root:

```sh
./prove check my-proofs/MyProofs.lean
./prove axioms my-proofs/MyProofs.lean
```

Read the list for your theorem. `sorryAx` marks a hole you still owe; any name outside the standard three is a principle you assumed, and belongs in your notes.

Write the audit in `my-proofs/DECISIONS.md`: the witness, each junk input with what your statement says there, and the axiom list. Then give your own theorem a verdict, `accept` or `reject`, with its evidence, as you would for a teammate. The witness and the junk inputs carry over to the capstone, milestone 8 (`capstones/your-theorem/`). On the Essentials path this is your last milestone before it: its `BRIEF.md` says which parts change when milestones 6 and 7 are not on your route. Keep your own work in a private repository, never in a public fork of this course.

## CARDS

```card
id: 12-06-a
q: What are the six audit questions, and what is the evidence for each?
a: Each is phrased so that yes means pass. Statement: is it the agreed one? (the statement lock on a course item; on a PR, the theorem read beside the agreed text). Strength: does it reject the wrong answers you try? (a kill by hand on a scratch copy, such as a constant, identity or stonewall body, or `./prove mutate`; with no implementation, part of question 1). Hypotheses: can they all hold at once? (a witness; the evidence line is `./prove check`, whose unused-variable warning points at a clash). Junk: is every junk input guarded or harmless? (the paper-reading rule). Axioms: only the standard ones? (`./prove axioms`). Constructs: free of `native_decide` and `set_option maxHeartbeats 0`? (the native axiom in `./prove axioms`; read the file). The first no means reject; if a wrong answer survives, check hypotheses before deciding. A verdict is accept or reject plus the `./prove` command whose output decides it; a no found by hand goes in the review notes.
```

```card
id: 12-06-b
q: `demos/HallucinatedLemma.lean` fails with "Unknown constant `List.sorted_insertionSort`". An assistant summarises: "Lean could not prove that insertion sort sorts, so the theorem is false." Is the summary accurate?
a: No. The message says that no declaration of that name exists where the file is checked. It says nothing about whether the statement is true; only this proof fails. Reject the PR with `./prove check` as evidence, and judge the statement separately.
```
