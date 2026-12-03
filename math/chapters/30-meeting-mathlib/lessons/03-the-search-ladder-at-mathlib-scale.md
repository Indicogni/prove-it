---
id: 30-03
title: The search ladder at Mathlib scale
minutes: 45
track: core
branch: math
lane: none
for_paths: []
experimental: false
explain: proof
introduces: [hint]
constructs: []
requires: []
lens: both
lab: name-forge
lab_model: 30-03
figures: [I28, I28b, I3031, I3032]
recall: [11-03-a, 30-02-a, 07-02-b]
skills: [search, reading-goals]
milestone: 0
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

Three cards come back: two reasons a failed `exact?` does not mean "no such lemma" ({{lesson 11-03}}), how to decode {{name lt_of_le_of_lt}} ({{lesson 30-02}}), and what a failed `rw` says about a lemma whose pattern is not in the goal ({{lesson 07-02}}). The first and the last meet today. A search, like a rewrite, compares the goal as it is written.

## COMMIT

{{lesson 30-02}} guessed names from the convention. Some statements resist a guess, and then you search. In this lesson the library is Mathlib, the community's library of formalized mathematics, which is far larger than the core library of chapter 11. The running example is the chapter's two-squares inequality, `2 * a * b ≤ a ^ 2 + b ^ 2` for real numbers `a` and `b` (`^` is read "to the power"), and its variant with the product written in another order, **the reordered inequality** `a * b * 2 ≤ a ^ 2 + b ^ 2`.

```commit
id: a
kind: choice
prompt: `exact?` closes `2 * a * b ≤ a ^ 2 + b ^ 2` and prints a line naming a Mathlib lemma. On `a * b * 2 ≤ a ^ 2 + b ^ 2`, the same claim with the product reordered, it reports that it could not close the goal. Why?
choice: x | Mathlib has a lemma for the product in one order and none for the other. | misc=M49
choice: w | On a library the size of Mathlib, the search ran out of time first. | misc=search-timed-out
choice: y | The search compares the goal as written and found no match for this order. | correct
choice: z | The search sees one product either way; the lemma needs an assumption. | misc=order-is-invisible
feedback: x | The search found no match; that is a fact about one comparison, not about the library. The reveal shows the same lemma closing the reordered inequality two rewrites later. Mathlib usually states a fact in one written form, sometimes under two names, and leaves the reordering to you.
feedback: y | Right. `a * b * 2` and `2 * a * b` are equal numbers, but they are different expressions, and the search compares the goal as written: it found no lemma whose conclusion has the product in this order. REASON draws both as trees.
feedback: w | A search that runs out of time says so, with a message about a time or heartbeat limit. "could not close the goal" means the search finished and found nothing that matched. The reveal shows the full message.
feedback: z | Lean does not treat `a * b * 2` and `2 * a * b` as the same expression; they are equal by a lemma (`mul_comm` and its relatives), not by being the same text. The lemma that proves the hook takes no assumption at all, only the two numbers.
```

The second question is about a new tactic, {{tactic hint}}. `exact?` looks for one lemma; `hint` tries tactics from a list, each a whole method of proof, and reports on them.

```commit
id: b
kind: choice
prompt: In your file you write `by hint` for the two-squares inequality, and the Infoview prints a report that lists several tactics. After the report appears, what does the proof in your file say?
choice: x | The tactic the report marks: Lean wrote it in place of `hint`. | misc=hint-writes-proof
choice: y | `hint`, exactly as you typed it. | correct
choice: z | Nothing: `hint` deletes itself once the goal is closed. | misc=hint-removes-itself
feedback: x | `hint` does what `exact?` did in {{lesson 11-03}}: it prints the report in the Infoview, and the file changes only when you click `[apply]` on a line or paste it yourself. Until then the file holds exactly what you typed, and every check runs the search again.
feedback: y | Right. The report lives in the Infoview. The file still holds the search, which runs on every check and may find something else, or nothing, after a Mathlib update. Replace it by the marked line.
feedback: z | A tactic never edits the file it runs in. `hint` stays where you typed it, and it runs again at every check: the proof depends on a search until you put the marked line in its place.
```

