---
id: 45-05
title: What large AI-assisted formalizations show
minutes: 42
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
lab: proof-theater
lab_model: 45-proofs-in-an-ai-world/examples/MagmaLaws
figures: [I146, I4505]
recall: [45-02-a, 45-03-a, 12-01-b]
skills: [evidence]
milestone: 0
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

Three cards come back. From {{lesson 45-02}}: three ways a green report misleads, and the check that finds each. From {{lesson 45-03}}: the audit loop, which reads the statement, the axioms and the witnesses before it trusts a proof. From {{lesson 12-01}}: how to test whether a statement says what you meant. In those lessons the package was one file of a few hundred lines. Today the packages are projects of thousands of files, some written largely by AI, and the same three questions decide what each one shows: what statement was proved, and who read it; what the proof rests on; and what the check left out.

## COMMIT

<!-- lint-allow: number reason=the statement of Fermat's Last Theorem and the decade of Wiles's proof, not counts -->
A **formalization** of a theorem is a proof of it written in a proof assistant's language, so that a checker can verify every step. Fermat's Last Theorem says that for no whole number n of 3 or more do positive whole numbers a, b and c satisfy aⁿ + bⁿ = cⁿ. Andrew Wiles proved it in the 1990s, with a final step done jointly with Richard Taylor, in a long argument from advanced number theory.

```commit
id: a
kind: choice
prompt: A headline says that an AI formalized a famous theorem in Lean and that two checkers agree. Which follow-up claim may a careful reader make from it?
choice: x | An AI model found a proof of the theorem that people did not have before. | misc=formalized-means-ai-discovered
choice: y | Some Lean statement has a checked proof; whether it is the theorem people mean is a separate question. | correct
choice: z | The Lean statement is the theorem as mathematicians mean it, since both checkers agree. | misc=checked-means-statement-right
choice: w | The proof will build on this course's version of Lean, since the checkers accepted it. | misc=proof-builds-on-any-version
feedback: x | "Formalizes" means a proof was written out in Lean and checked; it says nothing about the proof being new. For a theorem people have already proved, a formalization usually follows their proof, and the reveal shows that this one did.
feedback: z | Both checkers answer one question: does this proof prove this statement, with these axioms? Neither reads the statement for its meaning. That a statement says what mathematicians mean is checked by people reading it.
feedback: y | Right. The checkers settle that the proof proves its Lean statement from the axioms it lists. Whether that statement is the famous theorem is settled by people reading it, and the headline says nothing about who did.
feedback: w | Libraries rename and change definitions between versions ({{lesson 45-01}}), so a proof that builds on one version can fail on the next. Two checkers accepting it on their version says nothing about yours.
```

The LAB holds two theorems about a **magma**, a type with one operation, `op : α → α → α`, and no rule assumed about it: numbers with `+`, `Bool` with "and", any table of answers. A **law** is an equation that must hold for all elements, such as associativity, `op (op x y) z = op x (op y z)`. A law **implies** another when every magma that satisfies the first also satisfies the second. `leftProj_assoc` says the left-projection law (`op x y = x`) implies associativity; `comm_not_assoc` says commutativity (`op x y = op y x`) does not.

```commit
id: b
kind: choice
prompt: Which of the two theorems needs an argument about every magma, and which needs only one magma?
choice: x | Both need only one table each: a law is checked by computing it on a table. | misc=theorem-is-a-test-case
choice: z | Both need every magma: one table cannot show anything about all magmas. | misc=one-example-settles-nothing
choice: w | `comm_not_assoc` needs every magma; `leftProj_assoc` needs one table. | misc=implication-vs-refutation-swapped
choice: y | `leftProj_assoc` needs every magma; `comm_not_assoc` needs one magma, a table. | correct
feedback: x | A table settles one magma. "Implies" is a claim about every magma, including ones on types too large to tabulate, so it needs an argument that works for all of them.
feedback: y | Right. An implication is a "for every" claim and needs a proof; a non-implication is the claim that some magma breaks it, and one magma is enough.
feedback: z | "Does not imply" says that some magma meets the first law and fails the second. One such magma proves it, as one counterexample refutes any "for every" claim.
feedback: w | It is the other way round. "Implies" speaks of every magma; "does not imply" needs one magma that meets the first law and fails the second.
```

## LAB

The Equational Theories Project, one of the projects in this lesson, asked the commit's question many times over. `examples/MagmaLaws.lean` holds it at toy size.

