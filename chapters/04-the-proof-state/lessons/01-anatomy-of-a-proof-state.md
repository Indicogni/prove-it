---
id: 04-01
title: Anatomy of a proof state
minutes: 38
track: essentials
branch: spine
lane: none
for_paths: []
experimental: false
explain: proof
introduces: []
constructs: [Nat.le_of_dvd]
requires: []
lens: both
lab: proof-theater
lab_model: 04-the-proof-state/examples/ShareCheck
figures: [I8]
recall: [03-02-a, 03-03-a, 03-01-b]
skills: [reading-goals]
milestone: 0
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

Three cards come back from chapter 03: what the type of a proof is ({{lesson 03-02}}), what a green build with a `sorry` warning does and does not tell you ({{lesson 03-03}}), and how to read a line such as `h : P` aloud ({{lesson 03-01}}). This lesson leans on the last one most. Answer each card in your head before you turn it over. Recall is never required, and the site shows only the cards that are due for you.

## COMMIT

Here is a proof that a member of a workspace whose email address is verified may export a document, under three rules of a document-sharing service:

`exportRule (viewRule hMember) (commentRule (viewRule hMember) hVerified)`

It is correct, and it is hard to write in one go: you have to keep every rule's inputs in your head at once, and one argument in the wrong place spoils the whole line. In chapter 03 you wrote each proof in one piece like this. From this chapter on, most proofs are built in steps. You write one rule at a time, and between any two steps Lean shows a **proof state**: its record of what is left to do. This lesson teaches you to read every part of that display.

Why model a sharing service this way? Engineers who must audit an authorization policy write its rules down as statements and ask which decisions follow from them. A proof then says that a decision follows from the rules as written, and from nothing else. Here each rule is an assumption; later chapters replace such assumptions with statements about real code, starting with equalities about functions in chapter 07 and specifications in chapter 09.

The code examples use that service. Each **atom** is a proposition with no inner parts, a bare statement about one request ({{lesson 07-05}} uses the word in a different sense, for the terms `omega` reads): `signedIn` ("the user is signed in"), `verified` ("the user's email address is verified"), `member` ("the user is a member of the document's workspace"), `canView` ("the user may view the document"). Each rule of the service is a hypothesis that connects atoms, such as `viewRule : member → canView`, "members may view". The math examples are facts about the divisors of natural numbers.

The symbols in this lesson, with the way to read them aloud and to type them:

| Symbol | Read it as | Type it |
|---|---|---|
| `⊢` | "the goal is" (its name is the turnstile) | `\|-`; Lean writes it, and you rarely need to |
| `:` | "has type"; for a hypothesis, "is a proof of" ({{lesson 03-01}}) | `:` |
| `→` | "implies" | `\to` |
| `∣` | "divides"; a different character from the ASCII bar `\|` | `\mid` |
| `≤` | "is at most" ({{lesson 01-02}}, or {{lesson 01-00}} on the fast lane) | `\le` |

One more piece of syntax: `by` can start a tactic block wherever a proof is expected, even inside a `fun`; {{lesson 04-05}} explains how.

Two predictions. You can answer both from chapter 03 or from everyday sense.

```commit
id: a
kind: choice
prompt: In the proof state of `verified_user`, the list of names you may use begins with the line `signedIn verified : Prop`. What does that line tell you?
choice: y | `signedIn` and `verified` are names of statements; nothing more. | correct
choice: x | The user is signed in and the email address is verified. | misc=prop-means-true
choice: z | You still have to prove `signedIn` and `verified`. | misc=hyp-is-goal
feedback: x | `: Prop` says what kind of thing a name is, not that it holds. `signedIn : Prop` is like `n : Nat`: it names a statement, as `n` names a number. A line such as `hSigned : signedIn`, read "hSigned is a proof of signedIn", is what says the user is signed in.
feedback: y | Right. A name of type `Prop` is a statement. Whether it holds is a separate question, and a proof answers it.
feedback: z | Nothing above the line is owed. The names there are what you may use. Only the statement below the line is still to be proved.
```

