---
id: 10-01
title: "`simp` is `rw` in a loop with a stopping rule"
minutes: 39
track: essentials
branch: spine
lane: none
for_paths: []
experimental: false
explain: proof
introduces: [simp, simp (only), simp?, simp_all]
constructs: [attr-simp, List.length_cons, List.length_nil, List.length_singleton, Nat.gcd, Nat.gcd_zero_left, Nat.gcd_zero_right, Nat.gcd_mul_right_right, Nat.dvd_mul_right, Nat.dvd_mul_left]
requires: []
lens: both
lab: proof-theater
lab_model: 10-automation/examples/RetryLog
figures: [I25, I1000]
recall: [07-02-a, 07-05-a, 08-02-a]
skills: [reading-goals, evidence]
milestone: 0
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

Three cards come back. From {{lesson 07-02}}: `rw` is find-and-replace with one proven equation, used left to right. From {{lesson 07-05}}: `omega` closed linear arithmetic goals as a black box. From {{lesson 08-02}}: induction on a list has one case per constructor. The length of two lists joined is the sum of their lengths: {{lesson 07-05}} introduced that fact as the library lemma `List.length_append`, and {{lesson 08-02}} proved it by hand. The library lemma is tagged so that today's tactic uses it without being asked. That tag is what this lesson is about.

## COMMIT

`double n` is `n + n`, written as a function. A lemma is a proved equation with a name. `@[simp]` is an **attribute**: a label written in front of a declaration that tells Lean's tools how to use it. Tagging a lemma `@[simp]` (read "tagged simp") hands it to the tactic {{tactic simp}}, which rewrites with every tagged lemma it can match.

```commit
id: a
kind: choice
prompt: `double n` is `n + n`. A teammate tags `double_eq : double n = 2 * n` with `@[simp]`, then also tags the reverse, `two_mul_eq : 2 * n = double n`, "so simp can go either way". Both are proved. What does `simp` do on `double (a + b) = double a + double b`?
choice: y | It stops with an error: the two lemmas undo each other until Lean's limit. | correct
choice: x | It closes the goal: every lemma in the set is true, so every step is safe. | misc=M44
choice: z | It closes the goal: `simp` sees the two lemmas are reverses and uses the direction that helps. | misc=simp-picks-direction
choice: w | Lean refuses the second `@[simp]` tag where it is declared. | misc=simp-tag-checked
feedback: x | Each step is true, and true steps can still go round in a circle. Truth says what each rewrite keeps; it says nothing about where repeated rewriting ends.
feedback: y | Right. REASON shows the message Lean prints and the one-line fix.
feedback: z | `simp` has no idea of "helpful". It uses every lemma in its set left to right, wherever the left side matches, and it never compares two lemmas with each other.
feedback: w | Adding a tag checks nothing about loops. The loop appears only when `simp` runs on a goal that triggers it, which may be much later and in another file.
```

`++` is read "append": `xs ++ ys` is the list `xs` followed by the list `ys`, and `[]` is the empty list. `simp only [l]` is a form of `simp` with a list of lemmas in brackets.

```commit
id: b
kind: choice
prompt: `simp` closes `(xs ++ ys ++ []).length = xs.length + ys.length`. You replace it with `simp only [List.length_append]`, keeping one lemma. What happens?
choice: x | It still closes the goal: `simp only [l]` means the default lemmas plus `l`. | misc=simp-only-adds
choice: y | It leaves part of the goal: `simp only [l]` rewrites with `l` and nothing else. | correct
choice: z | It closes the goal: one lemma is enough, because `simp` repeats it until nothing changes. | misc=one-lemma-loops
feedback: x | "Only" means only. `simp only [l]` rewrites with exactly the lemmas in the brackets; the default lemmas are switched off.
feedback: y | Right. The length lemma splits both joins, and nothing in the list says what the length of `[]` is.
feedback: z | Repeating re-applies the same lemma to every place it matches. A piece of the goal that no listed lemma matches, here the `[]`, stays as it is, however often `simp` looks.
```

