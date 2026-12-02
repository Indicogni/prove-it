---
id: 05-03
title: False has no constructors; ¬P is P → False
minutes: 37
track: essentials
branch: spine
lane: none
for_paths: []
experimental: false
explain: proof
introduces: [exfalso, contradiction]
constructs: [¬, False, absurd, nomatch, False.elim, ≠, Int.lt_trichotomy]
requires: []
lens: both
lab: tactic-predictor
lab_model: 05-connectives/demos/NotGoalMoves
figures: [I21, I49]
recall: [05-02-a, 05-01-b, 04-03-a]
skills: [reading-goals, intent]
milestone: 0
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

Three cards come back: what splitting a proof of an "or" leaves you with ({{lesson 05-02}}), how to take a proof of an "and" apart ({{lesson 05-01}}), and what `intro` does to a goal ({{lesson 04-03}}). The first matters most today: this lesson splits a proof of something that has no constructors at all.

## COMMIT

This lesson adds "not" to the share policy. The symbol is `¬`, read "not" and typed `\not` or `\neg`. So `¬canEdit` is read "not can-edit": this user cannot edit. You have seen the symbol on the reading card since chapter 00; now you prove things with it.

You know two facts about a user, and you want a third.

```commit
id: a
kind: choice
prompt: The share policy says editors can edit (`editRule : editor → canEdit`). This user cannot edit (`hNoEdit : ¬canEdit`). The goal is `¬editor`, read "not editor". Which first move keeps the goal provable?
choice: x | Assume the user is an editor, and show that this leads to a contradiction. | correct
choice: y | Give up on the goal and prove False from the facts you already hold. | misc=exfalso-always-safe
choice: z | Point out that `hNoEdit` already contradicts the goal, and stop there. | misc=contradiction-searches
choice: w | None: "not" would need a rule of its own, and none applies here. | misc=M24
feedback: x | Right. Assuming the user is an editor gives `editRule` something to work on: it yields `canEdit`, and that clashes with `hNoEdit`. The lesson shows why this is the move Lean expects, not only a habit from paper.
feedback: y | Without the assumption that the user is an editor, the two facts you hold do not clash: a user who is neither an editor nor able to edit satisfies both. So "False" is out of reach, and a goal you could prove has become one you cannot.
feedback: z | `hNoEdit` is about editing; the goal is about being an editor. They are different statements, and nothing clashes yet. The clash appears only after you assume the user is an editor and run `editRule` on that assumption.
feedback: w | "Not editor" can be read as "if the user is an editor, then something impossible". That is an implication, and you already know the first move on an implication goal: assume its premise.
```

```commit
id: b
kind: number
prompt: Every user is an owner, an editor or a viewer: `h : owner ∨ editor ∨ viewer`. You type `rcases h with hOwner | hEditor | hViewer`. How many goals are open after that line?
answer: {{fact 05-connectives/examples/RoleSplit#s1 goals_after}}
band: exact | Right: one goal per role. `a ∨ b ∨ c` is `a ∨ (b ∨ c)`, and the pattern splits both "or"s at once.
band: close | Close, but goal counts are exact. Count the roles: one goal for each.
band: low | Too few. Each role is a case the proof must handle, and no case is dropped. | misc=or-holds-both
band: high | Too many. A split gives one goal per way the hypothesis could have been built, not one per hypothesis or per later step. | misc=M22
band: other | If you said two, you split only the outer "or", `owner` against `editor ∨ viewer`; the pattern has three names, so `rcases` splits the inner "or" too. If you said four or more, you counted one per name plus one: the split makes exactly one goal per role. | misc=or-holds-both
```

## LAB

:::lab tactic-predictor model=05-connectives/demos/NotGoalMoves caption="What you're looking at: the goal ¬editor and six first moves, covering commit a's answers (choice z two ways); Lean ran each one on this goal, and the lab shows what it did."
Pick the move you chose in commit a first, then try the others. Before each, say whether it keeps the goal provable, fails with an error, or leaves a goal nothing can prove.
:::