:::lab proof-theater model=45-proofs-in-an-ai-world/examples/MagmaLaws caption="What you're looking at: the Equational Theories Project's question at toy size: one law implies another in every magma (rewriting), and another implication fails in one small magma (a table Lean checks with decide)."
Step through `leftProj_assoc` first, then `comm_not_assoc`. At each step, say which of the two kinds of argument the step belongs to.
:::

:::reveal a
A Lean statement has a checked proof, and whether that statement is the theorem people mean is a separate question. Here is the announcement behind the headline, in the course's approved wording:

<!-- lint-allow: number reason=approved wording, AUTHORING §12.8 -->
In September 2026 Anthropic announced a complete Lean formalization of Fermat's Last Theorem, produced largely autonomously by an AI model, following Darmon–Diamond–Taylor's exposition of Wiles's proof, about 13 million lines, using only the three standard axioms, checked with comparator and an independent kernel, on an older Lean and Mathlib than this course's pin. Wiles proved the theorem; this is a formalization. The human-led Imperial project continues with different goals. Sources: [the announcement](https://www.anthropic.com/news/formalizing-fermats-last-theorem), [the repository](https://github.com/anthropics/fermats-last-theorem), and [the Lean FRO's page on the Imperial project](https://lean-lang.org/use-cases/flt).

<!-- lint-allow: number reason=the announcement's agent count, days and tokens, quoted from the source -->
What the sources add, as of {{date build}}: the announcement (4 September 2026) says dozens of AI agents worked for 11 days and used about six billion output tokens, and that the proof "is likely much longer than it needs to be". The repository's README says the Lean sources were produced by AI agents building on human-written open-source Lean (Mathlib, the Imperial project and flt-regular, a formalization of Kummer's theorem, the case of regular prime exponents), are "written to be checked rather than read", with machine-generated names, and that "What no tool can check is that each intermediate theorem means what its name suggests".

An **exposition** is a written account of a proof, here the account by Darmon, Diamond and Taylor of Wiles's proof. The **Imperial project** is a formalization of Fermat's Last Theorem at Imperial College London, led by Kevin Buzzard. By the authors' report, comparator confirmed that the theorem proved is Mathlib's statement, and a second kernel, written independently, accepted the whole development. "An AI found a proof" confuses a formalization with a discovery; "the statement must say what people mean" confuses a check of the proof with a reading of the statement. Figure I146 in REASON lays out what each check covered.
:::

:::misconception M13 src=chapters/45-proofs-in-an-ai-world/demos/StaleName.lean
A proof built on one version of Lean and Mathlib is evidence about that version. On another version, names change and definitions move, as `demos/StaleName.lean` showed in {{lesson 45-01}}. The 2026 Fermat repository pins its own older toolchain for that reason, and this course does not rebuild it.
:::

:::reveal b
`leftProj_assoc` needs every magma, and its proof never looks at the type: three rewrites with the law. `comm_not_assoc` needs one magma, `nand` on `Bool`, "not both": `nand a b` is `!(a && b)`, where `!` is "not" and `&&` is "and". Its table is symmetric, so it is commutative, and at `true`, `true`, `false` the two sides of associativity differ (`demos/NandTable.lean` pins both):

```lean src=chapters/45-proofs-in-an-ai-world/demos/NandTable.lean lines=13-19
```

After `unfold`, the goal of `comm_not_assoc` is a closed statement about `Bool`, and `decide` evaluates all eight triples.
:::

## REASON

If you chose "an AI model found a proof", you read *formalized* as *discovered*. If you chose "the statement must say what people mean", you read *checked* as *read*. Three words, three different claims:

- **Proved**: a person or a machine gave an argument that the theorem holds. Wiles proved Fermat's Last Theorem.
- **Formalized**: someone, or something, wrote a proof in a proof assistant's language.
- **Checked**: a checker confirmed that a formal proof proves a formal statement, from stated axioms.

None of the three says the formal statement is the theorem people meant. That is read by people, and it is the question this lesson asks of each project.

:::figure I4505 caption="What you're looking at: an implication proved for every magma by rewriting with the law, and a non-implication refuted by one table, nand on Bool, at the triple true, true, false." misread="checking one table proves a law holds in every magma"

### What each check covered

:::figure I146 caption="What you're looking at: four large formalizations, each with the same five fields: intent, statement, proof, what it rests on, and what checked it; every check covers the proof, not whether the statement is the one meant." misread='"formalized" means "AI proved it"'