## LAB

:::lab proof-theater model=10-automation/examples/RetryLog caption="What you're looking at: a retry-log claim proved three ways (rw, single-lemma simp only steps, one simp), then both commits' goals: the join with [] and double with one tag. Step and read each goal."
An HTTP client keeps a log of its retries, a list, and appends one entry per retry: `log ++ [e]`. Before each step, say which part of the goal it will change. Then count: how many steps does each proof take, and what does the single `simp` stand for? The last two proofs are the commits' goals. In `log_join_nil`, what does `simp only [List.length_append]` leave? In `double_add`, only one direction of the `double` lemma is tagged: where does `simp` stop?
:::

:::reveal a
Lean stops with an error. The file `demos/SimpLoop.lean` pins the message with `#guard_msgs`, so it is Lean's text on this course's version, not a summary:

```lean
/--
error: Tactic `simp` failed with a nested error:
maximum recursion depth has been reached
use `set_option maxRecDepth <num>` to increase limit
use `set_option diagnostics true` to get diagnostic information
-/
#guard_msgs in
example (a b : Nat) : double (a + b) = double a + double b := by
  simp
```

`simp` turned `double` into `2 * …`, then `2 * …` back into `double`, and so on, until Lean's limit on nested work stopped it. No proof was built.
:::

:::misconception M44 src=chapters/10-automation/demos/SimpLoop.lean
Commit a is that loop in a few lines of Lean: every lemma true, no proof built. REASON shows why it loops and how removing one tag fixes it. {{lesson 42-01}} returns to the other half, what a library upgrade does to a `simp` in the middle of a proof.
:::

:::reveal b
A goal is left. `List.length_append` rewrote both joins, and the length of `[]` stayed, because no lemma in the brackets mentions it. REASON reads the message Lean prints for exactly this file.
:::

## REASON

### True steps that never stop

If you picked "every lemma in the set is true, so every step is safe", you asked whether each step was correct. Each was: every rewrite replaced a true goal by an equally true one. The trouble was termination: the rewriting never ended. If you picked "`simp` uses the direction that helps", you gave `simp` a purpose. It has rules and a way to apply them, nothing more.

A **simp lemma** is a proved equation (or an iff, `↔`, read "if and only if") that `simp` uses left to right only: the left side is the pattern it looks for, the right side what it writes instead. `double_eq : double n = 2 * n` tells `simp` "where you see `double` of something, write `2 *` that something", never the reverse.

Compare with `rw` from {{lesson 07-02}}. With `rw [h]` you name one equation; Lean finds its left side in the goal, replaces it, tries to close the goal by `rfl`, and stops. `simp` does the same move with many equations and no end fixed in advance:

1. It takes every lemma in its **simp set**: the lemmas this call may use.
2. It visits every part of the goal, including parts inside other parts, and wherever a part matches the left side of a lemma, it writes the right side instead.
3. It looks at the result again, and repeats.

The stopping rule: when no lemma in the set matches any part of the goal, it stops. The goal at that point is the **normal form** for that set. If the normal form is `True`, `simp` closes the goal; an equation whose two sides are the same, `a = a`, becomes `True` along the way (REASON says by which rule). Otherwise it leaves the normal form as the new goal. What it leaves is the **residue**.

:::familiar math
These are the normal forms of algebra: expand and collect until no rule applies, then compare. The theory of such rewriting systems, and of when they stop, goes back to Knuth and Bendix; `CONCEPTS.md` has the reference.
:::

A second way to stop is not success: if rewriting never reaches a normal form, Lean's limit on how deep its work may nest ends the run with the error of commit a. No proof is built.

:::figure I25 caption="What you're looking at: simp's loop. Match a lemma's left side, write its right side, look again; when nothing matches, close the goal if it became True or a = a. Two lemmas that undo each other never get there." misread="`simp` always terminates"