:::reveal a
"Assume the user is an editor" is `intro hEditor`. "Give up on the goal and prove False" is the tactic {{tactic exfalso}}, which replaces the goal by `False`. "Point out that `hNoEdit` already contradicts the goal" is `exact hNoEdit`, or the tactic {{tactic contradiction}}. The lab ran each of them as the first move on this exact goal.

After `intro hEditor` the goal is {{goals 05-connectives/demos/NotGoalMoves@t1}}, with `hEditor : editor` in the context, and the proof finishes in one more line. After `exfalso` the goal is {{goals 05-connectives/demos/NotGoalMoves@t2}} too, but nothing in the context says the user is an editor, so no proof of it exists. The remaining moves fail with an error.
:::

After `intro hEditor` (assume the user is an editor), the context gains a hypothesis:

:::state 05-connectives/demos/NotGoalMoves@t1 after

After `exfalso` (prove False from what you have), the goal is the same word, `False`, but `hEditor` is missing. That is a dead end:

:::state 05-connectives/demos/NotGoalMoves@t2 after

The moves that fail outright are `exact hNoEdit`, `contradiction` and `apply hNoEdit`. Lean's output starts with a `sorry` warning for the `exfalso` dead end, then gives {{fact 05-connectives/demos/NotGoalMoves errors}} errors, one per failed move, in that order:

:::expected 05-connectives/demos/NotGoalMoves

:::misconception M24 src=chapters/05-connectives/demos/PrintConnectives.lean
Lean has no separate rule for "not". `¬p` is a name for `p → False`, so a goal `¬editor` is an arrow goal, and `intro` is its first move. The next section shows the definition, as Lean prints it.
:::