The rows differ in who wrote the proof: AI agents building on human-written Lean, people with automated provers, AI models, a team of people. They differ in who wrote the Lean statement too: in three rows people did, and in Tau Ceti AI models do, from roadmaps people write. They agree on what the check covered: the proof of the Lean statement (in the Equational Theories Project, of a generating set of its results). Lean's kernel, the small checker that every rung of the trust ladder relies on ({{lesson 41-05}}), checks a proof the same way whoever wrote it, and none of the checks reads a statement for its meaning.

### The Fermat formalization

What was proved: Mathlib's statement. On the course's pin it unfolds in three definitions, printed by `demos/FermatStatement.lean` in the math package; the formalization was checked against an older Mathlib's:

```lean src=math/chapters/45-proofs-in-an-ai-world/demos/FermatStatement.lean
/--
info: def FermatLastTheorem : Prop :=
∀ n ≥ 3, FermatLastTheoremFor n
-/
#guard_msgs in
#print FermatLastTheorem

/--
info: def FermatLastTheoremFor : ℕ → Prop :=
fun n => FermatLastTheoremWith ℕ n
-/
#guard_msgs in
#print FermatLastTheoremFor

/--
info: def FermatLastTheoremWith.{u_1} : (R : Type u_1) → [Semiring R] → ℕ → Prop :=
fun R [Semiring R] n => ∀ (a b c : R), a ≠ 0 → b ≠ 0 → c ≠ 0 → a ^ n + b ^ n ≠ c ^ n
-/
#guard_msgs in
#print FermatLastTheoremWith
```

Read aloud: for every n at least 3, the statement for n holds (`∀ n ≥ 3, …` is read "for every n with n ≥ 3"); the statement for n is the general one taken in `ℕ`, the natural numbers; and the general one says that in a number system `R`, for all a, b and c, none of them 0, aⁿ + bⁿ is not equal to cⁿ. `≠` is read "is not equal to" and typed `\ne`. Three pieces of notation in the last definition: `.{u_1}` and `Type u_1` say that `R` may be a type at any level of Lean's hierarchy of types; `[Semiring R]` asks Lean to find, by itself, the proof that `R` is a **semiring**: a type with `+` and `×` and the numbers 0 and 1, where both operations are associative, `+` is commutative, `×` distributes over `+`, and 0 times anything is 0 (`×` need not commute). Three short definitions, which a mathematician can check against the textbook statement in a few minutes. The proof is millions of lines; the statement is not. Mathlib also proves the statement false at n = 2, `not_fermatLastTheoremFor_two`:

```lean src=math/chapters/45-proofs-in-an-ai-world/demos/FermatStatement.lean
/-- info: not_fermatLastTheoremFor_two : ¬FermatLastTheoremFor 2 -/
#guard_msgs in
#check not_fermatLastTheoremFor_two
```

:::fold Write something before opening: why would a library prove that a famous statement fails for n = 2?
<!-- lint-allow: number reason=exponents, a Pythagorean triple and the line range of a cited Mathlib source, not counts -->
Not because 2 is a counterexample to Fermat's Last Theorem: the theorem is about exponents of 3 or more, and nobody claimed otherwise. It is a test of the definition. Suppose a typo made the definition reject every equation, solvable or not. It would then reject 3² + 4² = 5² too. Mathlib refutes `FermatLastTheoremFor 2` by applying the statement to that one solution, 3, 4, 5 (`Mathlib/NumberTheory/FLT/Basic.lean`, lines 70–71 on the pin's Mathlib, under `math/.lake/packages/mathlib/`). It is a kill of {{lesson 12-04}}, the way one magma refutes a non-implication in the LAB.
:::

