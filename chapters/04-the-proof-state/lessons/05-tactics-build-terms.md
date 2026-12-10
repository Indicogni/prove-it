---
id: 04-05
title: Tactics build terms
minutes: 40
track: essentials
branch: spine
lane: none
for_paths: []
experimental: false
explain: proof
introduces: []
constructs: ["#print", show … from]
requires: []
lens: both
lab: proof-theater
lab_model: 04-the-proof-state/examples/ThreeWays
figures: [I4, I6, I6b]
recall: [04-04-a, 04-03-b, 03-03-a]
skills: [reading-goals, evidence]
milestone: 0
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

Three cards come back: one from {{lesson 04-04}} on what `have` changes in the proof state, one from {{lesson 04-03}} on when `apply` can go wrong even with a true lemma, and one from {{lesson 03-03}} on what a green build with a `sorry` warning does and does not tell you. This lesson leans on the first and the last: it shows what `have` leaves in the finished proof, and asks what Lean actually checked when a build is green. Answer each card in your head before you turn it over. Recall is never required, and the site shows only the cards that are due for you.

## COMMIT

In chapter 03 you wrote proofs as terms: one expression whose type is the statement, such as `⟨hp, hq⟩` for `p ∧ q`. Since {{lesson 04-02}} you have written scripts: a list of tactics, each changing the proof state. These look like two different things. This lesson shows they are one thing, and says who finally checks it.

The symbols and commands in this lesson, with the way to read them aloud and to type them:

| Symbol | Read it as | Type it |
|---|---|---|
| `#print` | "print": show what a name was defined as | `#print` |
| `by` | "by": what follows is a tactic block | `by` |
| `⟨ ⟩` | "angle brackets": build a pair | `\<` and `\>` |
| `·` | "focus dot" | `\.` |
| `∀` | "for all" | `\forall` |
| `=>` | "maps to", in `fun x => …` (chapter 01) | `=>` |

Two predictions. You can answer both from chapter 03 and the lessons before this one, or from everyday sense.

```commit
id: a
kind: choice
prompt: Two theorems prove `p ∧ q` from `hp : p` and `hq : q`. `pair_tactic` uses `constructor` and two `exact` lines; `pair_term` is the term `⟨hp, hq⟩`. You run `#print` on both. What do you see?
choice: y | The same term for both. | correct
choice: x | Different output: `#print pair_tactic` shows its tactic script. | misc=M26
choice: z | Two different terms: tactic mode and term mode are separate logics, so each proof is kept in its own form. | misc=M27
feedback: x | `#print` shows what the name stands for, and a theorem stands for a proof term. The script was a way to write that term; once the term exists, Lean keeps the term and not the script.
feedback: y | Right. The script built a term, and it is the same term you would write by hand.
feedback: z | Every theorem is a value of its statement's type ({{lesson 03-02}}), however you wrote it. Tactic mode and term mode are two ways of writing that value, not two logics, and here they write the same one.
```

```commit
id: b
kind: choice
prompt: `may_comment` is proved by `apply commentRule`, then a bullet `apply viewRule` with `exact hMember` under it, then a bullet `exact hVerified`. The rules are `viewRule : member → canView` and `commentRule : canView → verified → canComment`. Which term does `#print may_comment` show as its proof?
choice: x | `commentRule hMember hVerified`: `apply viewRule` only checked that the view rule fits, so `hMember` went into the first hole. | misc=M8
choice: y | `commentRule (viewRule hMember) hVerified`: `hMember` sits inside the hole that `apply viewRule` made. | correct
choice: z | `viewRule (commentRule hMember hVerified)`: each later `apply` wraps the term the lines before it built. | misc=later-apply-wraps
feedback: x | Every move writes a piece of the term, `apply` included. `apply viewRule` wrote `viewRule _` into the first hole, and `exact hMember` filled the hole inside it. The term in this choice does not even fit: the first hole of `commentRule` takes a proof of `canView`, and `hMember` proves `member`.
feedback: y | Right. `apply commentRule` wrote `commentRule _ _`, one hole per condition. In the first bullet, `apply viewRule` wrote `viewRule _` into the first hole, and `exact hMember` filled the hole inside it; `exact hVerified` filled the second.
feedback: z | A tactic fills the hole of the goal it works on; it never wraps what is already written. `apply viewRule` works on the first goal left by `apply commentRule`, so `viewRule` goes inside, into that goal's hole.
```

## LAB

:::lab proof-theater model=04-the-proof-state/examples/ThreeWays caption="What you're looking at: the share check proved three ways, with Lean's proof state at each step. The term proof has no steps; the mixed proof has one, inside the term. Step with Next and Previous (or the arrow keys)."
`share_ready` is a script, `share_ready_term` a term, `share_ready_mixed` a term with a tactic block inside. Before you step into `share_ready_mixed`, predict the goal its one step starts from. Then read the `#print` at the end of the file.
:::