```commit
id: b
kind: choice
prompt: `keep_verified` states `signedIn → verified`, given `hVerified : verified`. Its proof starts `fun _ => by`, so the proof of `signedIn` that the `fun` receives gets no name. Inside the `by` block, is that proof still available?
choice: x | No: the `_` throws it away. | misc=dagger-is-gone
choice: y | Yes, under a name Lean made up, which you cannot type. | correct
choice: z | Yes, under the name `_`, which you can write to use it. | misc=dagger-typeable
feedback: x | `_` in a binder means "I will not refer to this by name", not "discard it". The proof stays in the context, and the proof state lists it.
feedback: y | Right. Lean keeps the proof and shows it under a name with a dagger. The dagger marks a name that no text you write can refer to.
feedback: z | `_` is not a name. In a binder it says "no name"; in a term it asks Lean to fill a hole ({{lesson 03-03}}). Lean gives the hypothesis a name of its own, marked with a dagger, and you cannot type that name either.
```

## LAB

:::lab proof-theater model=04-the-proof-state/examples/ShareCheck caption="What you're looking at: three short proofs about the share service, with Lean's own proof state before and after each step, and a badge on each step. Step with Next and Previous (or the arrow keys)."
Before each step, read the goal and name the hypothesis that will close it; then step and compare. In `keep_verified`, find the hypothesis whose name you did not choose.
:::

Each step carries a badge. Every step in this file has the circle badge, SAFE; {{lesson 04-03}} defines it and shows the other one.

:::reveal a
`signedIn verified : Prop` lists two names of type `Prop`: two statements. It says nothing about whether either one holds. The lines below it do that: `hSigned : signedIn` is read "hSigned is a proof of signedIn". And none of these lines is owed; only the line after the turnstile is. Here is the state of `verified_user` before its one step, generated from the file:
:::

:::state 04-the-proof-state/examples/ShareCheck@a1 before

:::reveal b
Yes. The state of `keep_verified` lists the proof of `signedIn` under the name `x✝`. The hypothesis is there; the dagger says its name is one you cannot type. REASON shows what happens when you try.
:::

:::state 04-the-proof-state/examples/ShareCheck@a3 before

## REASON

### What Lean shows between steps

If you picked "the user is signed in", you read `: Prop` as "is true". If you picked "you still have to prove them", you read every line as a goal. Both read the display without knowing what each part does, so take it apart.

A **proof state** is Lean's record of an unfinished proof. It is a list of **goals**. A goal is one statement still to be proved, together with everything you may use to prove it, and Lean draws each goal as a card. The names you may use sit above a line: the **context**, each name with its type. Below the line, after the **turnstile** `⊢` (read "the goal is"), sits the statement this card still owes, also called the goal.

Where does the card come from? Compare it with the theorem:

```lean
theorem verified_user (signedIn verified : Prop) (hSigned : signedIn) (hVerified : verified) :
    verified := by
  exact hVerified -- @at a1 -- @safe
```

Everything before the colon of the statement becomes the context, and the statement after the colon becomes the goal. (In the file, the line ends in a course label, a comment Lean ignores: `@at a1` names the line so this page can show the state there, and `@safe` gives the badge beside it.) Now read the state of `verified_user`, shown after commit a, one line at a time.

- `signedIn verified : Prop`. Two **objects**: names for the things the statement is about. Their type is `Prop`, so each one is a statement. Lean puts names that share a type on one line.
- `hSigned : signedIn` and `hVerified : verified`. Two **hypotheses**: names whose type is itself a statement. The colon still means "has type" ({{lesson 03-01}}); because the type of `hVerified` is a statement, "has type" reads as "is a proof of": hVerified is a proof that the user is verified. A hypothesis is a fact you may use.
- The line after `⊢`, here {{goals 04-the-proof-state/examples/ShareCheck@a1}}. The goal: what is still to show. It is the only line on the card that is owed.

