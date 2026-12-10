---
id: 03-04
title: What counts as a proof
minutes: 40
track: essentials
branch: spine
lane: none
for_paths: []
experimental: false
explain: proof
introduces: []
constructs: [∣, \mid, "|", Nat.dvd_refl, Nat.dvd_trans, "#check"]
requires: []
lens: both
lab: proof-theater
lab_model: 03-statements-are-types/examples/DivisibilityChain
figures: [I41, I149, I303, I304]
recall: [03-02-b, 03-03-a, 00-01-a]
skills: [reading-goals, evidence]
milestone: 2
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

Three cards come back: what a proof of an "and" statement is, what a green build with a `sorry` warning does and does not tell you, and the claim from chapter 00 that held for forty tests and then failed. Answer each one in your head before you turn it over. Recall is never required, and the site shows only the cards that are due for you.

## COMMIT

So far in this chapter Lean has done the checking. This lesson asks what Lean checks, and whether a proof on paper has to meet the same standard. The examples use **divisibility** of natural numbers: "a divides b" means that b is a times some natural number. So 3 divides 12, because 12 = 3 · 4, and 5 does not divide 12. In Lean "a divides b" is written `a ∣ b`, with a thin vertical bar between the two numbers, typed `\mid` in the editor.

Two predictions. You can answer both from chapters 00 to 02, or from everyday sense.

```commit
id: a
kind: choice
prompt: "a divides b", written `a ∣ b`, means b = a · k for some natural number k. Your Lean proof of `a ∣ c` from `a ∣ b` and `b ∣ c` is one line, `Nat.dvd_trans hab hbc`. A reader asks for a proof on paper, from the definition. Which answer is a proof?
choice: x | Write down the Lean line: `Nat.dvd_trans hab hbc` is the proof, on paper too. | misc=M84
choice: y | b = a · k and c = b · m for some k and m, so c = a · (k · m), and a divides c. | correct
choice: z | Take a = 2, b = 4, c = 8: 2 divides 4, 4 divides 8, and 2 divides 8. | misc=M2
choice: w | None of them: only a proof that a machine has checked is rigorous. | misc=lean-only-proof
feedback: x | The line is Lean syntax that a paper reader cannot parse: `hab`, `hbc` and `Nat.dvd_trans` are never introduced on the page. And this reader asked for the argument from the definition. Citing a known fact is a valid step on paper, written in words the reader knows; a proof in one language does not turn into a proof in the other by itself.
feedback: y | Right. Each step comes from the definition, from the two assumptions, or from ordinary algebra, and the last line is the claim.
feedback: z | That checks one triple of numbers. The claim is about every a, b and c, and one example says nothing about the others. Chapter 00 showed a claim that held for forty tests and failed on the next one.
feedback: w | A paper proof is rigorous when every step follows from the assumptions, from earlier steps or from a named fact. Lean checks steps against that standard by machine. The machine makes the check reliable; it does not invent the standard.
```

```commit
id: b
kind: choice
prompt: You type `theorem t : 3 | 12 := by decide`, using the vertical bar key on your keyboard. What happens?
choice: z | Lean stops with a parse error before `decide` runs. | correct
choice: x | Lean proves that 3 divides 12. | misc=M88
choice: y | Lean proves "3 or 12", as `|` means "or" in many programming languages. | misc=bar-is-or
feedback: x | The divides symbol `∣` and the keyboard bar `|` are two different characters that look alike. Lean never sees "divides" here.
feedback: y | In Lean the keyboard bar is not "or". It starts one case of a `match`, as in the definitions by cases of chapter 02, and a case needs `=>` after its pattern.
feedback: z | Right. Lean reads the keyboard bar as the start of a `match` case and stops when no `=>` follows.
```

## LAB

Start with commit b. `demos/AsciiBar.lean` contains the line of the prompt, typed with the keyboard bar. This is what `./prove check` prints for it:

{{output 03-statements-are-types/demos/AsciiBar}}

Now commit a. `decide` proves `3 ∣ 12` by running the library's decision procedure for `∣` ({{lesson 01-05}}, or {{lesson 01-00}} on the fast lane). So why not prove the divisibility chain the same way? Here is the attempt, and the message Lean prints, locked in the comment by `#guard_msgs` (`demos/DecideNeedsNumbers.lean`):

```lean
/--
error: Expected type must not contain free variables
  a ∣ c

Hint: Use the `+revert` option to automatically clean up and revert free variables
-/
#guard_msgs in
theorem chain (a b c : Nat) (hab : a ∣ b) (hbc : b ∣ c) : a ∣ c := by
  decide
```

