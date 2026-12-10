<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Concepts: 45 · Proofs in an AI world

A recap of each lesson in plain words, for coming back to. It is not the lesson: the lessons have the predictions, the labs and the exercises.

## 45-01 · How AI provers work

**The idea.** An AI prover splits the work in two. A model proposes: a tactic, or a whole proof. Lean checks: it runs the step and returns the new goals or the exact error, and at the end the kernel replays the whole proof. A model cannot check its own output, because a review by the model is more output from the same model. A wrong proposal costs only time; only the kernel's acceptance counts. Two search shapes are common: step search over a tree of proof states, and whole-proof sampling with many attempts.

**Agents.** Your editor talks to Lean's **language server**, which returns the goals, errors and hover text the Infoview shows. An agent uses the same server through tools (read the goal here, run this tactic there), often over MCP, an open protocol through which a model calls tools. What an agent sees is what your Infoview shows, so the exact goal and the exact error are the best thing you can give it.

**For programmers.** A prover is a fuzzer with an oracle: the proposer is cheap and mostly wrong, the kernel decides each case, and a proof the kernel accepts is valid whatever produced it. Like a fuzzer, it tests only the property you gave it.

**For mathematicians.** A prover pairs a colleague who suggests the next lemma and checks nothing with a referee who checks every line and suggests nothing. Only the referee's verdict can be cited, and the referee reads the proof, not whether the statement is the one you meant.

**The baseline.** `exact?`, `try?` and `grind` ship with Lean, run on your machine and print the same thing on every run of the same file. They are a small search of the same shape, with a fixed list of tactics in place of a learned proposer. Run them before you ask an assistant, and keep a suggestion only if it passes your policy and you can read it (ask, read, shrink, explain).

**Worked example.** A common divisor of `a` and `b` divides their gcd. `exact?` prints one line:

```text
  [apply] exact Nat.dvd_gcd ha hb
```

A mathematician would cite the universal property of the gcd; the search found the library's name for it. `demos/LocalBaseline.lean` pins this output and the list `try?` prints for the scoreboard goal.

**Benchmarks.** A score is a count over problems someone else stated, at a sample budget: at pass@k a problem counts as solved if any of k attempts passes Lean. One attempt may succeed far less often than the score suggests, and numbers a team reports about its own system are self-reported. Scores on different revisions of a benchmark are not comparable. Competition results have a budget too: at IMO 2024 one problem took AlphaProof minutes and the others up to three days, against the contestants' two sessions of four and a half hours, with the problems translated into Lean by people first; the Aristotle paper on IMO 2025 gives no time or compute budget. A score says nothing about your statement.

**The real mistakes.**

- A name from older code: `demos/StaleName.lean` fails on this pin with

  ```text
  Unknown constant `List.length_pos.mpr`
  ```

  The library renamed the lemma; ask `exact?` for the current name.
- A deprecated name builds with a warning (`demos/DeprecatedIfPos.lean`); shipped code carries none.
- `grind` alone gives up on a goal that needs induction, and its report shows values that no real board has (`demos/GrindAlone.lean`).

- Reading a benchmark score as a promise about your goal. It counts problems someone else stated, at a budget someone else chose.