:::reveal b
{{fact 05-connectives/examples/RoleSplit#s1 goals_after}} goals, one per role. `∨` associates to the right ({{lesson 05-01}}), so `owner ∨ editor ∨ viewer` is `owner ∨ (editor ∨ viewer)`, and the pattern with three names splits both "or"s in one line. REASON uses this split, in the role split, and shows the state after it.
:::

## REASON

### Not is an arrow

If you picked "none: not would need a rule of its own", you treated "not" as a new primitive, one more connective with its own rules to learn. Lean has no such primitive. Ask it what `Not` is:

```lean
/--
info: @[implicit_reducible] def Not : Prop → Prop :=
fun a => a → False
-/
#guard_msgs in
#print Not
```

As in {{lesson 05-01}}, the comment is Lean's output, locked in by `#guard_msgs`. Read the second line as a function: `Not` takes a proposition `a` and returns the proposition `a → False`. (Ignore the bracketed tag; it tells Lean how readily to unfold the definition.) So `¬editor` is `editor → False`: "if the user is an editor, then `False`". Everything about "not" in this lesson follows from that line and from what `False` is.

:::lean src=chapters/05-connectives/demos/PrintConnectives.lean
`¬p` is notation for `Not p`, defined as `p → False`. Lean unfolds the definition when a tactic needs an arrow, which is why `intro` works on the goal `¬editor`: the state after `intro hEditor` shows the goal `False` and the new hypothesis `hEditor : editor`.
:::

### False: the proposition with no proofs

In {{lesson 05-02}} you met `Or` as an inductive type: a type defined by listing its constructors, the only ways to build a value of it. `Or` has two, {{name Or.inl}} and {{name Or.inr}}, and splitting a proof of `p ∨ q` (read "p or q") gave one goal per constructor. Here is `False`:

```lean
/--
info: inductive False : Prop
number of parameters: 0
constructors:
-/
#guard_msgs in
#print False
```

:::figure I21 caption="What you're looking at: Or and False drawn as trees of constructors, next to List and Nat." misread="only data types are inductive"

The list after `constructors:` is empty. That one fact has two consequences, the two halves of this lesson.

**You cannot build a proof of `False`.** There is no constructor to build it with. You can only be handed one, as a hypothesis, or get one from a function that returns it, such as `hnp : ¬p`.

**From a proof of `False`, every goal follows.** Split a proof `h : False` the way you split an "or": one case per constructor. There are none, so no goals are left, whatever you were proving. In a term, that split is written `nomatch h`: a `match` with no arms. `nomatch h` is a term, not a tactic, so in a tactic proof you write `exact nomatch h`.

:::fold Write something before opening: why does nomatch h prove any goal when h : False?
A `match` must handle every way its subject could have been built. For `h : p ∨ q` that is two ways, so two arms. For `h : False` it is zero ways, so zero arms, and a match with zero arms has nothing left to prove, whatever the goal. Lean accepts it because there is no case it could have missed.
:::

The library names the same step {{name False.elim}}:

```lean
/-- info: False.elim.{u} {C : Sort u} (h : False) : C -/
#guard_msgs in
#check False.elim
```

Give it a proof `h` of `False`, and it returns a value of any type `C`, which Lean reads off the goal. `Sort u` means "any type at all, including any proposition"; ignore `.{u}` until chapter 41. The worked file has both versions: `anything_of_false` uses `nomatch h`, `anything_of_false'` uses `False.elim h`.

On paper this step is *ex falso quodlibet*: from a contradiction, anything follows. Lean does not assume it as an axiom; it falls out of how `False` is defined.

### Proving and using a negation

Put the two halves together and you have the blocks for `¬` and `False` in the grid of {{lesson 05-01}}.

:::figure I49 caption="What you're looking at: ¬P drawn as an arrow from P into False, the type with no proofs; using ¬P means feeding it a proof of P and landing in that empty box." misread="negation is a separate primitive"

**To prove `¬p`:** it is an arrow, so `intro hp`, then build a proof of `False`. You are writing a function that would turn any proof of `p` into a proof of `False`; since `False` has no proofs, `p` can have none either.

**To use `hnp : ¬p`:** it is a function, so apply it to a proof of `p`: `hnp hp` is a proof of `False`. The library packages "a proof of `a` and a proof of `¬a` give anything" as {{name absurd}}:

```lean
/-- info: absurd.{v} {a : Prop} {b : Sort v} (h₁ : a) (h₂ : ¬a) : b -/
#guard_msgs in
#check absurd
```

The same two moves, once on the share policy and once on divisibility:

:::two-handed code name="the non-editor"
Editors can edit; this user cannot edit; so this user is not an editor.

```lean
theorem not_editor_of_not_edit (editor canEdit : Prop) (editRule : editor → canEdit)
    (hNoEdit : ¬canEdit) : ¬editor := by
  intro hEditor -- @at s1 -- @safe
  apply hNoEdit -- @at s2 -- @choice
  exact editRule hEditor -- @at s3 -- @safe
```

`intro hEditor` proves the arrow inside `¬editor`, and the goal becomes `False`. `hNoEdit` is a function that ends in `False`, so `apply hNoEdit` works backward ({{lesson 04-03}}): to get `False`, give `hNoEdit` a proof of `canEdit`. `apply` with a hypothesis is a CHOICE in general; here it is harmless.
:::

:::two-handed math name="the divisor of a sum"
If `a` divides `b` but not `b + c`, then `a` does not divide `c`: a divisor of `b` and `c` would divide their sum. The core lemma `Nat.dvd_add` says so.

```lean
/-- info: Nat.dvd_add {a b c : Nat} (h₁ : a ∣ b) (h₂ : a ∣ c) : a ∣ b + c -/
#guard_msgs in
#check Nat.dvd_add
```

```lean
theorem not_dvd_of_not_dvd_add (a b c : Nat) (hab : a ∣ b) (hsum : ¬ a ∣ b + c) : ¬ a ∣ c := by
  intro hac -- @at s1 -- @safe
  apply hsum -- @at s2 -- @choice
  exact Nat.dvd_add hab hac -- @at s3 -- @safe
```

The negation does the work: the conclusion is a negation, so the proof assumes `a ∣ c`, and the hypothesis `hsum` is a negation, so it is what turns `a ∣ b + c` into `False`.
:::

In the non-editor, after `apply hNoEdit` the goal is the one thing `hNoEdit` needs:

:::state 05-connectives/examples/NotEditor@s2 after

`editRule hEditor` is that proof. In the lab, `apply hNoEdit` failed on the goal `¬editor`, before `intro`; one line later it fits, because `intro` turned the goal into `False`.

:::fold Write something before opening: write not_editor_of_not_edit as a term, with no tactics.
A proof of `¬editor` is a function from proofs of `editor` to proofs of `False`, so write that function. `editRule` turns `hEditor` into a proof of `canEdit`, and `hNoEdit` turns that into a proof of `False`:

```lean
theorem not_editor_term (editor canEdit : Prop) (editRule : editor → canEdit)
    (hNoEdit : ¬canEdit) : ¬editor :=
  fun hEditor => hNoEdit (editRule hEditor)
```

If you program, it is a pipeline of two function calls, and its type `editor → False` is what `¬editor` names.
:::

### Two tactics: exfalso and contradiction

{{tactic exfalso}} replaces any goal with `False`. That is always allowed, since {{name False.elim}} turns a proof of `False` into a proof of the old goal. But it is a CHOICE: `False` is provable only when the hypotheses already clash, so in a state where they do not, `exfalso` turns a provable goal into an unprovable one. If you picked "give up on the goal and prove False", you treated `exfalso` as free. In the lab, `exfalso` came before `intro`, so the context held only `editRule` and `hNoEdit`, which do not clash. Use `exfalso` when you can point at the clash.

{{tactic contradiction}} closes any goal when the clash is already in the context: a hypothesis of type `False`, or some `P` beside `¬P`, among a few other shapes of that kind. It never applies a rule to produce the clash:

```lean
theorem clash_closes (p q : Prop) (hp : p) (hnp : ¬p) : q := by
  contradiction -- @at s4 -- @safe
```

If you picked "`hNoEdit` already contradicts the goal", you expected `contradiction` to search for a clash that follows from the hypotheses. It does not search. (Nor is it the paper method "proof by contradiction", which {{lesson 05-06}} treats.) Here a suspended user who can edit is impossible under the share policy, and Lean still refuses:

:::read-the-error 05-connectives/demos/ContradictionFails
- Lean underlines `contradiction` itself, on line {{fact 05-connectives/demos/ContradictionFails first_error_line}}: the tactic failed, not a hypothesis.
- Under the failure it prints the goal it searched. Look for a pair `P` and `¬P`: there is `hEdit : canEdit`, but no `¬canEdit`.
- The `¬canEdit` is only the end of the rule `suspendRule : suspended → ¬canEdit`. A rule is not its conclusion, and `contradiction` applies nothing.
- The fix puts the clash in the context first: `have hNo : ¬canEdit := suspendRule hSuspended`. Then `contradiction` succeeds (`suspended_cannot_edit` in the worked file).
:::

:::deeper
`trivial` ({{lesson 03-02}}) has a list of closing moves: `assumption`, `rfl`, `contradiction`, `decide`, `True.intro`, and {{name And.intro}} followed by `trivial` on each half. It tries them from the end of that list to the start (Lean tries the newest first) and keeps the first that succeeds. `demos/TrivialOrder.lean` shows the order: on `1 = 1`, with `h : 1 = 1` in the context, the proof `trivial` built uses `decide`, not `h`:

```lean
/--
info: theorem TrivialOrder.one_eq_one : 1 = 1 → 1 = 1 :=
fun h => of_decide_eq_true (id (Eq.refl true))
-/
#guard_msgs in
#print one_eq_one
```

So it closes a goal whose clash sits in the context, and, like `contradiction`, it fails when the clash is only the end of a rule. When every move fails, it reports the error of the last one it tried, `assumption` (`demos/TrivialTries.lean`):

```lean
/--
error: Tactic `assumption` failed

suspended canEdit : Prop
hSuspended : suspended
hEdit : canEdit
suspendRule : suspended → ¬canEdit
⊢ False
-/
#guard_msgs in
theorem rule_not_applied (suspended canEdit : Prop) (hSuspended : suspended) (hEdit : canEdit)
    (suspendRule : suspended → ¬canEdit) : False := by
  trivial
```

The clash exercises turn `trivial` off because it hides which move closes the goal. `contradiction` and `hnp hp` both work there; write `exact hnp hp` at least once to see the clash.
:::

### The role split and the sign split

Both examples split a fact whose cases cover every possibility, and one of those cases cannot happen. The new moves close the impossible case.

:::two-handed code name="the role split"
Every user of the share policy is an owner, an editor or a viewer. This user is not an editor. So the user is an owner or a viewer. In the editor case, `hEditor` and `hNotEditor` sit side by side, so `exfalso` is a CHOICE that is harmless here, and `hNotEditor hEditor` is the proof of `False`.

```lean
theorem owner_or_viewer (owner editor viewer : Prop) (h : owner ∨ editor ∨ viewer)
    (hNotEditor : ¬editor) : owner ∨ viewer := by
  rcases h with hOwner | hEditor | hViewer -- @at s1 -- @safe
  · left -- @at s2 -- @choice
    exact hOwner -- @at s3 -- @safe
  · exfalso -- @at s4 -- @choice
    exact hNotEditor hEditor -- @at s5 -- @safe
  · right -- @at s6 -- @choice
    exact hViewer -- @at s7 -- @safe
```
:::

:::two-handed math name="the sign split"
Every integer is negative, zero or positive: the core lemma `Int.lt_trichotomy` says so, and `rcases` splits it. This integer is not zero, so it is negative or positive.

```lean
/-- info: Int.lt_trichotomy (a b : Int) : a < b ∨ a = b ∨ b < a -/
#guard_msgs in
#check Int.lt_trichotomy
```

`x ≠ 0` is read "x is not equal to 0" and typed `\ne`. Lean defines it with `Ne`, which `#print` shows:

```lean
/--
info: @[reducible] def Ne.{u} : {α : Sort u} → α → α → Prop :=
fun {α} a b => ¬a = b
-/
#guard_msgs in
#print Ne
```

So `x ≠ 0` is `¬(x = 0)`, which is the arrow `x = 0 → False`. In the zero case, {{name absurd}} takes `hzero` and `hne` and returns the goal in one step.

```lean
theorem neg_or_pos_of_ne_zero (x : Int) (hne : x ≠ 0) : x < 0 ∨ 0 < x := by
  rcases Int.lt_trichotomy x 0 with hneg | hzero | hpos -- @at s1 -- @safe
  · left -- @at s2 -- @choice
    exact hneg -- @at s3 -- @safe
  · exact absurd hzero hne -- @at s4 -- @safe
  · right -- @at s5 -- @choice
    exact hpos -- @at s6 -- @safe
```
:::

In both, `rcases` leaves {{fact 05-connectives/examples/RoleSplit#s1 goals_after}} goals, as commit b predicted: the pattern splits both "or"s. Each case sits under its own focus dot `·` (typed `\.`). Here is the impossible case of the role split, before and after `exfalso`:

:::state 05-connectives/examples/RoleSplit@s4 both

`exfalso` keeps its CHOICE badge; here you can see the clash before you type it. The sign split skips it: `exact absurd hzero hne` closes the goal, which is SAFE.

:::lean src=chapters/05-connectives/examples/SignSplit.lean
`x ≠ 0` unfolds to `¬(x = 0)`, so `hne : x ≠ 0` works wherever a `¬(x = 0)` is expected: `absurd hzero hne` type-checks as written, with no step that turns `≠` into `¬`.
:::

The blocks of the grid this lesson fills, with the badges:

| State | Prove (goal) | Use (hypothesis `h`) |
|---|---|---|
| `¬p`, read "not p", typed `\not` | `intro hp`, then prove `False`: SAFE | `h hp` is a proof of `False`; `absurd hp h` proves any goal: SAFE |
| `False` | no move: it has no constructor | `exact nomatch h` or `exact False.elim h`: any goal, SAFE |
| any goal | `exfalso` switches it to `False`: CHOICE | `contradiction` closes it when `P` and `¬P` sit in the context: SAFE |

:::paper
The sign split, as you would write it. Let x be an integer with x ≠ 0. By trichotomy, x is negative, zero or positive; take each case. If x is negative, the left side of "x < 0 or 0 < x" holds. If x is zero, this contradicts x ≠ 0, so this case cannot occur. If x is positive, the right side holds. In every case that can occur, x < 0 or 0 < x.
:::

:::not-proved
`neg_or_pos_of_ne_zero` rests on the core lemma `Int.lt_trichotomy`, whose proof the kernel checked when the library was built. It covers `Int` only, not rationals or reals. `owner_or_viewer` assumes that every user has one of the three roles; if the real policy has a fourth role, the theorem says nothing about it. Axioms of the role split: {{fact 05-connectives/examples/RoleSplit axioms}}; of the sign split: {{fact 05-connectives/examples/SignSplit axioms}}.
:::

:::from-code
`False` is the empty type, like `Never` in TypeScript, `typing.Never` in Python, `!` in Rust or an enum with no cases. A function that takes a `False` argument can never be called, so it may claim to return anything. `nomatch h` is a switch over an empty enum. `¬p` is the type of functions from `p` into the empty type.
:::

:::from-math
This is intuitionistic negation: ¬P is defined as P → ⊥, and *ex falso* is the elimination rule for ⊥, which has no introduction rule. Proving ¬P by assuming P and deriving ⊥ needs no excluded middle, unlike proving P by refuting ¬P ({{lesson 05-06}}). Over the reals the sign split follows from trichotomy for the order on ℝ. The way back, from `x < 0 ∨ 0 < x` to `x ≠ 0` for a real `x`, is a short Mathlib exercise: open it, delete the proof, and rebuild it with `rcases` and the order lemmas `ne_of_lt` and `ne_of_gt`. {{live 05-connectives/live/RealSignSplit#ne_zero_of_cases}}
:::

## IN YOUR EDITOR

Open `chapters/05-connectives/examples/NotEditor.lean` and put the cursor at the end of the `intro hEditor` line of `not_editor_of_not_edit`. The Infoview shows:

:::state 05-connectives/examples/NotEditor@s1 after

Move the cursor to the line before and compare: the goal `¬editor` turns into the goal `False`, and `hEditor` appears. Then check this lesson's exercises from the repository root:

```sh
./prove check 05-03
```

To check the worked file on its own, run `./prove check chapters/05-connectives/examples/NotEditor.lean`. You should see:

:::expected 05-connectives/examples/NotEditor

## PRACTICE

**Warm-up** (`05-03-ex1`): two faded proofs of the worked shape, a negation from an arrow into `False` and any goal from a clash. `trivial` is turned off here, because it hides which move closes the goal. In the browser: {{live 05-connectives/exercises/03-ex1-negation-is-an-arrow/NotBasics}}

**Core, code** (`05-03-ex2`): from the share policy's suspension rule, show a suspended user is not an editor. In the browser: {{live 05-connectives/exercises/03-ex2-suspension-rules/SuspensionRules}}

**Core, math** (`05-03-ex2m`): close the impossible zero case of a sign split, and show that a divisor of `b` that fails to divide `c` stops `b` from dividing `c`. In the browser: {{live 05-connectives/exercises/03-ex2m-sign-and-divisors/SignAndDivisors}}

Do either Core variant; both count.

**Read the proof state** (`05-03-st`, off the clock): a teammate started a proof with `exfalso` and got stuck. Find the step that made the goal unprovable, then prove the statement.

:::exercises

## EXPLAIN IT

Open `chapters/05-connectives/NOTES.md` (run `./prove notes 05` first if it does not exist yet) and answer the three prompts under 05-03, about the Core exercise you did (`05-03-ex2` or `05-03-ex2m`).

Compare your answers with "05-03 check your explanation" in `chapters/05-connectives/HINTS.md`.

## CARDS

```card
id: 05-03-a
q: What is `¬p`, by definition, and what does that make the first move on a goal `¬p`?
a: `p → False`; so `intro hp`, then prove `False`.
```

```card
id: 05-03-b
q: When does `contradiction` close a goal?
a: When the clash is already in the context (`False`, or `P` beside `¬P`); it does not apply rules for you.
```