A **free variable** is a name such as `a` that stands for no particular number. Here the goal mentions `a`, `b` and `c`, so there is nothing fixed to compute with. And even the claim for every `a`, `b` and `c` ranges over all of ℕ, which no decision procedure can run through ({{lesson 03-01}} showed a claim about every `n` below a bound, which `decide` can settle). (The hint names an option of `decide` that this lesson does not use.) Checking examples, by hand or by machine, is not proving the general claim.

With both settled, practise reading divisibility goals:

:::lab proof-theater model=03-statements-are-types/examples/DivisibilityChain caption="What you're looking at: four one-step proofs about divisibility, with Lean's own goal before each step and a badge on each step. Step with Next and Previous (or the arrow keys)."
Before each step, read the goal aloud and say which hypothesis or named fact the step uses. The last proof has no hypothesis and no named fact. What does `decide` do there instead?
:::

Every step carries the SAFE badge of {{lesson 03-01}}.

:::reveal a
The correct answer is the one that starts "b = a · k and c = b · m". It unpacks the definition, uses both assumptions, does one piece of algebra, and ends with the claim. REASON builds this proof line by line and grades it.

"Take a = 2, b = 4, c = 8" checks one case, as `decide` did for `3 ∣ 12`. "Write down the Lean line" hands a paper reader syntax they cannot parse, when they asked for the argument from the definition. "None of them" mixes up who checks with what counts: the standard is the same on paper and in Lean.
:::

:::misconception M84 src=chapters/03-statements-are-types/demos/DvdDefinition.lean
A Lean proof and a paper proof meet the same standard, but one does not turn into the other by itself. On paper, `Nat.dvd_trans hab hbc` is syntax the reader cannot parse: `hab`, `hbc` and the fact's name are never introduced. "By transitivity of divisibility" would be a valid step for a reader who knows that fact; this reader asked for the argument from the definition, which unpacks `∣` into "b = a · k for some k", as `demos/DvdDefinition.lean` prints. Going the other way, a paper step such as "by associativity" needs a named fact or a tactic in Lean. Practise both directions.
:::

:::reveal b
Lean stops with a parse error ({{lesson 03-02}}): it could not even read the line as Lean, so nothing was checked. Read the first line of the LAB output that contains `error:`. Lean read the keyboard bar as the start of one case of a `match`, like the line `| 0 => true` in the definition of `isEven` ({{lesson 03-01}}; chapter 02 taught definitions by cases). After a case's pattern Lean waits for `=>`, so it stopped at `:=`. The second error comes from the same misreading: Lean took `3` alone as the type of the theorem, and a number is not a type (`Sort ?u` in the message means "some type").
:::

:::misconception M88 src=chapters/03-statements-are-types/demos/AsciiBar.lean
`∣` (read "divides", typed `\mid`) and `|` (the keyboard bar) are different characters. `a ∣ b` is a statement about two numbers. The keyboard bar separates the cases of a `match`. In many fonts they look the same, so when a divisibility statement fails to parse, check which bar you typed.
:::

:::figure I304 caption="What you're looking at: the two bars side by side, each with its code point, how to type it, and what it does in Lean, and the error that tells you which one you typed." misread="the two bars are the same key"

## REASON

### What counts as a proof

If you picked "write down the Lean line", you treated a proof as whatever convinces one checker. If you picked "take a = 2, b = 4, c = 8", you treated one example as evidence for every case. Here is what both miss.

:::familiar math
A **proof** of a claim is a finite list of statements. Each one is:

- a **hypothesis**: something the claim lets you assume ("assume a divides b");
- a **definition**, unpacked ("a divides b means b = a · k for some k");
- a **named fact**, a lemma proved before, applied to earlier statements ("by associativity of multiplication", or {{name Nat.dvd_trans}});
- a statement that follows from earlier statements in the list by a rule of logic: from "if P then Q" and P, conclude Q (in Lean, applying a function, {{lesson 03-02}}).

The last statement is the claim. "It is clear that" is fine on paper when the reader can supply the step; "a few numbers worked" never is.
:::

An example is not such a step. "2 divides 4, 4 divides 8, and 2 divides 8" is about three particular numbers, not about every `a`, `b` and `c`. In chapter 00 a claim held for forty tests and failed at the next input.

For its paper exercises the course sets one standard, "prove it from the definition", and grades with four questions, the **rubric**, here and in every gate's paper item:

