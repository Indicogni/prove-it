---
id: 06-03
title: ∃ is a sealed box
minutes: 36
track: essentials
branch: spine
lane: none
for_paths: []
experimental: false
explain: proof
introduces: [rintro]
constructs: [∃, ∃ x > 0, Exists.intro, Nat.lt_irrefl, Nat.not_lt_zero]
requires: []
lens: both
lab: proof-theater
lab_model: 06-quantifiers/examples/NoLargest
figures: [I13]
recall: [06-01-b, 05-02-b, 05-03-a]
skills: [reading-goals, intent]
milestone: 0
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

Three cards come back: one from {{lesson 06-01}} that sets a real Lean message beside an AI's summary of it, why `rcases` on an "or" is SAFE while `left` is a CHOICE ({{lesson 05-02}}), and what `¬p` means ({{lesson 05-03}}). The second matters most today: opening an `∃` is SAFE for the same reason. The third comes back whenever a goal says "no such number exists".

## COMMIT

{{lesson 06-01}} used a `∀` hypothesis by applying it to a value. This lesson uses the other quantifier. `∃` is read "there exists" and typed `\exists`. So `∃ n : Nat, n < 0` is read "there exists a natural number `n` that is below zero". That is false, so a proof that assumes it should be able to reach `False`. Here is a first attempt, from the course file `demos/UnopenedBox.lean`:

```lean
theorem no_number_below_zero (h : ∃ n : Nat, n < 0) : False := by
  exact Nat.not_lt_zero n hn
```

The library fact on the `exact` line has this card, from `demos/PrintQuantifiers.lean`:

```lean
/-- info: Nat.not_lt_zero (n : Nat) : ¬n < 0 -/
#guard_msgs in
#check Nat.not_lt_zero
```

{{name Nat.not_lt_zero}} `n` says that the number `n` is not below zero. It is a negation, so given a proof `hn` of `n < 0` it returns `False` ({{lesson 05-03}}).

```commit
id: a
kind: choice
prompt: Lean checks `no_number_below_zero`. What does it report?
choice: x | Nothing: `h` supplies the number `n` and the proof `hn`, so the line checks. | misc=M16
choice: y | Unknown identifier `n`: no line of the proof has introduced that name yet. | correct
choice: z | A type mismatch: `n` names the proof `h` here, not a number. | misc=exists-name-is-proof
feedback: x | The `n` inside `∃ n : Nat, n < 0` belongs to the statement; it is not a name in your context. `hn` appears nowhere at all. In {{lesson 05-01}}, `h : p ∧ q` did not give you `hp` and `hq` either, until `obtain ⟨hp, hq⟩ := h` named them.
feedback: y | Right. The context holds `h` and nothing else. `n` and `hn` are names that some line must introduce, and none did. The lesson shows that line.
feedback: z | Lean never gets as far as comparing types: neither `n` nor `hn` is a name in the context. Inside the statement, `n` stands for a number, the witness; the proof about it is a separate part. Both parts get names only when `h` is taken apart.
```

```commit
id: b
kind: choice
prompt: Inside a proof, `obtain ⟨n, hn⟩ := h` takes `h : ∃ n : Nat, n > 0` apart and hands you a number `n`. Can a program, a definition whose result is a `Nat`, take `h` apart the same way and return that number?
choice: x | Yes: the number is stored inside `h`, so `obtain` can read it out for a program too. | misc=witness-is-data
choice: z | Yes, with `Classical.choose h`, which opens `h` and returns the number inside. | misc=choose-returns-witness
choice: y | No: Lean lets `obtain` take an `∃` apart only while proving a proposition. | correct
feedback: x | A proof of `∃` does contain a number, as the lesson shows. Containing it is not the same as giving it out: `obtain` and `cases` open an `∃` only while the goal is a proposition. Figure I9 in {{lesson 03-02}} warned about this row: a sealed pair, not data you can take out.
feedback: y | Right. Inside a proof the goal is a proposition, and Lean opens the `∃`. With a `Nat` as the result, it refuses, with a message the reveal shows.
feedback: z | `Classical.choose` does not open the box. It picks *some* number with the property, by the axiom of choice, the same one for every proof of the statement. Lean cannot run it, and it adds `Classical.choice` to the axiom list. A deeper note in REASON shows all three; the question was about opening `h` the way `obtain` does.
```

