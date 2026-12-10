---
id: 04-03
title: Working backward: intro and apply
minutes: 39
track: essentials
branch: spine
lane: none
for_paths: []
experimental: false
explain: proof
introduces: [intro, apply, assumption]
constructs: [Nat.dvd_add, Nat.dvd_antisymm]
requires: []
lens: both
lab: tactic-predictor
lab_model: 04-the-proof-state/examples/CommentRule
figures: [I11, I181, I182]
recall: [04-02-a, 04-01-b, 03-02-a]
skills: [reading-goals]
milestone: 0
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

Three cards come back: which goal a tactic acts on when several are open ({{lesson 04-02}}), whether you can type a name that carries a dagger ({{lesson 04-01}}), and what the type of a proof is ({{lesson 03-02}}). The first matters most today: the main move of this lesson often leaves several goals at once. Answer each card in your head before you turn it over. Recall is never required, and the site shows only the cards that are due for you.

## COMMIT

So far each proof in this chapter has ended with `exact`: you found a term whose type is the goal and handed it over. That works when such a term is in sight. Often it is not. The goal sits at the end of a chain of rules, and the facts you hold sit at the other end. This lesson gives you three moves for that situation, `intro`, `apply` and `assumption`, and a habit that goes with them: start from the goal.

The code examples come from the share service of {{lesson 04-01}}, the document-sharing service whose rules decide who may view, comment on, publish or share a document. Each fact about a user is a proposition, a statement that may or may not hold:

| Name | Read it as |
|---|---|
| `member` | the user is a member of the document's workspace |
| `invited` | the user was invited to the workspace |
| `verified` | the user's email address is verified |
| `signedIn` | the user is signed in |
| `canView` | the user may view the document |
| `canComment` | the user may comment on the document |
| `canPublish` | the user may publish the document |

Each rule is a hypothesis whose type is an implication. `viewRule : member → canView` says that a member may view. `commentRule : canView → verified → canComment` says that a user who may view and is verified may comment. The arrow `→` is read "implies" and typed `\to`. It groups to the right: `A → B → C` is `A → (B → C)`. Read it as "give A, then B, get C": a rule with two arrows takes its conditions one at a time ({{lesson 03-02}}). The math examples use `∣`, read "divides" and typed `\mid` ({{lesson 03-04}}).

Two predictions. You can answer both from earlier lessons, or from everyday sense.

```commit
id: a
kind: choice
prompt: The goal is canComment. The context holds `commentRule : canView → verified → canComment`, `hView : canView` and `hVerified : verified`. You type `exact commentRule`. What happens?
choice: y | A type mismatch: `commentRule` is a function still waiting for two proofs. | correct
choice: x | It closes the goal: the rule ends in canComment, which is the goal. | misc=M28
choice: z | It fails, and so would any move that starts from the goal: a proof has to begin with the hypotheses and derive canComment from them. | misc=M21
feedback: x | `exact` compares the whole type of the term with the goal, not its last part. The type of `commentRule` is an arrow, and the goal is not.
feedback: y | Right. The rule turns two proofs into a proof of canComment, but nobody handed it the two proofs. `exact` wants a finished proof of the goal.
feedback: z | `exact commentRule` does fail, but not for that reason. A proof may start from the goal and ask what would prove it; this lesson is about the move that does exactly that.
```

```commit
id: b
kind: number
prompt: The goal is canPublish. The context holds `publishRule : canView → verified → signedIn → canPublish` and a proof of each of its conditions. You type `apply publishRule`. How many goals are open right after it?
answer: {{fact 04-the-proof-state/examples/CommentRule#p1 goals_after}}
band: exact | Right: one goal per condition of the rule, in the order the rule takes them. `apply` replaced the goal by what the rule still needs.
band: close | Goal counts are exact. Count the conditions of the rule, the parts before the last arrow.
band: low   | One goal would mean the conditions became one block, "canView and verified and signedIn"; zero would mean `apply` closed the goal. It does neither: it makes one goal per condition, and each is proved on its own. | misc=apply-one-goal
band: high  | Far too many. `apply` adds no goal for the hypotheses you already hold; it asks only for the rule's conditions. | misc=M28
band: other | If you said four, you kept the goal canPublish open beside the conditions; `apply` replaces it. If you said two, count the arrows again: the rule takes three conditions before it gives canPublish. | misc=apply-keeps-goal
```

## LAB