1. Does it state what is assumed?
2. Does it unpack every definition it uses?
3. Is each step justified by a hypothesis, an earlier step or a named fact?
4. Does it end with the claim?

The question about unpacking definitions is this course's standard for paper exercises, not a law of proofs: "by transitivity of divisibility" is a valid paper step for a reader who knows the fact. Lean checks the last two questions mechanically: a step is a term, accepted only when its type is the statement it must prove, and the last type must be the claim. The first question is answered by the binders and hypotheses before the colon, such as `hab`. The unpacking question Lean does not ask: it accepts a cited lemma such as {{name Nat.dvd_trans}}. A step that does not fit is refused: the section on the two library facts shows one.

### The symbol `∣`

`a ∣ b` is read "a divides b"; you type `∣` as `\mid`, never with the bar key (commit b). It is a statement, of type `Prop` ({{lesson 03-01}}), as `demos/DvdCards.lean` shows:

```lean
/-- info: 3 ∣ 12 : Prop -/
#guard_msgs in
#check 3 ∣ 12
```

This lesson's symbols, with the new row first:

| Symbol | Read it as | Type it |
|---|---|---|
| `∣` | "divides" | `\mid` |
| `\|` | "the keyboard bar": starts one case of a `match` | the bar key |
| `∧` | "and" | `\and` |
| `→` | "implies" | `\to` |
| `⊢` | "the goal is" | `\\|-` |

:::figure I41 caption="What you're looking at: the reading and input card from chapters 00 and 01; this lesson's symbol table adds the row for ∣, read divides, typed \mid." misread="you must type Unicode by hand"

The usual conventions at 0 hold for Lean's `∣` on `Nat`. Two library facts say so (`demos/DvdCards.lean`): every number divides 0, since 0 = a · 0, and 0 divides only 0.

```lean
/-- info: Nat.dvd_zero (a : Nat) : a ∣ 0 -/
#guard_msgs in
#check Nat.dvd_zero

/-- info: Nat.eq_zero_of_zero_dvd {a : Nat} (h : 0 ∣ a) : a = 0 -/
#guard_msgs in
#check Nat.eq_zero_of_zero_dvd
```

:::deeper
What does Lean mean by `a ∣ b`? `#print` shows the definition behind the symbol (`demos/DvdDefinition.lean`):

```lean
/--
info: @[instance_reducible] def Nat.instDvd : Dvd Nat :=
{ dvd := fun a b => ∃ c, b = a * c }
-/
#guard_msgs in
#print Nat.instDvd
```

Ignore the bracketed tag, the name `Nat.instDvd` and the wrapper `Dvd Nat`: they say how Lean attaches the symbol `∣` to `Nat`. The part after `dvd :=` is a function that takes `a` and `b` and returns the statement "there exists a `c` with `b = a * c`" (`∃` is read "there exists", from the card in {{lesson 00-03}}; chapter 06 teaches it). That is the textbook definition, word for word. The paper proof in this lesson unpacks exactly this.
:::

### Two library facts

The library proves the two facts this lesson needs. `#check` prints them (`demos/DvdCards.lean`):

```lean
/-- info: Nat.dvd_refl (a : Nat) : a ∣ a -/
#guard_msgs in
#check Nat.dvd_refl

/-- info: Nat.dvd_trans {a b c : Nat} (h₁ : a ∣ b) (h₂ : b ∣ c) : a ∣ c -/
#guard_msgs in
#check Nat.dvd_trans
```

Read the first card aloud: "for any natural number a, a divides a", so `Nat.dvd_refl 6` proves `6 ∣ 6`. Read the second: "give me proofs that a divides b and that b divides c, and I give you a proof that a divides c", a function from proofs to a proof ({{lesson 03-02}}). The curly braces mark `a`, `b` and `c` as **implicit arguments** ({{lesson 01-04}}, or {{lesson 01-00}} on the fast lane): Lean fills them in from the proofs you pass.

The order of the two proofs matters. `demos/ChainWrongOrder.lean` gives the link to `c` first:

```lean
theorem chain (a b c : Nat) (hab : a ∣ b) (hbc : b ∣ c) : a ∣ c :=
  Nat.dvd_trans hbc hab
```

Lean refuses:

:::expected 03-statements-are-types/demos/ChainWrongOrder

