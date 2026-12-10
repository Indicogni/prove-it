---
id: 11-03
title: "Find the lemma: hover, `#check`, the naming convention, `exact?`, Loogle"
minutes: 38
track: essentials
branch: spine
lane: none
for_paths: []
experimental: false
explain: proof
introduces: [exact?, apply?, rw?, show_term]
constructs: [Nat.dvd_mul_right_of_dvd, Nat.dvd_mul_left_of_dvd, Nat.mod_lt]
requires: []
lens: both
lab: tactic-predictor
lab_model: 11-stuck/demos/SearchFails
figures: [I28]
recall: [07-02-a, 03-04-a, 10-02-a]
skills: [search, reading-goals]
milestone: 0
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

Three cards come back: how `rw` finds the piece of the goal it rewrites ({{lesson 07-02}}), how `a ∣ b` is read and typed ({{lesson 03-04}}), and why `decide` and `omega` each have a territory ({{lesson 10-02}}).

## COMMIT

Sometimes the claim is true and the step it needs is a fact someone has already proved: a **lemma**, a small theorem kept in the library so that others can use it. This lesson is about finding that lemma. A stuck proof has one of four causes: (a) a bug in the code, (b) a false statement, (c) a carried statement too weak to pass along, or (d) a missing lemma; this lesson is about (d). On every path except Mathematics express, {{lesson 11-01}} sorts all four; on that path, the fold "Which of the four kinds is it?" in REASON does. When no small input breaks the claim, one test tells (c) from (d): an attempt that carries a statement from step to step, as an induction does, is (c) if that statement is too weak; an attempt that carries none is (d).

The code example is a ring buffer: a fixed row of `capacity` slots, used round and round, as a log or a queue of requests uses it. `nextSlot` gives the slot after `cursor`, wrapping from the last slot back to slot 0:

```lean
def nextSlot (cursor capacity : Nat) : Nat :=
  (cursor + 1) % capacity
```

`%` is read "mod": `a % b` is the remainder when `a` is divided by `b`. The promise is that the next slot is a real slot, `nextSlot cursor capacity < capacity` (`<` is read "is less than"), as long as the buffer has a slot (`h : 0 < capacity`). The tactic {{tactic exact?}} (read "exact question mark") searches the library for one lemma that closes a goal.

```commit
id: a
kind: choice
prompt: `exact?` reports that it could not close `nextSlot cursor capacity < capacity`, with `h : 0 < capacity` in the context. `nextSlot cursor capacity` is defined as `(cursor + 1) % capacity`. What follows?
choice: z | No lemma matched the goal as it is written; after `unfold nextSlot`, one might. | correct
choice: x | The library has no lemma that proves this claim, so you must prove it from scratch. | misc=M49
choice: y | The claim is false for some cursor and capacity, and the search noticed it. | misc=search-means-false
feedback: x | The search did not find a lemma. That is a fact about the search, not about the library. A library lemma about remainders exists, and the reveal shows it closing this very goal.
feedback: y | A failed search says nothing about truth. A remainder after dividing by `capacity` is always below `capacity`, so the claim holds; the search failed for a reason that has nothing to do with whether it is true.
feedback: z | Right. No library lemma mentions `nextSlot`, a name defined in this file. `unfold` ({{lesson 07-01}}) replaces it with its definition, and then the goal has a shape a library lemma can match.
```

```commit
id: b
kind: choice
prompt: After `unfold nextSlot`, `exact?` closes the goal and prints `Try this: exact Nat.mod_lt (cursor + 1) h`. You leave `exact?` in the file, and it builds. What do you now know?
choice: x | Why the goal holds: the search worked out the reason, and the green check records it. | misc=M47
choice: y | Which lemma closes it, not why. | correct
choice: z | Nothing yet: the suggestion may be wrong, though the file builds. | misc=search-unchecked
feedback: x | The search tells you which lemma fits, and nothing about why the lemma is true or why it fits here. If someone asked you why the next slot is below `capacity`, the green check would not answer them.
feedback: y | Right. The suggestion is a proof, and you still have to read it: read the lemma's statement, then paste the printed line in place of `exact?`. The reveal reads the statement aloud; REASON explains why the printed line should replace the search.
feedback: z | `exact?` closed the goal with a real term, and Lean checked that term like any proof you write. Nothing about it is a guess. What is missing is your understanding of it.
```

## LAB

