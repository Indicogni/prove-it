---
id: 04-02
title: The goal stack
minutes: 36
track: essentials
branch: spine
lane: none
for_paths: []
experimental: false
explain: proof
introduces: [constructor, ·]
constructs: [Nat.pos_of_dvd_of_pos]
requires: []
lens: both
lab: goal-tree
lab_model: 04-the-proof-state/examples/ShareBoth
figures: [I7, I7b]
recall: [04-01-a, 03-02-b, 03-04-a]
skills: [reading-goals]
milestone: 0
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

Three cards come back before you start: one from {{lesson 04-01}} on reading a proof state, one from {{lesson 03-02}} on what a proof of `p ∧ q` is, and of `p → q`, and one from {{lesson 03-04}} on naming a proof pattern and how the symbol `∣` is read and typed. Answer each in your head before you turn it over. Recall is never required, and the site shows only the cards that are due for you.

## COMMIT

In {{lesson 04-01}} you read goal cards one at a time; one of them carried a case tag, `case left`, because it was one of two. This lesson is about proof states with several cards. A statement such as "the user is signed in **and** verified" has two parts, and a proof of it has to prove both. Lean turns the one goal into one goal per part, and for a while several goals are open at once. This lesson is about that moment: which goal your next line works on, how to point a line at the goal you mean, and how to count the goals before Lean shows them to you.

The code examples come from the share service of {{lesson 04-01}}, a document-sharing service whose access rules are hypotheses. Each fact about a user is a proposition: `signedIn` (the user is signed in), `verified` (the user's email address is verified), `member` (the user is a member of the document's workspace). The math examples use divisibility of natural numbers.

The symbols in this lesson, with the way to read them aloud and to type them:

| Symbol | Read it as | Type it |
|---|---|---|
| `∧` | "and" | `\and` |
| `·` | "focus": a centred dot, not a full stop. REASON explains it | `\.` |
| `∣` | "divides"; a different character from the ASCII bar `\|` | `\mid` |

The chapter's opening puzzle is in `demos/FirstGoalOnly.lean`. Two facts, `hp : p` and `hq : q`, and the goal `p ∧ q`:

```lean
theorem both (p q : Prop) (hp : p) (hq : q) : p ∧ q := by
  constructor -- @at f1
  exact hq -- @at f2
```

`constructor` is the new move: on a goal `p ∧ q` it replaces the goal by its two parts. One more fact for commit b: `∧` groups to the right, so `p ∧ q ∧ r` is `p ∧ (q ∧ r)`.

```commit
id: a
kind: choice
prompt: The context holds hp : p and hq : q; the goal is p ∧ q. `constructor` replaces the goal by two goals, p and then q. The next line is `exact hq`. What happens?
choice: x | It closes q, the goal that hq fits, and p stays open. | misc=tactic-finds-its-goal
choice: z | It closes both goals, and the proof is finished. | misc=M25
choice: y | An error: `exact hq` is tried on p, the first goal. | correct
feedback: x | The tactics of this lesson do not search the open goals for one they fit. `exact hq` is tried on the first goal, p, and fails there; Lean never offers it q.
feedback: y | Right. After `constructor` the goal p comes first, and `exact` works on the first goal only. hq proves q, not p.
feedback: z | `exact hq` proves one statement, q, and no tactic in this chapter acts on every open goal at once. Here it meets p alone, and does not fit it.
```

```commit
id: b
kind: number
prompt: The goal is signedIn ∧ verified ∧ member. The context holds a proof of each part. You type `constructor`. How many goals are open right after it?
answer: {{fact 04-the-proof-state/examples/ShareBoth#t1 goals_after}}
band: exact | Right: one goal for signedIn, and one for verified ∧ member, which is still a conjunction. `∧` groups to the right, so the statement is signedIn ∧ (verified ∧ member), and one `constructor` splits the outer `∧` only.
band: close | Goal counts are exact. Count the parts of the outer `∧` only.
band: low   | Zero would mean `constructor` proved the conjunction. It proves nothing by itself: it replaces the goal by one goal per part, and each part still needs its own proof. | misc=constructor-closes
band: high  | Far too many. Five or more would mean that `constructor` made goals for more than the parts of the statement. It makes one goal per part of the outer `∧`, and nothing else. | misc=constructor-splits-all
band: other | If you said three, you split both `∧` signs at once: `constructor` splits the outer one, and the inner pair, verified ∧ member, stays a single goal. If you said one, you counted the pair that is left and forgot signedIn. If you said four, you counted the conjunction itself as well as its parts. | misc=constructor-splits-all
```