Lean underlines `hab`, the second argument, on line {{fact 03-statements-are-types/demos/ChainWrongOrder first_error_line}}. The result must be `a ∣ c`, so the second argument must prove that something divides `c`: the type `?m ∣ c` in the message, where `?m` is a number Lean has not worked out yet. `hab` ends at `b`, so it does not fit. In the application line, Lean prints your `hbc` as `?m` too, because it set the first argument aside. Each `?m` is a placeholder for something not yet filled, and two of them need not be the same thing. The link from `a` goes first, as in the sentence.

### One claim, three languages

Here is one claim in prose, in symbolic logic and in Lean, for each lens.

:::two-handed math name="the divisibility chain"
- Prose: "If a divides b and b divides c, then a divides c."
- Logic: ∀ a b c ∈ ℕ, a ∣ b ∧ b ∣ c → a ∣ c. Read `∀` as "for all" (typed `\forall`), `∈` as "in", and ℕ as "the natural numbers". `∧` binds more tightly than `→`, so the two links together are the "if" part.
- Lean, from `examples/DivisibilityChain.lean`:

```lean
theorem dvd_chain (a b c : Nat) (hab : a ∣ b) (hbc : b ∣ c) : a ∣ c := by
  exact Nat.dvd_trans hab hbc -- @at d2 -- @safe
```
:::

:::two-handed code name="the batch chain"
An export job splits `total` records into pages of `page` records, and each page into batches of `batch` records.

- Prose: "If the batch size divides the page size and the page size divides the total, then the batch size divides the total."
- Logic: ∀ batch page total ∈ ℕ, batch ∣ page ∧ page ∣ total → batch ∣ total.
- Lean, from the same file:

```lean
theorem batch_chain (batch page total : Nat) (hb : batch ∣ page) (hp : page ∣ total) :
    batch ∣ total := by
  exact Nat.dvd_trans hb hp -- @at d3 -- @safe
```
:::

The two proofs are the same line with other names. The three languages do not match word for word:

:::figure I303 caption="What you're looking at: the divisibility chain in prose, logic and Lean; lines join the parts that say the same thing, and notes say what changed form." misread="the Lean statement is a word-for-word translation of the sentence"

- "For all a, b, c" became **binders** before the colon: `(a b c : Nat)` names the numbers and their type. Binders before the colon say the same as `∀ a b c : Nat,` after it.
- "If a divides b and b divides c" became two **named hypotheses**, `hab` and `hbc`. The logic line joins the two with `∧`; Lean takes them one after the other. That is the same claim: `A → B → C` is read `A → (B → C)`, because the arrow groups to the right, and it is equivalent to `A ∧ B → C`.
- "Then a divides c" became the type after the colon.

:::deeper Two arrows or one "and": the same claim
`demos/CurriedArrows.lean` proves both directions, and checks the grouping and the binders:

```lean
/-- The arrow groups to the right: `A → B → C` is `A → (B → C)`, by `rfl`. -/
theorem arrows_group (A B C : Prop) : (A → B → C) = (A → (B → C)) := rfl

/-- From the "and" form to the two-arrow form: take the two proofs, pair them, apply `h`. -/
theorem pair_to_arrows (A B C : Prop) (h : A ∧ B → C) : A → B → C :=
  fun ha hb => h ⟨ha, hb⟩

/-- From the two-arrow form to the "and" form: split the pair, feed both halves to `h`. -/
theorem arrows_to_pair (A B C : Prop) (h : A → B → C) : A ∧ B → C :=
  fun p => h p.1 p.2
```

`p.1` and `p.2` are the two halves of the pair `p`. The same file checks with `#check` that `chain_binders`, with `(a b c : Nat)` before the colon, and `chain_forall`, with `∀ a b c : Nat,` after it, have the same statement.
:::

### A paper proof, graded

Here is the proof from commit a, written for a reader who knows the definition but not Lean's library.

:::paper
Let a, b and c be natural numbers, and assume that a divides b and that b divides c. By the definition of "divides", there is a natural number k with b = a · k, and there is a natural number m with c = b · m. Substituting the first equation into the second, c = (a · k) · m. By associativity of multiplication, (a · k) · m = a · (k · m). So c = a · (k · m), where k · m is a natural number. By the definition of "divides", a divides c.
:::

Now grade it with the rubric.

1. Assumed: the first sentence names a, b, c and both hypotheses.
2. Unpacked: "divides" is unpacked into k and into m, and packed again at the end.
3. Justified: substitution uses the two equations; regrouping cites associativity, a named fact.
4. Ends with the claim: "a divides c".

The Lean proof cites {{name Nat.dvd_trans}}; the paper proof unpacks the definition. Both are proofs, with steps of different sizes: one large step that someone else proved, or several small ones. Neither turns into the other by itself, so PRACTICE asks for both.