:::figure I8 caption="What you're looking at: one goal card drawn with placeholder boxes, each part labelled: the case tag, an object, a hypothesis, a name Lean made, the line, and the goal below it." misread="the lines above `⊢` are more goals to prove"

Here is one real card with every part, from `demos/StateAnatomy.lean`. Its proof takes a condition with `fun _ =>` and then splits the goal with `constructor`, a move of {{lesson 04-02}}; the card is the first of the two goals that move leaves:

:::state 04-the-proof-state/demos/StateAnatomy@k1 before

- `case left` is the **case tag**, the name of this goal. A goal has a tag when the step that made it gave it one. A theorem's first goal has none, which is why the states of `verified_user` and `dvd_le` show none; here `constructor` made the goal and called it `left`.
- `p q r : Prop` are objects, and `hp : p` and `hq : q` are hypotheses.
- `x✝ : r` is a hypothesis under a name Lean made up; the next sections explain the dagger.
- The line after the turnstile, `p`, is the goal.

:::familiar math
On paper you write the same thing as the header of a proof: "Let m and n be natural numbers. Assume (1) n > 0 and (2) m divides n. We must show m ≤ n." The objects are the "Let", the hypotheses are the "Assume", and the goal is the "We must show". The state of `dvd_le` in REASON below is exactly this header.
:::

:::familiar code
The state is a debugger paused inside a function: the variables in scope, each with its type, and the return type the function still owes. The difference is that the values here are proofs, and Lean never runs them. It only checks their types.
:::

### The goal is a type

`exact e` ({{lesson 03-02}}) asks Lean one question: is the type of the term `e` the goal, as Lean computes it? A **term** is any expression you can write, such as `hVerified` or `viewRule hMember`. The goal of `verified_user` is the type `verified`. `hVerified` has that type; `hSigned` has the type `signedIn`. Choosing between them is a matter of reading types. Here is what Lean says to the wrong one (`demos/WrongHypothesis.lean`):

:::read-the-error 04-the-proof-state/demos/WrongHypothesis
- Lean underlines the `exact hSigned` line, line {{fact 04-the-proof-state/demos/WrongHypothesis first_error_line}} of the demo. The message first names `hSigned`, the term it could not use.
- "has type `signedIn`" is what you gave: the type of `hSigned`, read from the context.
- "is expected to have type `verified`" is the goal, the line after the turnstile. For `exact`, the expected type is the goal.
- The cause is the choice of hypothesis, not the tactic. The fix is `exact hVerified`, which is `verified_user` in `examples/ShareCheck.lean`.
:::

"As Lean computes it" matters. Lean unfolds definitions and computes where it needs to while it compares two types, so `1 + 1` and `2` count as the same. Both proofs in `demos/ExactComputes.lean` pass:

```lean
theorem two_dvd_sum : 2 ∣ 1 + 1 := by
  exact Nat.dvd_refl 2 -- @at e1 -- @safe

theorem two_dvd_two (h : 2 ∣ 1 + 1) : 2 ∣ 2 := by
  exact h -- @at e2 -- @safe
```

`Nat.dvd_refl 2` proves `2 ∣ 2`, and the goal is `2 ∣ 1 + 1`; Lean computes `1 + 1` and finds the same type. Lean computes, but it does not reason for you: `signedIn ∧ verified` and `verified ∧ signedIn` say the same thing to a person, and Lean still treats them as different types ({{lesson 04-04}} shows the message, from `demos/ShowChecksTheGoal.lean`). Two types that are the same after unfolding and computing are called **definitionally equal**; {{lesson 04-04}} uses that name.

:::lean src=chapters/04-the-proof-state/demos/ExactComputes.lean
`exact e` closes the goal if the type of `e` is the goal up to unfolding definitions and computing, and fails otherwise. It never searches the context for a hypothesis that fits, and never turns the goal into something else.
:::