Every step carries the badge SAFE (a circle): splitting a conjunction and closing goals that share no hole never lose a provable goal. The term proof shows no steps and no badges, because no tactic runs in it. The mixed proof shows one step, `exact hVerified`, inside the angle brackets: Lean runs that tactic block with its own goal, the second half of the pair.

:::reveal a
The same term. Both outputs are pinned in `demos/PrintProofs.lean`:

```lean
/--
info: theorem PrintProofs.pair_tactic : ∀ (p q : Prop), p → q → p ∧ q :=
fun p q hp hq => ⟨hp, hq⟩
-/
#guard_msgs in
#print pair_tactic

/--
info: theorem PrintProofs.pair_term : ∀ (p q : Prop), p → q → p ∧ q :=
fun p q hp hq => ⟨hp, hq⟩
-/
#guard_msgs in
#print pair_term
```

No `constructor`, no bullet, no `exact`: the script is gone, and what it built is left.
:::

:::misconception M26 src=chapters/04-the-proof-state/demos/PrintProofs.lean
The script is not the proof. It is a program that writes the proof, a term. `#print` shows that term, and a script and a hand-written term that build the same term print the same.
:::

:::reveal b
`commentRule (viewRule hMember) hVerified`. Each move wrote a piece: `apply commentRule` wrote `commentRule` applied to two holes, one per condition; in the first bullet, `apply viewRule` wrote `viewRule` applied to a hole into the first of them; and the two `exact` lines filled the holes that were left, `hMember` inside `viewRule` and `hVerified` in the second hole of `commentRule`. REASON shows the printed term and draws the holes being filled.
:::

:::misconception M27 src=chapters/04-the-proof-state/demos/PrintProofs.lean
Term mode and tactic mode are not two logics. Every tactic writes a piece of one term, and `by` is itself a term: it stands for the term its tactics build. So a tactic block can fill any hole in a term, and `exact` can hand a term to a tactic proof, as deep as you like.
:::

:::misconception M8 src=chapters/04-the-proof-state/demos/PrintProofs.lean
Tactics do not decide whether a proof is right. They build a term, and the kernel, a small checker, re-checks that term against the statement. A tactic that goes wrong fails, or hands the kernel a term the kernel refuses. A tactic can make a statement pass only by putting an axiom into the term, such as `sorryAx` from `sorry` ({{lesson 03-03}}), and `#print axioms` lists every one.
:::

## REASON

### What `#print` shows

If you picked "it shows its tactic script", you took the script for the proof. It is not; it writes the proof. `#print`, read "print", shows what a name stands for. On a theorem it shows the statement and then, after `:=`, the proof **term**: the expression ({{lesson 04-01}}) that is the proof.

Read the output of `#print pair_tactic` in two parts. The statement is `∀ (p q : Prop), p → q → p ∧ q`. The symbol `∀` is read "for all" and typed `\forall`, so the statement reads "for all propositions p and q, p implies (q implies p and q)": everything before the theorem's colon has moved into it. The proof, `fun p q hp hq => ⟨hp, hq⟩`, is a function (chapter 01) whose parameters are those same names and whose body is the pair of {{lesson 03-02}}. The proof also takes `p` and `q` themselves: a proof of a statement for all `p` is a function that, given any `p`, returns a proof about that `p`. So a theorem with hypotheses is a function from its objects and from proofs of its hypotheses to a proof of the conclusion, and the script was a way to write its body. Chapter 06 says more about `∀`.

:::familiar code
If you program, you have seen this shape: a function's parameter list and its return type, then its body. The difference is that the parameters here include proofs, and nobody calls the function; Lean only checks that its type is right.
:::