### The proof-patterns map

A **proof pattern** is the overall shape of an argument. Every proof in this chapter is a **direct proof**: start from the hypotheses and chain named facts until you reach the claim. Other shapes have their own Lean moves, mostly in later chapters.

:::figure I149 caption="What you're looking at: proof patterns, each with its idea, Lean move and lesson. Solid cards are usable now; dotted cards come later." misread="contradiction and contrapositive are the same move"

Two cards are yours now. A direct proof is a term, often written with `exact`. **Refuting by computing** shows that a claim about fixed values is false: its decision procedure answers `false`, and you prove `decide P = false`, its Bool form ({{lesson 03-01}}). That is one case, settled by running a program. A **counterexample** is a different move: it refutes a claim about every case with one case where it fails, as "every odd number is prime" fails at 9. In Lean that waits for chapter 06. Cases ({{lesson 05-02}}), proving not P ({{lesson 05-03}}), contradiction and contrapositive ({{lesson 05-06}}) and induction (chapter 08) come later. On the map, proving not P stops at the wall, False, because False is what it must reach; contradiction stops at the same wall and turns back, because from False it still has to get to C.

:::fold Write something before opening: contradiction and contrapositive both involve "not". How do they differ?
A proof by **contradiction** of a claim C assumes "not C" and ends at an impossibility, such as a statement and its opposite both holding. It proves C itself.

A proof by **contrapositive** of "P implies Q" proves a different statement, "not Q implies not P", directly: assume not Q, show not P. No impossibility needs to appear. It works because the two statements are equivalent in classical logic. Proving "P implies Q" from "not Q implies not P" needs excluded middle, which {{lesson 05-06}} names; the other direction does not.

Example: "if 6 divides n, then 3 divides n". Contrapositive: assume 3 does not divide n, and show that 6 does not divide n. Contradiction: assume 6 divides n and 3 does not, and derive an impossibility. In the figure the contradiction card stops at a wall and turns back to C, and the contrapositive card turns the arrow around; a separate wall card, proving not P, assumes P and reaches False, which needs no classical principle. Chapter 05 gives each its own Lean move.
:::

:::from-code
A specification often appears in three languages too: the sentence in a ticket ("retry only idempotent requests"), a predicate in code (`isIdempotent req`), and a type signature that a checker enforces. They drift apart the same way prose and Lean do. In shells `|` is a pipe and in regular expressions it is alternation, which is why your eye reads `∣` as a bar. In Lean, write `∣` for "divides" and keep `|` for `match`.
:::

:::from-math
Lean's `∣` on `Nat` is the textbook definition: `a ∣ b` when `b = a * c` for some `c`, so 0 divides 0 and every number divides 0. A theorem of the form "for all a, b, c, if … then …" is usually stated in Lean with binders and named hypotheses before the colon, as `dvd_chain` is. The proof patterns of an introduction-to-proofs text map onto Lean moves as the figure shows; for the patterns themselves, see D. J. Velleman, *How to Prove It: A Structured Approach*, 3rd ed., Cambridge University Press, 2019.
:::

:::not-proved
`dvd_chain` and `batch_chain` are about `Nat` only, not `Int`. Both rest on the library lemma {{name Nat.dvd_trans}} and its axioms. The file's axioms: {{fact 03-statements-are-types/examples/DivisibilityChain axioms}}: propositional extensionality, which says that two statements that imply each other are equal; it comes with the library's divisibility facts ({{lesson 03-03}} reads axiom lists). The batch chain says nothing about how a real export job splits its records: the job's code is not in the file.
:::

## IN YOUR EDITOR