:::lab tactic-predictor model=11-stuck/demos/SearchFails caption="What you're looking at: the ring-buffer goal before nextSlot is unfolded, and six first moves; Lean ran each one on this exact goal, and the lab shows which closed it, which failed and which changed it."
Predict first: which moves close the goal, which fail with an error, and which leave a new goal? One of them names a library lemma by hand. Before you open each result, say what that move needs to see in the goal.
:::

:::reveal a
"No lemma matched the goal as written". Here is the failure, pinned in `demos/SearchFails.lean`:

```lean
/-- error: `exact?` could not close the goal. Try `apply?` to see partial suggestions. -/
#guard_msgs in
example (cursor capacity : Nat) (h : 0 < capacity) :
    nextSlot cursor capacity < capacity := by
  exact? -- @at f1
```

The same file runs the same search after `unfold nextSlot`, and it succeeds:

```lean
/--
info: Try this:
  [apply] exact Nat.mod_lt (cursor + 1) h
-/
#guard_msgs in
example (cursor capacity : Nat) (h : 0 < capacity) :
    nextSlot cursor capacity < capacity := by
  unfold nextSlot -- @at u1
  exact? -- @at u2
```

The claim did not change, and neither did the library. Only the goal's text changed: {{goals 11-stuck/demos/SearchFails@f1}} became the remainder written out. In the lab, `exact Nat.mod_lt _ h` closed even the folded goal.
:::

:::misconception M49 src=chapters/11-stuck/demos/SearchFails.lean
`exact?` failing means only that no single lemma, with your hypotheses, closes the goal as it is shown. The goal may hide its shape behind your own definition, or need two steps. It never means the claim is false or that no lemma exists.
:::

:::reveal b
You know which lemma closes the goal. To know why, read the lemma's statement. `#check` prints it; here is the card, pinned in the chapter's file of cards:

```lean
/-- info: Nat.mod_lt (x : Nat) {y : Nat} (hy : 0 < y) : x % y < y -/
#guard_msgs in
#check Nat.mod_lt
```

Read it aloud: "for any number `x` and any `y`, given a proof `hy` that `0 < y`, the remainder `x % y` is less than `y`". The curly braces mark `y` as implicit: Lean reads it off the goal (implicit arguments, chapter 01). So `Nat.mod_lt (cursor + 1) h` says: the remainder of `cursor + 1` by `capacity` is below `capacity`, because `capacity` is positive. That sentence is the explanation. The search found it; you supplied the reading.
:::

:::misconception M47 src=chapters/11-stuck/demos/SearchTactics.lean
A search that closes a goal has done your finding, not your understanding. For every automated close, read the statement of the lemma it used, and say in one sentence why it fits. `show_term`, below, shows what a tactic built, so nothing has to stay hidden.
:::

## REASON

If you picked "the library has no lemma", you read a failed search as a report on the library. It is a report on one comparison: the goal as written against the statements the library holds, the way `rw` ({{lesson 07-02}}) looks for a pattern in the goal's text. When the comparison fails, there are other places to look. This lesson orders them from cheap to expensive.

### The ladder

:::figure I28 caption="What you're looking at: the search ladder, cheapest rung at the bottom; climb only when the rung below fails. Beside exact?, what its failure does and does not mean." misread="`exact?` failing means no lemma exists"

**Rung 1: hover and go to definition.** In the editor, rest the mouse on any name to see its type and documentation; press F12 (or Ctrl-click; Cmd-click on macOS) to open its definition. That is how you find what `nextSlot` means without leaving the file.

**Rung 2: guess the name, then `#check` it.** Library names follow a convention, so you can often guess one.

**Rung 3: `exact?`.** Ask Lean to search for one lemma that closes the goal.

**Rung 4: `apply?` and `rw?`.** Ask for partial steps: lemmas that leave something to prove, or equations to rewrite with.

**Rung 5: Loogle.** Search the library by the shape of a statement.

**Rung 6: read the documentation for a namespace, or ask someone** with a small example that fails the same way ("More from the lesson" under 11-03 in `CONCEPTS.md`).

