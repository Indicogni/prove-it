---
id: 04-06
title: Reading errors
minutes: 39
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
lab: proof-theater
lab_model: 04-the-proof-state/demos/WrongRuleApplied
figures: [I30]
recall: [04-05-a, 04-04-b, 04-02-a]
skills: [reading-goals, evidence]
milestone: 0
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

Three cards come back from earlier in this chapter: what `#print` shows for a theorem proved by tactics ({{lesson 04-05}}), what is left after `suffices h : t by tac` and why it is a CHOICE ({{lesson 04-04}}), and which goal the next tactic works on when two are open ({{lesson 04-02}}). Answer each in your head before you turn it over. Recall is never required, and the site shows only the cards that are due for you.

## COMMIT

Every lesson of this chapter has shown you an error or two: `exact hq` aimed at the wrong goal in {{lesson 04-02}}, an `apply` whose rule did not fit in {{lesson 04-03}}. This lesson reads them on purpose. By its end you can read any error from this chapter in under a minute, and you know where to look for the mistake, which is often not where Lean draws its underline.

The code examples come from the share service of this chapter. Its atoms are bare propositions: `canView` and `canComment` (the user may view, or comment on, the document), `verified` (the user's email address is verified), `member` (the user is a member of the document's workspace), `invited` (the user was invited to it), `linkUser` (the user arrived through a share link). Its rules are hypotheses: `commentRule : canView → verified → canComment` says that a user who may view the document and has a verified address may comment.

A teammate restates the comment rule as a theorem and proves it with the moves of {{lesson 04-03}}: name the two conditions, apply the rule, close the goals it leaves. Lean rejects the proof (`demos/SwappedNames.lean`; the badges are the SAFE and CHOICE labels of {{lesson 04-03}}):

```lean
theorem may_comment (canView verified canComment : Prop)
    (commentRule : canView → verified → canComment) :
    canView → verified → canComment := by
  intro hVerified hView -- @at w1 -- @safe
  apply commentRule -- @at w2 -- @choice
  · exact hView -- @at w3 -- @safe
  · exact hVerified -- @at w4 -- @safe
```

Two predictions. You can answer both from the earlier lessons of this chapter.

```commit
id: a
kind: choice
prompt: Lean underlines the line `exact hView` and says that `hView` proves the wrong statement for that goal. Where is the mistake?
choice: y | Two lines up: `intro` gave the names in the wrong order. | correct
choice: x | On that line: `exact` is the wrong tactic for this goal. | misc=M30
choice: z | In the statement: the rule cannot prove `canComment`, so the theorem is false. | misc=error-means-false
choice: w | Anywhere: the text under the message's first line is boilerplate, so reread the code from the top. | misc=M31
feedback: x | The underline marks where Lean noticed a problem, not where it began. `exact` is the right move once a hypothesis has the goal's type; here the types disagree because of a name given earlier.
feedback: y | Right. `intro` hands out names from the left of the goal, so the first name, `hVerified`, went to the condition `canView`. Every later line trusted the names.
feedback: z | The statement is the comment rule itself, so the rule proves it. An error says that this attempt failed at that step. It says nothing yet about whether the statement holds.
feedback: w | Every message has four parts, and each is evidence: the header (file, line, column and the severity `error`), the first line (the kind, a type mismatch), the body (the type `hView` has, and the type the goal wanted), and the trailers. The body's two types point at the swap; rereading the code without them is slower.
```

A second teammate's proof, `demos/ProofEndsEarly.lean`, applies the comment rule to the goal `canComment`, closes the first goal it leaves in a bullet, and stops there:

```lean
theorem may_comment (member canView verified canComment : Prop) (viewRule : member → canView)
    (commentRule : canView → verified → canComment) (hMember : member) (hVerified : verified) :
    canComment := by
  apply commentRule
  · apply viewRule
    exact hMember
```

```commit
id: b
kind: choice
prompt: In `ProofEndsEarly`, the goal `verified` is never closed. Where does Lean report the problem?
choice: x | On the last line, `exact hMember`, the step after which the proof ran out with `verified` still open. | misc=M30
choice: y | At the `by` that opened the proof, at the end of the statement (the line `canComment := by`), above every tactic line. | correct
choice: z | On the line `apply commentRule`, the step that made the goal `verified`, which no later line closed. | misc=open-goal-at-maker
choice: w | Where an assistant's one-line summary puts it: "the proof is incomplete after `exact hMember`". | misc=M76
feedback: x | The last line closed its own goal, `member`, without error. Lean reports a goal left open where the block that owed it began, as {{lesson 04-02}} showed for a `·` block.
feedback: y | Right. An unfinished proof is reported at the `by` that opened it, at the end of the statement (the line `canComment := by`), above every tactic line. The missing step belongs below the last line.
feedback: z | `apply commentRule` did its job: it made two goals. Lean does not blame the step that made a goal; it reports a goal left open at the `by` or the `·` whose block had to close it.
feedback: w | A summary of a Lean message is a claim about the message, not the message. This one names a line Lean did not underline: Lean reports the open goal at the `by` that opened the proof. Read the message, then keep only the parts of a summary it supports.
```