## LAB

:::lab proof-theater model=06-quantifiers/examples/NoLargest caption="What you're looking at: the chapter hook's statement B refuted, step by step. The opened box hands you an m you did not choose; the ∀ inside it lets you choose n := m."
Before each step, say what the context will hold after it. After `rintro ⟨m, hm⟩`, which names appear, and what does `hm` say? On the `exact` line, which number does the proof give to `hm`, and why that one?
:::

:::reveal a
Lean stops at the first line, with one error for each name. Here is what `./prove check` prints for the demo file, generated in the Lean version this course uses:

{{output 06-quantifiers/demos/UnopenedBox}}

The context of `no_number_below_zero` holds `h` alone. The missing line goes before the `exact`: `obtain ⟨n, hn⟩ := h`, the same move that took a proof of "and" apart in {{lesson 05-01}}. The lab's file uses {{tactic rintro}}, which does the same to an `∃` that the goal assumes.
:::

:::misconception M16 src=chapters/06-quantifiers/demos/UnopenedBox.lean
Holding `h : ∃ n, P n` does not put `n` in your context. You open the box first, with `obtain ⟨n, hn⟩ := h`, or with `rintro ⟨n, hn⟩` when the goal assumes it. Only the lines after that may mention `n`.
:::

:::reveal b
No. `demos/WitnessNotData.lean` tries it. The comment above the attempt is Lean's message, locked in by `#guard_msgs`:

```lean
/--
error: Tactic `cases` failed with a nested error:
Tactic `induction` failed: recursor `Exists.casesOn` can only eliminate into `Prop`

h : ∃ n, n > 0
⊢ Nat
-/
#guard_msgs in
example (h : ∃ n : Nat, n > 0) : Nat := by
  obtain ⟨n, _⟩ := h
  exact n
```

The goal under the message is `Nat`: a type of data, not a proposition. The same file opens the same box inside a proof, where the goal is a proposition, and Lean accepts it:

```lean
theorem not_all_zero (h : ∃ n : Nat, n > 0) : ¬ ∀ n : Nat, ¬ n > 0 := by
  intro hall
  obtain ⟨n, hn⟩ := h
  exact hall n hn
```
:::

## REASON

### What a proof of ∃ is

If you picked "Nothing: `h` supplies the number `n`", you read `h` as if it were already open. To see why it is not, ask Lean how a proof of `∃` is built. As in chapter 05, the comment is Lean's output, locked in by `#guard_msgs` (`demos/PrintQuantifiers.lean`):

```lean
/-- info: Exists.intro.{u} {α : Sort u} {p : α → Prop} (w : α) (h : p w) : Exists p -/
#guard_msgs in
#check Exists.intro
```

{{name Exists.intro}} is the only way to build a proof of `Exists p`. Its first two arguments sit in braces, so Lean works them out: a type `α`, the *domain*, the values the quantifier ranges over, and a property `p`, a function from `α` to propositions. (`Sort u` means any type, including `Prop`, as in {{lesson 05-03}}; ignore `.{u}`.) Then the two arguments that matter: a value `w`, the *witness*, and a proof `h` of `p w`, the property at that witness. The symbol `∃` is a way of writing `Exists p`:

```lean
/-- info: ∃ n, n > 0 : Prop -/
#guard_msgs in
#check Exists (fun n : Nat => n > 0)
```

:::deeper
`#print Exists` shows the whole definition. Read it like `Or` in {{lesson 05-02}}: an inductive type, defined by the ways to build a proof of it, and here there is exactly one, the constructor above.

```lean
/--
info: inductive Exists.{u} : {α : Sort u} → (α → Prop) → Prop
number of parameters: 2
constructors:
Exists.intro : ∀ {α : Sort u} {p : α → Prop} (w : α), p w → Exists p
-/
#guard_msgs in
#print Exists
```
:::