## LAB

:::lab goal-tree model=04-the-proof-state/examples/ShareBoth caption="What you're looking at: the proof all_three from examples/ShareBoth.lean as a tree of goals that grows one tactic at a time; each card is one goal. Step with Next and Previous (or the arrow keys)."
Before each step, count the open goals, the cards with no check mark yet, and say which card the next line will work on. Then step and compare. The first step settles commit b. Watch where each `constructor` puts its new cards, and which card each `exact` closes.
:::

:::reveal a
An error at the line `exact hq`. The check of `demos/FirstGoalOnly.lean` prints this (the first two lines and the last are the course's checker; the lines between are Lean's message):

{{output 04-the-proof-state/demos/FirstGoalOnly}}

"Expected to have type `p`": the line was checked against the goal `p`, the first one, and `hq` does not prove `p`. REASON reads the message phrase by phrase.
:::

:::misconception M25 src=chapters/04-the-proof-state/demos/FirstGoalOnly.lean
Every tactic of this lesson acts on the first goal only. The other open goals are still there, waiting, but the tactic does not see them: `exact hq` is checked against `p` and fails, although the goal `q` sits right below it. To work on another goal, finish the first, or focus on it with `·`.
:::

:::reveal b
Lean shows {{fact 04-the-proof-state/examples/ShareBoth#t1 goals_after}} goals after the first `constructor` of `all_three`: `signedIn`, and `verified ∧ member`, which is a conjunction of its own. Here is the state after that line, generated from the file:
:::

:::state 04-the-proof-state/examples/ShareBoth@t1 after

## REASON

### A stack of goals, worked from the top

If you picked "it closes q", you pictured a tactic that looks through the open goals for one it fits. If you picked "it closes both goals", you pictured a tactic that acts on all of them. Lean does neither. While several goals are open, Lean keeps them in order, and this course calls that ordered list the **goal stack**. New goals go on top, and every tactic of this lesson works on the top goal, the **first goal**. The others wait; the tactic does not see them. The Infoview prints the stack from the top down.

:::figure I7 caption="What you're looking at: the goal stack as cards. constructor turns one card into two; each tactic after it acts on the top card only; and the goals a step makes go on top of those already waiting." misread="a tactic acts on every goal"

Here is the stack in the opening puzzle, right after `constructor`, as Lean prints it:

:::state 04-the-proof-state/demos/FirstGoalOnly@f1 after

Each goal is a full card: the context above, and the goal after the turnstile `⊢` (read "the goal is"). Both cards carry the same context; only the goal differs. The first line of each card is its **case tag**, the name the step that made the goal gave it ({{lesson 04-01}}). `constructor` takes its tags from the names of the two arguments of the pair builder: `left` for the part on the left of `∧`, `right` for the part on the right. {{lesson 05-01}} shows that builder.

So the line `exact hq` meets `case left`, the goal `p`. Lean reads the error from there:

:::read-the-error 04-the-proof-state/demos/FirstGoalOnly
- Lean underlines `exact hq`, line {{fact 04-the-proof-state/demos/FirstGoalOnly first_error_line}} of the demo: the line that met a goal it could not close.
- "`hq` has type `q`" is what you gave: a proof of `q`.
- "but is expected to have type `p`" is what the first goal wants. The message never mentions the goal `q`, because `exact` never looked at it.
- The cause is the order of the lines, not `hq`: it is a good proof of `q`, used while `p` was on top. The fix is to close `p` first, with `exact hp` and then `exact hq`, or to give each goal its own block with the focus dot, below.
:::

Where do new goals go? On top, in front of the goals already waiting. `demos/NewGoalsFirst.lean` proves `(p ∧ q) ∧ r` with no focus dots. The first `constructor` leaves `p ∧ q` and then `r`. The second `constructor` works on the first of those, and its two parts go in front of `r`:

:::state 04-the-proof-state/demos/NewGoalsFirst@n2 after

The tags record where each goal came from: `left.right` is the right part of the left part. The three `exact` lines in that file close `p`, `q` and `r`, in that order, and the proof passes.

:::familiar code
A programmer knows this structure: a stack of pending tasks. The step that splits a task pushes its pieces on top, so the newest pieces are worked first, depth first.
:::

:::fold Write something before opening: why does Lean not search for the goal a tactic fits?
Because then a line would not say what it does. Two open goals can have the same type, and a move such as `constructor` fits every conjunction in the list; a tactic that picked its own goal would make the script depend on a search you cannot see. With a fixed rule, each line has one target, the error message can name it, and you can read a proof from the top down. {{lesson 04-04}} meets one move that does pick its goal, `show`, and it picks by the statement you write, so the line still says what it does. When you do want one tactic on every goal, you say so: {{lesson 05-04}} teaches the moves for that.
:::

### The focus dot

Putting the lines in the right order works for two goals. For more, there is a better tool: the **focus dot** `·` (typed `\.`, read "focus"). A line that starts with `·` **focuses** on the first goal. The block written after the dot, on its line and on the lines indented under it, sees that goal alone; the other goals are hidden. The block must close its goal before it ends. Then the next goal is first, and the next `·` focuses on it.

:::figure I7b caption="What you're looking at: a focus dot fences off the first goal. The block inside sees one goal; it either closes it, and the next goal becomes first, or ends with an error at the dot." misread="the dot is only indentation, and Lean ignores it"

With dots, the two-part check of the share service reads like this (`examples/ShareBoth.lean`; on this page each line ends in a badge, explained below):

```lean
theorem share_ready (signedIn verified : Prop) (hSigned : signedIn) (hVerified : verified) :
    signedIn ∧ verified := by
  constructor -- @at b1 -- @safe
  · exact hSigned -- @at b2 -- @safe
  · exact hVerified -- @at b3 -- @safe
```

One dot per goal, in the order of the goal stack. The proof now has the shape of the statement, and a reader sees where each goal is closed. Put the cursor inside the first block and the Infoview shows one card, and it still carries its tag:

:::state 04-the-proof-state/examples/ShareBoth@b2 before

Dots also keep errors apart. `demos/BulletErrors.lean` is the opening puzzle with each `exact` in its own block, still in the wrong order.

:::fold Write something before opening: the opening puzzle with dots, both lines in the wrong order. How many errors does Lean report?
{{output 04-the-proof-state/demos/BulletErrors}}

That is {{fact 04-the-proof-state/demos/BulletErrors errors}} errors, one per block. The version without dots, `demos/FirstGoalOnly.lean`, reports only {{fact 04-the-proof-state/demos/FirstGoalOnly errors}}: without dots, the tactic block stops at its first error, and you learn nothing about the lines after it. With dots, each block is checked on its own: a wrong block gets its own error, and the next block still runs.
:::

:::fold Write something before opening: a block splits its goal again and closes only one piece. Is that fine, since the dot is only indentation? If not, where does Lean report the other piece?
`demos/BulletLeftOpen.lean` proves the three checks, but its second block, `· constructor`, closes `verified` and forgets `member`:

{{output 04-the-proof-state/demos/BulletLeftOpen}}

It is not fine: the dot is not layout. Lean reports the goal `member`, tagged `right.right`, at line {{fact 04-the-proof-state/demos/BulletLeftOpen first_error_line}}: the line `· constructor`, the dot whose block made that goal and did not close it, not the end of the file.
:::

:::lean src=chapters/04-the-proof-state/demos/BulletLeftOpen.lean
A `·` block must close the goal it focuses on. A goal it leaves open is reported at that dot, as `demos/BulletLeftOpen.lean` shows.
:::

### The bounds of a divisor and three checks

`∧` groups to the right: `p ∧ q ∧ r` means `p ∧ (q ∧ r)`. So one `constructor` on a three-part conjunction splits off the first part and leaves the rest as one goal, still a conjunction. The skill is the same in both lenses: count the parts of the outer `∧`, and give each goal its block.

:::two-handed math name="the divisor bounds"
A divisor `d` of a positive number `n` lies between 1 and `n`: it is positive, and it is at most `n`. That is a conjunction, `0 < d ∧ d ≤ n`, and it is why a positive number has only finitely many divisors:

```lean
theorem divisor_between (d n : Nat) (hn : 0 < n) (hd : d ∣ n) : 0 < d ∧ d ≤ n := by
  constructor -- @at c1 -- @safe
  · exact Nat.pos_of_dvd_of_pos hd hn -- @at c2 -- @safe
  · exact Nat.le_of_dvd hn hd -- @at c3 -- @safe
```

Each goal needs its own library fact. The second is {{name Nat.le_of_dvd}} from {{lesson 04-01}}. The first is {{name Nat.pos_of_dvd_of_pos}}, new in this lesson: a divisor of a positive number is positive. Its card (`demos/LibraryCards.lean`) takes the two facts in the other order, the divisibility first:

```lean
/-- info: Nat.pos_of_dvd_of_pos {m n : Nat} (H1 : m ∣ n) (H2 : 0 < n) : 0 < m -/
#guard_msgs in
#check Nat.pos_of_dvd_of_pos
```
:::

:::two-handed code name="the three checks"
Before the share service lets a user act on a document, it checks all three facts. The first `constructor` leaves `signedIn` and `verified ∧ member`. The second block opens with its own `constructor`, and its two blocks, indented one step further, close the two inner parts:

```lean
theorem all_three (signedIn verified member : Prop) (hSigned : signedIn) (hVerified : verified)
    (hMember : member) : signedIn ∧ verified ∧ member := by
  constructor -- @at t1 -- @safe
  · exact hSigned -- @at t2 -- @safe
  · constructor -- @at t3 -- @safe
    · exact hVerified -- @at t4 -- @safe
    · exact hMember -- @at t5 -- @safe
```

Each level of dots matches one `∧`.
:::

The divisor bounds right after their `constructor`: two goals with the same context, each owed by its own lemma. `constructor` does not care what the parts need; it only splits.

:::state 04-the-proof-state/examples/DivisorBetween@c1 after

Inside the second block of the three checks, its own `constructor` leaves two goals, tagged with their path from the top:

:::state 04-the-proof-state/examples/ShareBoth@t3 after

:::familiar math
On paper, a three-part "and" is a list of three claims. Lean's `∧` groups to the right, so a three-part "and" is a pair whose second part is itself a pair: `0 < d ∧ d ≤ a ∧ d ≤ b` is `0 < d ∧ (d ≤ a ∧ d ≤ b)`. Paper notation hides that nesting, and the goal stack shows it.
:::

### Splitting is SAFE

Every line of these proofs carries the circle badge, SAFE; {{lesson 04-03}} defines it. `constructor` on a conjunction earns it because it loses nothing: in any state, a proof of `p ∧ q` needs a proof of `p` and a proof of `q`, so splitting the goal only writes down what you had to do anyway. If the conjunction was provable, both parts are.

`constructor` is not the only way to prove a pair. In {{lesson 03-02}} you built one in a single step, `exact ⟨hp, hq⟩`. Both routes give the same proof; {{lesson 04-05}} shows Lean printing it. `constructor` with dots is the better choice when the parts need several lines each.

:::paper
Let d and n be natural numbers with n > 0, and assume that d divides n, say n = d · k. We show that 0 < d and d ≤ n. First, d is not 0: otherwise n = 0 · k = 0, against n > 0. Second, k is not 0 for the same reason, so k ≥ 1 and n = d · k ≥ d. Both claims hold, so d lies between 1 and n.
:::

:::not-proved
`share_ready` and `all_three` hold for any propositions: if each check holds, then all hold together. They do not say that any user is signed in, verified or a member, and they say nothing about the code of a real access check; the atoms are bare propositions. Their axioms: {{fact 04-the-proof-state/examples/ShareBoth axioms}}. `divisor_between` is about `Nat` only, not `Int`. It rests on the library lemmas {{name Nat.pos_of_dvd_of_pos}} and {{name Nat.le_of_dvd}}, and its axioms are {{fact 04-the-proof-state/examples/DivisorBetween axioms}}.
:::

:::from-code
The goal stack is a stack of pending obligations: new ones are pushed on top, and the top one is worked first. A `·` block is like a scoped block that must return: one obligation is in scope, and falling off the end of the block without discharging it is an error at the block, not somewhere later. Case tags such as `right.left` are paths into the tree of obligations, the tree the LAB drew.
:::

:::from-math
A careful paper proof of a conjunction says "We prove both claims. Claim 1: … Claim 2: …", and numbers sub-claims 2(a) and 2(b). Each `·` block is one claim, and the indentation is that numbering. Lean insists on what a careful referee would: each claim is finished before the next one starts.
:::

## IN YOUR EDITOR

Open `chapters/04-the-proof-state/examples/ShareBoth.lean` and put the cursor at the end of the line `constructor` in `share_ready`, line {{fact 04-the-proof-state/examples/ShareBoth#b1 line}}. The Infoview shows the goal stack; the box names the line:

:::state 04-the-proof-state/examples/ShareBoth@b1 after

Move the cursor down one line at a time and watch the first goal close, then the second.

Check this lesson's exercises from the repository root:

```sh
./prove check 04-02
```

Before you fill any GAP, each exercise reports "starter state", and the last line counts it under "in starter state". For the example file itself, `./prove check chapters/04-the-proof-state/examples/ShareBoth.lean` prints:

:::expected 04-the-proof-state/examples/ShareBoth

## PRACTICE

The **Warm-up** gives you a worked proof with focus dots, then a check whose parts come in a different order from the hypotheses; the split and the dots are supplied, and you close each goal. The **Core** comes in two variants of the same skill, a conjunction of three parts with nested dots: the math variant bounds a common divisor of two numbers, the code variant works on the share service. In each, both splits and every dot are supplied, and you close one goal per GAP: the skill is reading which goal each block holds. Do either; both count. The **read the proof state** item is off the clock: a teammate's block left a goal open. Each item ends with a supplied witness, as in {{lesson 04-01}}: it shows that the hypotheses can hold together, so the theorem is not true only because they never can.

Open them in your browser, without installing anything:

- Warm-up: {{live 04-the-proof-state/exercises/02-ex1-split-the-check/SplitTheCheck}}
- Core, math: {{live 04-the-proof-state/exercises/02-ex2m-common-divisor/CommonDivisorCore}}
- Core, code: {{live 04-the-proof-state/exercises/02-ex2-three-checks/ThreeChecks}}

:::exercises

## EXPLAIN IT

Run `./prove notes 04` once. It writes `chapters/04-the-proof-state/NOTES.md` with the prompts for every lesson of this chapter, and it never overwrites your answers. Open that file and answer the three prompts under 04-02, about the Core exercise you did (`04-02-ex2` or `04-02-ex2m`).

Compare your answers with "04-02 check your explanation" in `chapters/04-the-proof-state/HINTS.md`.

## CARDS

```card
id: 04-02-a
q: Two goals are open. Which one does the next tactic work on?
a: The first. Every move of 04-02 and 04-03 acts on the first goal only (`show`, lesson 04-04, is the one exception); to work on another, finish the first, or focus it with `·`.
```

```card
id: 04-02-b
q: What does `·` (typed `\.`) do?
a: It focuses on the first goal, hides the others, and fails unless the block under it closes that goal.
```