## LAB

The lab shows a third teammate's proof, `demos/WrongRuleApplied.lean`. The share service has two rules that end in `canView`: `memberRule : member → canView` (workspace members may view) and `linkRule : linkUser → canView` (so may anyone who arrived through a share link). A third rule, `inviteRule : invited → member`, makes invited users members. This user arrived through a share link: `hLink : linkUser`. Nothing says the user was invited.

:::lab proof-theater model=04-the-proof-state/demos/WrongRuleApplied caption="What you're looking at: a teammate's proof that a share-link user may view the document, with Lean's goals, the badges, and the error on the step that produced it. Step with Next and Previous (or the arrow keys)."
Step to the end first: the error sits on the last step. Then step back one state at a time. After which step did the goal become unprovable: which state is the first one whose goal nothing in the context can prove? Name the step that produced it, then check its badge.
:::

:::reveal a
Lean reports one error per `exact` line ({{fact 04-the-proof-state/demos/SwappedNames errors}} in all). The check prints this:

{{output 04-the-proof-state/demos/SwappedNames}}

Read the first one: `hView` has type `verified`, while the goal at that line is `canView`. Where did `hView : verified` come from? From the line `intro hVerified hView`. `intro` names the conditions of the goal from left to right ({{lesson 04-03}}), so the first name went to `canView` and the second to `verified`. `intro` cannot object: a name is a label, and Lean cannot know which label you meant. The mistake is on the `intro` line, above both underlines.
:::

:::reveal b
At the `by` that opened the proof, on the last line of the theorem's statement. The check of `demos/ProofEndsEarly.lean` prints this:

{{output 04-the-proof-state/demos/ProofEndsEarly}}

Line {{fact 04-the-proof-state/demos/ProofEndsEarly first_error_line}} is the line that ends with the theorem's `by`. The body is the goal still open, `verified`, with its case tag. REASON reads the parts of messages like this one.
:::

## REASON

### The anatomy of a message

:::figure I30 caption="What you're looking at: a schematic file with the underline on one step and the cause above it, and the four parts of every message: header, first line, body, trailers." misread="the squiggle marks the cause"

Every message Lean prints has four parts, in this order.

- **The header** gives the file, the line and the column where Lean noticed the problem, then a **severity** word. `error` means the file does not build. `warning` means it builds, with advice.
- **The first line** names the **kind** of problem, such as a type mismatch or an unknown identifier.
- **The body** holds the evidence for that kind: usually two things Lean compared and found different.
- **Trailers**, lines that start with `Note:` or `Hint:`, add facts or suggestions. Some messages end with the proof state at that point.

In the editor, the header's position becomes the **squiggle**, a wavy underline; put the cursor on it and the Infoview shows the message.

An `error` does not remove the declaration. Lean still adds it, filled with `sorry`, so later lines can keep checking; `#print axioms` then lists `sorryAx`. `demos/ErrorStillAdded.lean` pins it:

```lean
/-- info: 'ErrorStillAdded.verified_user' depends on axioms: [sorryAx] -/
#guard_msgs in
#print axioms verified_user
```

:::familiar code
Compiler messages have this layout too: position, severity, a one-line summary, details. What is new here is the vocabulary of the body.
:::

The first line tells you which lines of the body to compare. These are the kinds this chapter has met:

| First line | The body shows | Ask yourself |
|---|---|---|
| a type mismatch | the term you gave, its type, and the type the goal wanted | which of the two types is not what I meant? |
| an application type mismatch | one argument, its type, the type the function wanted there | is the argument in the wrong place? |
| `apply` failed | the rule's conclusion and the goal | is this the rule that ends in my goal? |
| `assumption` failed | the whole proof state | which hypothesis did I think was there? |
| an unknown identifier | the name alone | where should this name have come from? |
| a goal left open | each goal still open, with its case tag if it has one | which step is missing? |

### Where Lean noticed, and where the cause is