So a proof of `∃ n, P n` is a pair: a witness and a proof about that witness. Figure I9 in {{lesson 03-02}} ends with this row, "a sealed pair". This lesson draws it as a box, in four frames:

:::figure I13 caption="What you're looking at: a proof of ∃ n, P n as a sealed box, in four frames: what is inside it, how a proof opens it, why a program cannot, and how lesson 06-04 builds one." misread="you can take the witness out inside a program"

### Opening the box: obtain and rintro

`obtain ⟨n, hn⟩ := h` opens `h : ∃ n, P n`. The pattern `⟨n, hn⟩` (typed `\<` and `\>`) names the two parts in the order the constructor takes them: the witness first, then the proof. Afterwards the context holds `n` and `hn : P n` where `h` was. The move is SAFE, for the reason the RECALL card from {{lesson 05-02}} gave for `rcases`: `⟨n, hn⟩` would rebuild `h` from its parts, so in any state nothing is lost.

What do you know about `n`? Exactly what `hn` says, and nothing more. `n` is *fixed*: one particular number, the same on every later line. It is also *unknown*: the box does not say which number, and you do not get to decide. With `hn : n < 0` you cannot add "and `n` is 3", any more than you could after `intro n` in {{lesson 06-01}}. On paper this is the sentence "let `n` be a number with `P n`".

Which line may first mention `n`? Only a line after the one that opens the box. That is commit a, and Lean's report of it is worth reading slowly:

:::read-the-error 06-quantifiers/demos/UnopenedBox
- Lean underlines two places on line {{fact 06-quantifiers/demos/UnopenedBox first_error_line}}, the `exact` line: first `n`, then `hn`. There is one error for each name, and both say "Unknown identifier".
- "Unknown identifier" means Lean found the name neither in the context nor in the library. The context holds `h` alone.
- The cause is a line that is missing above it: nothing opened `h`, so nothing introduced `n` or `hn`.
- The fix is that line, `obtain ⟨n, hn⟩ := h`, followed by the same `exact`.
:::

When the goal itself assumes the box, there is a shortcut. The goal `¬ ∃ n : Nat, n < 0` is the arrow `(∃ n : Nat, n < 0) → False` ({{lesson 05-03}}), so you could write `intro h` and then `obtain ⟨n, hn⟩ := h`. {{tactic rintro}} does both in one line: `rintro ⟨n, hn⟩` introduces the assumption and opens it with the pattern. It is SAFE for the same reasons as `intro` and `obtain`. The lab used it on statement B.

### Divisibility is a box

{{lesson 04-01}} made a promise about `a ∣ b`, read "a divides b" and typed `\mid`: on `Nat` it means that `b = a * c` for some `c`. "For some" is an `∃`, so `obtain` opens a divisibility hypothesis. In `demos/OpenDivides.lean`, after `obtain ⟨c, hc⟩ := h`:

:::state 06-quantifiers/demos/OpenDivides@s1 after

:::lean src=chapters/06-quantifiers/demos/OpenDivides.lean
On `Nat`, `a ∣ b` is an `∃` underneath: `obtain` accepts `h : a ∣ b`, and the state after it holds a number `c` and `hc : b = a * c`.
:::

`c` is the box's witness, fixed and unknown, and `hc` is all you know about it. The next step on paper would replace `b` by `a * c` wherever it appears. That step is rewriting, and it arrives with `rw` in chapter 07.

### The shorthand ∃ x > 0

{{lesson 06-01}} wrote `∀ n ≥ 5, …` for a `∀` with a condition. `∃` has the same shorthand, and Lean reads it back in long form:

```lean
/-- info: ∃ x, x > 0 ∧ x < 5 : Prop -/
#guard_msgs in
#check ∃ x > 0, x < 5
```

So `∃ x > 0, P x` is a box holding a witness and a proof of an "and". One pattern opens both layers, with one name for the witness and one for each half: `obtain ⟨x, hx0, hx⟩ := h`. Here it is in `examples/PositiveBox.lean`; Lean already shows `h` in long form before the step:

:::state 06-quantifiers/examples/PositiveBox@s2 both