:::lab tactic-predictor model=04-the-proof-state/examples/CommentRule caption="What you're looking at: the goal canComment, with the view rule, the comment rule and two facts in the context, and six first moves. Lean ran each move on this goal at build time; pick one, predict, compare."
Start with the move you would type first. Before each try, say whether Lean will make progress, close the goal or stop with an error. Then try `exact commentRule`, the move of commit a, and `apply commentRule`, the backward move of this lesson. Which moves fail, and does any of them fail for the same reason?
:::

:::reveal a
A type mismatch. The check of `demos/ExactNotApply.lean`, which holds the state of commit a, prints this:

{{output 04-the-proof-state/demos/ExactNotApply}}

`exact` hands over a finished proof, and Lean compares its type with the goal. The type of `commentRule` is `canView → verified → canComment`: a function still waiting for two proofs. The goal wants `canComment`, which is what the function returns once it has them.
:::

:::misconception M28 src=chapters/04-the-proof-state/demos/ExactNotApply.lean
`exact` and `apply` are not two spellings of one move. `exact e` must close the goal now: the type of `e` must be the goal. `apply h` asks only that the goal match the end of the type of `h`; whatever `h` still needs before that end becomes new goals for you to prove.
:::

:::misconception M21 src=chapters/04-the-proof-state/examples/CommentRule.lean
A proof does not have to start from the hypotheses. You may start from the goal and ask what would prove it, which is what `apply commentRule` does. Both directions are legal, and most tactic proofs mix them. {{lesson 04-04}} shows the forward direction.
:::