Open `chapters/03-statements-are-types/examples/DivisibilityChain.lean` and put the cursor on line {{fact 03-statements-are-types/examples/DivisibilityChain#d2 line}}, the `exact Nat.dvd_trans hab hbc` line of `dvd_chain`. Before that step, the Infoview shows:

:::state 03-statements-are-types/examples/DivisibilityChain@d2 before

Read it in the three languages: the numbers `a b c : Nat` are the binders, `hab` and `hbc` are the two named hypotheses, and the line that starts with `⊢` (read "the goal is") is the type after the colon, the claim.

Check this lesson's exercises from the repository root:

```sh
./prove check 03-04
```

Before you fill any GAP, each exercise reports "starter state": the file is as shipped. It turns into "goal met: pass" when every GAP is filled and every check passes.

For the example file itself, `./prove check chapters/03-statements-are-types/examples/DivisibilityChain.lean` prints:

:::expected 03-statements-are-types/examples/DivisibilityChain

## PRACTICE

The **Warm-up** gives you a worked proof that cites {{name Nat.dvd_refl}}, then two gaps: one cites a fact, one chains two links. The **Core** comes in two variants of the same skill, citing the two library facts in the right order and building a pair. The code variant works on batch sizes, the math variant on a chain of divisors. Do either; both count. Each graded theorem with hypotheses ends with a supplied witness ({{lesson 03-02}}): the theorem applied to concrete numbers, which shows that its hypotheses can all hold at once.

Open them in your browser, without installing anything:

- Warm-up: {{live 03-statements-are-types/exercises/04-ex1-cite-the-fact/CiteTheFact}}
- Core, code: {{live 03-statements-are-types/exercises/04-ex2-batch-sizes/BatchSizes}}
- Core, math: {{live 03-statements-are-types/exercises/04-ex2m-divisibility-links/DivisibilityLinks}}

:::exercises

**Paper item** (off the grader, about 5 minutes). Prove on paper: "if a divides b, then a divides b · m, for every natural number m." Copy the frame below into `NOTES.md` under 03-04 and fill each blank.

```text
Let a, b and m be natural numbers, and assume that a divides b.
By the definition of "divides", there is a natural number k with b = ____ .
Then b · m = ____ = a · ( ____ ), by ____ of multiplication.
Since ____ is a natural number, by the definition of "divides", ____ .
```

Grade your answer with "03-04 paper rubric" in `chapters/03-statements-are-types/HINTS.md`: the same four questions as REASON.

## EXPLAIN IT

Run `./prove notes 03` once. It writes `chapters/03-statements-are-types/NOTES.md` with the prompts for every lesson of this chapter, and it never overwrites your answers. Answer the three prompts under 03-04, about the Core exercise you did (`03-04-ex2` or `03-04-ex2m`).

Compare your answers with "03-04 check your explanation" in `chapters/03-statements-are-types/HINTS.md`.

## YOUR THEOREM

This is milestone 2 of your own theorem. In {{lesson 01-05}} you tested a function or a formula from your own work or coursework, and you wrote down a claim about every input that you would like to prove. The fast lane skips that milestone: if you came by {{lesson 01-00}}, pick such a function or formula now and test it on a few inputs. Now write that claim in the three languages of this lesson:

1. One sentence of prose, as you would say it to a colleague.
2. One line of logic, with `∀` for "for all" and `→` for "implies".
3. One Lean statement, with `sorry` as its proof for now.

If you have no `my-proofs/` folder yet, run `./prove my-proofs init`; it copies the course's template, with `my-proofs/MyProofs.lean`, into the folder that git ignores. Put the Lean statement in your file from milestone 1 (`MyProofs.lean` from the template, or the file you made in {{lesson 01-05}} on the core paths), below your tests and inside its `namespace`. A shape to fill in:

```text
theorem my_claim (x : Nat) (h : …) : … := sorry
```

The binders before the colon are the "for all" part, each `h` is one "if" part, and the type after the colon is the "then" part. Then, from the repository root:

```sh
./prove check my-proofs/MyProofs.lean
./prove axioms my-proofs/MyProofs.lean
```

Read what the check says about your theorem, and find `sorryAx` in its axiom list: the hole, as in {{lesson 03-03}}.

Compare your three versions. Which words of the sentence became binders, which became named hypotheses, and which became the type after the colon? Did writing the Lean line force you to decide something the sentence left open, such as the type of a number, or what happens at 0? Write each decision down: the capstone, milestone 8 (`capstones/your-theorem/`), asks for the English and the Lean side by side in its `STATEMENTS.md`, and for each decision in its `DECISIONS.md`. Keep your own work in a private repository, never in a public fork of this course.

## CARDS

```card
id: 03-04-a
q: Name the proof pattern of "a ∣ b and b ∣ c, so a ∣ c, by a library fact", and say how `a ∣ b` is read and typed.
a: A direct proof: each step follows from the hypotheses or a named fact. `a ∣ b` is read "a divides b" and typed `\mid`, never with the keyboard bar `|`.
```

```card
id: 03-04-b
q: Read `Nat.dvd_trans hab hbc` aloud. What does it prove, and in what order do its links go?
a: From `hab : a ∣ b` and `hbc : b ∣ c` it proves `a ∣ c`: a divides b and b divides c, so a divides c. The link from `a` comes first.
```
