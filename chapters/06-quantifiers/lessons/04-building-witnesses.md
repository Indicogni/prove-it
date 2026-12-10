---
id: 06-04
title: Building witnesses
minutes: 39
track: essentials
branch: spine
lane: none
for_paths: []
experimental: false
explain: proof
introduces: [exists, refine]
constructs: ["⟨w, h⟩", ∃, ?_]
requires: []
lens: both
lab: proof-theater
lab_model: 06-quantifiers/examples/Witnesses
figures: [I54, I601]
recall: [06-03-a, 05-02-b, 05-05-b]
skills: [reading-goals, intent]
milestone: 0
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

Three cards come back: one from {{lesson 06-03}} on what an opened `∃` hands you, one from {{lesson 05-02}} on why picking a side of an "or" is a CHOICE, and one from {{lesson 05-05}} on the witness that shows a theorem's hypotheses can hold. Answer each in your head before you turn it over. This lesson builds on all three.

## COMMIT

In {{lesson 06-03}} you used an `∃`: you opened the sealed box and worked with the value inside, fixed but unknown. This lesson goes the other way. When the goal is an `∃`, you have to pack a box: name a value, the **witness**, and prove that it has the property. {{lesson 05-05}} used the word for one case in which all of a theorem's hypotheses hold; that check is itself an `∃`, as REASON shows.

`∃` is read "there exists" and typed `\exists`. The new tactic `exists w` names the witness `w`.

```commit
id: a
kind: choice
prompt: A proof of `∃ n : Nat, 3 < n` is the single line `exists 2`. What does Lean do with it?
choice: y | It takes 2, is left with `3 < 2` to prove, and reports that nothing proved it. | correct
choice: x | It sees that 2 does not work and tries 3, 4 and so on until one works. | misc=lean-searches-witness
choice: z | It accepts the proof: the statement asks for some number, and 2 is a number. | misc=any-witness-works
feedback: x | Lean does not look for a better witness. `exists 2` is your choice, and Lean keeps it. Proof checking means checking the proof you wrote, not repairing it for you.
feedback: y | Right. The witness is yours to choose, and so is the mistake. After the choice, Lean has to prove the property about 2, and it is false.
feedback: z | The number has to have the property. A proof of `∃ n, 3 < n` is a number together with a proof that 3 is below it, so after `exists 2` Lean still owes a proof of `3 < 2`.
```

```commit
id: b
kind: choice
prompt: Can you prove `∃ n : Nat, 3 < n` without typing any number for `n`?
choice: x | No: a proof of an `∃` has to begin by typing its witness. | misc=M17
choice: y | Yes: a `_` for the number can be filled when another part fixes it. | correct
choice: z | Yes: the number can be left out, since only the property is checked. | misc=refine-skips-witness
feedback: x | You may delay the choice. {{lesson 03-03}} showed that Lean fills a `_` by matching types (unification); a witness can be such a hole, filled later by the proof of the property.
feedback: y | Right. The witness is still there in the finished proof; you did not type it, a lemma's statement fixed it.
feedback: z | The number cannot be skipped. A proof of an `∃` is a witness and a proof about it; a hole for the number is a goal of its own, of type `Nat`, and the proof is finished only when something fills it.
```

## LAB

:::lab proof-theater model=06-quantifiers/examples/Witnesses caption="What you're looking at: three proofs that some number is above 3, then the chapter's statement A, one tactic at a time with Lean's own goals and a SAFE or CHOICE badge on each step."
Turn on predict mode. Before each step, say how many goals will follow and what each asks for. Pick a theorem from the list above the source. In `above_three_hole`, look at the goals after `refine ⟨?_, ?_⟩`: what is the type of the first one? After the next line, where did the number come from?
:::

The file is `examples/Witnesses.lean`. `above_three` and `above_three_hole` prove the same statement in two ways, and `above_three_pair` proves it a third way, as a single term with no tactic steps. The badges: SAFE (a circle) is a kind of move that keeps a provable goal provable in every state where it applies; CHOICE (a diamond) is a kind of move that can lose a provable goal in some state, as {{lesson 04-03}} defined them. The witness 4 works, so `exists 4` is a CHOICE that is harmless here.