:::reveal b
{{fact 04-the-proof-state/examples/CommentRule#p1 goals_after}}: one per condition of the rule, `canView`, then `verified`, then `signedIn`, in the order the rule takes them. Here is the state before and after `apply publishRule` in `may_publish` (`examples/CommentRule.lean`):
:::

:::state 04-the-proof-state/examples/CommentRule@p1 both

## REASON

### Backward and forward

:::figure I11 caption="What you're looking at: a proof growing from both ends, backward from the goal and forward from the context, finished where a fact fits a goal." misread="one direction is the correct one"

**Working backward** starts at the goal and asks what would prove it, until what is asked for is a fact you hold. **Working forward** starts from the facts and derives new ones until one of them is the goal. This lesson works backward; {{lesson 04-04}} works forward. Neither is the right one; backward is often easier to start, because the goal tells you which rules could end the proof.

### `exact` closes, `apply` works backward

If you picked "it closes the goal", you read the rule by its last word; `exact` reads the whole type. A rule is a function ({{lesson 03-02}}): `commentRule` takes a proof of `canView` and a proof of `verified`, and returns a proof of `canComment`. `exact commentRule` offers the function where Lean wants what it returns.

`exact` closes the goal now: `may_comment_term` in `examples/CommentRule.lean` writes the whole term at once, inside out, as `exact commentRule (viewRule hMember) hVerified`.

`apply h` splits that work into steps. Lean lines up the goal with the end of the type of `h`. When the goal is not an arrow, as `canComment` is not, that end is the conclusion of `h`, after the last arrow. If they match, the goal is replaced by the conditions of `h`, one new goal per condition, in the order `h` takes them. You then prove each one, by any move you like.

When the goal is itself an arrow, the match can use only part of the rule's chain, and fewer goals are left: on `verified → canComment`, `apply commentRule` leaves {{fact 04-the-proof-state/demos/ApplyOnArrowGoal#v1 goals_after}} goal, `canView` (`demos/ApplyOnArrowGoal.lean`).

:::fold Write something before opening: the goal is a ∣ b → b ∣ c → a ∣ c, and the context holds no hypothesis. How many goals does apply Nat.dvd_trans leave?
It leaves {{fact 04-the-proof-state/demos/ApplyOnArrowGoal#w1 goals_after}} goals. With `commentRule` on `verified → canComment`, the goal lined up with the last two links of `canView → verified → canComment`, so only `canView` was left. The whole goal is the type of {{name Nat.dvd_trans}} with its letters filled in, so the match uses the entire arrow chain and no condition is left over: the line closes the goal. `demos/ApplyOnArrowGoal.lean` holds this proof as `dvd_links_arrow`. That is why the proofs of this lesson start with `intro`: once the conditions are in the context, the goal is not an arrow, and `apply` leaves one goal per condition.
:::

:::figure I181 caption="What you're looking at: a rule lined up with a goal. Its conclusion matches the goal, its conditions drop down as new goals, and the match, which compares shapes only, fills in its letters." misread="apply checks that the new goals can be proved"

In the state of reveal b, each new goal carries a case tag ({{lesson 04-01}}): the name of the argument it fills, after its parent's tag. The conditions of `publishRule` have no names, so each is `a`; a library lemma's named arguments give their names. Tags need not differ: here all three goals are `case a`, so tell goals apart by their place in the stack and the line after `⊢`.

:::fold Write something before opening: apply viewRule runs inside a goal tagged a and leaves one goal. What is its tag?
Still `a`. When `apply` leaves only one goal, that goal keeps the tag it had: after `apply viewRule` in the first bullet of `may_comment` (anchor `c2`), the goal `member` is still `case a`. In `demos/ApplyLeavesMiddle.lean` the first goal has no tag, so the one goal left after `apply Nat.dvd_trans hab` has none either. With several goals, the parent's tag goes in front: a rule with two conditions applied inside `case a` makes `case a.a` twice, as the output of the review `04-review` shows.
:::

:::lean src=chapters/04-the-proof-state/examples/CommentRule.lean
Several goals left by one `apply` are tagged with the names of the arguments they fill; an arrow names none, so each is tagged `a`.
:::

Here is the whole of `may_comment`, worked backward:

```lean
theorem may_comment (member canView verified canComment : Prop)
    (viewRule : member → canView) (commentRule : canView → verified → canComment)
    (hMember : member) (hVerified : verified) : canComment := by
  apply commentRule -- @at c1 -- @choice
  · apply viewRule -- @at c2 -- @choice
    exact hMember -- @at c3 -- @safe
  · exact hVerified -- @at c4 -- @safe
```

The first bullet works backward again: no hypothesis says `canView`, but `viewRule` ends in it and asks for `member`, which `hMember` proves. The second bullet closes `verified`. Each `apply` carries the diamond badge, CHOICE; a later section says what the badges mean.

### `intro`: assume the condition

`may_comment` was handed its two facts as hypotheses. `comment_of_member` states them as conditions instead: its goal is `member → verified → canComment`, "a verified member may comment". To prove an implication, do what you would on paper: assume the condition, then prove the conclusion. `intro hMember` adds `hMember : member` to the context and leaves the rest of the arrow as the goal:

:::state 04-the-proof-state/examples/CommentRule@i1 both

A second `intro` takes the next condition:

:::state 04-the-proof-state/examples/CommentRule@i2 both

Now the state is the one `may_comment` started from. One line can do both: `intro hMember hVerified`. Several names on one `intro` line go to the conditions from left to right. Here is the state after that line in `demos/IntroTwoNames.lean`:

:::state 04-the-proof-state/demos/IntroTwoNames@t1 after

:::figure I182 caption="What you're looking at: one intro line with two names, matched to the goal's conditions from left to right. The names are labels; intro checks nothing about what they say." misread="intro reads the names and gives each to the condition it describes"

`intro` checks nothing about the names, which are labels ({{lesson 04-06}} swaps two). It never loses a provable goal: if `p → q` can be proved, `q` can be once `p` is assumed.

:::fold Write something before opening: you write intro with no name after it. Is the condition lost?
No. `intro` still adds it to the context, under a name Lean makes up and marks with a dagger. As {{lesson 04-01}} showed, you cannot type that name, but the hypothesis is there, and the next section shows a move that can use it without its name. The state below is from `demos/BareIntro.lean`, after its first line, a bare `intro`.
:::

:::state 04-the-proof-state/demos/BareIntro@b1 both

### `assumption`: let Lean find it

`assumption` closes the goal with any hypothesis whose type is the goal. You do not name it; Lean looks through the context. In `comment_of_member` both bullets end with `assumption`. It works on dagger names too, which is how `demos/BareIntro.lean` finishes. Like `exact` with a hypothesis, it either closes the goal or fails and leaves the state as it was; the shared-hole case below is the exception.

:::fold Write something before opening: what does assumption print when no hypothesis has the goal's type?
It says that it failed and prints the state it was given, so you can look for the hypothesis that is missing (`demos/AssumptionFails.lean`):

```lean
/--
error: Tactic `assumption` failed

member canView : Prop
viewRule : member → canView
hMember : member
⊢ canView
-/
#guard_msgs in
theorem may_view_too_soon (member canView : Prop) (viewRule : member → canView)
    (hMember : member) : canView := by
  assumption
```

`assumption` does not work backward through rules: `viewRule` would give `canView` from `hMember`, but only `apply viewRule` takes that step.
:::

### When the rule does not end in the goal

`apply` needs the rule's conclusion to match the goal. Here the goal is `canView` and the proof applies the download rule, `downloadRule : member → canDownload`, which ends in something else (`demos/ApplyWrongConclusion.lean`). Lean's message, read part by part:

:::read-the-error 04-the-proof-state/demos/ApplyWrongConclusion
- Lean underlines the `apply downloadRule` line, line {{fact 04-the-proof-state/demos/ApplyWrongConclusion first_error_line}} of the demo, which is also the line at fault.
- "could not unify the conclusion of `downloadRule` … with the goal": to **unify** is to make two types the same, filling in anything left open. The conclusion `canDownload` and the goal `canView` are different propositions, so no filling makes them equal.
- The Note gives the full type of `downloadRule`, so you can see its conditions too. Then comes the state at that step, unchanged: the failed `apply` did nothing.
- The cause is the choice of rule. The fix is the rule that ends in the goal: `apply viewRule`, then `exact hMember`.
:::

### The same move in both worlds

In mathematics the rule is a lemma. Each example takes one step that leaves a goal per condition, then closes each with a hypothesis.

:::two-handed math name="the divisor of a sum"
If a divides b and a divides c, then a divides b + c. The library states it as {{name Nat.dvd_add}}, new in this lesson. Its `#check` card (`demos/LibraryCards.lean`):

```lean
/-- info: Nat.dvd_add {a b c : Nat} (h₁ : a ∣ b) (h₂ : a ∣ c) : a ∣ b + c -/
#guard_msgs in
#check Nat.dvd_add
```

Read it as: from a proof `h₁` that a divides b and a proof `h₂` that a divides c, get a proof that a divides b + c. The braces mean that Lean finds `a`, `b` and `c` itself, from the goal. Working backward:

```lean
theorem dvd_sum (a b c : Nat) (hab : a ∣ b) (hac : a ∣ c) : a ∣ b + c := by
  apply Nat.dvd_add -- @at s1 -- @choice
  · exact hab -- @at s2 -- @safe
  · exact hac -- @at s3 -- @safe
```
:::

:::two-handed code name="the publish rule"
A user who may view, is verified and is signed in may publish. `apply publishRule` replaces the goal `canPublish` by its three conditions, each tagged `a`, and one bullet per goal closes each with a hypothesis:

```lean
theorem may_publish (canView verified signedIn canPublish : Prop)
    (publishRule : canView → verified → signedIn → canPublish)
    (hView : canView) (hVerified : verified) (hSigned : signedIn) : canPublish := by
  apply publishRule -- @at p1 -- @choice
  · exact hView -- @at p2 -- @safe
  · exact hVerified -- @at p3 -- @safe
  · exact hSigned -- @at p4 -- @safe
```
:::

In the divisor of a sum, the arguments of {{name Nat.dvd_add}} have names, so the goals are tagged with them:

:::state 04-the-proof-state/examples/DivisorOfSum@s1 both

### Applying a true lemma to a true goal

{{name Nat.dvd_add}} is a true lemma, and `2 ∣ 1 + 1` ("two divides one plus one") is a true statement: 1 + 1 is 2, and 2 divides 2. `demos/SumSplitDeadEnd.lean` applies the lemma to it anyway.

:::fold Write something before opening: the lemma is true and the goal is true. After apply Nat.dvd_add, are the goals it leaves provable?
No. Lean lines up `b + c` with `1 + 1`, so `b` and `c` both stand for `1`, and the goals ask for `2 ∣ 1` ("two divides one"), twice. Two does not divide one. A true lemma promises its conclusion only when its conditions hold, and here they do not.
:::

:::state 04-the-proof-state/demos/SumSplitDeadEnd@s1 both

No later move can prove either goal: the goal became unprovable at the `apply` line, and Lean reported nothing there. Here is Lean's tree for the proof that works, `exact Nat.dvd_refl 2` (`examples/OneAddOne.lean`; `1 + 1` computes to `2`), with the dead end beside it:

:::tree 04-the-proof-state/examples/OneAddOne dead=04-the-proof-state/demos/SumSplitDeadEnd@s1
:::

:::familiar math
On paper this is "it suffices to show that 2 divides 1, twice". The step is valid, but it reduces the claim to a false sufficient condition, so the argument cannot be finished.
:::

That is the difference the badges mark. A badge labels a **kind of move**: a tactic, with the named lemma it uses (a hypothesis argument stands for any hypothesis), on a class of goals. A kind of move is **SAFE**, drawn as a circle, if in every state where it applies, the goals it leaves are provable whenever the goal it started from was. Otherwise it is a **CHOICE**, drawn as a diamond: in some state it loses a provable goal, as `apply Nat.dvd_add` did here. A CHOICE badge stays on when this particular choice was right, as in `may_comment`: a CHOICE that is harmless here.

`intro`, and `constructor` on a conjunction, are SAFE. `exact e` and `assumption` on a goal that shares no `?` hole with another open goal are SAFE: they close that goal and leave the others as they were, or fail. (A `?` hole is a part of a goal not filled yet; the last section shows one.) On a goal that shares a hole, the same moves are a CHOICE: filling the hole changes the other goal too. `apply` with a rule is a CHOICE. Read-the-proof-state items ask the question the tree answers: after which step did the goal become unprovable? That step is a CHOICE.

### How to show a goal cannot be proved

"No later move can prove it" is a strong claim. To check one, describe a situation in which every hypothesis is true and the goal is false. Lean proves only what holds in every situation where the hypotheses hold, so one such situation shows that no proof exists. With numbers, the situation is a choice of values; `2 ∣ 1` has no letters, and it is false as it stands.

With atoms, the situation is a choice of true or false for each one. Suppose the context holds `viewRule : member → canView`, `linkRule : linkUser → canView` and `hLink : linkUser`, and a step has left the goal `member`:

| `member` | `linkUser` | `canView` | `viewRule : member → canView` | `linkRule : linkUser → canView` | `hLink : linkUser` | goal `member` |
|---|---|---|---|---|---|---|
| false | true | true | true | true | true | false |

Every hypothesis is true and the goal is false, so `member` cannot be proved there. A rule with a false condition, such as `viewRule` here, counts as true: it promises nothing when its condition fails ({{lesson 05-05}} explains why).

### A goal that asks for a number

`apply` fills in the rule's letters from the goal. {{name Nat.dvd_trans}} concludes `a ∣ c` from `a ∣ b` and `b ∣ c`, and on the goal `a ∣ c` the goal names `a` and `c` but not the middle number. So `apply Nat.dvd_trans` leaves {{fact 04-the-proof-state/demos/ApplyLeavesMiddle#m1 goals_after}} goals: {{goals 04-the-proof-state/demos/ApplyLeavesMiddle@m1}}. `?b` is read "a hole Lean has not filled yet": the unknown middle number. The goal whose type is `Nat` asks for that number, and closing one goal can fill the hole in the others. Name the first link yourself, `apply Nat.dvd_trans hab`, and Lean knows the middle number from the start: the one goal left is {{goals 04-the-proof-state/demos/ApplyLeavesMiddle@n1}}.

:::deeper
**When goals share a hole, closing one is a choice.** In `demos/ApplyLeavesMiddle.lean`, closing the first goal `a ∣ ?b` with `exact hab` fills the hole with `b`, which also answers the goal of type `Nat`, so the proof needs only two bullets. That `exact hab` carries the CHOICE badge in the file: its goal shares `?b` with the other goals, so the term it hands over also decides what they ask. Now add one more fact to the context, `had : a ∣ d`, and let `assumption` close the first goal (`demos/SharedHole.lean`). It picks `had`, which fills the hole with `d`, and the second goal becomes `d ∣ c`:

{{output 04-the-proof-state/demos/SharedHole}}

This is the shared-hole case of the badges: `assumption` on `a ∣ ?b` is a CHOICE, and here it chose wrong. The fix is the named form, `apply Nat.dvd_trans hab`, which fixes the middle number before any goal is closed.
:::

:::paper
Let a divide the natural numbers b and c, say b = a · k and c = a · l. We show that a divides b + c: indeed b + c = a · (k + l).

In the share service: a verified member may comment. By the comment rule, it suffices to show that the user can view the document and is verified. They can view it by the view rule, as a member, and they are verified by assumption.
:::

:::not-proved
`may_comment`, `comment_of_member` and `may_publish` show that the share rules give their conclusions for any propositions, not that any user is a member or verified, nor anything about a real sharing service. Their axioms: {{fact 04-the-proof-state/examples/CommentRule axioms}}. `dvd_sum` is about `Nat` only, not `Int`. It rests on the core library lemma {{name Nat.dvd_add}}, and its axioms are {{fact 04-the-proof-state/examples/DivisorOfSum axioms}}; {{lesson 05-06}} explains that axiom.
:::

:::from-code
`apply f` is a function call whose arguments are not computed yet: each missing argument becomes a goal, and the proof fills them in later, in any order the bullets choose. Searching backward from the goal is how a type checker, or a Prolog engine, looks for a value of a type: find a function that returns that type, then look for its arguments. `intro` is the start of a function body, the moment its parameters come into scope, in the order they are declared.
:::

:::from-math
This is backward reasoning, the analysis half of analysis and synthesis: to prove Q, find a result of the form "P implies Q" and reduce the problem to P. The same move works over the real numbers: the rule "0 < a and 0 < b give 0 < a + b" reduces proving 0 < a + b to proving 0 < a and 0 < b. As with any CHOICE, the conditions may be false where the conclusion is true: a + b can be positive when a is not.

Mathlib (chapter 30) names that rule `add_pos`. The real-number proof has the shape of the divisor of a sum: `apply add_pos`, then one bullet per goal, `0 < a` first and `0 < b` second. Optional and ungraded: {{live 04-the-proof-state/live/RealAddPos#sum_pos}}
:::

## IN YOUR EDITOR

Open `chapters/04-the-proof-state/examples/CommentRule.lean` and put the cursor at the end of the first `apply commentRule` line (line {{fact 04-the-proof-state/examples/CommentRule#c1 line}}). The Infoview shows this:

:::state 04-the-proof-state/examples/CommentRule@c1 after

Move the cursor into each bullet in turn. Inside a bullet the Infoview shows only that bullet's goal ({{lesson 04-02}}). Then go to `comment_of_member` and watch the context grow after each `intro`.

Check this lesson's exercises from the repository root:

```sh
./prove check 04-03
```

Before you fill any GAP, each exercise reports "starter state": the file is as shipped. The example file itself passes; `./prove check chapters/04-the-proof-state/examples/CommentRule.lean` prints:

:::expected 04-the-proof-state/examples/CommentRule

## PRACTICE

The **Warm-up** gives you a worked proof by `intro` and `apply`, then one to write. The **Core** comes in two variants of one skill, proving an implication by assuming its conditions and working backward through rules: the code variant chains three rules of the share service, the math variant uses {{name Nat.dvd_antisymm}} and {{name Nat.dvd_add}}. Do either; both count. The **read the proof state** item is off the clock: a teammate's dead end on `3 ∣ 1 + 2`, and you name the step that lost the goal. Each Core exercise ends with a supplied witness, as in {{lesson 04-01}}.

The math Core uses one more library fact, new in this lesson: {{name Nat.dvd_antisymm}} says that two natural numbers that divide each other are equal. To prove an equation `a = b` of natural numbers, work backward with it: `apply Nat.dvd_antisymm` leaves `a ∣ b` and `b ∣ a`. Its card (`demos/LibraryCards.lean`):

```lean
/-- info: Nat.dvd_antisymm {m n : Nat} : m ∣ n → n ∣ m → m = n -/
#guard_msgs in
#check Nat.dvd_antisymm
```

Open them in your browser, without installing anything:

- Warm-up: {{live 04-the-proof-state/exercises/03-ex1-work-backward/WorkBackward}}
- Core, code: {{live 04-the-proof-state/exercises/03-ex2-the-comment-chain/CommentChain}}
- Core, math: {{live 04-the-proof-state/exercises/03-ex2m-divisor-of-a-sum/DivisorOfSumCore}}

:::exercises

## EXPLAIN IT

Run `./prove notes 04` once. It writes `chapters/04-the-proof-state/NOTES.md` with the prompts for every lesson of this chapter, and it never overwrites your answers. Open that file and answer the three prompts under 04-03, about the Core exercise you did (`04-03-ex2` or `04-03-ex2m`).

Compare your answers with "04-03 check your explanation" in `chapters/04-the-proof-state/HINTS.md`.

## CARDS

```card
id: 04-03-a
q: What do `intro h` and `apply h` each do to the goal?
a: `intro h` on the goal `p → q` adds `h : p` to the context and leaves the goal `q`; with several names, `intro h₁ h₂` names the conditions from left to right. `apply h` with `h : p → q` and the goal `q` replaces the goal by `p`: one new goal per condition of `h`.
```

```card
id: 04-03-b
q: When can `apply` go wrong even with a true lemma?
a: When the conditions it leaves cannot be proved: `apply Nat.dvd_add` on the true goal `2 ∣ 1 + 1` leaves `2 ∣ 1` twice. `apply` is a CHOICE.
```