### The seal: only a proof opens it

If you picked "yes, the number is stored inside `h`", you treated the box as a container of data. Commit b's reveal showed Lean refusing. The message names the step that failed: `Exists.casesOn` is how Lean takes a proof of `∃` apart, case by case, and it "can only eliminate into `Prop`". *Eliminate* is the logician's word for *use*, as in the ∃-elimination rule of natural deduction (the note for mathematicians at the end of REASON); *into `Prop`* means: only while building a proof of a statement. Whatever you build after opening the box must be a proposition. The goal `False` in `not_all_zero` is one; `Nat` is not.

:::lean src=chapters/06-quantifiers/demos/WitnessNotData.lean
`obtain` on a proof of `∃` works only when the goal is a proposition. With the goal `Nat`, Lean refuses with "can only eliminate into `Prop`"; with a proposition as the goal, the same line opens the same box.
:::

So opening the box, with `obtain` or `cases`, cannot produce data. When a program should carry a value together with evidence about it, Lean has types built for that, starting with subtypes (chapter 21 on the software branch, {{lesson 40-00}} on the mathematics mastery path). Here, an `∃` is opened inside proofs only.

:::deeper
If `obtain` cannot, can anything turn a proof of `∃` into a number? For an arbitrary property, one thing can, at a price. The library's `Classical.choose` takes a proof of `∃ x, p x` and returns *some* `x`, by the axiom of choice. `demos/ChooseWitness.lean` tries it:

```lean
/-- info: @Classical.choose : {α : Sort u_1} → {p : α → Prop} → (∃ x, p x) → α -/
#guard_msgs in
#check @Classical.choose

/--
error: failed to compile definition, consider marking it as 'noncomputable' because it depends on 'Classical.choose', which is 'noncomputable'
-/
#guard_msgs in
def runWitness (h : ∃ n : Nat, n > 0) : Nat := Classical.choose h
```

Lean accepts the definition only when it is marked `noncomputable`: a value that no program can run. The same file proves that the chosen value has the property, and prints the cost:

```lean
/-- info: 'ChooseWitness.someWitness' depends on axioms: [Classical.choice] -/
#guard_msgs in
#print axioms someWitness
```

`Classical.choose` does not open the box. It gives *a* witness, the same one for every proof of the statement, and nobody can compute which. This course keeps it out of its proofs; you meet it again where classical mathematics needs it (chapter 30). One case needs no choice: when a program can check the property for each natural number, it can search 0, 1, 2, … for a witness and use the proof of `∃` only to know that the search stops.
:::

:::deeper
Why the seal? `demos/SealedBox.lean` builds two proofs of `∃ n, n > 0`, one around the number 1 and one around the number 2, and asks Lean whether they are equal:

```lean
theorem two_boxes_one_proof :
    (⟨1, by decide⟩ : ∃ n : Nat, n > 0) = ⟨2, by decide⟩ := by
  rfl
```