:::reveal a
Lean reports an error. Here is what `./prove check` prints for `demos/WrongWitness.lean`:

{{output 06-quantifiers/demos/WrongWitness}}

The proof stops with `3 < 2` left to prove. Lean did not try 3 or 4: the witness 2 was your choice, and it stays. Note where the report points: line {{fact 06-quantifiers/demos/WrongWitness first_error_line}} of the file, the line of the `by`, and not the `exists` line. {{lesson 04-06}} explained why: a proof that ends with work left over is reported at the start of the block that owed it.
:::

:::reveal b
Yes. `above_three_hole` in the lab's file does it:

```lean
theorem above_three_hole : ∃ n : Nat, 3 < n := by
  refine ⟨?_, ?_⟩ -- @at h1 -- @safe
  case refine_2 => exact Nat.lt_add_one 3 -- @at h2 -- @safe
```

`refine ⟨?_, ?_⟩` builds the pair with both parts left open; each `?_` is a hole. After that line, Lean shows {{fact 06-quantifiers/demos/HoleWitness#s1 goals_after}} goals, generated from `demos/HoleWitness.lean`: {{goals 06-quantifiers/demos/HoleWitness@s1}}. `refine` names its holes `refine_1` and `refine_2`, in order. The first goal is the witness itself, a number still owed. The second is the property, and it mentions the first hole; a hole that appears inside another goal is printed with a `?`, as `?refine_1`. The `case refine_2` line closes the property with a lemma, and the witness gets filled on the way.
:::

:::misconception M17 src=chapters/06-quantifiers/demos/HoleWitness.lean
You need not know the witness when you start. You may leave it as a hole (`?_`) and let a later step fill it. You cannot skip it: the hole is a goal of type `Nat`, and the proof is finished only when it is filled.
:::

## REASON

If you picked "Lean tries 3, 4 and so on", you expected Lean to search. Lean never searches for a better witness and never repairs yours: after `exists 2` it checks `3 < 2` and nothing else. (Some tactics do search for proofs, as chapters 10 and 11 show; the kernel then checks whatever they produce.) If you picked "2 is a number, so it is accepted", you read an `∃` as asking for any value. It asks for a value *and* a proof about that value.

### An ∃ is built as a pair

{{lesson 06-03}} showed that `Exists` has one constructor, {{name Exists.intro}}. This lesson builds with it. Here is its `#check` card again, from `demos/PrintQuantifiers.lean`:

```lean
/-- info: Exists.intro.{u} {α : Sort u} {p : α → Prop} (w : α) (h : p w) : Exists p -/
#guard_msgs in
#check Exists.intro
```

Read it argument by argument. `α` is the domain, the type the witness comes from (`Nat` in this lesson); `.{u}` and `Sort u` say only that it may be any type, `Prop` included. `p` is the property, a function from `α` to statements. Both sit in braces, so Lean works them out from the goal. Then the two arguments you supply: `w`, the witness, and `h : p w`, a proof that `w` has the property. The result is `Exists p`, which Lean writes `∃ x, p x`. So {{name Exists.intro}}, given the witness `4` and a proof `h` of `3 < 4`, proves `∃ n, 3 < n`.

The angle brackets build the same thing with less to write: `⟨4, h⟩` means "use the only constructor, with these fields". Read `⟨w, h⟩` as "a witness and its proof"; type the brackets as `\<` and `\>`. {{lesson 05-01}} built `p ∧ q` the same way. The difference is that here the second field is *about* the first: change the witness and the statement the proof must prove changes with it. That is all `above_three_pair` is:

```lean
theorem above_three_pair : ∃ n : Nat, 3 < n := ⟨4, by decide⟩
```

:::familiar math
This is the rule you already use: to prove "there is an `n` with `P(n)`", exhibit one and verify `P` for it. Logicians call it ∃-introduction. Lean's version keeps the exhibit inside the proof.
:::

### Three ways to give the witness

Each way below makes the same choice, the number 4. They differ in when Lean checks it.

| Move | What it does | Badge |
|---|---|---|
| `exact ⟨4, by decide⟩` | gives the witness and its proof as one term | SAFE: a wrong witness fails on this line |
| `exists 4` | places the witness, then tries to finish | CHOICE: a wrong witness leaves a false goal |
| `refine ⟨4, ?_⟩` | places the witness, leaves the property open | CHOICE: a wrong witness leaves a false goal |

The three moves make the same logical choice, the number 4. The badge asks something else: can a wrong choice leave you in a worse state than before? The pair either succeeds or fails on its own line, and a failed line leaves the state untouched; `exists 2` succeeds and leaves you holding a false goal. That is the question {{lesson 06-03}} asked of `obtain`, and the pair is labelled SAFE for the same reason `exact Or.inr hp` was in 05-02: the proof travels with the choice. `demos/WitnessCheckedNow.lean` offers 2 inside the pair:

:::lean src=chapters/06-quantifiers/demos/WitnessCheckedNow.lean
`⟨2, by decide⟩` for `∃ n : Nat, 3 < n` fails on its own line: `decide` evaluates the property at the witness and reports it false.
:::

{{output 06-quantifiers/demos/WitnessCheckedNow}}

`exists 4` places the witness and then tries the tactic `trivial` on what is left (Lean's documentation of `exists` says so). When the rest is a closed fact such as `3 < 4`, that finishes the proof, which is why `above_three` is one line. When the rest mentions a variable, it may not. `demos/ExistsTriesTrivial.lean` shows both: after `exists 4` there are {{fact 06-quantifiers/demos/ExistsTriesTrivial#s1 goals_after}} goals left, and after `exists n + 1` in `above_any` there is {{fact 06-quantifiers/demos/ExistsTriesTrivial#s2 goals_after}}: {{goals 06-quantifiers/demos/ExistsTriesTrivial@s2}}.

`refine` is the general tool: it takes a term with holes, and each `?_` (read "a hole that becomes a goal") turns into a goal for the next lines. `refine ⟨4, ?_⟩` fixes the witness and leaves the property:

:::state 06-quantifiers/demos/HoleWitness@t1 after

### Delaying the choice

`refine ⟨?_, ?_⟩` leaves *both* parts open. It is SAFE: it commits to nothing, so whatever witness would have worked can still be put into the first hole. Now there are two goals, and the first one asks for a number.

:::figure I54 caption="What you're looking at: a proof of ∃ n, 3 < n, frame by frame. Dashed cards are holes, each a goal. The witness starts as a hole and is filled when a lemma closes the property." misread="`refine` avoids giving a witness"

In `above_three_hole`, the next line proves the property with {{name Nat.lt_add_one}} applied to 3, which proves `3 < 3 + 1`. To accept it, Lean must match `3 < 3 + 1` against `3 < ?refine_1`, and that fixes the hole: it becomes `3 + 1`. This is unification, the matching of types piece by piece from {{lesson 03-03}}. No line of the proof types the witness, yet the finished proof holds one.

:::lean src=chapters/06-quantifiers/demos/HoleFilled.lean
`#print` on the finished `above_three_hole` shows the term the tactics built: `Exists.intro (3 + 1) (Nat.lt_add_one 3)`. The witness is `3 + 1`, put there by unification.
:::

:::fold Write something before opening: why does above_three_hole name the case before the lemma, instead of writing the lemma on a line of its own?
A tactic on its own line acts on the first goal, as in {{lesson 04-02}}, and here the first is the witness, of type `Nat`. A proof of `3 < 3 + 1` is not a number. `demos/HoleGoalFirst.lean` leaves out the `case`, and Lean says so:

{{output 06-quantifiers/demos/HoleGoalFirst}}

The `case` of {{lesson 05-04}} picks a goal by its name, wherever it sits in the list; `refine` names the property `refine_2`.
:::

:::fold Write something before opening: refine ⟨?_, ?_⟩ is SAFE and refine ⟨4, ?_⟩ is a CHOICE. Both use refine. What makes the difference?
The number. `⟨?_, ?_⟩` decides nothing, so any proof of the `∃` can still be finished from there. `⟨4, ?_⟩` decides the witness, and what is left is the property at 4: `3 < 4` in the state you saw. For `∃ n : Nat, 5 < n` the property at 4 would be `5 < 4`, which no tactic proves. The badge belongs to the kind of move, over every state, not to whether 4 happens to work today.
:::

### The witness may use what is in scope

The chapter opened with statement A, `∀ n : Nat, ∃ m, m > n`. `intro n` names an arbitrary `n` (06-01). The `∃` comes next, and its witness may use `n`:

```lean
theorem above_every : ∀ n : Nat, ∃ m, m > n := by
  intro n -- @at a1 -- @safe
  exact ⟨n + 1, Nat.lt_add_one n⟩ -- @at a2 -- @safe
```

The witness is `n + 1`, an expression in `n`, not a fixed number: each `n` gets its own `m`. `m > n` is another way to write `n < m`, so `Nat.lt_add_one n`, a proof of `n < n + 1`, fits. A witness may use anything already in the context. {{lesson 06-05}} asks what happens when the quantifiers come in the other order and the witness has to be chosen before `n` exists.

The same rule explains a dead end. `demos/WitnessBeforeBox.lean` must prove that some user can edit, from a rule and a box `h : ∃ u, owner u`. It names the user `guest` first and opens the box afterwards:

```lean
theorem someone_can_edit (User : Type) (owner canEdit : User → Prop)
    (rule : ∀ u, owner u → canEdit u) (h : ∃ u, owner u) (guest : User) :
    ∃ u, canEdit u := by
  exists guest -- @at s1 -- @choice
  obtain ⟨u, hu⟩ := h -- @at s2 -- @safe
  sorry
```

After both lines, the state is:

:::state 06-quantifiers/demos/WitnessBeforeBox@s2 after

The goal is about `guest`, and the box spoke about a different user, `u`, the one inside it. Nothing in the context connects them. Open boxes before you choose; the read-the-state item asks you to repair this proof.

### Read the error

:::read-the-error 06-quantifiers/demos/WrongWitness
- Lean marks the `by` at the end of the statement's line, line {{fact 06-quantifiers/demos/WrongWitness first_error_line}}, and not the `exists 2` line below it. A goal left open when the block ends is reported at the block's start (04-06).
- The message lists what is still owed after the last tactic: `3 < 2`. `exists` placed 2 in the witness slot and its `trivial` could not close the rest, because it is false.
- The cause is the choice on the `exists` line. Nothing after it can help: no proof of `3 < 2` exists.
- The fix: choose a number above 3 (`exists 4`), or write `exact ⟨4, by decide⟩`, which checks the witness on its own line.
:::

Here is the proof of `above_three` as a tree of goals, with the wrong choice of `demos/WrongWitness.lean` grafted on as a dashed branch at the goal where it was made:

:::tree 06-quantifiers/examples/Witnesses dead=06-quantifiers/demos/WrongWitness@s1
:::

### A witness for hypotheses is an ∃

{{lesson 05-05}} checked that the three hypotheses of the edit rule ({{lesson 05-02}}) can hold together by applying the theorem to `True`, `False` and `True`. That check is a statement of its own, an `∃` over propositions, and the witness is the three values:

```lean
theorem edit_rule_can_apply : ∃ owner editor canEdit : Prop,
    (owner → canEdit) ∧ (editor → canEdit) ∧ (owner ∨ editor) :=
  ⟨True, False, True, by decide⟩
```

`∃ owner editor canEdit : Prop, …` is three `∃`s in a row, and the brackets take the three witnesses and then the proof, in order. This `∃` ranges over `Prop`, a type like any other ({{lesson 06-03}}: the domain may be any type, `Prop` included), so its witnesses are the propositions `True`, `False` and `True`. `decide` evaluates the connectives between them, since the truth of `True` and `False` can be computed.

### Same shape, two worlds

A square above 100, and an index where the log holds 404. Each is an `∃` with a witness you choose. The symbol `∣` is read "divides" and typed `\mid`.

:::two-handed math name="a square above 100"
Some square number is above 100. Name the number whose square it is:

```lean
theorem big_square : ∃ n : Nat, n * n > 100 := by
  exists 11 -- @at q1 -- @choice
```

Divisibility is an `∃` too. On `Nat`, `a ∣ b` means "there is a `c` with `b = a * c`" ({{lesson 06-03}} opened one), so the witness of a divisibility is the quotient:

```lean
theorem three_divides_twelve : 3 ∣ 12 := ⟨4, by rfl⟩
```

`rfl` checks `12 = 3 * 4` by computing. The witness may also be a variable:

```lean
theorem divides_multiple (a k : Nat) : a ∣ a * k := ⟨k, by rfl⟩
```

With the witness `k`, what is left is `a * k = a * k`, and `rfl` accepts it. For `a ∣ a` the natural quotient is 1, and what is left is `a = a * 1`. That is true, yet `rfl` refuses it (`demos/RflStuck.lean`):

```lean
/--
error: Tactic `rfl` failed: The left-hand side
  a
is not definitionally equal to the right-hand side
  a * 1

a : Nat
⊢ a = a * 1
-/
#guard_msgs in
example (a : Nat) : a = a * 1 := by rfl
```

`rfl` does not compare spellings, and it does not ask whether an equation is true. It unfolds definitions and computes both sides, then compares what it reached: definitional equality ({{lesson 03-01}}). Multiplication on `Nat` is defined by recursion on its second argument: `n * 0` is `0`, and `n * (m + 1)` is `n * m + n`. Addition is defined the same way, by recursion on its second argument. So `a * 1` computes to `a * 0 + a`, and then to `0 + a`; the demo's `times_one_unfolds` proves `a * 1 = 0 + a` by `rfl`. There the computation stops. `0 + a` is an addition whose second argument is the unknown `a`, so its definition has no case to apply, and `rfl` cannot reach `a`. The same demo closes `n * 0 = 0` by `rfl`, because there the second argument is the known `0`. `Nat.dvd_refl` ({{lesson 03-04}}) proves `a ∣ a` directly, and equations such as `a = a * 1` are chapter 07's subject.
:::

:::two-handed code name="an index where the log holds 404"
A log is a list of response codes, and `entryAt` reads the entry at a position, counting from 0 (`examples/LogEntry.lean`, written with `match` as in 02-03):

```lean
def entryAt : List Nat → Nat → Option Nat
  | [], _ => none
  | x :: _, 0 => some x
  | _ :: rest, i + 1 => entryAt rest i

/-- A short log of response codes. -/
def codes : List Nat := [200, 301, 404, 500]
```

`#eval entryAt codes 2` prints {{fact 06-quantifiers/examples/LogEntry#at2 eval}}. The theorem says that some position holds the code 404. Its witness is a position:

```lean
theorem has_404 : ∃ i, entryAt codes i = some 404 := by
  exists 2 -- @at l1 -- @choice
```

After `exists 2`, what is left is `entryAt codes 2 = some 404`, a closed fact, and the `trivial` inside `exists` settles it: the line leaves {{fact 06-quantifiers/examples/LogEntry#l1 goals_after}} goals.
:::

### The grid, completed

Chapter 05's grid asked of every connective how to prove it and how to use it. Here are the rows for the two quantifiers. Read the small lines: they say who chooses the value.

:::figure I601 caption="What you're looking at: the prove-and-use grid of figure I10, continued with the rows for ∀ and ∃. Circles are SAFE, diamonds CHOICE; the small lines say who chooses the value." misread="proving a quantifier and using one are the same move"

:::paper
Fill the blanks, then compare with the fold.

**Claim.** Some natural number has a square greater than 100.

**Proof.** Take n = ____. Then n · n = ____, which is greater than 100. So this n is a witness, and the claim holds. ∎

**Claim.** 3 divides 12. **Proof.** 12 = 3 · ____, so the quotient is a witness. ∎
:::

:::fold Write something before opening: what goes in the three blanks?
n = 11, and 11 · 11 = {{fact 06-quantifiers/examples/BigSquare#sq11 eval}}. The quotient is 4, since 12 = 3 · 4. Each proof names its witness and then checks the property at that witness, the same two parts as `⟨w, h⟩`.
:::

:::not-proved
`has_404` says that one fixed list, `codes`, holds 404 at some position, and the witness says which one. It says nothing about the log a running service writes, nothing about any other list, and nothing about whether your code reads logs the way `entryAt` does: `entryAt` is defined in this file, and the theorem is about that definition. `big_square` shows that one number works; it does not say that 11 is the smallest one. Axioms: `has_404` {{fact 06-quantifiers/examples/LogEntry axioms}}; `big_square` {{fact 06-quantifiers/examples/BigSquare axioms}}. The kernel is the trusted base.
:::

:::from-math
Mathlib's `use` ({{lesson 30-01}}) plays the role of `exists`. Every proof of an `∃` in this lesson names its witness: that is the constructive reading of "there exists", where a proof is a witness with evidence. A classical proof need not name one. Naming the witness does not by itself keep `Classical.choice` out of the axiom list: the library's procedure that decides `∈` on a list relies on it, while deciding a comparison does not (`demos/MemberAxioms.lean`):

```lean
/-- info: 'MemberAxioms.four_member' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms four_member
```

```lean
/-- info: 'MemberAxioms.nine_above_five' does not depend on any axioms -/
#guard_msgs in
#print axioms nine_above_five
```

The witness of a statement such as `∃ x ∈ [3, 8, 5], x > 6` is still named; the classical axiom comes from checking membership, not from the choice. In {{lesson 06-06}}, `∃ x, ¬ P x` follows from `¬ ∀ x, P x` through `Classical.choice` (05-06), and that proof tells you that a counterexample exists without telling you which.
:::

:::from-code
Proving an `∃` is like returning a search result together with its evidence: the index, and a check that the entry is there. Lean checks the evidence, never your search. How you found 2 never reaches the checker, so a wrong witness is never repaired; there is nothing to search with. Unlike a `find` that returns `some 2`, the proof is not a value a program can read back ({{lesson 06-03}}).
:::

## IN YOUR EDITOR

Open `chapters/06-quantifiers/examples/Witnesses.lean` and put the cursor at the end of the `refine ⟨?_, ?_⟩` line in `above_three_hole`. The Infoview shows two goals, the witness first:

:::state 06-quantifiers/examples/Witnesses@h1 after

Then change `exists 4` in `above_three` to `exists 2`, and read where Lean puts the error. Change it back.

Run this lesson's checks from the repository root:

```sh
./prove check 06-04
```

Each exercise reports "starter state" until you fill its GAPs. The worked example checks clean:

:::expected 06-quantifiers/examples/Witnesses

## PRACTICE

The Warm-up has you name witnesses: a quotient for a divisibility, and a member of a list. `decide` and `trivial` are turned off there, because on those closed statements they would settle the goal without anyone naming a witness. The member's axiom list will show `Classical.choice`, from the membership check, as the note for mathematicians in REASON explains. The Core asks for witnesses in the log of the code example or among multiples of 4 and 6. In the code variant one statement needs two witnesses, and one is about every non-empty log, so its witness cannot come from reading entries. In the math variant one witness is already sitting in a hypothesis. The read-the-state item repairs the proof that chose its user before opening the box.

- Warm-up `06-04-ex1` in the browser: {{live 06-quantifiers/exercises/04-ex1-name-a-witness/NameAWitness}}
- Core `06-04-ex2` in the browser: {{live 06-quantifiers/exercises/04-ex2-find-the-entry/FindTheEntry}}
- Core `06-04-ex2m` in the browser: {{live 06-quantifiers/exercises/04-ex2m-divisibility-witnesses/DivisibilityWitnesses}}

:::exercises

## EXPLAIN IT

Open `chapters/06-quantifiers/NOTES.md` (run `./prove notes 06` first if it does not exist yet) and answer the three prompts under 06-04, about the Core exercise you did (`06-04-ex2` or `06-04-ex2m`). For the first prompt, say what your witness is and why the statement needs one.

Compare your answers with "06-04 check your explanation" in `chapters/06-quantifiers/HINTS.md`.

## CARDS

```card
id: 06-04-a
q: Name three ways to prove `∃ n : Nat, 3 < n` with the witness 4. What happens to each with a wrong witness?
a: `exact ⟨4, by decide⟩`; `exists 4`; `refine ⟨4, ?_⟩` then `decide`. With a wrong witness the pair fails on its own line; the other two leave a false goal behind.
```

```card
id: 06-04-b
q: After `refine ⟨?_, ?_⟩` on `∃ n : Nat, 3 < n`, what are the goals, and how can the first be filled without typing a number?
a: The witness, a goal of type `Nat`, and the property `3 < ?refine_1`. Closing the second with `Nat.lt_add_one 3` fills the witness with `3 + 1` by unification.
```