## LAB

:::lab name-forge model=30-03 caption="What you're looking at: the statements of this lesson's lemmas as the pinned Mathlib prints them; type a name for each, and the lab checks it against the names it read from that library."
The first rung of the ladder is a guess. Read each statement left to right and build its name the way {{lesson 30-02}} decodes one, then check it. A guess that starts with `two_mul_`, `abs_sub_` or `mul_self_` gets a sure answer, because the lab holds every name with that start; for any other guess it sends you to `#check`.
:::

:::lab tactic-predictor model=30-meeting-mathlib/demos/SearchLadder caption="What you're looking at: the reordered inequality before any step, and five first moves; Lean ran each on this exact goal, and the lab shows which closed it, which failed and which left a new goal."
Before you open each result, predict it: does the move fail, close the goal, or leave a goal? If it leaves one, write that goal. Three of the moves are rewrites. For each, point at the product you expect it to change, as in {{lesson 07-02}}.
:::

:::reveal a
"The search compares the goal as written and found no match". The course's file `demos/SearchLadder.lean` pins all four searches. On the hook, the search succeeds, and its line names the lemma {{lesson 30-02}} could not guess:

```lean src=math/chapters/30-meeting-mathlib/demos/SearchLadder.lean
/--
info: Try this:
  [apply] exact two_mul_le_add_sq a b
-/
#guard_msgs in
example (a b : ℝ) : 2 * a * b ≤ a ^ 2 + b ^ 2 := by
  exact?
```

On the reordered inequality, it fails:

```lean src=math/chapters/30-meeting-mathlib/demos/SearchLadder.lean
/-- error: `exact?` could not close the goal. Try `apply?` to see partial suggestions. -/
#guard_msgs in
example (a b : ℝ) : a * b * 2 ≤ a ^ 2 + b ^ 2 := by
  exact?
```

The message says the search finished and found nothing. A search that runs out of time prints a different message, a "(deterministic) timeout" naming the maximum number of heartbeats, Lean's measure of work (`demos/SearchFailsAsWritten.lean` pins one, with the limit set very low on purpose). Two rewrites later, the same lemma closes the reordered inequality. That proof is in REASON.
:::

:::misconception M49 src=math/chapters/30-meeting-mathlib/demos/SearchFailsOnVariant.lean
At Mathlib's scale, the belief that a failed `exact?` means "no such lemma" costs more than it did in chapter 11, because Mathlib almost always has the fact. The failure means only that no lemma, with your hypotheses, matched the goal as written. Restate the goal, then search again.
:::

:::reveal b
"`hint`, exactly as you typed it". `demos/HintOnTheHook.lean` pins the report on the two-squares inequality:

```lean src=math/chapters/30-meeting-mathlib/demos/HintOnTheHook.lean
/--
info: Try these:
  [apply] 🎉️ exact two_mul_le_add_sq a b
  [apply] field_simp
  Remaining subgoals:
  ⊢ 2 * a * b ≤ a ^ 2 + b ^ 2
  [apply] norm_num
  Remaining subgoals:
  ⊢ 2 * a * b ≤ a ^ 2 + b ^ 2
  [apply] noncomm_ring
  Remaining subgoals:
  ⊢ 2 • (a * b) ≤ a * a + b * b
  [apply] ring_nf
  Remaining subgoals:
  ⊢ a * b * 2 ≤ a ^ 2 + b ^ 2
  [apply] abel_nf
  Remaining subgoals:
  ⊢ 2 * a * b ≤ a ^ 2 + b ^ 2
  [apply] add_group
  Remaining subgoals:
  ⊢ a * b * 2 ≤ a ^ 2 + b ^ 2
  [apply] group
  Remaining subgoals:
  ⊢ a * b * 2 ≤ a ^ 2 + b ^ 2
  [apply] field_simp
  Remaining subgoals:
  ⊢ 2 * a * b ≤ a ^ 2 + b ^ 2
-/
#guard_msgs (whitespace := lax) in
example (a b : ℝ) : 2 * a * b ≤ a ^ 2 + b ^ 2 := by
  hint
```