:::fold Write something before opening: if every lemma is true, how can rewriting go wrong?
Truth is kept by every step, so a wrong answer is impossible. What can fail is the end of the process. A rewrite rule that points "back" to where another rule came from makes a cycle, and a cycle has no last step. On paper you would notice the cycle and stop; `simp` follows its rules. Tagging one direction only, from the more complicated side to the simpler one, is the author's job.
:::

### What did `simp` do? Ask it

In the lab, the hand proof `log_length_rw` used lemmas you named; the single `simp` used lemmas nobody named. {{tactic simp?}} runs `simp` and prints the `simp only` call that repeats it, with every lemma it used. Here it is on both halves of today's pair.

:::two-handed code name="the retry log"
The log grows by one entry per retry. The claim: appending one entry makes it one longer.

```lean
theorem log_length_simp (log : List Nat) (e : Nat) : (log ++ [e]).length = log.length + 1 := by
  simp -- @at s1
```

`simp?` on the same goal prints this suggestion, pinned in `demos/SimpTrace.lean`:

```lean
/--
info: Try this:
  [apply] simp only [List.length_append, List.length_cons, List.length_nil, Nat.zero_add, Nat.add_left_cancel_iff]
-/
#guard_msgs in
example (log : List Nat) (e : Nat) : (log ++ [e]).length = log.length + 1 := by
  simp?
```

`simp` took a different route from yours. It never used {{name List.length_singleton}}. It read `[e]` as `e :: []` (the list with `e` in front of the empty list; `::` is read "cons") and took the length one piece at a time.
:::