### A rule is a hypothesis with an arrow

In `may_view`, the context holds a rule:

:::state 04-the-proof-state/examples/ShareCheck@a2 before

`viewRule : member → canView` is a hypothesis like any other, but its type is an arrow. {{lesson 03-02}} gave the reading: a proof of `member → canView` is a function from proofs of `member` to proofs of `canView`. So `viewRule` is a function, and applying it to `hMember` gives a term of type `canView`, the goal:

```lean
theorem may_view (member canView : Prop) (viewRule : member → canView) (hMember : member) :
    canView := by
  exact viewRule hMember -- @at a2 -- @safe
```

Reading a rule means reading two types: what it takes (left of the arrow) and what it gives (right of the arrow). The goal must match what it gives, and you must hand it what it takes. Think of the rule as a machine with input slots and one output; {{lesson 04-03}} draws it that way (figure I181) when it runs rules backward.

:::fold Write something before opening: the context holds inviteRule : invited → member, viewRule : member → canView and hInvited : invited. What does exact viewRule hInvited do?
It fails. `viewRule` takes a proof of `member`, and `hInvited` proves `invited`. The check of `demos/FeedTheWrongFact.lean` prints this:

{{output 04-the-proof-state/demos/FeedTheWrongFact}}

The first two lines and the last line come from the course's checker, not from Lean: the file, a one-line summary, and the verdict ("as expected" means the demo failed the way it was written to fail). The lines between them are Lean's message. "Application type mismatch" means an argument does not have the type the function takes. "Expected" here is the rule's input type, `member`, not the goal. The fix is to make a proof of `member` first and then hand it over: `exact viewRule (inviteRule hInvited)`. Read it from the inside out: `inviteRule hInvited` proves `member`, and `viewRule` turns that into `canView`.
:::

### The same reading, two lenses

The objects of a state are not always statements. The share check and the divisor bound put the two kinds side by side.

:::two-handed code name="the share check"
In `verified_user`, every object has type `Prop`: the objects are statements about a request. The hypotheses are proofs of both statements, and the goal is one of them.

```lean
theorem verified_user (signedIn verified : Prop) (hSigned : signedIn) (hVerified : verified) :
    verified := by
  exact hVerified -- @at a1 -- @safe
```
:::

:::two-handed math name="the divisor bound"
In `dvd_le`, the objects `m n : Nat` are numbers, not statements. The hypotheses are facts about those numbers: `h : m ∣ n` reads "h is a proof that m divides n", and `hn : 0 < n` says that n is positive. The goal says that m is at most n. The library fact {{name Nat.le_of_dvd}}, new in this lesson, says exactly that: a divisor of a positive number is at most that number.

```lean
theorem dvd_le (m n : Nat) (hn : 0 < n) (h : m ∣ n) : m ≤ n := by
  exact Nat.le_of_dvd hn h -- @at d1 -- @safe
```
:::

The state of the divisor bound, before its step:

:::state 04-the-proof-state/examples/DivisorBound@d1 before

The object line `m n : Nat` has the same shape as `signedIn verified : Prop`; only the type differs. The card for {{name Nat.le_of_dvd}} (`demos/LibraryCards.lean`) says what it takes and what it gives:

```lean
/-- info: Nat.le_of_dvd {m n : Nat} (h : 0 < n) : m ∣ n → m ≤ n -/
#guard_msgs in
#check Nat.le_of_dvd
```

The arguments in curly braces are **implicit**: Lean works out `m` and `n` from the proofs you pass, so you write `Nat.le_of_dvd hn h`. The card writes its second input after the colon, as an arrow, `m ∣ n → m ≤ n`; it is still an input, since a proof of an arrow is a function ({{lesson 03-02}}), so the fact takes two proofs in a row. A context can also hold no hypotheses at all. In `dvd_self` the only name is the object `a`, and the goal is {{goals 04-the-proof-state/examples/DivisorBound@d2}}, which {{name Nat.dvd_refl}} closes.