The marked line, the one with a celebration mark before it, is the line that closed the goal; it is the same line `exact?` printed. Every other line ends in "Remaining subgoals" and the goal that tactic left. None of them closed it: some changed the goal (`ring_nf` turned it into the reordered inequality), and some left it as it was. Three marks need a word. `[apply]` is a button: in the editor, a click on it puts that line into your file in place of `hint`. `•` in `2 • (a * b)` is scalar multiplication, "2 copies of `a * b`", met properly in chapter 36. And a tactic can appear twice in a report, as `field_simp` does here; read each entry by the goal under it. The file still says `hint`.
:::

## REASON

If you picked "Mathlib has no lemma for the other order", you read a failed search as a report on the library. {{lesson 11-03}} met the same mistake on the core library, with two causes: a goal folded behind a definition, and a goal that needs two steps. Mathlib adds a third, which this lesson is about: **a goal written in a different shape from the lemma**.

### The ladder at a larger scale

:::figure I28 caption="What you're looking at: the search ladder of chapter 11, cheapest rung at the bottom, and the note beside exact?: a failure means no single lemma matches the goal as shown." misread="`exact?` failing means no lemma exists"

{{lesson 11-03}} built the ladder: hover, guess the name and `#check` it, `exact?`, `apply?` and `rw?`, Loogle, and asking someone. Each rung costs more than the rung under it, so you climb only when a rung fails. Mathlib adds three rungs: reading beside a name you have, `hint`, and search by words. The end of this REASON draws the whole ladder.

### Rung: `exact?`