:::fold Write something before opening: pair_tactic has four names before its colon. Where does each one appear in the printed statement?
`p` and `q` appear in `∀ (p q : Prop),`. `hp` appears as the condition of the first arrow, `p →`, and `hq` as the condition of the second, `q →`. The hypotheses lost their names in the statement and kept them in the proof, as the parameters of the `fun`. A parameter whose type is a proposition is a hypothesis, and in the statement it shows up as the condition of an arrow. {{lesson 05-01}} uses this to turn rules with two conditions into rules with one.
:::

### A script fills holes in a term

When a proof begins, its term is not written yet: it is one **hole**, a missing part of the term, whose type is the statement. The goal Lean shows you is that hole: the target is the hole's type, and the context lists the names you may use to fill it. Each tactic fills a hole, completely or with a piece that has new holes in it.

:::figure I6 caption="What you're looking at: the term a script builds, frame by frame. Dashed boxes are holes, each one a goal; solid boxes are filled. The last frame shows what goes to the kernel." misread="the script is what the kernel checks"

`constructor` fills the hole for `p ∧ q` with a pair of two new holes, which is why it leaves the goals tagged `left` and `right`. `exact hp` fills the left hole, and its goal is closed. When no hole is left, no goal is left. The script goes nowhere; the term is what Lean keeps.

:::familiar math
On paper you do the same: "To prove p and q, it suffices to prove p and to prove q" leaves two blanks in the argument, and you fill each in turn. The state is the list of blanks you have not filled yet.
:::

### What each move writes

Every move of this chapter writes a piece of term. `demos/PrintProofs.lean` pins each one.

| Move | The piece of term it writes |
|---|---|
| `exact e` | `e` itself, into the hole |
| `constructor` (on `∧`) | a pair `⟨_, _⟩` with a hole for each half |
| `intro h` | `fun h =>` in front of a new hole |
| `apply r` | `r` applied to a new hole for each of its conditions |
| `have h : t := e` | `have h := e;` in front of a new hole |
| `suffices h : t by tac` | the same `have` term as `have`; only the order you write it in differs |
| `show t` (tactic) | `id` applied to the rest: a wrapper that does nothing but record the type |
| `assumption` | the hypothesis it found, into the hole |
| `show t from e` (term) | `have this := e; this` |

The term `have h := e; rest` reads "let `h` be the proof `e` in `rest`": the name `h` stands for `e` inside `rest` and nowhere else. When you give no name, Lean uses the name `this`.

The backward proof `may_comment` of the share service ({{lesson 04-03}}) prints as one rule applied to another:

```lean
/--
info: theorem PrintProofs.may_comment : ∀ (member canView verified canComment : Prop),
  (member → canView) → (canView → verified → canComment) → member → verified → canComment :=
fun member canView verified canComment viewRule commentRule hMember hVerified =>
  commentRule (viewRule hMember) hVerified
-/
#guard_msgs in
#print may_comment
```

Read it from the outside in. `apply commentRule` wrote `commentRule _ _`, one hole per condition. In the first bullet, `apply viewRule` wrote `viewRule _` into the first hole and `exact hMember` filled the hole inside it; the second bullet's `exact hVerified` filled the last one.

:::figure I6b caption="What you're looking at: the term of may_comment, frame by frame, in words. Dashed boxes are holes, each one a goal; solid boxes are filled. The first hole is filled by a piece that has a hole of its own." misread="apply proves the rule's conditions"

`intro` writes a `fun`, so a script that starts with `intro` prints the same as a term that starts with `fun`:

```lean
/--
info: theorem PrintProofs.keep_first : ∀ (p q : Prop), p → q → p :=
fun p q hp hq => hp
-/
#guard_msgs in
#print keep_first
```

### The same idea, two lenses

A forward proof leaves its `have` in the term, and different terms can prove one statement; different scripts can also build one term.

:::two-handed math name="the bounded sum as a term"
The bounded sum of {{lesson 04-04}} names its fact `hsum : d ∣ a + b` with `have`. The `have` survives into the term. Here is the bounded sum without its `show` line, as `sum_bound` in the demo:

```lean
/--
info: theorem PrintProofs.sum_bound : ∀ (d a b : Nat), 0 < a + b → d ∣ a → d ∣ b → d ∣ a + b ∧ d ≤ a + b :=
fun d a b hpos hda hdb =>
  have hsum := Nat.dvd_add hda hdb;
  ⟨hsum, Nat.le_of_dvd hpos hsum⟩
-/
#guard_msgs in
#print sum_bound
```

The bounded sum of {{lesson 04-04}}, with its `show` line, prints the same `have`, and wraps the last step in `id`, the function that returns its argument unchanged. `show` leaves that trace and nothing else:

```lean
/--
info: theorem PrintProofs.sum_bound_show : ∀ (d a b : Nat), 0 < a + b → d ∣ a → d ∣ b → d ∣ a + b ∧ d ≤ a + b :=
fun d a b hpos hda hdb =>
  have hsum := Nat.dvd_add hda hdb;
  id ⟨hsum, Nat.le_of_dvd hpos hsum⟩
-/
#guard_msgs in
#print sum_bound_show
```

The `suffices` version, which states the last step first, prints exactly the same term as `sum_bound` (the demo pins it too). And a term with no name for the fact is an equally good proof of the same statement (`examples/SumBoundTerm.lean`):

```lean
theorem sum_bound_term (d a b : Nat) (hpos : 0 < a + b) (hda : d ∣ a) (hdb : d ∣ b) :
    d ∣ a + b ∧ d ≤ a + b :=
  ⟨Nat.dvd_add hda hdb, Nat.le_of_dvd hpos (Nat.dvd_add hda hdb)⟩
```

Without a name, the proof `Nat.dvd_add hda hdb` of `d ∣ a + b` is written where each half uses it: twice. That repetition is what `have` saves.
:::

:::two-handed code name="the share check three ways"
The share check of the lab, proved as a script, as a term and as a mix (`examples/ThreeWays.lean`):

```lean
theorem share_ready_term (signedIn verified : Prop) (hSigned : signedIn)
    (hVerified : verified) : signedIn ∧ verified :=
  ⟨hSigned, hVerified⟩
```

```lean
theorem share_ready_mixed (signedIn verified : Prop) (hSigned : signedIn)
    (hVerified : verified) : signedIn ∧ verified :=
  ⟨hSigned, by exact hVerified⟩ -- @at m1 -- @safe
```

The file pins `#print` for all three, and all three print the term `fun signedIn verified hSigned hVerified => ⟨hSigned, hVerified⟩`. Pick the style that is easiest to read; the term does not record which one you chose.
:::

### Switching modes: `by`, `exact`, `show … from`

`by` switches from a term to tactics. Wherever a term is expected, `by` followed by tactics stands for the term those tactics will build; inside the block, the goal is the type that term must have. `exact` switches back: its argument is a term. They nest freely, so `⟨hSigned, by exact hVerified⟩` is a term holding a tactic block holding a term.

The mixed proof of the share check's shape, from `demos/PrintProofs.lean`, prints the same term as the script and the hand-written pair:

```lean
theorem pair_mixed (p q : Prop) (hp : p) (hq : q) : p ∧ q :=
  ⟨hp, by exact hq⟩
```

```lean
/--
info: theorem PrintProofs.pair_mixed : ∀ (p q : Prop), p → q → p ∧ q :=
fun p q hp hq => ⟨hp, hq⟩
-/
#guard_msgs in
#print pair_mixed
```

The tactic block inside the term left no trace: it printed as `hq`.

`show t from e` is the term-mode cousin of the `show` tactic of {{lesson 04-04}}: it states the type `t` that the term `e` proves, right where `e` is used. The two print differently. The tactic leaves `id`, as in `dvd_chain_show`; the term prints as a `have` named `this`:

```lean
/--
info: theorem PrintProofs.pair_show : ∀ (p q : Prop), p → q → p ∧ q :=
fun p q hp hq =>
  have this := ⟨hp, hq⟩;
  this
-/
#guard_msgs in
#print pair_show
```

In a long term it is a signpost: `show canComment from …` tells the reader which fact the next piece proves.

### Who checks the term

:::figure I4 caption="What you're looking at: the way from your text to an accepted theorem. The parser and the elaborator report almost every error; the kernel checks the finished term at the end." misread="errors all come from the kernel"