<!-- lint-allow: number reason=the build's hours, jobs and memory and the patch count, quoted from the repository's README -->
What it rests on: the three standard axioms, the kernel, and the checkers. Comparator ({{lesson 41-05}}) builds the proof in a sandbox and confirms that the theorem proved is the challenge statement, here Mathlib's. An independent kernel is a second checker, written separately, so that one bug in one kernel cannot pass a wrong proof alone; this one is nanoda, written in Rust, one of the external checkers listed in the reference manual's chapter [Validating a Lean Proof](https://lean-lang.org/doc/reference/4.36.0/ValidatingProofs/). The authors report that comparator and nanoda accepted the development, nanoda run with four patches of their own: one for progress output and three that speed up its search for definitional equality, none of which, they say, changes a typing rule. These are the authors' runs, so self-reported; anyone with the hardware can repeat them (the README gives about 5.5 hours at 96 parallel jobs and 153 GB of memory for the build, and about 15 hours for comparator).

What it left out: whether Mathlib's statement is the theorem people mean. People wrote it and read it years before 2026, and you have now read it too. It also left out every version but its own: the proof targets an older Lean and Mathlib than this course's pin. What the pin does have is Mathlib's proof of one case, n = 4, with its axioms:

```lean src=math/chapters/45-proofs-in-an-ai-world/demos/FermatStatement.lean
/-- info: fermatLastTheoremFour : FermatLastTheoremFor 4 -/
#guard_msgs in
#check fermatLastTheoremFour

/-- info: 'fermatLastTheoremFour' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms fermatLastTheoremFour
```

That is a case Mathlib proves on this pin, by a different, older argument; it is not part of the 2026 proof. The Imperial project continues with different goals: it formalizes a modern version of the proof and contributes its definitions to Mathlib.

### The Equational Theories Project

<!-- lint-allow: number reason=the final report's counts of laws, implications and formalized results -->
The Equational Theories Project settled all 22,028,942 implications between 4,694 magma laws. Lean checks a generating set of them (about 10,700 implications and 587,000 refutations); programs outside Lean extend those to the whole graph by transitivity (if one law implies a second and the second a third, the first implies the third) and duality (each law has a mirror image with the operation's two inputs swapped) ([final report](https://arxiv.org/abs/2512.07087), §3; [project page](https://teorth.github.io/equational_theories)). Each question was the LAB's, at scale: an implication proved for every magma, as `leftProj_assoc` is, or refuted by one magma, often a small table, as `comm_not_assoc` is. A refutation by table is where a decider earns its place. Ask `decide` whether `nand` is associative:

:::read-the-error 45-proofs-in-an-ai-world/demos/NandRefutes
- Lean underlines line {{fact 45-proofs-in-an-ai-world/demos/NandRefutes first_error_line}}, the `decide` line of `nand_assoc`.
- "Tactic `decide` proved that the proposition … is false" means `decide` evaluated the whole closed statement, every triple of `Bool`, and got `false`. It is not stuck, as it is on a goal with free variables ({{lesson 10-02}}): it found the claim wrong.
- The cause is the claim, not the proof: `nand` is not associative. On `true`, `true`, `false` the two sides differ, as Figure I4505 shows.
- The fix is the negation, `¬ Assoc Bool nand`, which is provable; `45-05-st` has you prove it. For a finite magma, a decider's "false" is a counterexample, and that is how a non-implication gets checked.
:::

<!-- lint-allow: number reason=the tool name lean4checker, not a count -->
The project checked its tables with `decide` and its relatives, never with `native_decide`, whose proofs rest on an extra axiom for compiled code ({{lesson 12-05}}): the final report says such tactics were not permitted, and that lean4checker confirmed no axiom outside a small trusted set was used (§3).

What the project's check left out: which laws were worth asking about, whether "law" was defined as meant, and the step from the generating set to the full graph, which ran outside Lean. People chose the list. Modern AI played no major role, Tao writes, partly because the work was largely done in 2024, before the most recent models, and because automated provers were far cheaper and already settled most of what the newer tools could ([his account](https://terrytao.wordpress.com/2025/12/09/the-equational-theories-project-advancing-collaborative-mathematical-research-at-scale/); the final report, §11, lists the limited uses). The organising tools were a blueprint, automated theorem provers that search for proofs and counterexamples, and Lean's kernel.

### Tau Ceti

<!-- lint-allow: number reason=the audit loop's step numbers, not a count -->
As of {{date build}}, Tau Ceti is an AI-authored Lean math library, downstream of Mathlib, built from human roadmaps with adversarial AI review; incubated by the Lean FRO and the Mathlib Initiative ([project page](https://lean-lang.org/use-cases/tau-ceti)). Downstream means it builds on Mathlib and defers to Mathlib's choices. Its page says Lean's kernel checks every proof the AI contributors write. The intent comes from roadmaps, which people write; AI reviewers compare the definitions and statements with a roadmap's intent. The page says all the material is AI-generated, statements included, and that so far the evidence is that adversarial AI review makes it "good enough" to build on. That review is the audit loop of {{lesson 45-03}}, steps 4 and 5, run by AI: a review, as a referee's report is, not a proof check. A wrong statement that a reviewer misses would still be proved and still be checked.

### PFR, the human-led baseline

The polynomial Freiman–Ruzsa conjecture (PFR) is a statement of additive combinatorics: roughly, a set that is nearly closed under addition is close to a subgroup. <!-- lint-allow: number reason=dates of the cited posts -->
Its proof was formalized in about three weeks in late 2023 by a team led by Terence Tao ([project page](https://teorth.github.io/pfr)): Tao's [tour of its blueprint](https://terrytao.wordpress.com/2023/11/18/formalizing-the-proof-of-pfr-in-lean4-using-blueprint-a-short-tour/), dated 18 November 2023, says the project had been launched less than a week before, and in a comment on that post on 5 December 2023 he recorded that "the entire dependency graph is now green". The team worked from a **blueprint**, a document that lists every lemma with its statement and what it uses, so that contributors can prove lemmas in parallel ({{lesson 42-05}}; if your path took the math branch, you met PFR in {{lesson 36-05}}). People wrote the Lean statement from the paper; the proof rests on the standard axioms. Every row of Figure I146 has the same core: Lean's kernel checks a proof of a Lean statement. Who wrote the statements differs: people in PFR and Fermat, people choosing the law list in the Equational Theories Project, AI models in Tau Ceti. So does who wrote the proofs.

### What this means

:::two-handed math name="Fermat's statement"
The scarce human work moves to statements and definitions. Mathlib's `FermatLastTheoremWith` takes any semiring, so read it the way you read any general definition: what does `a ≠ 0` mean in `ℕ`, and would `0 < a` say the same? It would; in `ℕ`, nonzero is positive. The repository's headline theorem, `fermat_last_theorem` ([its file](https://github.com/anthropics/fermats-last-theorem/blob/main/Theorems/Thm_fermat_last_theorem.lean)), states exactly that elementary form, with `0 < a`, `0 < b` and `0 < c`, while comparator checked the build against a challenge file that states the theorem with Mathlib ([`verification/comparator/Challenge.lean`](https://github.com/anthropics/fermats-last-theorem/blob/main/verification/comparator/Challenge.lean)). The kill at n = 2 tests that the definition accepts a known solution, and `fermatLastTheoremFour` is a case you can use today (the math-lens item `45-05-ex2m` applies it over the integers). A blueprint is a contract between mathematicians and whoever proves its lemmas, people or AI.
:::

:::two-handed code name="a verified component"
Cedar is a language for writing access policies, the rules that say who may do what. AWS writes executable Lean models of Cedar's components, proves properties about them, and checks the Rust implementation against them with differential random testing (AWS's own account: [How We Built Cedar: A Verification-Guided Approach](https://arxiv.org/abs/2407.01688); [Lean FRO use case](https://lean-lang.org/use-cases/cedar/)): random inputs run through both the model and the shipped code, and any difference in their answers is a bug. What is proved: properties of the model. What is tested: that the shipped code gives the same answers as the model, on the inputs sampled. The gap between the two is the model gap of the evidence table ({{lesson 12-05}}), and it is the scoreboard of {{lesson 45-02}} at scale: the contract and the model are yours, the proofs can be anyone's.
:::

:::paper
Claim: in every magma that satisfies the left-projection law, the operation is associative. Let `op` satisfy `op x y = x` for all `x` and `y`, and take any `x`, `y`, `z`. The left side `op (op x y) z` is `op x y` by the law (the first input is `op x y`), and that is `x` by the law again. The right side `op x (op y z)` is `x` by the law, since its first input is `x`. Both sides equal `x`. No property of the type was used, so the argument holds for every magma at once; this is why an implication needs a proof and not a table.
:::

:::not-proved scope=system
A formalization does not buy confidence in a statement nobody read: the kernel checks the proof against the statement as written. It does not buy the next version: the 2026 Fermat proof targets older releases than this course's pin. It says nothing about other theorems in the same paper, which are separate statements with separate proofs, or about the software that runs on top of a verified component, as Cedar's tested Rust code shows. The checks rest on the kernel, the checkers' own code and the three standard axioms.
:::

:::from-code
A verified component inside an unverified system is common in practice: a parser proved against its grammar, called by a service that is not. The proof moves the risk to the boundary. Ask what the caller assumes about the component, and whether the component's theorem states it. In the Core `45-05-ex2` you state what the leaderboard page assumes, and prove it for the team's model of the page, not for the page.
:::

:::from-math
A referee reads a paper's statements and its argument and judges both. A proof checker judges only the second, completely. A formalization therefore frees the referee from line-by-line checking, and leaves the statements, the definitions and the significance to people, which is where the referee's judgement mattered most.
:::

### What comes next

This is the last lesson of chapter 45. On the Mastery path for mathematics, chapter 46, Mathlib in depth, comes next. On both Mastery paths, two steps remain, and `./prove next` names the first. First, a metaprogramming capstone: `reflect` finishes the tactic of {{lesson 44-04}}, a tactic that proves every propositional tautology by reflection, if you want to build automation; `audit-tool` turns this chapter's audit loop into a command, `#audit`, that reads every theorem of a file for what {{lesson 41-05}} taught you to check, if you want to review other people's proofs. Then two mastery drills, two hours each on a blank page in a domain no lesson has used. The site's [Mastery page](/learn/prove-it/mastery/) lists, for your path, what Mastery asks you to show: every gate on the path passed once without hint 3 or 4, the checkpoints, two capstones (your branch's and a metaprogramming one), the two drills, and your calibration, shown and never graded.

Chapter 00 began with a claim that held for forty cases and failed at the next one. A checker settles such a claim for every case, whoever writes the proof; deciding which claim is worth checking was your part then, and it still is.

## IN YOUR EDITOR

Open `chapters/45-proofs-in-an-ai-world/examples/MagmaLaws.lean` and put the cursor on line {{fact 45-proofs-in-an-ai-world/examples/MagmaLaws#n4 line}}, the `unfold Assoc nand` step of `comm_not_assoc`. After it runs, the Infoview shows:

:::state 45-proofs-in-an-ai-world/examples/MagmaLaws@n4 after

The goal has no free variable: `x`, `y` and `z` are bound by its `∀` and range over `Bool`, and the rest is `Bool` values, `!` ("not") and `&&` ("and"), so `decide` can evaluate it; the hypothesis `h` in the context does not matter to `decide`, which reads only the goal. On the Math lens, also open `math/chapters/45-proofs-in-an-ai-world/demos/FermatStatement.lean` and hover over each name to read its definition. Then check this lesson's exercises:

```sh
./prove check 45-05
```

The Warm-up's starter reports:

:::expected 45-proofs-in-an-ai-world/exercises/05-ex1-one-law-implies-another/MagmaImplication

## PRACTICE

**Warm-up** (`45-05-ex1`, 5 minutes): prove that the right-projection law implies associativity in every magma, and refute "associativity implies commutativity" with one magma on `Bool`.

**Core, code** (`45-05-ex2`, 8 minutes): a team's release notes make three claims about its verified scoreboard library. Name the theorem that covers each claim, or `none`, prove the witness that shows the main theorem's hypothesis can hold, and state the theorem the leaderboard page relies on, which the release never proved.

**Core, math** (`45-05-ex2m`, 8 minutes): apply Mathlib's `fermatLastTheoremFour` to prove the case n = 4 over the integers, and the case n = 12. Its folder is `math/chapters/45-proofs-in-an-ai-world/exercises/05-ex2m-fermat-four-over-the-integers/`, in the math package.

**Off the clock.** The Stretch `45-05-ex3` settles three implications between magma laws, each by a proof for every magma or by one magma that refutes it. The read-the-state item `45-05-st` asks three questions about the states of `comm_not_assoc`, then has you prove the negation of the claim in `demos/NandRefutes.lean`.

:::exercises

## EXPLAIN IT

Open `chapters/45-proofs-in-an-ai-world/NOTES.md` (run `./prove notes 45` first if it does not exist yet) and answer the three prompts under 45-05, about the Warm-up's `rightProj_assoc` or the Core you chose. For the first prompt, say what the statement claims about every magma, or about the release. For the second, name the hypothesis or law that, removed or changed, makes the statement false, and the magma or board that shows it. For the third, say what the check leaves to a person, as the four projects of this lesson do.

Compare your answers with "45-05 check your explanation" in `chapters/45-proofs-in-an-ai-world/HINTS.md`.

## CARDS

```card
id: 45-05-a
q: What did the 2026 Fermat formalization's check cover, and what did people still check?
a: A Lean proof of Mathlib's statement with the three standard axioms, checked, by the authors' report, with comparator and an independent kernel. People wrote and read the statement (and Mathlib proves the statement for exponent 2 false, so the definition is not true of every exponent). The proof follows Wiles's, via Darmon–Diamond–Taylor; it targets an older Lean and Mathlib than the course's pin.
```

```card
id: 45-05-b
q: In the Equational Theories Project, how is a non-implication between two laws checked in Lean?
a: By one magma, often a small finite table, that satisfies the first law and not the second; `decide` checks the table. An implication needs a proof that works for every magma.
```