Lean checks a proof step by step from the top, and underlines the first step where a check fails. Each `·` block is checked on its own, so a proof with bullets can show one error per block ({{lesson 04-02}}). The cause can be on the underlined line. Often it is earlier, in a step that passed every check and set up the failure. Here are three such errors, read with the four parts.

:::read-the-error 04-the-proof-state/demos/SwappedNames
- Lean underlines `exact hView` on line {{fact 04-the-proof-state/demos/SwappedNames first_error_line}}, then the other `exact`; the `intro` line, line {{fact 04-the-proof-state/demos/SwappedNames#w1 line}}, has no underline.
- The kind is a type mismatch. `hView` is the term you gave, "has type `verified`" is what it proves, and "is expected to have type `canView`" is the goal at that line.
- The real cause is the `intro` line: it named the proof of `verified` `hView`, so each `exact` hands a goal the proof of the other one.
- The fix: `intro hView hVerified`, the names in the order the goal lists its conditions.
:::

:::misconception M30 src=chapters/04-the-proof-state/demos/SwappedNames.lean
Lean underlines the first place where a check fails. Calling a proof of `canView` `hVerified` breaks no rule, so the `intro` line passes, and the failure shows up only where a name meets a goal. To find the cause, read the states upward from the underline.
:::

In `demos/WrongRuleApplied.lean`, the lab's proof, the first step chose the member rule:

:::state 04-the-proof-state/demos/WrongRuleApplied@r1 both

Is `member` provable from that context? Use the check of {{lesson 04-03}}: set `invited` and `member` false, and `linkUser` and `canView` true. Every hypothesis is then true (each rule with a false condition promises nothing, and `linkRule` gives `canView`), and `member` is false, so no proof of `member` exists here. The goal became unprovable at the first step, the one with the CHOICE badge; the error arrives on the last.

:::read-the-error 04-the-proof-state/demos/WrongRuleApplied
- Lean underlines the last line, `exact hLink`, line {{fact 04-the-proof-state/demos/WrongRuleApplied first_error_line}}; the `apply` lines have no underline.
- A type mismatch again: `hLink` proves `linkUser`, and the goal at that line is `invited`.
- The real cause is `apply memberRule`, a CHOICE whose condition nothing proves. `apply inviteRule` passed the problem along, from `member` to `invited`.
- The fix: the rule this user can feed. `exact linkRule hLink` proves the goal in one SAFE step.
:::

:::fold Write something before opening: an `exact` with a whole term, such as `exact linkRule hLink`, is SAFE. If that term were wrong, where would Lean report it?
On that very line. `exact` must close the goal at once, so a wrong term fails where it is written: the cause and the underline coincide. A CHOICE such as `apply` passes as long as the rule's conclusion matches the goal, even when the goals it leaves cannot be proved, and the failure appears later. When you step back from an error, look at the CHOICE steps first. They are not the only suspects: the swapped names came from a SAFE `intro`.
:::

The third error is in a divisibility chain (`∣` is read "divides", typed `\mid`), worked forward with `have` ({{lesson 04-04}}):

:::read-the-error 04-the-proof-state/demos/MissingHypothesis
- Lean underlines the name `hbc` in the `have` line, line {{fact 04-the-proof-state/demos/MissingHypothesis first_error_line}}.
- The kind is an unknown identifier, and the body is the name alone: nothing called `hbc` is in the context.
- The real cause is the statement above: it names `hab` and `hcd`, never `hbc`. The proof needs the middle link `b ∣ c`, and nothing supplies it.
- The fix belongs to whoever owns the statement: add `(hbc : b ∣ c)`, if that is what was meant.
:::

This time the statement itself is false as written. Take `a = b = 2` and `c = d = 1`: then `a ∣ b` and `c ∣ d` hold, and `a ∣ d` says that 2 divides 1, which is false. No proof can fix it; only a change of statement can. Compare the swapped names, where the statement was true and only the attempt was at fault. An error alone does not tell you which case you are in; a counterexample like this one does.

Two of the repairs, from `examples/FixedErrors.lean`:

:::two-handed code name="the swapped names"
One name per `intro` line, in the order the statement lists the conditions:

```lean
theorem may_comment (canView verified canComment : Prop)
    (commentRule : canView → verified → canComment) :
    canView → verified → canComment := by
  intro hView -- @at f1 -- @safe
  intro hVerified -- @at f2 -- @safe
  apply commentRule -- @at f3 -- @choice
  · exact hView -- @at f4 -- @safe
  · exact hVerified -- @at f5 -- @safe
```

After `apply commentRule` the goals are {{goals 04-the-proof-state/examples/FixedErrors@f3}}, and each name now says what it proves.
:::

:::two-handed math name="the missing link"
The middle link `hbc` added to the statement; the proof is the teammate's:

```lean
theorem dvd_chain (a b c d : Nat) (hab : a ∣ b) (hbc : b ∣ c) (hcd : c ∣ d) : a ∣ d := by
  have hac : a ∣ c := Nat.dvd_trans hab hbc -- @at f7 -- @safe
  exact Nat.dvd_trans hac hcd -- @at f8 -- @safe
```

{{name Nat.dvd_trans}} chains two divisibility facts that share a middle number; without `hbc`, nothing links `b` to `c`.
:::

:::familiar math
On paper, the teammate's claim is "if a divides b and c divides d, then a divides d", and a referee would answer with a counterexample: 2 divides 2 and 1 divides 1, but 2 does not divide 1. The missing link `b ∣ c` is what turns the claim into a true one; the unknown identifier is where Lean noticed it was missing.
:::

:::lean src=chapters/04-the-proof-state/demos/SwappedNames.lean
`intro` names the conditions of the goal from left to right and checks nothing about the names, so `intro hVerified hView` succeeds.
:::

### The reverse: a goal left open

Sometimes the underline sits above the cause. Commit b is that case: `demos/ProofEndsEarly.lean` is reported at line {{fact 04-the-proof-state/demos/ProofEndsEarly first_error_line}}, which ends with the theorem's `by`, because an unfinished proof is reported at the `by` that opened it. The missing step belongs below the last line, and the body names it: the goal `verified` is still open. In {{lesson 04-02}}, a `·` block that left its goal open was reported at its own `·` (`demos/BulletLeftOpen.lean`); a `by` block inside a term is reported at its own `by`.

:::misconception M31 src=chapters/04-the-proof-state/demos/ApplyWrongConclusion.lean
The lines under the first line are the evidence. A type mismatch prints what you gave and what the goal wanted; a failed `apply` prints the conclusion and the goal; a goal left open prints the goal. Reading them usually names the fix.
:::

### A method that takes under a minute

1. Read the header: which line, and is it an error or a warning?
2. Read the first line: the kind.
3. Read the body the kind comes with: compare the two types, or read the goal left open.
4. Open the proof state at the underlined line, in the Infoview or in Proof Theater.
5. Step back one state at a time to the first state you did not intend. The step that produced it is the cause. If every state looks right, read the statement.

### An error is about the attempt

An error says that this attempt failed at this step, not that the statement is false. `examples/FixedErrors.lean` proves the statement of `demos/WrongRuleApplied.lean` with the same hypotheses:

```lean
theorem may_view (invited member linkUser canView : Prop)
    (inviteRule : invited → member) (memberRule : member → canView)
    (linkRule : linkUser → canView) (hLink : linkUser) : canView := by
  exact linkRule hLink -- @at f6 -- @safe
```

The whole file passes, with two messages whose severity word is `warning`:

:::expected 04-the-proof-state/examples/FixedErrors

Same four parts. The kind: the proof never used `inviteRule` or `memberRule`. That is no defect in the proof; it says the statement assumes two rules its conclusion does not need.

Read an assistant's summary of a message the same way. Suppose one summarises the swapped names: "Lean says `hView` has the wrong type. The comment rule takes its conditions in the other order, so the theorem is false as stated. Swap the two conditions in the statement." Check it against the message, sentence by sentence. The first matches it. The second is not in the message, and it is wrong: the statement is the comment rule itself. The third edits your statement to fit a broken proof; the statement is yours, and the proof has to fit it.

:::misconception M76 src=chapters/04-the-proof-state/demos/WrongRuleApplied.lean
A summary of a Lean message is a claim about it. Keep the sentences the message supports, drop the ones it does not, and never let a summary edit your statement. The AI item `04-ai1` gives you a case this lesson does not solve.
:::

:::paper
Let a, b, c and d be natural numbers with a ∣ b, b ∣ c and c ∣ d. We show that a divides d. Write b = a · k, c = b · l and d = c · m. Then d = ((a · k) · l) · m = a · (k · l · m), so d is a multiple of a. Each link supplies one factor; drop the middle link b ∣ c, and nothing ties c to a. That is the teammate's missing hypothesis, and with a = b = 2 and c = d = 1 the remaining two hold while 2 does not divide 1.

The share service has the same shape. Assume the four rules and that the user arrived through a share link. We show that the user may view the document. By the link rule, anyone who arrived through a share link may view it; this user did, so this user may view it. The member rule and the invitation rule are not used.
:::

:::not-proved
A proof that builds shows that its statement follows from its hypotheses and the listed axioms; for `examples/FixedErrors.lean` they are {{fact 04-the-proof-state/examples/FixedErrors axioms}}, brought in by {{name Nat.dvd_trans}}. It does not show that the statement is the one you, a teammate or an assistant meant: a statement edited until a broken proof fits is proved as edited. The rules are bare propositions, so nothing is shown about a real share service. The unused-rule warnings do not weaken the proof.
:::

:::from-code
Compilers report a type error where a value is used, not where the wrong value was made: pass a misnamed variable through three calls, and the complaint lands at the call that finally checks its type. A stack trace points at the line where the program failed; the bug is usually in the state that reached that line. Debugging both means walking back from where the problem surfaced to where it began. Proof Theater keeps every earlier state on screen, so walking back costs nothing.
:::

:::from-math
A referee who writes "this does not follow" beside one step of your proof has found where the argument stopped working, which is not always why. Often the cause is earlier: a lemma applied with the wrong middle term, or a case never set up. You reread backwards to the first claim you cannot justify. A Lean error is that referee's note, from a reader who never skips a step.
:::

## IN YOUR EDITOR

Open `chapters/04-the-proof-state/demos/SwappedNames.lean` and put the cursor at the end of the line `intro hVerified hView`. The Infoview shows this:

:::state 04-the-proof-state/demos/SwappedNames@w1 after

Read the names against their types: `hVerified : canView` is the swapped pair. Now put the cursor on `hView` in the line `exact hView`; the Infoview adds the message from REASON. For the same view in the terminal, `./prove goals chapters/04-the-proof-state/demos/SwappedNames.lean` prints every step with its goals.

The check of the demo file itself prints this; the error is the point of the demo, so the last line says "as expected":

:::expected 04-the-proof-state/demos/SwappedNames

Check this lesson's exercises from the repository root:

```sh
./prove check 04-06
```

Before you fill any GAP, each exercise reports "starter state": the file is as shipped. It turns into "goal met: pass" once every GAP is filled and every check passes.

## PRACTICE

The **Warm-up** gives you the repair of the swapped names as a worked proof, then asks you to prove the share rule's version, where a teammate swapped the names too. The **Core** comes in two variants of the same skill, reading a teammate's failing proof back to its cause and then proving the statement: the code variant on the share service, the math variant on divisibility. Do either; both count. Each ends with a supplied witness, as in {{lesson 04-01}}. In each, the cause you find goes into your notes and is checked against `HINTS.md` by you; the grader checks the proof.

Open them in your browser, without installing anything:

- Warm-up (`04-06-ex1`): {{live 04-the-proof-state/exercises/06-ex1-fix-the-names/FixTheNames}}
- Core, code (`04-06-ex2`): {{live 04-the-proof-state/exercises/06-ex2-the-rule-that-fits/RuleThatFits}}
- Core, math (`04-06-ex2m`): {{live 04-the-proof-state/exercises/06-ex2m-the-missing-link/MissingLinkCore}}

**Off the clock.** The read-the-state item `04-06-st` sends you to `demos/NestedByEndsEarly.lean`, a tactic block inside a term that stops one step short: write down where Lean reported the problem and where the missing step belongs, then finish the proof. The chapter's review, `04-review`, is a teammate's proof whose bullets close the wrong goals. The AI item `04-ai1` (in `ai/1-explains-error/`) gives you an assistant's summary of a real Lean error to check against the generated message.

:::exercises

## EXPLAIN IT

Run `./prove notes 04` once. It writes `chapters/04-the-proof-state/NOTES.md` with the prompts for every lesson of this chapter, and it never overwrites your answers. Answer the three prompts under 04-06, about the Core exercise you did (`04-06-ex2` or `04-06-ex2m`).

Compare your answers with "04-06 check your explanation" in `chapters/04-the-proof-state/HINTS.md`.

## CARDS

```card
id: 04-06-a
q: Lean underlines a line. Is the mistake on that line?
a: Not always. The underline marks where Lean noticed; the cause is often earlier (a wrong `intro` name, a wrong `apply`, a hypothesis the statement never named), and an unfinished proof is reported at its `by`.
```

```card
id: 04-06-b
q: The check of `demos/WrongRuleApplied.lean` prints `error: Type mismatch` at `exact hLink`, then `hLink` "has type `linkUser`" and "is expected to have type `invited`". An assistant summarises: "nothing proves `invited`, so the theorem is false." Is the summary accurate?
a: No. The message is about one line of one attempt; it does not say the statement is false. The goal `invited` came from the `apply memberRule` choice two lines up, and `exact linkRule hLink` proves the theorem (`examples/FixedErrors.lean`).
```