:::deeper
**The fifth rung: Loogle.** [Loogle](https://loogle.lean-lang.org/) finds lemmas by a pattern in their statement. `?a % ?b < ?b` asks for a statement where some remainder is less than its divisor; the `?` names are placeholders that must match the same thing each time they appear. As of {{date build}}, Loogle searches Mathlib together with the core library it builds on, so it can show lemmas the course's core package does not have. Check any name you find with `#check` in your own file.

**The sixth rung: the documentation.** The library's [documentation site](https://leanprover-community.github.io/mathlib4_docs/) has a page per file, with every declaration and its type; the core library's files are there under `Init`. Reading a namespace's page (say, divisibility on `Nat`) shows which facts exist and how they are named.
:::

### Guess the name

{{lesson 07-02}} gave the rule for equations: the name spells the left side, from the outside in ({{name Nat.mul_add}} is about `n * (m + k)`). For other statements, the name spells the **conclusion** the same way, a word per symbol:

| Symbol | Word | Read |
|---|---|---|
| `∣` | `dvd` | "divides", typed `\mid` |
| `%` | `mod` | "mod" |
| `<`, `≤` | `lt`, `le` | "less than", "at most" (`\le`) |
| `+`, `*` | `add`, `mul` | plus, times |
| `++` | `append` | joins two lists |
| `.length` | `length` | the length of a list |

The front part, `Nat.` or `List.`, is the namespace: the type the fact is about. Mathlib keeps the words and often drops the namespace: its `dvd_trans` is {{name Nat.dvd_trans}} stated once for every type with an associative multiplication, so at `Nat` the two say the same. {{lesson 30-02}} reads Mathlib's names this way. Two cards from the chapter's file of cards:

```lean
/-- info: List.length_append.{u} {α : Type u} {as bs : List α} : (as ++ bs).length = as.length + bs.length -/
#guard_msgs in
#check List.length_append

/-- info: Nat.dvd_add {a b c : Nat} (h₁ : a ∣ b) (h₂ : a ∣ c) : a ∣ b + c -/
#guard_msgs in
#check Nat.dvd_add
```

{{name List.length_append}} reads "the length of an append"; {{name Nat.dvd_add}} reads "divides a sum", from its two hypotheses `h₁` and `h₂`. In a name about a product, `_right` and `_left` name where the new (other) factor sits:

| Name | Conclusion | The new factor sits |
|---|---|---|
| `Nat.dvd_mul_right a b` | `a ∣ a * b` | on the right (`b`) |
| `Nat.dvd_mul_left a b` | `a ∣ b * a` | on the left (`b`) |
| `Nat.dvd_mul_right_of_dvd h c` | `a ∣ b * c`, from `h : a ∣ b` | on the right (`c`) |

`_of_` introduces a hypothesis: {{name Nat.dvd_mul_right_of_dvd}} reads "divides a product with a new factor on the right, from a `dvd`":

```lean
/-- info: Nat.dvd_mul_right_of_dvd {a b : Nat} (h : a ∣ b) (c : Nat) : a ∣ b * c -/
#guard_msgs in
#check Nat.dvd_mul_right_of_dvd
```

A wrong guess fails loudly. Here someone guessed the length fact backwards:

:::read-the-error 11-stuck/demos/WrongGuess
- Lean underlines the name after `#check`, on line {{fact 11-stuck/demos/WrongGuess first_error_line}}: the command is fine; the name is the problem.
- "Unknown constant" means no declaration with exactly that name exists here. Lean does not suggest near misses.
- The cause: the guess reads the statement inside out, `append` then `length`. The conclusion starts with the length of an append.
- The fix: reorder the words, {{name List.length_append}}, and `#check` again.
:::

### Let Lean search

`exact?` looks for one library lemma that closes the goal as stated, with your hypotheses filling its arguments. When it finds one, it prints `Try this:` and a line; click the `[apply]` suggestion in the Infoview and the editor puts that line in place of `exact?`.

`demos/SearchTactics.lean` runs the other three tactics once each. {{tactic rw?}} looks for an equation to rewrite with, and shows the goal it would leave:

```lean
/--
info: Try this:
  [apply] rw [List.length_append]
  -- no goals
-/
#guard_msgs in
theorem length_append_example (xs ys : List Nat) :
    (xs ++ ys).length = xs.length + ys.length := by
  rw?
```

{{tactic apply?}} accepts lemmas that leave something to prove. Each suggestion is a `refine` line ({{lesson 06-04}}: `?_` is a hole for later) followed by the goals it leaves. On the even product the list is long; the demo pins its first two entries:

```lean
/--
info: Try this:
  [apply] refine Nat.dvd_mul_right_of_dvd ?_ (n + 1)
  -- Remaining subgoals:
  -- ⊢ 2 ∣ n
---
info: Try this:
  [apply] refine Nat.dvd_mul_left_of_dvd ?_ n
  -- Remaining subgoals:
  -- ⊢ 2 ∣ n + 1
-/
#guard_msgs (substring := true) in
example (n : Nat) : 2 ∣ n * (n + 1) := by
  apply?
```

{{tactic show_term}} runs the tactics inside it, automation included, and prints the term they built ({{lesson 04-05}}: tactics build terms), so you can read what was built, and keep it.

:::deeper
`show_term` on a small proof, from the same file:

```lean
/--
info: Try this:
  [apply] exact And.casesOn h fun hp hq => ⟨hq, hp⟩
-/
#guard_msgs in
theorem and_swap (p q : Prop) (h : p ∧ q) : q ∧ p := by
  show_term
    obtain ⟨hp, hq⟩ := h
    exact ⟨hq, hp⟩
```

`And.casesOn h` is the split that `obtain` performed, and the function after it builds `⟨hq, hp⟩` from the two halves.
:::

Why paste the printed line instead of keeping the search? The pasted line names its lemma, so a reader sees what the proof depends on. A kept `exact?` searches again on every check, and after a library upgrade it may find another lemma, or none.

### When search fails

The search compares the goal's shape with lemma statements, without unfolding your definitions. That gives two reasons for a failure, one per example.

:::two-handed code name="the ring buffer index"
The goal says `nextSlot`, which no library lemma mentions, so `exact?` fails. Yet the lemma, named by hand, closes the same folded goal:

```lean
example (cursor capacity : Nat) (h : 0 < capacity) :
    nextSlot cursor capacity < capacity := by
  exact Nat.mod_lt _ h -- @at p1
```

`exact` may unfold definitions while it compares; the search only compares shapes. Once `unfold nextSlot` writes out the remainder, the shape is `x % y < y` and the search finds {{name Nat.mod_lt}}. Reason one: **the goal is folded behind a definition.**
:::

:::two-handed math name="the even product, searched"
`exact?` fails on `2 ∣ n * (n + 1)` (`demos/SearchFails.lean`, anchor `f2`). The claim is true, and the library has what it needs in two pieces, which `apply?` offered: an even left factor, or an even right factor. Given either fact as a hypothesis, `exact?` finds the matching lemma:

```lean
/--
info: Try this:
  [apply] exact Nat.dvd_mul_right_of_dvd h (n + 1)
-/
#guard_msgs in
theorem even_product_of_left (n : Nat) (h : 2 ∣ n) : 2 ∣ n * (n + 1) := by
  exact?
```

Reason two: **the goal needs two steps**, here a case split and then a lemma. The missing step, `2 ∣ n ∨ 2 ∣ n + 1` (read `∨` as "or"), is `omega`'s territory ({{lesson 10-02}}). The finished proof is the even product, with a searched lemma per case (on every path except Mathematics express, {{lesson 11-01}} proved it with a {{name Nat.dvd_trans}} chain instead):

```lean
theorem even_product (n : Nat) : 2 ∣ n * (n + 1) := by
  have h : 2 ∣ n ∨ 2 ∣ n + 1 := by omega -- @at s1
  rcases h with h | h -- @at s2
  · exact Nat.dvd_mul_right_of_dvd h (n + 1) -- @at s3
  · exact Nat.dvd_mul_left_of_dvd h n -- @at s4
```
:::

:::fold Write something before opening: which of the four kinds is it? A proof stops at a failed `omega`. Before you search for a lemma, which questions tell you that a lemma is what is missing?
A failed step is a verdict on that step, not on the theorem. The four kinds of stuck need four different repairs, so decide the kind before you change anything. Ask these questions in this order; on every path except Mathematics express, {{lesson 11-01}} draws them as figure I58.

1. **Is the theorem false?** Look for a counterexample, an input where the statement fails. Try small inputs and the edges first (0, an empty list, a buffer with no slots), with `#eval` or by hand. A counterexample answers the question for good; finding none after many tries is evidence, not proof.
2. **If it is false, does the code do what you meant on that input?** If not, the kind is **(a), a bug in the code**: fix the code, keep the statement. If the code is right, the kind is **(b), a false statement**: the statement promises too much, often because it lacks a hypothesis. The ring buffer was this kind before `h : 0 < capacity` was added: at capacity 0, `nextSlot 0 0` is `1 % 0`, which is 1, not below 0, and a ring with no slots is no ring, so the statement was what needed the fix.
3. **If no counterexample turns up, does the stuck attempt carry a statement from one step to the next?** An induction carries its induction hypothesis from `n` to `n + 1`; a proof about a loop carries an invariant. If the attempt carries one, ask whether it allows a **bad state**: a value the carried statement permits, the real computation never reaches, and the goal fails on. If so, the kind is **(c), what the proof carries is too weak**, and the fix is to prove more, so that what you get back at each step is stronger. Generalizing a statement before induction ({{lesson 08-04}}) is one way.
4. **If the attempt carries nothing**, the thing that allows too much is a term the tactic cannot see into. `omega` reads `+`, `-`, numerals, and `*`, `/` and `%` by a numeral ({{lesson 10-02}}); a product of two unknowns, such as `n * (n + 1)`, or a call of your own recursive function is one more unknown number to it, with no facts attached. The kind is **(d), a missing lemma**: state a fact about that term, then prove it yourself or find it with the ladder of this lesson.

Classify the attempt as it was given to you, not the repair you plan. An attempt of `unfold` then `omega`, with no induction, carries no statement, so if it is stuck on a true claim the kind is (d), even when the lemma you then write is proved by induction.

The even product, sorted: `2 ∣ n * (n + 1)` holds at n = 0, 1, 2 and 3, so there is no counterexample in sight; the failed `omega` was not inside an induction, so nothing is carried; and `omega` sees `n * (n + 1)` as one unknown. Kind (d): the missing facts are the two lemmas this section's search found, one per case.
:::

### Equal by definition, equal by a lemma

Why could `exact Nat.mod_lt _ h` close the folded goal when the search could not? Lean treats two statements as the same when one becomes the other by unfolding definitions and computing: they are **definitionally equal**. `exact` checks its term's type against the goal up to definitional equality, so it may unfold `nextSlot` on the way. The search compares the lemma's conclusion with the goal as written:

| Goal | `Nat.mod_lt`'s conclusion | Same shape? |
|---|---|---|
| `nextSlot cursor capacity < capacity` | `?x % ?y < ?y` | no: the goal's text has no `%` |
| `(cursor + 1) % capacity < capacity`, after `unfold nextSlot` | `?x % ?y < ?y` | yes: `?x` is `cursor + 1`, `?y` is `capacity` |

A fact that needs a theorem is different. `a * b * c` and `a * (b * c)` are the same number, but no unfolding turns one term into the other; a rewrite with a lemma does. "By definition" is free; "by a lemma" is a step.

In the ring buffer index, `unfold` is the only change:

:::state 11-stuck/demos/SearchFails@u1 both

In the even product, after `rcases` each case holds the fact its lemma needs:

:::state 11-stuck/examples/EvenProductSearch@s2 after

:::lean src=chapters/11-stuck/demos/SearchFails.lean
On this pin, `exact?` fails on the folded goal and succeeds after `unfold nextSlot`, while `exact Nat.mod_lt _ h` closes the folded goal. It fails on `2 ∣ n * (n + 1)` and succeeds once a hypothesis supplies an even factor.
:::

:::fold Write something before opening: the search failed on the even product. Which rung would you try next, and why?
`apply?`, rung 4. A failed `exact?` with no definition to unfold suggests that the goal needs more than one step, and `apply?` shows lemmas that leave something to prove. Its first suggestion turns `2 ∣ n * (n + 1)` into `2 ∣ n`, which is not always true; its second gives `2 ∣ n + 1`, also not always true. Neither alone works, which is the hint: split into the case where `n` is even and the case where `n + 1` is.
:::

:::paper
The product of consecutive numbers n and n + 1 is even. One of them is even. If n = 2k, then n(n + 1) = 2(k(n + 1)); if n + 1 = 2k, then n(n + 1) = 2(nk). Either way, 2 divides n(n + 1).
:::

:::not-proved
`even_product` rests on two library lemmas, which the kernel checked when the library was built, and on `omega`'s proof of the helper. The search only found the lemmas; it adds nothing to what the theorem says, and nothing about integers. Axioms: {{fact 11-stuck/examples/EvenProductSearch axioms}}.
:::

:::from-code
This is search by type signature. Haskell's Hoogle finds a function from a type such as `[a] -> Int`; Loogle does the same for Lean statements, which are types. Hover and go-to-definition are the same editor moves you use in any language server.
:::

:::from-math
On paper, "by a standard lemma" hides a name you would look up. With Mathlib the library is far larger, so the ladder matters more: {{lesson 30-03}} climbs it at that scale, with natural-language search and the `hint` tactic added. The two reasons for a failed search stay the same. Whether a goal needs two steps depends on the library, though: Mathlib states the even product as a single fact, so there `exact?` closes `2 ∣ n * (n + 1)` in one step. Try it, optional and ungraded: {{live 11-stuck/live/EvenSearch}}
:::

## IN YOUR EDITOR

Open `chapters/11-stuck/examples/EvenProductSearch.lean` and put the cursor at the end of the `rcases` line, line {{fact 11-stuck/examples/EvenProductSearch#s2 line}}. The Infoview shows the two cases:

:::state 11-stuck/examples/EvenProductSearch@s2 after

Now replace `exact Nat.dvd_mul_right_of_dvd h (n + 1)`, the next line, with `exact?`. The Infoview shows a `Try this` line (`./prove check` does not echo it; it is in the raw log the check names on its last line, under "learner messages"); compare it with the line you removed (`demos/SearchFails.lean` pins the same search on the same goal, in `even_product_of_left`). Click the suggestion and the editor puts it in place of `exact?`. Then undo your edits, so that the file matches the course again (its `-- @at` comments mark the steps this page shows), and check it:

```sh
./prove check chapters/11-stuck/examples/EvenProductSearch.lean
```

You should see:

:::expected 11-stuck/examples/EvenProductSearch

To read the other search tactics, open `chapters/11-stuck/demos/SearchTactics.lean` and put the cursor on each `exact?`, `rw?`, `apply?` and `show_term` line. Read, do not click there: the `#guard_msgs` above each one expects the message, and a replaced call would fail the check. Then check this lesson's exercises:

```sh
./prove check 11-03
```

## PRACTICE

The search tactics are turned off in every check of this lesson: use them while you work, then replace each call by the line it printed, so that the finished file names its lemmas. Read the printed line in the Infoview, or in the raw log that `./prove check` names on its last line, under "learner messages": the check itself does not echo it.

From here, `split` and `simpa` are refused in the checks of this lesson and of 12-01, 12-02, 12-03, 12-05 and 12-06: the Mathematics express path runs through those lessons and skips the ones that teach the two tactics (09-03 and 10-05). Where you would split an `if`, write `by_cases h : c` and then `simp [f, h]` in each case; where you would write `simpa`, write `simp [...] at h ⊢` and then `exact h`.

**Warm-up** (`11-03-ex1`, about 5 minutes): three facts the library proves. Guess each name, `#check` it, and close the goal with `exact`. In the browser: {{live 11-stuck/exercises/03-ex1-guess-the-name/GuessTheName}}

<!-- lint-allow: number reason=minutes of practice, not a count of steps -->
**Core, code** (`11-03-ex2`, about 8 minutes): the ring buffer steps back one slot. Watch `exact?` fail on the folded goal, open the definition, then find and name the lemma; and name the fact that a key's remainder is at most the key. In the browser: {{live 11-stuck/exercises/03-ex2-the-ring-buffer-back/RingBack}}

<!-- lint-allow: number reason=minutes of practice, not a count of facts or steps -->
**Core, math** (`11-03-ex2m`, about 8 minutes): three facts about divisors; one needs two steps, which `apply?` helps you find. In the browser: {{live 11-stuck/exercises/03-ex2m-divisors-by-search/DivisorsBySearch}}

Do either Core variant; both count.

**Read the proof state** (`11-03-st`, off the clock): a teammate's `exact?` failed on a goal written with their own definition, and they concluded the library has no such fact. Read the goal the search saw, then prove the statement.

**More on the Essentials path.** If you need help beyond the ladder, "More from the lesson" under 11-03 in `chapters/11-stuck/CONCEPTS.md` has a short recipe for a minimal working example, the smallest file that fails the same way as yours.

:::exercises

## EXPLAIN IT

Open `chapters/11-stuck/NOTES.md` (run `./prove notes 11` first if it does not exist yet) and answer the three prompts under 11-03, about the Core exercise you did (`11-03-ex2` or `11-03-ex2m`). In the first answer, read each lemma you used aloud, as the reveal of commit b read {{name Nat.mod_lt}}.

Compare your answers with "11-03 check your explanation" in `chapters/11-stuck/HINTS.md`.

## CARDS

```card
id: 11-03-a
q: `exact?` failed. Name two reasons that are not "no such lemma".
a: The goal is folded behind a definition (unfold it, then search again); or the goal needs two steps or a case split (try `apply?`, or state the missing fact with `have`).
```

```card
id: 11-03-b
q: What does the name `Nat.dvd_mul_right_of_dvd` promise?
a: From `a ∣ b` (the `_of_dvd` part), `a` divides a product `b * c` with the extra factor on the right (`dvd_mul_right`).
```