:::fold Write something before opening: what does Lean mean by a ∣ b on Nat? Does 0 divide 0?
`#print` shows the definition behind the symbol (`demos/DvdMeaning.lean`):

```lean
/--
info: @[instance_reducible] def Nat.instDvd : Dvd Nat :=
{ dvd := fun a b => ∃ c, b = a * c }
-/
#guard_msgs in
#print Nat.instDvd
```

Read it as: `a ∣ b` means that `b = a * c` for some natural number `c`. So every number divides 0 (take `c = 0`), and 0 divides only 0, since `0 * c` is always 0. The same file pins the two library facts that say so, `Nat.dvd_zero` and `Nat.eq_zero_of_zero_dvd`. That is why {{name Nat.le_of_dvd}} asks for `0 < n`: 5 divides 0, and 5 is not at most 0. This chapter uses `∣` only through library facts such as {{name Nat.le_of_dvd}}; chapter 06 opens the `∃` ("there exists") and works with the `c` inside.
:::

### Names you cannot type

`keep_verified` takes its proof of `signedIn` with `fun _ =>`:

```lean
theorem keep_verified (signedIn verified : Prop) (hVerified : verified) : signedIn → verified :=
  fun _ => by
    exact hVerified -- @at a3 -- @safe
```

Inside the `by`, the goal is only `verified`: `fun _ =>` has already received the proof of `signedIn`, and the state after commit b lists that proof as `x✝ : signedIn`. Lean keeps every hypothesis, named or not, and needs a name for each one in the display. When you give none, it picks one and adds the dagger `✝`. Lean writes the dagger, and you never type it: no name you write can contain it. A **dagger name** is **inaccessible**: no name you write refers to it. That way a name Lean invents can never clash with a name in your text.

:::fold Write something before opening: can you write exact x✝ to use the hypothesis?
No. Lean reads `x` as a name, finds no hypothesis called `x`, and then stops at the dagger, which cannot be part of a name. The check of `demos/DaggerCannotBeTyped.lean` prints this:

{{output 04-the-proof-state/demos/DaggerCannotBeTyped}}

The fix is to give the hypothesis a name you can type: `fun hSigned => …`. {{lesson 04-03}} shows a step that makes a dagger name of its own (`a✝`), and a tactic that can still use a hypothesis with a dagger.
:::

`keep_verified` never needed the proof of `signedIn`, so the `_` did no harm there. When you need a hypothesis, name it. When a step leaves more than one goal, the state shows one card per goal, each with its own tag; {{lesson 04-02}} is about that list.

:::paper
Let signedIn and verified be statements. Assume (1) signedIn and (2) verified. We show verified: it is assumption (2).

Let m and n be natural numbers. Assume (1) n > 0 and (2) m divides n. We show m ≤ n. By (2), n = m · k for some natural number k. If k were 0, then n would be 0, against (1); so k ≥ 1, and n = m · k ≥ m · 1 = m.
:::

:::not-proved
`verified_user`, `may_view` and `keep_verified` hold for any propositions. They do not say that any user is signed in, verified or a member, and they say nothing about the code of a real share service: the atoms are bare propositions, and the rules are assumed, not checked against any system. Their axioms: {{fact 04-the-proof-state/examples/ShareCheck axioms}}. `dvd_le` and `dvd_self` are about `Nat` only, not `Int`. `dvd_le` rests on the core library lemma {{name Nat.le_of_dvd}}, and the file's axioms are {{fact 04-the-proof-state/examples/DivisorBound axioms}}. That is `propext` (propositional extensionality: two statements that imply each other are equal), an axiom ordinary mathematics accepts without comment; it comes from the library's divisibility facts, and {{lesson 05-06}} says more.
:::