`rfl` closes it: in Lean, any two proofs of the same proposition are equal. This is called *proof irrelevance* ({{lesson 03-02}} named it). If a program could open a box and return its number, it would return 1 for the first box and 2 for the second, two different results from two equal inputs. So Lean lets a proof of `∃`, and of any proposition whose proof could carry data, be taken apart only where the result is again a proposition, and there nobody can tell the two boxes apart. Propositions whose proofs carry no hidden data are exempt and may be taken apart into anything. You met one in {{lesson 05-03}}: {{name False.elim}} returns a value of any type, because a proof of `False` has nothing inside to reveal. `And` and `Eq` are others: everything a proof of them holds is either a proof or already written in the statement. Sources: "Axioms and Computation" in [Theorem Proving in Lean 4](https://lean-lang.org/theorem_proving_in_lean4/Axioms-and-Computation/); "Inductive Types" in the [Lean reference manual](https://lean-lang.org/doc/reference/4.36.0/The-Type-System/Inductive-Types/), on which inductive propositions may eliminate into data.
:::

### Open the box, then use the ∀ at its value

Most proofs that use an `∃` hypothesis go in one order: open the box, then use the other facts at the value it hands you. Both examples refute a statement, so both start by assuming it.

:::two-handed code name="someone holds the key"
The share policy, now over users. `owner` and `canEdit` are properties of a user, and `ownerRule` says every owner can edit. Some user is an owner (`h`). Then it is false that every user is locked out. `hall` is the assumption the proof refutes: no user can edit. The natural statement would be `∃ u, canEdit u`, "someone can edit"; proving an `∃` is next lesson's work, so this one states the fact as a refutation. Read its statement in three steps:

| Lean | Read aloud |
|---|---|
| `¬ canEdit u` | user `u` cannot edit |
| `∀ u, ¬ canEdit u` | every user is locked out |
| `¬ ∀ u, ¬ canEdit u` | not every user is locked out |

```lean
theorem some_owner_not_all_locked (User : Type) (owner canEdit : User → Prop)
    (ownerRule : ∀ u, owner u → canEdit u) (h : ∃ u, owner u) : ¬ ∀ u, ¬ canEdit u := by
  intro hall -- @at s1 -- @safe
  obtain ⟨u, hu⟩ := h -- @at s2 -- @safe
  exact hall u (ownerRule u hu) -- @at s3 -- @safe
```

After `obtain`, the context holds a user `u` and one fact about it, `hu : owner u`. `hall` and `ownerRule` are `∀`s, so you choose where to use them ({{lesson 06-01}}): at that same `u`. `ownerRule u hu` proves `canEdit u`, and `hall u` turns that into `False`.
:::

:::two-handed math name="no largest number"
Statement B of the chapter hook says some natural number `m` is greater than every natural number `n`. It is false. `m > n` is notation for `n < m`, read "m is greater than n". A library fact refutes the inequality this proof meets; it is a negation, so it turns a proof of a bad inequality into `False`:

```lean
/-- info: Nat.lt_irrefl (n : Nat) : ¬n < n -/
#guard_msgs in
#check Nat.lt_irrefl
```

{{name Nat.lt_irrefl}} says no number is below itself (`irrefl` for irreflexive). Since `m > m` is `m < m`, `Nat.lt_irrefl m` turns a proof of it into `False`.

```lean
theorem no_largest : ¬ ∃ m : Nat, ∀ n, m > n := by
  rintro ⟨m, hm⟩ -- @at s1 -- @safe
  exact Nat.lt_irrefl m (hm m) -- @at s2 -- @safe
```

After `rintro`, you hold a number `m` you did not choose, and `hm`, which says `m` is above every `n`. `hm` is a `∀`, so you choose the `n`, and the choice that hurts is `m` itself: `hm m` says `m > m`.
:::

In both, the value came out of the box, and you then chose to use a `∀` at that value. Every step carries a SAFE badge: `intro` and the openings lose nothing, and an `exact` either closes the goal or fails on its own line. The thinking is in which value you give the `∀`, and the box has already handed you the one that works.

:::paper
The no-largest-number proof, with two blanks. Suppose some natural number m is greater than every natural number n. Take n to be ___. Then m > m, which ___. So no such m exists.
:::

:::fold Write something before opening: fill the two blanks of the paper proof.
Take n to be m itself, the number the assumption gave you. Then m > m, which is impossible, since no number is greater than itself. On paper the first sentence often reads "let m be such a number"; that is the opening of the box.
:::

:::not-proved
`no_largest` is about `Nat`. The same argument refutes statement B over any numbers in which nothing is below itself, because `>` is strict. Its partner, statement A, is where the domain matters: on `Nat` every number has one above it, but when the numbers stop at 4, the number 4 has none ({{lesson 06-05}} plays such games). `some_owner_not_all_locked` assumes the owner rule and an owner; it says nothing about a real sharing system. Axioms: {{fact 06-quantifiers/examples/NoLargest axioms}} for `no_largest`, and {{fact 06-quantifiers/examples/SomeOwner axioms}} for the share policy.
:::

:::from-code
An `∃` is like a value of an existential type, or an object behind an interface: you may use what the interface promises (`hn`), but you cannot inspect the value itself. The difference: opening the box hands the value to proofs only. A program that needs the number computes it, or picks one with `Classical.choose` and can no longer be run.
:::

:::from-math
`obtain` is ∃-elimination in natural deduction: from ∃x P(x), and a derivation of C from P(a) for a fresh a that occurs neither in C, nor in ∃x P(x), nor in any other open assumption, conclude C. The freshness condition is "fixed but unknown": `obtain` adds a new name, and nothing but `hn` is known about it. On paper, existential instantiation is a rule of logic and uses no choice: you name the witness and reason about it, which is what `obtain` does inside a proof. Lean adds one restriction: outside a proof, to compute a value, the witness cannot be extracted, because `∃` lives in `Prop`; in general the only way through is `Classical.choose`, which rests on the axiom of choice and is noncomputable (a deeper note of REASON). When the property is decidable on `Nat`, that is, a program can check it for each number, there is a second way: a program can search 0, 1, 2, … for a witness and use the proof of `∃` only to show that the search stops (Mathlib's `Nat.find`, which uses no axiom at all; Mathlib arrives in chapter 30). Sources: Gerhard Gentzen, "Untersuchungen über das logische Schließen I", Mathematische Zeitschrift 39, 1935 ([doi:10.1007/BF01201353](https://doi.org/10.1007/BF01201353)); Dag Prawitz, *Natural Deduction*, 1965.
:::

## IN YOUR EDITOR

Open `chapters/06-quantifiers/examples/NoLargest.lean` and put the cursor at the end of the `rintro ⟨m, hm⟩` line of `no_largest` (line {{fact 06-quantifiers/examples/NoLargest#s1 line}}). The Infoview shows:

:::state 06-quantifiers/examples/NoLargest@s1 after

Move the cursor to the line before and compare: there the context is empty and the goal is the whole negation. After `rintro`, `m` and `hm` appear and the goal is `False`. Then check this lesson's exercises from the repository root:

```sh
./prove check 06-03
```

To check the worked file on its own, run `./prove check chapters/06-quantifiers/examples/NoLargest.lean`. You should see:

:::expected 06-quantifiers/examples/NoLargest

## PRACTICE

The Warm-up shows a box opened by `rintro`, then has you open one with `obtain`: a single counterexample, still sealed, refutes a `∀`. The Core has you open a box and use the rules at its value: in the code variant, a share policy with two rules; in the math variant, a divisor that rules out primality. The read-the-state item shows a proof that used a `∀` before opening the box.

- Warm-up `06-03-ex1` in the browser: {{live 06-quantifiers/exercises/03-ex1-open-the-box/OpenTheBox}}
- Core `06-03-ex2` in the browser: {{live 06-quantifiers/exercises/03-ex2-someone-can-view/SomeoneCanView}}
- Core `06-03-ex2m` in the browser: {{live 06-quantifiers/exercises/03-ex2m-a-proper-divisor/ProperDivisor}}

Do either Core variant; both count.

:::exercises

## EXPLAIN IT

Open `chapters/06-quantifiers/NOTES.md` (run `./prove notes 06` first if it does not exist yet) and answer the three prompts under 06-03, about the Core exercise you did (`06-03-ex2` or `06-03-ex2m`).

Compare your answers with "06-03 check your explanation" in `chapters/06-quantifiers/HINTS.md`.

## CARDS

```card
id: 06-03-a
q: You hold `h : ∃ n : Nat, n * n > 100` and write `obtain ⟨n, hn⟩ := h`. What do you know about `n`, and can you now decide that `n` is 11?
a: Only `hn : n * n > 100`. `n` is fixed but unknown: the box fixed it, and you cannot choose it or add facts about it.
```

```card
id: 06-03-b
q: Why can a proof open `h : ∃ n, P n` while a program returning `Nat` cannot, and what does `Classical.choose h` give instead?
a: `obtain` and `cases` take `Exists` apart only to prove a proposition (`Exists.casesOn` eliminates only into `Prop`). `Classical.choose h` gives some witness by the axiom of choice: Lean cannot run it, and `Classical.choice` joins the axiom list.
```