Lean works in stages. The **parser** reads your characters and builds syntax; a missing bracket fails here. The **elaborator** turns that syntax into a term: it fills in what you left out (such as the implicit arguments of {{name Nat.le_of_dvd}}, {{lesson 04-01}}), runs your tactics, and checks types as it goes. The type mismatches and goals left open of this chapter all came from the elaborator. Last, the **kernel**, the small checker of {{lesson 00-04}}, checks the finished term against the statement before the theorem is added. The Lean reference manual calls the kernel a small type checker that checks new definitions "to guard against potential bugs in elaboration" ([Elaboration and Compilation, "The Kernel"](https://lean-lang.org/doc/reference/4.36.0/Elaboration-and-Compilation/#The-Lean-Language-Reference--Elaboration-and-Compilation--The-Kernel)).

So tactics are helpers the kernel does not trust: however clever or buggy, they hand it only a term. `#print axioms`, from {{lesson 03-03}}, reads that term too and lists what it rests on:

```lean
/-- info: 'PrintProofs.pair_tactic' does not depend on any axioms -/
#guard_msgs in
#print axioms pair_tactic

/-- info: 'PrintProofs.sum_bound' depends on axioms: [propext] -/
#guard_msgs in
#print axioms sum_bound
```

The axiom `propext` comes with the library's divisibility facts, not from anything the script did; `demos/LibraryCards.lean` pins the list of {{name Nat.le_of_dvd}}:

```lean
/-- info: 'Nat.le_of_dvd' depends on axioms: [propext] -/
#guard_msgs in
#print axioms Nat.le_of_dvd
```

:::lean src=chapters/04-the-proof-state/demos/PrintProofs.lean
A tactic script, a term and a mix that build the same term print the same. `#print` shows the term the elaborator produced, which is the term the kernel checks.
:::

### The same error, written as a term

Term mode reports the same check as tactic mode, phrased for a term. `demos/TermModeMismatch.lean` swaps the halves of the pair, `⟨hq, hp⟩`:

:::read-the-error 04-the-proof-state/demos/TermModeMismatch
- Lean underlines `hq` inside the angle brackets, on line {{fact 04-the-proof-state/demos/TermModeMismatch first_error_line}} of the demo: the first argument that did not fit.
- "Application type mismatch: The argument `hq` has type `q`" is what you gave. "but is expected to have type `p`" is what the first slot of the pair takes. It is the check that `exact hq` failed in {{lesson 04-02}}, where the expected type was the first goal.
- "in the application `And.intro hq`" names the application Lean was building. `⟨hq, hp⟩` is notation for the pair's constructor, the function that builds a proof of `∧`; {{lesson 05-01}} introduces its name.
- The cause is the order of the halves. The fix is `⟨hp, hq⟩`, as in `pair_term`.
:::

:::deeper
When both halves of a pair are wrong and one is a tactic block, which error comes first? `demos/NestedByOrder.lean` pins the answer:

```lean
/--
error: Application type mismatch: The argument
  hp
has type
  p
but is expected to have type
  q
in the application
  ⟨?m.3, hp⟩
---
error: Type mismatch
  hq
has type
  q
but is expected to have type
  p
-/
#guard_msgs in
theorem both (p q : Prop) (hp : p) (hq : q) : p ∧ q :=
  ⟨by exact hq, hp⟩
```

The tactic block comes first in the text, but its error comes second. The elaborator postpones a `by` block until the term around it is elaborated, so that the block's goal is as fully known as possible. Meanwhile the block is a hole, printed `?m.3`: a hole Lean has not filled yet. So when a term holds a tactic block, read every message, not only the first one.
:::

:::paper
Let p and q be statements. Assume p and assume q. We show p and q: p holds by the first assumption, and q by the second. The script, the term and the mix are three ways of writing this one argument, and Lean keeps the same proof for each.
:::

:::not-proved
`#print` and the kernel tell you that a term fits its statement as it is written. They say nothing about whether that statement is the one you meant: Lean checks the proof, and you own the statement. `share_ready` says only that two propositions, once assumed, hold together; it knows nothing about real users. Its axioms: {{fact 04-the-proof-state/examples/ThreeWays axioms}}. `sum_bound_term` is about `Nat` only; its axioms: {{fact 04-the-proof-state/examples/SumBoundTerm axioms}}, which come with {{name Nat.dvd_add}} and {{name Nat.le_of_dvd}}. The kernel itself is trusted, not checked.
:::

:::from-code
A tactic script is a program that writes a program: like a code generator, it runs at build time, and its output is what ships. Reviewing the generator is useful, but the kernel checks the generated term, the way a compiler type-checks generated code. `#print` is your view of that output.
:::

:::from-math
This is the Curry–Howard correspondence in one line: a proof of an implication is a function from proofs of its condition to proofs of its conclusion, and a proof of a conjunction is a pair. Tactics are a way to write that function backward, from the goal toward the hypotheses, one hole at a time.
:::

## IN YOUR EDITOR

Open `chapters/04-the-proof-state/examples/ThreeWays.lean` and put the cursor right after `by` in the line `⟨hSigned, by exact hVerified⟩` of `share_ready_mixed` (line {{fact 04-the-proof-state/examples/ThreeWays#m1 line}}). The Infoview shows the goal of the tactic block, the second half of the pair:

:::state 04-the-proof-state/examples/ThreeWays@m1 before

Then predict, and check. Open this lesson's Warm-up file, `chapters/04-the-proof-state/exercises/05-ex1-write-the-term/WriteTheTerm.lean`. Directly above its last line, `end WriteTheTerm`, add a fourth proof of the share check under a new name, with the statement of `share_ready` and a script of one line, `exact ⟨hSigned, hVerified⟩`, and below it a `#print` of that name. Predict the output, then put the cursor on the `#print` line and read the Infoview; compare it with the three `#print` blocks pinned at the end of `ThreeWays.lean`. In the terminal, `./prove check 04-05-ex1` refuses the file, because the new lines sit outside the GAP, and the raw log it names (`.prove-out/04-05-ex1.log`) holds the printed term. Delete the lines again before you do the exercise.

Check this lesson's exercises from the repository root:

```sh
./prove check 04-05
```

Before you fill any GAP, each exercise reports "starter state", and the last line counts it under "in starter state". For the example file itself, `./prove check chapters/04-the-proof-state/examples/ThreeWays.lean` prints:

:::expected 04-the-proof-state/examples/ThreeWays

## PRACTICE

The **Warm-up** shows a script and the term it builds, then asks you to write the term for a longer script. The **Core** comes in two variants of one skill, writing terms and switching between the modes: the code variant nests a tactic block in a term and a term in a script on the share service, the math variant writes facts about divisors as terms. Do either; both count. The grader checks what each proof proves, not its mode: a GAP that asks for a term with no `by` also passes with a script, so the mode is a self-check until the engine can grade it. Commit b of this lesson checks that you can read a term. The **read the proof state** item is off the clock: a teammate's mixed proof fails inside its tactic block. This lesson also holds the chapter's **Stretch**: the payout release of {{lesson 04-04}} and a share chain, each as a single term. Each item ends with supplied witnesses, as in {{lesson 04-01}}.

Open them in your browser, without installing anything:

- Warm-up: {{live 04-the-proof-state/exercises/05-ex1-write-the-term/WriteTheTerm}}
- Core, code: {{live 04-the-proof-state/exercises/05-ex2-mixed-modes/MixedModes}}
- Core, math: {{live 04-the-proof-state/exercises/05-ex2m-divisor-facts-as-terms/DivisorTerms}}

:::exercises

## EXPLAIN IT

Run `./prove notes 04` once. It writes `chapters/04-the-proof-state/NOTES.md` with the prompts for every lesson of this chapter, and it never overwrites your answers. Open that file and answer the three prompts under 04-05, about the Core exercise you did (`04-05-ex2` or `04-05-ex2m`).

Compare your answers with "04-05 check your explanation" in `chapters/04-the-proof-state/HINTS.md`.

## CARDS

```card
id: 04-05-a
q: What does `#print` show for a theorem proved by tactics?
a: The term the tactics built, not the script. A script, a term and a mix that build the same term print the same.
```

```card
id: 04-05-b
q: Who checks the finished proof term?
a: The kernel, a small checker that re-checks the term against the statement. The elaborator runs your tactics and reports most errors; it cannot make the kernel accept a term that does not fit.
```