:::from-code
A proof state is what a type checker knows at a typed hole: the names in scope above, with their types, and the type the hole needs below. `exact e` fills the hole, and Lean checks the type of `e` against it, as a compiler checks a returned value against the declared return type, computing what it needs as it compares. A dagger name is like a compiler-generated temporary: it exists, it has a type, and your source code has no way to mention it.
:::

:::from-math
The state is the header of the current step of a written proof: "Let … Assume … To show …". A hypothesis name such as `hab` plays the part of a label like (1): it lets you cite the assumption later. The difference from paper is strictness: a step may cite only what is in the context, and the cited fact must be the goal as Lean computes it. Lean will compute `1 + 1` to `2` for you, but it will not supply a remark such as "by symmetry", however obvious it is to a reader.
:::

## IN YOUR EDITOR

Open `chapters/04-the-proof-state/examples/ShareCheck.lean` and put the cursor at the start of the `exact hVerified` line of `verified_user` (line {{fact 04-the-proof-state/examples/ShareCheck#a1 line}}). The Infoview, the editor's panel for proof states, shows this:

:::state 04-the-proof-state/examples/ShareCheck@a1 before

Move the cursor to the end of the same line: the step has closed the goal, and the Infoview says no goals are left. Then try `keep_verified` and find the dagger.

Check this lesson's exercises from the repository root:

```sh
./prove check 04-01
```

Before you fill any GAP, each exercise reports "starter state": the file is as shipped, and the last line counts it under "in starter state", apart from "passed" and "not met". An exercise turns into "goal met: pass" only when every GAP is filled and every check passes.

For the example file itself, `./prove check chapters/04-the-proof-state/examples/ShareCheck.lean` prints:

:::expected 04-the-proof-state/examples/ShareCheck

The warning is Lean noticing that `verified_user` never uses `hSigned`. A warning is not an error: the file passes, and the last line, written by the course's checker, names the axioms its proofs depend on.

## PRACTICE

The **Warm-up** gives you a worked proof, then the same move with two gaps. The **Core** comes in two variants of one skill, reading the state and handing over a term whose type is the goal: the code variant feeds the share service's rules, the math variant matches goals about divisors with library facts. Do either; both count. The **read the proof state** item is off the clock: a teammate's proof tries to use a dagger name.

Each Core exercise ends with a supplied witness ({{lesson 03-02}}): a theorem that applies yours to concrete values and proves every hypothesis there. It is there so that the hypotheses are known to hold together, and the theorem is not true only because they never can. {{lesson 05-05}} tells the full story.

Open them in your browser, without installing anything:

- Warm-up: {{live 04-the-proof-state/exercises/01-ex1-pick-the-hypothesis/PickHypothesis}}
- Core, code: {{live 04-the-proof-state/exercises/01-ex2-feed-the-rule/FeedTheRule}}
- Core, math: {{live 04-the-proof-state/exercises/01-ex2m-match-the-lemma/MatchTheLemma}}

:::exercises

## EXPLAIN IT

Run `./prove notes 04` once. It writes `chapters/04-the-proof-state/NOTES.md` with the prompts for every lesson of this chapter, and it never overwrites your answers. Open that file and answer the three prompts under 04-01, about the Core exercise you did (`04-01-ex2` or `04-01-ex2m`).

Compare your answers with "04-01 check your explanation" in `chapters/04-the-proof-state/HINTS.md`.

## CARDS

```card
id: 04-01-a
q: In a proof state, what is the difference between `p : Prop` and `hp : p`?
a: `p : Prop` says p is a statement. `hp : p` says hp is a proof of p, so p holds and you may use it.
```

```card
id: 04-01-b
q: The context shows `x✝ : q`. Can you write `exact x✝`?
a: No. The dagger marks a name you cannot type. Name the hypothesis yourself (`fun hq => …`), or (lesson 04-03) let `assumption` find it.
```