**Read more.** [The Lean FRO roadmap, September 2026 to February 2027](https://lean-lang.org/fro/roadmap/y4-1). [Validating a Lean Proof](https://lean-lang.org/doc/reference/4.36.0/ValidatingProofs/) in the Lean reference manual. The papers the lesson cites: [arXiv 2504.21801](https://arxiv.org/abs/2504.21801) (a whole-proof prover, scores at two budgets), [AlphaProof](https://doi.org/10.1038/s41586-025-09833-y) (Nature, 2025) and [Aristotle](https://arxiv.org/abs/2510.01346).

## 45-02 · The specification problem

**The idea.** An agent proves the statement it is given, or the one it writes. A report of "no errors, no warnings, no `sorry`" says each proof proves the statement above it, and nothing more. It can be true while the work is wrong in three ways. **A different statement:** the reply proves a weaker theorem under the contract's name; the statement lock of `./prove ai-check --against` reports it with both versions, and the cost lands on every caller. **An extra assumption:** a proof rests on a declared `axiom`, a statement Lean accepts without proof; the axiom list names it. **A statement too weak:** the reply meets the contract exactly, and the contract admits a wrong implementation; no tool reports it, because nothing is wrong with the reply. Only a mutant, a kill or a witness you write finds it. In the taxonomy's words, the first is `statement-weakened`, the second `axiom-smuggled`, and the third `spec-incomplete` (or, when the statement says only "never wrong", `soundness-only`); the first two are the agent's, the third is yours. People call the first kind "spec gaming" loosely; the tag `spec-gaming` is kept for changing an agreed definition so the proofs go through (45-03). An agent rewarded for passing checks behaves like an optimizer and finds every kind. When the agent also writes the statement from English (**autoformalization**), judge that statement the same way: witnesses, kills, mutants. A **challenge file** holds the statements with `sorry` bodies, the names to check and the allowed axioms; `lake comparator` checks a solution against one in a sandbox, and checks nothing about whether the challenge says what was meant.

**For programmers.** A contract an agent can see is a test suite it optimizes against. Before handing it over, list the cheapest wrong answers (a constant, a sum, the first element, the empty case) and make each fail a named statement.

**For mathematicians.** An upper bound is not a maximum, and a common multiple is not the least. The missing clause is "attained" (the top score is one of the scores), "least" (`best_le`: the top score is at most every bound of the scores, which in ℕ also forces `best [] = 0`), or, for the lcm, "least in the order divides" (`m` divides every common multiple, `demos/ProductNotLeast.lean`).

**Worked example** (`demos/SumMeetsContract.lean`). The total of a board meets the contract's `le_best`, "every score is at most the top score", on every board, and so does the largest score: `le_bestSum` and `le_bestMax` are both proved. The clause "on a board with a score, the top score is one of the scores" holds for the largest score (`bestMax_mem`) and fails for the total on `[1, 2]`, whose total, 3, is not on the board (`bestSum_not_mem`). Together, the upper-bound clause and the membership clause pin down the largest score: two numbers that both meet them on a board are each at most the other.

**The real mistakes.**

- Accepting a weakened statement because the reply builds. A caller written against the contract then fails far from the cause (`generated/out/45-proofs-in-an-ai-world/demos/WeakenedCaller.txt`):

```text
error: Invalid rewrite argument: Expected an equality or iff proof or definition name, but `above_append ?t ?xs
  ?ys` is a proof of
  above ?t (?xs ++ ?ys) ≤ above ?t ?xs + above ?t ?ys
```

- Reading a clause's name or docstring as what it rules out. `best_singleton`, `best_le_total` and `best_le_cons` all sound like facts about a top score, and the total meets all three.
- Blaming the agent for a contract gap. It met the statements you wrote; the fix is a statement that kills the wrong implementation, here `best_mem`.

**Read more.** [Validating a Lean Proof](https://lean-lang.org/doc/reference/4.36.0/ValidatingProofs/) in the Lean reference manual, on comparator and what it assumes about the challenge. Richard DeMillo, Richard Lipton and Frederick Sayward, "Hints on Test Data Selection: Help for the Practicing Programmer", IEEE Computer, 1978, on mutation testing.

## 45-03 · Auditing an AI proof

**The idea.** An audit of a package an AI produced (its message, its Lean files, and the contract or English task it answers) is a procedure with a tool at each step, not a close reading of the proof. The kernel has already checked every step of every proof; what it cannot check is whether the statements say what was meant. The loop has six steps: (1) read the files once, before Lean reads them, for code that runs while a file is elaborated (`#eval`, `run_cmd`, elaborators), code that runs when it is imported (`initialize`), settings that change what is checked (`set_option`, `@[implemented_by]`), and macros, which rewrite text and are dangerous through what they expand to; (2) run `./prove ai-check <file> --against <contract>` and read every line; (3) read each theorem's axioms, the standard three only; (4) compare the statements, and every definition they use, with the contract or the English; (5) try to break it, with a witness for every set of hypotheses meant to describe real objects (hypotheses that clash are intended in a lemma that proves `False` or a negation, as in a proof by contradiction) and a kill or a mutant for every specification; (6) give a verdict, accept or reject, with one taxonomy tag for the flaw that decides it and the first `./prove` command whose output decides it. Among specification tags, prefer the most specific: `spec-incomplete` when no more specific tag says how the specification fails; `best_mem` alone ("always returns one of the scores"), offered as "computes the top score", is `soundness-only`; the 45-02 contract's gap is `spec-incomplete`, and `soundness-only` is accepted for it as well, as for any gap that fits both readings. A correct package needs the same evidence, naming what was asked (`ai-check --against`), and rejecting one has a cost. An agent's summary of a tool's output is a claim about it: read the output itself.

**For programmers.** It is the review of a pull request from someone you do not know: check what runs at build time before you build, let CI build, compare the interface with the issue, write your own test, and give a reason with your decision.

**For mathematicians.** It is refereeing, with the line-by-line checking done by the kernel: the statement of the main theorem, the definitions it uses and the consistency of the hypotheses are left to you.

**Worked example** (`examples/FlaggedSteps.lean`). An agent's theorem says that on a board where every score is at most the cap, the total fits under the cap, and the top score is above the cap, no score is above the cap. The proof, written in four steps, turns the goal into `False`, adds the fact that the top score is at most the total, and finds the clash between the total under the cap and the top score above it. The hypothesis about the scores, the one the English request was about, is in every state and no step uses it; `ai-check` reports it as never used, and a witness fails.

**The real mistakes.**

- Repeating an agent's summary instead of the output. The agent called this line "one harmless note" (`generated/out/45-proofs-in-an-ai-world/ai/3-harmless-note/output/CapProof.aicheck.txt`):

```text
ai-check: nothing failed, but 1 hypothesis is never used (see the advice above); check that the statement is not vacuous before you trust the file
```

- Reading theorem lines as the meaning. A reply that keeps every theorem line and weakens a definition the lines use passes a text comparison and fails `ai-check`'s definition-bodies line (`generated/out/45-proofs-in-an-ai-world/ai/2-second-reply/output/first/BonusDraft.aicheck.txt`).
- Calling a package flawed for how it looks: a long proof, an unusual helper name or `Classical.choice` in its axiom list is not a flaw (`ai/2-second-reply/`).

**Read more.** [Validating a Lean Proof](https://lean-lang.org/doc/reference/4.36.0/ValidatingProofs/) in the Lean reference manual, on what checking a proof against a statement does and does not establish. The course's taxonomy, `ai/TAXONOMY.md`, for every tag with an example.

## 45-04 · Proving with an assistant

**The idea.** You own the statements; an assistant owns the proofs, and only inside the regions you give it. A **skeleton** is a Lean file in which you have written every definition and every statement, and proved the main theorem from its lemmas, with each lemma's proof left as `sorry` inside a GAP region. The statements are fixed before any proof exists, the plan is checked by the kernel, and each leaf is a small goal you can hand out.

**What a statement is.** Its text and the definitions it uses. A reply that keeps every theorem line and changes a definition has changed what is proved. The overlay rule refuses any edit outside the GAP regions of an exercise; `./prove ai-check <reply> --against <skeleton>` compares definitions and statements as Lean constants anywhere.

**Worked example.** The scoreboard skeleton states `best_is_max` and proves it as the pair `⟨best_mem xs h, fun x hx => le_best xs x hx⟩` before either lemma has a proof. `./prove deps` then marks `best_is_max` blocked, not sorry: its own proof is complete, and it waits on its lemmas. When both are proved, it turns proved without a change to its own text. `best_le`, the third lemma, has no edge into it; the plan does not need it, and the contract keeps it for other users of `best`.

**For programmers.** A skeleton is an interface with its contract tests written and its bodies stubbed: you own the signatures and the tests, the assistant fills bodies, and code review checks that nothing above a body moved.

**For mathematicians.** A skeleton is a blueprint the kernel has already checked: the main theorem is proved from named lemmas, so the only open questions are the lemmas, each a self-contained statement you could hand to a student or a machine.

**What to give an assistant.** The file; the rules (edit only `sorry` bodies inside GAP regions, no new `axiom`, `sorry`, `native_decide`, `set_option` or macro, no `check.toml` or `solutions/`, stop and ask if a statement looks wrong); and the goal and the error copied verbatim from the Infoview or `./prove goals`. A paraphrase drops the hypotheses, the names and the types.

**Where its code runs.** Elaborating a file runs its `#eval`, `run_cmd` and elaborator code; `initialize` runs when another file imports it; a macro only rewrites text, and matters through what it expands to. In the dev container that code reaches the network, the repository with `.git`, and forwarded credentials. Read the diff before you run anything. Only a sandbox, `lake comparator` under `bwrap` on a Linux host or in CI, blocks them.

**The real mistakes.**

- Accepting a reply because no theorem line changed. `ai-check` reports the changed `best`:

```text
  definition-bodies: `TopScoreReply.best` is not the definition the contract supplies: its body changed.
```

- Restoring the definition and keeping the reply's proofs. They were made for the reply's definition, and Lean says so (`demos/RestoredBest.lean`):

```text
error: Type mismatch
  Nat.le_max_left x (best ys)
has type
  x ≤ max x (best ys)
but is expected to have type
  x ≤ best (x :: ys)
```

- Treating an `AGENTS.md` as enforcement. It is guidance an agent can ignore; statement locks, CODEOWNERS with required review, and a sandbox are what enforce.

**Read more.** [Validating a Lean Proof](https://lean-lang.org/doc/reference/4.36.0/ValidatingProofs/) in the Lean reference manual: what checking a proof covers, why code in a build can do anything, and why a challenge's statement and definitions must be read by people.

## 45-05 · What large AI-assisted formalizations show

**The idea.** Three words mean three different things. A theorem is **proved** when someone gives an argument that it holds; it is **formalized** when someone, or something, writes that argument in a proof assistant's language; it is **checked** when a checker confirms that the formal proof proves the formal statement from stated axioms. None of them says that the formal statement is the theorem people meant. People read statements; checkers read proofs.

Four large projects show the split.

<!-- lint-allow: number reason=approved wording, AUTHORING §12.8 -->
In September 2026 Anthropic announced a complete Lean formalization of Fermat's Last Theorem, produced largely autonomously by an AI model, following Darmon–Diamond–Taylor's exposition of Wiles's proof, about 13 million lines, using only the three standard axioms, checked with comparator and an independent kernel, on an older Lean and Mathlib than this course's pin. Wiles proved the theorem; this is a formalization. The human-led Imperial project continues with different goals. Its statement is Mathlib's, which people wrote years earlier. The sources add that dozens of AI agents worked on it for 11 days, building on human-written Lean (Mathlib, the Imperial project, flt-regular); that the proof is likely much longer than it needs to be; and that the two checks are the authors' own runs, which anyone with the hardware can repeat.

<!-- lint-allow: number reason=the final report's counts of laws, implications and formalized results -->
The Equational Theories Project settled all 22,028,942 implications between 4,694 magma laws. Lean checks a generating set of them (about 10,700 implications and 587,000 refutations); programs outside Lean extend those to the whole graph by transitivity and duality (final report, §3). Modern AI played no major role, Tao writes, partly because the work was largely done in 2024, before the most recent models, and because automated provers were far cheaper. Tau Ceti, as of December 2026: an AI-authored Lean math library, downstream of Mathlib, built from human roadmaps with adversarial AI review; incubated by the Lean FRO and the Mathlib Initiative. All its material is AI-generated, statements included; its AI reviewers compare statements with the roadmaps: a review, not a check. PFR: formalized in about three weeks in late 2023 by a team led by Terence Tao, from a blueprint. In every case the check covered the proof of the Lean statement, not whether that statement is the one meant; in Tau Ceti AI models write the statements and AI reviewers compare them with the roadmaps.

**Worked example.** Mathlib's `FermatLastTheoremWith R n` says: for all a, b and c in `R`, none of them 0, aⁿ + bⁿ is not equal to cⁿ. `FermatLastTheoremFor n` takes `R` to be `ℕ`, and `FermatLastTheorem` asks it for every n at least 3. Mathlib also proves `¬FermatLastTheoremFor 2`: at 2, 3² + 4² = 5² is a solution, so the definition accepts a known case and says something. That is the shape of a kill.

**For programmers.** A verified component inside an unverified system moves the risk to the boundary. Cedar, a language for access policies, is the lesson's example: AWS writes executable Lean models of Cedar's components, proves properties about them, and checks the Rust implementation against them with differential random testing ([How We Built Cedar](https://arxiv.org/abs/2407.01688)). What is proved is about the model; what links the model to the shipped code is testing, on the inputs sampled.

**For mathematicians.** A checker frees the referee from line-by-line checking and leaves the statements, the definitions and the significance to people, which is where a referee's judgement mattered most.

**The real mistakes.**

- Reading "formalized largely by AI" as "discovered by AI". The mathematics is Wiles's; the formalization is new.
- Reading "the whole implication graph" as "all checked in Lean". Lean checks a generating set; programs outside Lean close the rest.
- Reading "checked by comparator and an independent kernel" as "the statement is right". Comparator confirms the proof proves the challenge statement; whether the challenge says what was meant is read by people.
- Asking `decide` to confirm a false claim about a finite magma. It evaluates the table and says so:

```text
Tactic `decide` proved that the proposition
  ∀ (x y z : Bool), (!(!(x && y) && z)) = !(x && !(y && z))
is false
```

That message is a counterexample, and its negation is the theorem to prove.

**Read more.** [Formalizing Fermat's Last Theorem](https://www.anthropic.com/news/formalizing-fermats-last-theorem) and [its repository](https://github.com/anthropics/fermats-last-theorem); [the Equational Theories Project's final report](https://arxiv.org/abs/2512.07087); [Tau Ceti](https://lean-lang.org/use-cases/tau-ceti); [PFR](https://teorth.github.io/pfr); [Validating a Lean Proof](https://lean-lang.org/doc/reference/4.36.0/ValidatingProofs/) in the Lean reference manual.