:::two-handed math name="gcd with zero"
{{name Nat.gcd}} is the greatest common divisor in core Lean; `a.gcd 0` is another way to write `Nat.gcd a 0`. "Greatest" is meant in the divisibility order: the gcd is the common divisor that every other common divisor divides. Every number divides 0, so the common divisors of `a` and 0 are the divisors of `a`, and the gcd is `a`, in either order. That holds for `a = 0` too: `#eval Nat.gcd 0 0` gives {{fact 10-automation/examples/GcdZero#z0 eval}} (`examples/GcdZero.lean`), although in the order of size 0 and 0 have no greatest common divisor. And `a` divides `a * b`, so the gcd of `a` and `a * b` is `a`.

```lean
theorem gcd_zero_both (a : Nat) : Nat.gcd a 0 = a ∧ Nat.gcd 0 a = a := by
  simp -- @at g1
```

`simp?` prints, for that one and for the multiple:

```lean
/--
info: Try this:
  [apply] simp only [Nat.gcd_zero_right, Nat.gcd_zero_left, and_self]
-/
#guard_msgs in
example (a : Nat) : Nat.gcd a 0 = a ∧ Nat.gcd 0 a = a := by
  simp?

/--
info: Try this:
  [apply] simp only [Nat.gcd_mul_right_right]
-/
#guard_msgs in
example (a b : Nat) : Nat.gcd a (a * b) = a := by
  simp?
```

The two gcd lemmas turn each half into `a = a`, and `and_self` ("p and p" is p) merges two equal halves; `simp` closes what is left.
:::

Each name in a suggestion is a library lemma you can `#check`. The deeper block below has the cards for every library lemma this lesson uses.

:::deeper Library lemmas used here
The list lemmas, as Lean states them:

```lean
/-- info: List.length_cons.{u} {α : Type u} {a : α} {as : List α} : (a :: as).length = as.length + 1 -/
#guard_msgs in
#check List.length_cons

/-- info: List.length_nil.{u} {α : Type u} : [].length = 0 -/
#guard_msgs in
#check List.length_nil

/-- info: List.length_singleton.{u} {α : Type u} {a : α} : [a].length = 1 -/
#guard_msgs in
#check List.length_singleton
```

And the gcd lemmas, with one more you meet later in this lesson:

```lean
/-- info: Nat.gcd (m n : Nat) : Nat -/
#guard_msgs in
#check Nat.gcd

/-- info: Nat.gcd_zero_left (y : Nat) : Nat.gcd 0 y = y -/
#guard_msgs in
#check Nat.gcd_zero_left

/-- info: Nat.gcd_zero_right (n : Nat) : n.gcd 0 = n -/
#guard_msgs in
#check Nat.gcd_zero_right

/-- info: Nat.gcd_mul_right_right (m n : Nat) : n.gcd (n * m) = n -/
#guard_msgs in
#check Nat.gcd_mul_right_right

/-- info: Nat.dvd_mul_right (a b : Nat) : a ∣ a * b -/
#guard_msgs in
#check Nat.dvd_mul_right

/-- info: Nat.dvd_mul_left (a b : Nat) : a ∣ b * a -/
#guard_msgs in
#check Nat.dvd_mul_left
```

`Nat.dvd_mul_left` is the mirror of `Nat.dvd_mul_right`, with the factor on the other side; {{lesson 11-01}} uses it, and on paths that skip 11-01 this is where you meet it. Read `.{u} {α : Type u}` as "for a list of any element type": the braces are implicit arguments ({{lesson 01-04}}, or {{lesson 01-00}} on the fast lane), and `.{u}` is a universe level, which {{lesson 41-01}} explains. `∣` is read "divides".
:::

A suggestion is a starting point, not the answer. Paste the retry log suggestion back as a line of your proof, and Lean itself names a lemma the pasted call did not use (`demos/SimpShrink.lean`):

```lean
/--
warning: This simp argument is unused:
  Nat.add_left_cancel_iff

Hint: Omit it from the simp argument list.
  [apply] simp only [List.length_append, List.length_cons, List.length_nil, Nat.zero_add]

Note: This linter can be disabled with `set_option linter.unusedSimpArgs false`
-/
#guard_msgs in
example (log : List Nat) (e : Nat) : (log ++ [e]).length = log.length + 1 := by
  simp only [List.length_append, List.length_cons, List.length_nil, Nat.zero_add, Nat.add_left_cancel_iff]
```

The `[apply]` in front of each suggestion marks it as one: in the editor it is a link that writes the call into your file.

:::fold Write something before opening: why did simp? list a lemma that the pasted call does not use?
A trace option, a setting that makes a tactic print each step it takes, answers it: `demos/SimpUnusedTrace.lean` pins every rewrite of both runs, in order. Each line names a rule, then a number after a colon: the rule's priority. When several rules match the same term, `simp` tries the higher priority first. In the default set `Nat.add_left_cancel_iff` carries 10000, above the 1000 of `eq_self`, the built-in rule that `a = a` is `True`. So in the full `simp` run it fired first and rewrote `log.length + 1 = log.length + 1` to `1 = 1`, and `eq_self` closed `1 = 1`. In the pasted call, `eq_self` closed `log.length + 1 = log.length + 1` itself, and the listed lemma never fired. A suggestion records the run that made it, not the least it needs.
:::

To **shrink** a suggestion is to replace it with the smallest proof you can read that names what it uses. It may be two lines. The shrunk proof reads as an argument: these lemmas make the claim true.

### `simp only`: exactly the list

`simp` with no brackets uses the default simp set: every lemma tagged `@[simp]` that is in scope, meaning visible to your file, from the file itself and from everything it imports. In core Lean that is a long list. `simp [l]` uses the default set plus `l`. `simp only [l]` uses `l` and nothing else. After rewriting, every form also uses a few built-in closing rules that are not in any list you write, such as `eq_self`: `a = a` is `True`.

:::figure I1000 caption="What you're looking at: the lemmas each call may use. simp: the default simp set. simp [l]: that set plus l. simp only [l]: l alone. All three also use built-in closing rules, such as a = a is True." misread="`simp only [l]` also uses the default simp set"

:::familiar code
Why prefer `simp only` in a finished proof? It names what the proof needs, and it keeps its meaning. A bare `simp` uses whatever the library tags today; after an upgrade it may build a different proof, or leave a different residue. That matters most for a **non-terminal** `simp`, one that is not the last step: the lines after it depend on its exact output. `simp only [..]` uses the same lemmas in every version that still has them.
:::

The price is that the list must be complete. Commit b's file is `demos/SimpOnlyMissing.lean`:

:::read-the-error 10-automation/demos/SimpOnlyMissing
- Lean reports the error on line {{fact 10-automation/demos/SimpOnlyMissing first_error_line}}, at the `by` that opens the proof, not at the `simp only` line: the tactic ran without complaint, and the proof as a whole ended with a goal still open.
- The message says the proof ran out of tactics with a goal still open, and prints that goal. It is the residue: both joins are gone, and `+ [].length` remains.
- The cause: the list has a lemma for the length of a join and none for the length of `[]`. `simp only` does not add one for you.
- The fix is a longer list. {{name List.length_nil}} alone is not enough: the residue becomes `… + 0` (`demos/SimpOnlyAddZero.lean`). Add {{name Nat.add_zero}} too, or start with {{name List.append_nil}}.
:::

Both fixes, from `demos/SimpOnlyAddZero.lean`:

```lean
/-- Fix one: add the lemma for `n + 0` (lesson 07-02). -/
theorem log_length_add_zero (xs ys : List Nat) :
    (xs ++ ys ++ []).length = xs.length + ys.length := by
  simp only [List.length_append, List.length_nil, Nat.add_zero]

/-- Fix two: remove the empty list first, so no `[].length` ever appears. -/
theorem log_length_append_nil (xs ys : List Nat) :
    (xs ++ ys ++ []).length = xs.length + ys.length := by
  simp only [List.append_nil, List.length_append]
```

:::lean src=chapters/10-automation/demos/SimpOnlyMissing.lean
`simp only [..]` rewrites with exactly its list, however often it repeats: a piece that no listed lemma matches stays in the goal.
:::

Two more things. First, numerals. `simp only []` makes no progress on `f (2 + 3) = 0`, and a bare `simp` does: its default set includes a step that computes `2 + 3` to `5` inside the goal (`demos/SimpNumerals.lean`):

:::state 10-automation/demos/SimpNumerals@n1 both

:::fold Write something before opening: in the lab's chain of simp only lines, the last rewrite left a sum of numerals on one side, and the goal closed, though no listed lemma mentions that sum. What closed it?
In `log_length_steps` the last line left `0 + 1` where the goal had `1`. A built-in closing rule closed it, `eq_self`, which turns `a = a` into `True`. It treats two sides as the same once numeral arithmetic such as `0 + 1` is computed. It does not unfold `n + 0`, and it does not unfold your own definitions. `demos/SimpNumerals.lean` pins the three cases: `simp only []` closes `n + (0 + 1) = n + 1`, and makes no progress on `n + 0 = n`, or on `g 2 = 3` where `g n` is defined as `n + 1`.
:::

It also decides a comparison of numerals, then takes the branch of the `if` (`demos/SimpDecidesIf.lean`): `2 < 5` becomes `True`, and `if True then f 7 else f 9` becomes `f 7`:

:::state 10-automation/demos/SimpDecidesIf@i1 both

With `8 < 5` in the condition, the `else` branch is left (`picks_else` in the same file). `simp?` names the two steps, one for the comparison and one for the `if`:

```lean
/--
info: Try this:
  [apply] simp only [Nat.reduceLT, ↓reduceIte]
-/
#guard_msgs in
example (f : Nat → Nat) (h : f 7 = 0) : (if 2 < 5 then f 7 else f 9) = 0 := by
  simp?
  exact h
```

And the brackets may name a definition of your own, as in `simp [totalWait]`: its defining equations then become rewrite rules for that call. Unlisted, your definition is a name `simp` cannot see inside (`demos/SimpUnfoldsListed.lean`).

### Your own simp lemmas

You add a lemma of your own to the default set by tagging it: `@[simp] theorem …`. Two rules of thumb follow from the loop:

- Put the more complicated side on the left, so each rewrite makes the goal simpler.
- Never tag both directions of an equation.

Commutativity, {{name Nat.add_comm}}, is not in the default set: on `a + b = b + a` a bare `simp` makes no progress (`demos/SimpNoProgress.lean`). You name it when you want it, as with `rw` in {{lesson 07-02}}.

:::fold Write something before opening: every result of a + b = b + a matches its left side again. Does simp [Nat.add_comm] loop?
No. `simp` recognises a lemma whose two sides are the same terms in a different order, and rewrites with it only when the result comes earlier in a fixed order on terms. So `simp only [Nat.add_comm]` closes `a + b = b + a`, and `simp [Nat.add_comm]` closes the lengths of two lists joined in the other order (`demos/SimpCommOrdered.lean`); neither loops. The library still leaves it out of the default set, because the order it imposes is hard to predict. The looping example of this lesson stays the pair `double_eq` and `two_mul_eq`.
:::

The fix for commit a keeps one direction (`demos/SimpOneWay.lean`):

```lean
@[simp] theorem double_eq (n : Nat) : double n = 2 * n := by
  unfold double
  omega

theorem two_mul_eq (n : Nat) : 2 * n = double n := by
  unfold double
  omega

theorem double_add (a b : Nat) : double (a + b) = double a + double b := by
  simp -- @at s1
  omega -- @at s2
```

`two_mul_eq` is still a theorem, usable by name with `rw`; only `double_eq` is in the simp set. Now `simp` rewrites every `double` away and stops at a normal form that is not `True`:

:::state 10-automation/demos/SimpOneWay@s1 both

No lemma in the default set multiplies out `2 * (a + b)`, so that is the residue. It is linear arithmetic, and `omega` finishes it.

:::lean src=chapters/10-automation/demos/SimpOneWay.lean
A tagged lemma is used left to right only: with `double_eq` tagged, `simp` rewrites `double` into `2 * …` and never back.
:::

### Hypotheses: `simp at h` and `simp_all`

`simp at h` rewrites the hypothesis `h` instead of the goal. A log with one more entry cannot have length 0:

:::state 10-automation/examples/SimpHypotheses@h1 before

After `simp at h` no goal is left: `simp` rewrote `h` to `False`, and from `False` every goal follows ({{lesson 05-03}}). The same happens with `h : n + 1 = 0` in `succ_ne_zero_any`.

{{tactic simp_all}} simplifies every hypothesis and the goal, each using the others as rewrite rules. In `log_length_after` (same file), `h : log.length = n` rewrites the goal once the length of the join is expanded, and no goal is left:

:::state 10-automation/examples/SimpHypotheses@a1 both

The cost: what `simp_all` does depends on every hypothesis in sight, so it is the hardest form to predict. The checker of Gate 10 refuses `simp_all`, so that each of your steps says what it rewrites.

### `simp` is not a search

`a ∣ a * b` (`∣` is read "divides") is true, and the library proves it. `simp` still fails (`demos/SimpNoProgress.lean`):

```lean
/-- error: `simp` made no progress -/
#guard_msgs in
example (a b : Nat) : a ∣ a * b := by
  simp

/-- The library lemma, used by name. -/
example (a b : Nat) : a ∣ a * b := Nat.dvd_mul_right a b
```

No lemma in the default set matches this goal, so `simp` changed nothing and said so. It rewrites; it does not look for a proof. {{name Nat.dvd_mul_right}}, from the fold of library lemmas, proves it by name.

:::paper
The retry log, on paper. Let `log` be a list and `e` an entry. The length of two lists joined is the sum of their lengths, so the length of `log` followed by `[e]` is the length of `log` plus the length of `[e]`. A list with one element has length 1. So the length is the length of `log` plus 1: each retry makes the log one entry longer.
:::

:::not-proved
The theorem is about the lengths of lists, nothing more: not about the client that writes the log, and not about its retry policy. `simp`'s proof is a term the kernel checked, built from the lemmas `simp` used, which the kernel also checked when the library was built. Axioms: {{fact 10-automation/examples/RetryLog axioms}}. It does not establish that the next library version tags the same lemmas: a bare `simp` may then build a different proof, or fail. `simp only` pins the lemmas, not their survival.
:::

:::from-code
`simp` is an optimizer's rewrite pass run to a fixed point: apply rules until none fires. `simp only [..]` pins the rule set, as you pin a dependency version. Tagging both directions is two rewrite rules that undo each other, the compiler pass that never terminates. And a bare `simp` in the middle of a proof is a build that depends on whatever the latest library tags.
:::

:::from-math
`simp` computes normal forms in a term-rewriting system: oriented equations applied until no rule applies. Whether that process terminates, and whether the normal form is independent of the order of rewrites (confluence), is the author's responsibility; Lean checks neither when you tag a lemma. `CONCEPTS.md` (10-01) gives the classic reference. Mathlib adds many simp lemmas and further tactics built on `simp`; {{lesson 31-03}} meets them.
:::

## IN YOUR EDITOR

Open `chapters/10-automation/examples/RetryLog.lean` and put the cursor at the end of the `simp only [List.length_cons]` line of `log_length_steps` (line {{fact 10-automation/examples/RetryLog#t2 line}}). The Infoview shows:

:::state 10-automation/examples/RetryLog@t2 after

Now go to `log_length_simp` and change `simp` to `simp?`. Put the cursor on that line and read the suggestion in the Infoview; it is the one pinned in the retry log. Change it back to `simp`.

Run this lesson's checks from the repository root:

```sh
./prove check 10-01
```

Each exercise reports "starter state" until you fill its GAPs. The worked file checks clean:

:::expected 10-automation/examples/RetryLog

## PRACTICE

The Warm-up asks you to run `simp?` and shrink what it prints. The Core gives you a working `@[simp]` lemma proved by induction and asks for the same kind of lemma about a second function, then a fact that one `simp` closes because your lemma is tagged: in the code variant, the number of tries in a retry schedule; in the math variant, the parity of odd numbers. The read-the-state item asks you to read `simp only` residues and a normal form.

- Warm-up `10-01-ex1` in the browser: {{live 10-automation/exercises/01-ex1-shrink-a-simp/ShrinkSimp}}
- Core `10-01-ex2` in the browser: {{live 10-automation/exercises/01-ex2-teach-simp-a-lemma/RetryTries}}
- Core `10-01-ex2m` in the browser: {{live 10-automation/exercises/01-ex2m-parity-by-simp/ParityStep}}

Do either Core variant; both count.

:::exercises

## EXPLAIN IT

Open `chapters/10-automation/NOTES.md` (run `./prove notes 10` first if it does not exist yet). Under "10-01" it has three prompts: "What I proved, and why the statement says what I meant", "Which hypothesis or definition, if changed, breaks it" and "What this proof does not establish". Answer them about the Core exercise you did (`10-01-ex2` or `10-01-ex2m`). Under the first prompt, name the lemma that does the work in each step, not only the tactic.

Compare your answers with "10-01 check your explanation" in `chapters/10-automation/HINTS.md`.

## CARDS

```card
id: 10-01-a
q: What is the difference between `simp [l]` and `simp only [l]`?
a: `simp [l]` rewrites with the default simp set plus `l`; `simp only [l]` rewrites with `l` alone (and closes a goal that becomes True or a = a).
```

```card
id: 10-01-b
q: Two true lemmas, `double n = 2 * n` and `2 * n = double n`, are both tagged `@[simp]`. Why does `simp` fail?
a: `simp` uses every tagged lemma left to right, so each undoes the other; it rewrites until Lean's recursion limit stops it. Tag one direction only.
```