{{tactic exact?}} looks for one library lemma whose conclusion, with your hypotheses filling its arguments, is the goal. On the hook it found `two_mul_le_add_sq` (commit a's reveal). Its card:

```lean src=math/chapters/30-meeting-mathlib/demos/NameCards.lean
/--
info: two_mul_le_add_sq.{u} {R : Type u} [CommSemiring R] [LinearOrder R] [ExistsAddOfLE R]
  [MulPosStrictMono R] [AddLeftReflectLE R] [AddLeftMono R] (a b : R) : 2 * a * b ≤ a ^ 2 + b ^ 2
-/
#guard_msgs (whitespace := lax) in
#check two_mul_le_add_sq
```

Cut at the underscores, the name reads the conclusion: `two_mul` is `2 * _`, `le` is `≤`, `add_sq` is the right side, a sum of squares. `demos/SearchLadder.lean` runs `exact?` on four forms of the inequality. It succeeds on the hook and on **the `≥` form**. `≥` is read "at least" and typed `\ge`, and `x ≥ y` is notation for `y ≤ x`, so the search sees the hook's own goal:

```lean src=math/chapters/30-meeting-mathlib/demos/SearchLadder.lean
/--
info: Try this:
  [apply] exact two_mul_le_add_sq a b
-/
#guard_msgs in
example (a b : ℝ) : a ^ 2 + b ^ 2 ≥ 2 * a * b := by
  exact?
```

It fails on the reordered inequality, and it fails again after a first rewrite, `rw [mul_comm]`:

```lean src=math/chapters/30-meeting-mathlib/demos/SearchLadder.lean
/-- error: `exact?` could not close the goal. Try `apply?` to see partial suggestions. -/
#guard_msgs in
example (a b : ℝ) : a * b * 2 ≤ a ^ 2 + b ^ 2 := by
  rw [mul_comm]
  exact?
```

Why still nothing? Look at the goal the rewrite left:

:::state 30-meeting-mathlib/demos/SearchLadder@r1 after

The 2 is in front now, but the product is grouped as `2 * (a * b)`. The lemma's left side, `2 * a * b`, means `(2 * a) * b`, because `*` groups to the left. A second rewrite, `rw [← mul_assoc]` (read `←` as "from right to left", typed `\l`), regroups it:

:::state 30-meeting-mathlib/demos/SearchLadder@r2 after

Now the goal is the lemma's conclusion, and `exact two_mul_le_add_sq a b` closes it. The cards of the two rewriting lemmas:

```lean src=math/chapters/30-meeting-mathlib/demos/SearchLadderCards.lean
/--
info: mul_assoc.{u_1} {G : Type u_1} [Semigroup G] (a b c : G) : a * b * c = a * (b * c)
-/
#guard_msgs (whitespace := lax) in
#check mul_assoc
```

```lean src=math/chapters/30-meeting-mathlib/demos/NameCards.lean
/-- info: mul_comm.{u_1} {G : Type u_1} [CommMagma G] (a b : G) : a * b = b * a -/
#guard_msgs in
#check mul_comm
```

Read `mul_assoc` as "a product of three, regrouped to the right"; with `←` it regroups to the left. The figure draws each left side as a tree, which is how Lean holds an expression: the outermost `*` at the top, the two things it multiplies below it.

:::figure I3031 caption="What you're looking at: the lemma's left side and three forms of the reordered inequality's left side, each as a tree of products; only the form whose tree equals the lemma's matches, and each rewrite changes the tree." misread="Lean sees a * b * 2 and 2 * a * b as the same expression"

:::fold Write something before opening: why does `rw [mul_comm]` turn `a * b * 2` into `2 * (a * b)`, and not into `2 * a * b` or `b * a * 2`?
`rw` fills the holes of its pattern `?a * ?b` at the first match, and it meets each piece before the pieces inside it ({{lesson 07-02}}). The first product it meets is the whole left side, `(a * b) * 2`, so `?a` is `a * b` and `?b` is `2`. The result is `2 * (a * b)`: the two factors swap places, and the inner product moves as one block. To swap `a` and `b` instead, you would name them, `rw [mul_comm a b]`.
:::

The failure, with the reordered inequality as a theorem of its own:

:::read-the-error 30-meeting-mathlib/demos/SearchFailsOnVariant
- Lean underlines `exact?` itself, on line {{fact 30-meeting-mathlib/demos/SearchFailsOnVariant first_error_line}}: the statement above it is fine; the search is what failed.
- "could not close the goal" means the search ran to the end and no lemma's conclusion matched. "Try `apply?`" offers the next rung up.
- The cause is the shape, not the truth: the claim is true, and Mathlib proves it under the name `two_mul_le_add_sq`, but for the product written `2 * a * b`.
- The fix: restate the goal into the lemma's shape with `rw` ({{name mul_comm}}, `mul_assoc`, `add_comm`, `mul_left_comm`), then search again, or apply the lemma.
:::

One option narrows the search: `exact? using h` keeps only the proofs that use the hypothesis `h`. Plain `exact?` may find one that ignores it:

```lean src=math/chapters/30-meeting-mathlib/demos/SearchUsing.lean
/--
info: Try this:
  [apply] exact sq_nonneg x
-/
#guard_msgs (info, drop warning) in
example (x : ℝ) (h : 0 ≤ x) : 0 ≤ x ^ 2 := by
  exact?

/--
info: Try this:
  [apply] exact pow_succ_nonneg h 1
-/
#guard_msgs in
example (x : ℝ) (h : 0 ≤ x) : 0 ≤ x ^ 2 := by
  exact? using h
```

### Rungs: `apply?` and `rw?` at scale

{{tactic apply?}} accepts lemmas that leave something to prove, and {{tactic rw?}} offers equations to rewrite with. Both work as in chapter 11, but their reports grow with the library. On the reordered inequality, much of what `apply?` offers applies some function to both sides first. Two suggestions from its report, pinned in `demos/ApplyAtScale.lean`, each with the goals it would leave:

```lean src=math/chapters/30-meeting-mathlib/demos/ApplyAtScale.lean
/--
info: Try this:
  [apply] refine Real.exp_le_exp.mp ?_
  -- Remaining subgoals:
  -- ⊢ Real.exp (a * b * 2) ≤ Real.exp (a ^ 2 + b ^ 2)
---
info: Try this:
  [apply] refine (Real.log_le_log_iff ?_ ?_).mp ?_
  -- Remaining subgoals:
  -- ⊢ 0 < a * b * 2
  -- ⊢ 0 < a ^ 2 + b ^ 2
  -- ⊢ Real.log (a * b * 2) ≤ Real.log (a ^ 2 + b ^ 2)
-/
#guard_msgs (substring := true) in
example (a b : ℝ) : a * b * 2 ≤ a ^ 2 + b ^ 2 := by
  apply?
```

The first moves the goal to exponentials, `Real.exp`. The second moves it to logarithms, `Real.log`, and adds a side goal, `0 < a * b * 2`, that is false for some `a` and `b`.

:::fold Write something before opening: the first suggestion turns your goal into "the exponential of the left side is at most the exponential of the right side". Is that progress?
No. The new goal is equivalent to the old one, because the exponential is strictly increasing, so `exp x ≤ exp y` exactly when `x ≤ y`; but you now need to prove an inequality between exponentials, which is harder than the one you had. A suggestion is progress only when the goal it leaves is one you know how to close. Read every remaining goal before you choose; when every goal is harder, the better move is to restate the goal you have.
:::

### A search for a tactic: `hint`

Where `exact?` searches the lemmas, `hint` searches a short list of tactics that Mathlib registers. It tries them in order of priority, stops at the first one that closes the goal, and reports on the tactics that ran without an error, as commit b's reveal read. Then do what you did after `exact?`: replace `hint` by the marked line, so that the file names what proves the goal.

:::figure I3032 caption="What you're looking at: hint tries its list and prints a report; you copy the marked line into the file. With no marked line, the goal has been closed with sorry: a warning, not a proof." misread="hint writes the proof into your file"

The tactics in commit b's report (`field_simp`, `norm_num`, `ring_nf` and the rest) are Mathlib's methods for arithmetic and algebra; chapters 31 and 36 teach the ones you will use. For now, read their names; do not write them in this chapter's exercises.

When nothing in the list closes the goal, there is no marked line. On the reordered inequality, the report ends with a warning that the declaration uses `sorry`: `hint` has closed the goal with `sorry`. The file builds, with a warning, and holds no proof.

```lean src=math/chapters/30-meeting-mathlib/demos/HintFindsNothing.lean
/--
info: Try these:
  [apply] field_simp
  Remaining subgoals:
  ⊢ a * b * 2 ≤ a ^ 2 + b ^ 2
  [apply] field_simp
  Remaining subgoals:
  ⊢ a * b * 2 ≤ a ^ 2 + b ^ 2
  [apply] norm_num
  Remaining subgoals:
  ⊢ a * b * 2 ≤ a ^ 2 + b ^ 2
  [apply] noncomm_ring
  Remaining subgoals:
  ⊢ 2 • (a * b) ≤ a * a + b * b
  [apply] ring_nf
  Remaining subgoals:
  ⊢ a * b * 2 ≤ a ^ 2 + b ^ 2
  [apply] abel_nf
  Remaining subgoals:
  ⊢ a * b * 2 ≤ a ^ 2 + b ^ 2
  [apply] group
  Remaining subgoals:
  ⊢ a * b * 2 ≤ a ^ 2 + b ^ 2
---
warning: declaration uses `sorry`
-/
#guard_msgs (whitespace := lax) in
example (a b : ℝ) : a * b * 2 ≤ a ^ 2 + b ^ 2 := by
  hint
```

### Search by shape and by words

**Loogle** ([loogle.lean-lang.org](https://loogle.lean-lang.org/)) searches Lean and Mathlib by a pattern of the statement. `_` stands for any term, and a named placeholder such as `?a` must stand for the same term each time it appears. So `2 * ?a * ?b ≤ ?a ^ 2 + ?b ^ 2` asks for a statement containing the two-squares shape. Try it on the site, then try the reordered shape `?a * ?b * 2 ≤ ?a ^ 2 + ?b ^ 2`, and note which of the two patterns lists the lemma this lesson found. Loogle also takes a constant's name, such as `Real.exp`, and lists the statements that mention it, or a fragment of a name in quotes, such as `"add_sq"`, and lists the names that contain it. Its results come from its own copy of Mathlib, which may be newer than the course's, so read each result as a candidate and `#check` it here. A pattern is a shape too.

**Search by words.** Some services take a question in plain English, such as "twice a product is at most the sum of the squares", and return Mathlib names. As of {{date build}}, [LeanSearch](https://leansearch.net/) is one; services of this kind come and go, so use the one your colleagues use.

Every name you find on a website, in a forum post or from an assistant is a guess until `#check` confirms it on your Mathlib. `demos/OldNames.lean` shows the risk: `pow_le_pow_left`, a name from older posts, is "Unknown identifier" on this course's Mathlib, and the fact now lives under `pow_le_pow_left₀`:

```lean src=math/chapters/30-meeting-mathlib/demos/OldNames.lean
/--
info: pow_le_pow_left₀.{u_2} {M₀ : Type u_2} [MonoidWithZero M₀] [Preorder M₀] {a b : M₀} [PosMulMono M₀]
  [MulPosMono M₀] (ha : 0 ≤ a) (hab : a ≤ b) (n : ℕ) : a ^ n ≤ b ^ n
-/
#guard_msgs (whitespace := lax) in
#check pow_le_pow_left₀
```

The `₀` at the end is a subscript zero, typed `\0`; in Mathlib's names it marks the version of a lemma stated for structures with a zero, as the card's `[MonoidWithZero M₀]` shows. Even a search's own line is worth a `#check`: Mathlib sometimes keeps a second name for the same statement, and a search may print either.

```lean src=math/chapters/30-meeting-mathlib/demos/SearchLadderCards.lean
/--
info: two_mul_le_add_pow_two.{u} {R : Type u} [CommSemiring R] [LinearOrder R] [ExistsAddOfLE R]
  [MulPosStrictMono R] [AddLeftReflectLE R] [AddLeftMono R] (a b : R) : 2 * a * b ≤ a ^ 2 + b ^ 2
-/
#guard_msgs (whitespace := lax) in
#check two_mul_le_add_pow_two
```

Write the name, `#check` it, and compare the card with your goal as written.

### Rung: read beside a name you have

A name is also an address. Go to definition on it (rung 1 of {{lesson 11-03}}), and the editor opens the Mathlib file that proves it. Lemmas about one notion sit together, so a neighbour is often the variant you need next: below `two_mul_le_add_sq` sits `four_mul_le_sq_add`, and the `≤` lemma `mul_nonpos_iff` sits next to the `<` lemma `mul_neg_iff`:

```lean src=math/chapters/30-meeting-mathlib/demos/NeighbourCards.lean
/--
info: four_mul_le_sq_add.{u} {R : Type u} [CommSemiring R] [LinearOrder R] [ExistsAddOfLE R] [MulPosStrictMono R]
  [AddLeftReflectLE R] [AddLeftMono R] (a b : R) : 4 * a * b ≤ (a + b) ^ 2
-/
#guard_msgs (whitespace := lax) in
#check four_mul_le_sq_add

/--
info: mul_neg_iff.{u} {R : Type u} [Ring R] [LinearOrder R] {a b : R} [PosMulStrictMono R] [MulPosStrictMono R]
  [AddLeftStrictMono R] : a * b < 0 ↔ 0 < a ∧ b < 0 ∨ a < 0 ∧ 0 < b
-/
#guard_msgs (whitespace := lax) in
#check mul_neg_iff

/--
info: mul_nonpos_iff.{u} {R : Type u} [Ring R] [LinearOrder R] {a b : R} [MulPosStrictMono R] [PosMulStrictMono R]
  [AddLeftMono R] : a * b ≤ 0 ↔ 0 ≤ a ∧ b ≤ 0 ∨ a ≤ 0 ∧ 0 ≤ b
-/
#guard_msgs (whitespace := lax) in
#check mul_nonpos_iff
```

The [Mathlib documentation](https://leanprover-community.github.io/mathlib4_docs/) shows the same files as pages, and its search box finds a name from a fragment, such as `nonpos_iff`.

:::deeper Reading a documentation page
Each page is one Mathlib file. It opens with the file's own description, often a summary of its main results and the names to look for, and then lists every declaration in the order of the file: its statement with the square-bracket arguments, its docstring, and a `source` link to the line that proves it. The page of a class also lists its instances, the declarations that instance search ({{lesson 30-04}}) can find. Read the description first, then the statements near the one you know. The pages are built from the newest Mathlib, which may be ahead of this course's version, so `#check` a name before you use it.
:::

### When nothing works: ask with a minimal working example

:::familiar code
When the ladder runs out, ask a person, and send a **minimal working example**: one file that anyone can paste into an empty Lean file to see your failure. The recipe:

1. Start a new file with `import Mathlib`, plus any `open` or `variable` line your statement needs, and nothing else from your project.
2. Copy only the statement that fails, with the hypotheses it needs. Replace other proofs with `sorry`.
3. Remove lines one at a time while the failure stays the same.
4. Write down the exact message, and the versions: this course uses Lean {{version lean}} and Mathlib {{version mathlib}}.
:::

`demos/SearchFailsOnVariant.lean` is such a file: one import, one theorem, one failure. Post it on the Lean community's [Zulip chat](https://leanprover.zulipchat.com), in the [new members](https://leanprover.zulipchat.com/#narrow/stream/113489-new-members) channel for a first question, inside a code block of three backticks. The community's page on [minimal working examples](https://leanprover-community.github.io/mwe.html) gives the same advice, and the course keeps it as a card on the [reference page](/learn/prove-it/reference/#ask-for-help). Never post code you are not allowed to share.

The whole ladder at this scale, with the branch this lesson adds:

:::figure I28b caption="What you're looking at: the search ladder at Mathlib scale. A new rung reads beside a name you have; hint sits beside exact?, search by words beside Loogle; a failed search branches to restating the goal with rw." misread="a failed search sends you up the ladder every time"

:::two-handed code name="the ring buffer, again"
In {{lesson 11-03}}, `exact?` failed on `nextSlot cursor capacity < capacity`, because no lemma mentions the course's own `nextSlot`. After `unfold nextSlot` the goal showed `(cursor + 1) % capacity < capacity`, and the search found `Nat.mod_lt`. The fix had the same form as today's: change how the goal is written, keep what it says, and search again. There the change was unfolding a definition; here it is reordering a product.
:::

:::two-handed math name="the reordered inequality"
The reordered inequality, `a * b * 2 ≤ a ^ 2 + b ^ 2`, is the hook with its product written in another order. `exact?` fails on it as written. `rw [mul_comm]` moves the 2 to the front, `rw [← mul_assoc]` regroups the product, and then the hook's lemma fits:

```lean src=math/chapters/30-meeting-mathlib/demos/SearchLadder.lean
example (a b : ℝ) : a * b * 2 ≤ a ^ 2 + b ^ 2 := by
  rw [mul_comm] -- @at r1
  rw [← mul_assoc] -- @at r2
  exact two_mul_le_add_sq a b -- @at r3
```
:::

:::paper
For real numbers a and b, ab·2 = 2ab, by commuting and regrouping the product. By the two-squares inequality, 2ab ≤ a² + b², which holds because (a − b)² ≥ 0. So ab·2 ≤ a² + b².
:::

:::not-proved
A search result proves the goal as written and nothing near it: the reordered inequality needed its own rewrites. The lemma it found carries its own hypotheses and square-bracket conditions; here they ask only for the structure of ℝ, but in general they are yours to meet. Results depend on the imports and on the Mathlib version, so a kept search can find another lemma, or none, after an update. Axioms of the worked file: {{fact 30-meeting-mathlib/demos/SearchLadder axioms}}.
:::

:::from-code
A search that fails on `a * b * 2` and succeeds on `2 * a * b` behaves like an exact-text lookup, not a search for meaning: `grep` for `2 * a * b` misses `a * b * 2`. Search indexes normalise their input before the lookup, by lowercasing words for example. The rewrites in this lesson are that normalisation, done by hand, into the form the library chose.
:::

:::from-math
On paper, commuting a product is not a step anyone writes down. In Lean it is a step here, because the library states each fact in one written form, and the search compares forms. Later lessons give tactics that absorb such reordering: `ring` and `linarith` arrive in {{lesson 31-03}}, and then a Lean proof can follow the paper proof. Until then, and whenever no such tactic fits, knowing that the search compares the goal as written turns "Mathlib lacks this" into "restate and search again". When you ask on the Zulip chat whether a lemma exists, a minimal working example lets the person answering test their answer before they send it.
:::

## IN YOUR EDITOR

Open `math/chapters/30-meeting-mathlib/demos/SearchLadder.lean` and put the cursor at the end of the `rw [← mul_assoc]` line in the last `example`, line {{fact 30-meeting-mathlib/demos/SearchLadder#r2 line}}. The Infoview shows the goal in the lemma's shape; compare it with the card of `two_mul_le_add_sq`:

:::state 30-meeting-mathlib/demos/SearchLadder@r3 before

To watch a search print its line, open the warm-up's file, `math/chapters/30-meeting-mathlib/exercises/03-ex1-search-then-replace/SearchThenReplace.lean`, and write `exact?` in place of the first `sorry -- GAP`. After a few seconds the Infoview shows `Try this:` and the line to keep. (In the demos the searches sit under `#guard_msgs`, which checks their messages; edit the exercise file, not the demos.) Then check this lesson's exercises from the repository root:

```sh
./prove check 30-03
```

To check the demo on its own, run `./prove check math/chapters/30-meeting-mathlib/demos/SearchLadder.lean`. You should see:

:::expected 30-meeting-mathlib/demos/SearchLadder

## PRACTICE

The search tactics (`exact?`, `apply?`, `rw?`, `show_term`, `hint`) are allowed while you work and refused in every check of this lesson: use them, then replace each call by the line it printed, so that the finished file names its lemmas. If you run `./prove check` with a search still in the file, the check first prints what the search found, a `Try this` line, and then refuses the search: copy that line into the GAP in place of the search. The Infoview shows the same line, and the raw log the check names on its last line keeps it too, under "learner messages".

**Warm-up** (`30-03-ex1`, about 5 minutes): three facts about real numbers. Let `exact?` find each lemma, then put the line it printed in place of the search and read the lemma's card.

**Core** (`30-03-ex2`, about 8 minutes): two forms of the two-squares inequality on which `exact?` fails. Restate each goal with `rw` until the lemma fits it as written, then apply the lemma.

**Stretch** (`30-03-ex3`, off the clock): the `≤` version of a fact whose `<` version you have a card for. Find it beside the `<` lemma, in Mathlib's source or its documentation, then make the goal fit it as written.

**Read the proof state** (`30-03-st`, off the clock): a teammate rewrote the reordered inequality once and searched again in vain. Read the steps of `demos/SearchLadder.lean`, answer three questions in `ANSWERS.toml`, then prove the goal their rewrite left.

**AI item** (`30-ai1`, off the clock): an assistant's one-line proof cites two Mathlib names. Check each against this pin, then find what states each fact here with the ladder, and `#check` it.

:::exercises

## EXPLAIN IT

Open `math/chapters/30-meeting-mathlib/NOTES.md` (run `./prove notes 30` first if it does not exist yet) and answer the three prompts under 30-03, about the Core exercise (`30-03-ex2`). In the first answer, say which rung of the ladder found the lemma, and what you changed in each goal before it fitted.

Compare your answers with "30-03 check your explanation" in `math/chapters/30-meeting-mathlib/HINTS.md`.

## CARDS

```card
id: 30-03-a
q: `exact?` closes `2 * a * b ≤ a ^ 2 + b ^ 2` but fails on `a * b * 2 ≤ a ^ 2 + b ^ 2`. What do you try next?
a: Restate the goal into the lemma's shape, then search again: `rw [mul_comm]` gives `2 * (a * b)`, `rw [← mul_assoc]` regroups it to `2 * a * b`, and `two_mul_le_add_sq a b` fits. The search compares the goal as written; the failure says nothing about Mathlib lacking the fact.
```

```card
id: 30-03-b
q: What does `hint` do, and what do you do after it runs?
a: It runs a list of tactics on the goal and prints a report: a marked line that closed the goal, and other lines with the goal each one left. It changes nothing in the file. Replace `hint` by the marked line; with no marked line, `hint` has closed the goal with `sorry`, which is not a proof.
```
