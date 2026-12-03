---
id: 32-04
title: Choice and `noncomputable`
minutes: 42
track: core
branch: math
lane: none
for_paths: []
experimental: false
explain: proof
introduces: [choose, contrapose!]
constructs: [noncomputable, Classical.choose, Classical.choose_spec]
requires: []
lens: both
lab: proof-theater
lab_model: 32-sets-and-functions/examples/RightInverse
figures: [I137, I3205]
recall: [06-03-b, 06-06-a, 32-03-a]
skills: [intent, reading-goals]
milestone: 0
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

Three cards come back. The first matters most today. In {{lesson 06-03}} a proof could open `h : ∃ n, P n`, a program could not, and `Classical.choose h` gave a witness at a price. Before you open the card, answer it in one line: a teammate writes `def g (b : β) : α := Classical.choose (hf b)` with no keyword in front. What does Lean say? The second card pushes a negation through quantifiers by hand ({{lesson 06-06}}); today a tactic does it. The third asks what a preimage is ({{lesson 32-03}}): the function this lesson builds picks one point from each preimage.

## COMMIT

{{lesson 32-03}} defined the word. A function `f : α → β` is *surjective* when every `b` in `β` has some `a` in `α` with `f a = b`. In Lean that is `Function.Surjective f`, and a proof `hf` of it works like a function: give it a `b`, and `hf b` is a proof of `∃ a, f a = b`.

```commit
id: a
kind: choice
prompt: A teammate writes `noncomputable def pick … := fun b => Classical.choose (hf b)`, then `theorem pick_spec … : f (pick f hf b) = b := Classical.choose_spec (hf b)` with no keyword, then `#eval` of `pick` at the identity map on ℕ and 5. What does Lean do?
choice: x | It accepts the theorem and refuses the `#eval`. | correct
choice: y | It refuses the theorem until it is marked `noncomputable` too. | misc=theorem-needs-noncomputable
choice: z | It accepts both, and the `#eval` prints 5. | misc=M23
choice: w | It accepts both, and the `#eval` prints a default value of ℕ. | misc=M23
feedback: x | Right. A theorem is a proof, and Lean never compiles proofs, so `pick_spec` needs no keyword. `#eval` must run `pick`, and `pick` has no code.
feedback: y | `noncomputable` is about code. Lean compiles a definition so that programs can call it, and it erases proofs, which no program ever runs. `pick_spec` is a proof: using `Classical.choose_spec`, or mentioning `pick`, costs it nothing but an entry in its axiom list.
feedback: z | 5 is the only possible value, and Lean can even prove that `pick` gives 5 here. Proving a value is not computing it: `Classical.choose` comes from an axiom, which has no code, so `#eval` has nothing to run.
feedback: w | Lean has no "default until later". `pick`'s value is `Classical.choose (hf 5)`, a term with no code, and `#eval` refuses it with the same message that asked for `noncomputable`.
```

```commit
id: b
kind: choice
prompt: The `choose` tactic turns `hf : ∀ b, ∃ a, f a = b` into a function `g : β → α` and a proof `hg : ∀ b, f (g b) = b`. The theorem `exists_right_inverse` is proved that way. Which axioms does `#print axioms exists_right_inverse` list?
choice: x | None: `choose` only renames what the hypothesis already gives. | misc=choose-tactic-free
choice: y | `propext`, `Classical.choice` and `Quot.sound`: every classical proof uses all three. | misc=all-three-axioms
choice: z | `Classical.choice` alone. | correct
feedback: x | `hf` gives, for each `b` on its own, a sealed pair. `g` is one function that answers for every `b` at once. Getting the second from the first is the axiom of choice, and the axiom list shows it.
feedback: y | `#print axioms` lists only what a proof reaches. This proof never proves two sets or two propositions equal, so nothing brings in `propext` or `Quot.sound`.
feedback: z | Right. `choose` builds `g` from `Classical.choose`, one pick for each `b`, and that rests on `Classical.choice`. Nothing else in the proof needs an axiom.
```

## LAB

:::lab proof-theater model=32-sets-and-functions/examples/RightInverse caption="What you're looking at: the right inverse, one step at a time. The context before and after `choose g hg using hf`, then the line that closes the goal."
Step to the `choose` line and compare the context before and after it. Which hypothesis disappeared, and which two names took its place? Then step to the last line: it uses both new names.
:::

:::reveal a
The theorem is accepted and the `#eval` is refused. `pick_spec` compiles with no keyword, and its axiom list is the only price it pays:

```lean
/-- info: 'ChoiceAxioms.pick_spec' depends on axioms: [Classical.choice] -/
#guard_msgs in
#print axioms pick_spec
```

The `#eval` fails, with the message that asks for `noncomputable`:

```lean
/--
error: failed to compile definition, consider marking it as 'noncomputable' because it depends on 'pick', which is 'noncomputable'
-/
#guard_msgs in
#eval pick (fun n : ℕ => n) (fun b => ⟨b, rfl⟩) 5
```

Why "definition"? `#eval` first compiles the expression you give it as a small hidden definition, and runs that; the message is about the hidden definition. Marking anything `noncomputable` cannot help here, because there would still be no code to run.

And the same file proves the value:

```lean
/-- The same pick, at 5: `pick_spec` says the picked point lands on 5, and for the identity map
that is the point itself. Its value is proved, and no code computes it. -/
theorem pick_five : pick (fun n : ℕ => n) (fun b => ⟨b, rfl⟩) 5 = 5 :=
  pick_spec (fun n : ℕ => n) (fun b => ⟨b, rfl⟩) 5
```

Lean can prove that the value is 5 and has no code that computes it. The teammate's file is `demos/ChoiceAxioms.lean`.
:::

:::misconception M23 src=math/chapters/32-sets-and-functions/demos/ChoiceAxioms.lean
Classical reasoning is free inside proofs: Lean never runs a proof, so a proof may choose and pay only in its axiom list. A definition is different, because Lean compiles it so that programs can call it, and a definition that chooses has no code to compile. Classical logic is allowed in Lean; it is not free in programs.
:::

:::reveal b
The list is {{fact 32-sets-and-functions/demos/ChoiceAxioms axioms}}, pinned in the same demo:

```lean
/-- info: 'ChoiceAxioms.exists_right_inverse' depends on axioms: [Classical.choice] -/
#guard_msgs in
#print axioms exists_right_inverse
```

`choose` built `g` out of `Classical.choose`, one pick for each `b`. The worked file of this lesson, `examples/RightInverse.lean`, has the same proof, and the Proof Theater shows its states.
:::

## REASON

### From a sealed pair to a function

If you picked "it accepts both, and the `#eval` prints 5", you read `Classical.choose` as a search that finds a preimage. It searches nothing. Here is what it is.

In {{lesson 06-03}}, a proof of `∃ a, f a = b` was a sealed pair: a witness and a proof about it. A proof may open the pair with `obtain`, because what it builds is again a proof. That gives one `a`, for one `b`, inside one proof. A function `g : β → α` needs a value for every `b` at once, usable outside proofs, and `obtain` cannot give that. Two library constants can, at a price. Given `h : ∃ x, p x`, their types are:

```lean
/-- info: Classical.choose h : α -/
#guard_msgs in
#check Classical.choose h
```

```lean
/-- info: Classical.choose_spec h : p (Classical.choose h) -/
#guard_msgs in
#check Classical.choose_spec h
```

{{name Classical.choose}} turns the proof `h` into a value of type `α`. {{name Classical.choose_spec}} proves that this value satisfies `p`. Nothing else is known about the value: when several `x` satisfy `p`, nobody can say which one `Classical.choose h` is.

Where does the value come from? From an axiom:

```lean
/-- info: Classical.choice.{u} {α : Sort u} : Nonempty α → α -/
#guard_msgs in
#check Classical.choice
```

`Nonempty α` is the proposition "`α` has at least one element". It is a proposition, so a proof of it is sealed: it holds no element that a program could read. {{name Classical.choice}} says: from such a proof, give me an element anyway. No definition can compute that, so Lean takes it as an axiom, and `Classical.choose` is built on it:

```lean
/-- info: 'Classical.choose' depends on axioms: [Classical.choice] -/
#guard_msgs in
#print axioms Classical.choose
```

Now apply it to a surjection. The **fibre** of a point `b` is `f ⁻¹' {b}`, every `a` with `f a = b`. Surjective means no fibre is empty. Choice picks one point in each fibre, for all fibres at once:

:::figure I137 caption="What you're looking at: a surjective f, with the fibre above each point of β, every a that f sends there. Choice marks one point in every fibre at once; the dashed arrows back from β are the function g." misread="choice computes the preimage"

The two examples build that function, once as a theorem and once as a definition.

:::two-handed math name="the right inverse"
Every surjection `f` has a *right inverse*: a function `g` going back, with `f (g b) = b` for every `b`. As the table of {{lesson 32-03}} put it, `Function.RightInverse g f` says that `f ∘ g` is the identity on `β`, and it makes `f` surjective; here the direction is reversed, from surjective to a right inverse. The tactic {{tactic choose}} builds it:

```lean
theorem exists_right_inverse {α β : Type} (f : α → β) (hf : Function.Surjective f) :
    ∃ g : β → α, ∀ b, f (g b) = b := by
  choose g hg using hf -- @at s1 -- @safe
  exact ⟨g, hg⟩ -- @at s2 -- @safe
```

`choose g hg using hf` reads `hf` as `∀ b, ∃ a, f a = b`: a sealed pair for each `b`. It replaces `hf` by two new names: `g`, the function that picks an `a` for each `b`, and `hg`, the proof that each pick works. `exact ⟨g, hg⟩` gives `g` as the witness and `hg` as its property.
:::

:::two-handed code name="the account lookup"
Accounts carry an id, as in the id lookup of {{lesson 32-03}}. A store `db` is a set of accounts, and `hf` says that every number is the id of some account in the store. Then for each id you can pick an account of the store with that id. The pick is a definition, so it must be marked:

```lean
/-- An account record: a numeric id and an age in years. -/
structure Account where
  id : ℕ
  age : ℕ

/-- For each id, an account of the store `db` with that id, picked from the proof that one
exists. When several accounts of the store share an id, nothing says which one is picked. -/
noncomputable def lookup (db : Set Account) (hf : ∀ n, ∃ a ∈ db, a.id = n) : ℕ → Account :=
  fun n => Classical.choose (hf n)

/-- The account the lookup returns comes from the store and has the id you asked for. -/
theorem lookup_spec (db : Set Account) (hf : ∀ n, ∃ a ∈ db, a.id = n) (n : ℕ) :
    lookup db hf n ∈ db ∧ (lookup db hf n).id = n :=
  Classical.choose_spec (hf n)
```

`∃ a ∈ db, a.id = n` is `∃ a, a ∈ db ∧ a.id = n`, the bounded `∃`, so `Classical.choose_spec` gives both facts at once: the pick is in the store, and it has the id. `lookup` is a `def`, a value that programs could call, and `noncomputable` says that none can.
:::

In the right inverse, here is the context before and after `choose`:

:::state 32-sets-and-functions/examples/RightInverse@s1 both

`hf` is gone, and `g` and `hg` took its place. Axioms of the right inverse: {{fact 32-sets-and-functions/examples/RightInverse axioms}}. Of the account lookup: {{fact 32-sets-and-functions/examples/AccountLookup axioms}}.

:::fold Write something before opening: what function did choose put in the place of g?
For each `b`, the point that `Classical.choose` picks from the proof `hf b`. The worked file proves the same statement again by that term, with no tactic:

```lean
theorem exists_right_inverse_term {α β : Type} (f : α → β) (hf : Function.Surjective f) :
    ∃ g : β → α, ∀ b, f (g b) = b :=
  ⟨fun b => Classical.choose (hf b), fun b => Classical.choose_spec (hf b)⟩
```

`choose` saves you from writing those calls, and it works for any number of `∀` in front of the `∃`. Either way, `Classical.choice` is in the list.
:::

Without the keyword, Lean refuses the account lookup. This is the teammate's definition:

:::read-the-error 32-sets-and-functions/demos/NeedsNoncomputable
- Lean flags line {{fact 32-sets-and-functions/demos/NeedsNoncomputable first_error_line}}, where `lookup` is declared, and underlines the name: the whole definition failed, not one term inside it.
- "failed to compile definition": Lean turns every `def` into code that programs can call, and for this one it could not. "consider marking it as 'noncomputable'": the fix Lean proposes. "because it depends on 'Classical.choose', which is 'noncomputable'": the reason, a constant with no code.
- The cause is the choice in the body. The hypothesis `hf`, a proof, is fine, and proofs are never compiled. Nothing is wrong with the mathematics.
- The fix is `noncomputable def`, as in the account lookup. What you lose is running it: `#eval` fails, as commit a's reveal showed.
:::

Sources for this section: `demos/ChoiceAxioms.lean`, `demos/ChoiceItself.lean` and `demos/NeedsNoncomputable.lean`.

### Why choice rarely matters in mathematics and matters in programs

:::familiar code
The right inverse says that some `g` exists. For mathematics that is often all you need: later proofs use `g` through `hg` and never ask which `g` it is. A program needs an algorithm, a way to compute `g b` for the `b` in front of it. `#print axioms` tells you which kind of result you hold: if `Classical.choice` is in the list, some step chose without a recipe.
:::

A function with a recipe can still be the wrong function. `makeAccount` builds an account with the id you ask for:

```lean
def makeAccount (n : ℕ) : Account :=
  { id := n, age := 0 }

theorem makeAccount_spec (n : ℕ) : (makeAccount n).id = n := rfl

#eval (makeAccount 7).id -- @at v1
```

`#eval` prints {{fact 32-sets-and-functions/examples/AccountLookup#v1 eval}}. `makeAccount` has the id half of `lookup_spec`, and it is not a lookup: it invents an account instead of finding one in the store, and nothing proves `makeAccount n ∈ db`. A lookup that runs must search a finite store ({{lesson 32-05}} shows the sets a program can walk through), and prove both halves of the specification.

This lesson is the first time a step you write chooses. `Classical.choice` had already come in, through a library lemma ({{name Nat.even_iff}}, {{lesson 32-01}}) and through `tauto` ({{lesson 32-02}}); proving two sets equal brought `propext` and `Quot.sound` ({{lesson 32-01}}), and Cantor's theorem needed none ({{lesson 32-03}}). Quotients, in {{lesson 32-05}}, bring no new axiom, only the place where `Quot.sound` lives. A library lemma can bring in several axioms at once, so read each proof's list instead of guessing it.

### Negations, pushed and turned around

Choice gave a classical proof on purpose. Here is the other classical move you will use daily: turning a statement around.

`push Not` ({{lesson 30-01}}) moves every `¬` inward until it sits on something it cannot pass. {{lesson 06-06}} did that by hand for `∀` and `∃`. Here it acts on six hypotheses at once:

:::state 32-sets-and-functions/demos/PushNotShapes@p1 both

Read the state's two halves side by side, one hypothesis at a time:

| Name | Read the after as |
|---|---|
| `h1` | not both: if `P`, then not `Q` |
| `h2` | not either: neither |
| `h3` | the arrow fails: `P` holds and `Q` does not |
| `h4` | the order flips, and no `¬` is left |
| `h5` | two negations cancel |
| `h6` | `∀` becomes `∃`, `∃` becomes `∀`, and `<` becomes `≤` |

The same tactic says what "not surjective" means. `unfold Function.Surjective` writes the definition out, and `push Not` moves the `¬` inside:

:::state 32-sets-and-functions/examples/NotSurjective@n2 both

Some `b` is missed by every `a`. The chapter's second AI item relies on this reading.

{{lesson 05-06}} proved `P → Q` by proving `¬Q → ¬P`, the contrapositive. The tactic {{tactic contrapose!}} does this on a hypothesis, in one step. On a goal `Q` with a hypothesis `h : P`, `contrapose! h` makes `¬Q` the new hypothesis, still named `h`, and `¬P` the new goal, then runs `push Not` on both. The goal and the hypothesis trade places, each negated:

:::figure I3205 caption="What you're looking at: contrapose! h crossing a hypothesis P and a goal Q over each other, each picking up a not on the way, and then push Not moving each not inward." misread="contrapose! only negates the goal"

:::two-handed math name="the ε squeeze"
A real number `x` that is at most every positive `ε` (read "epsilon", typed `\epsilon`) is at most `0`. `∀ ε > 0, x ≤ ε` is read "for every ε greater than 0, x is at most ε". Going forward from `h`, you would have to pick one `ε`, and no single `ε` proves `x ≤ 0`. Turned around, the statement is: if `0 < x`, then some positive `ε` is below `x`. That one has a witness.

```lean
theorem le_zero_of_forall (x : ℝ) (h : ∀ ε > 0, x ≤ ε) : x ≤ 0 := by
  contrapose! h -- @at e1
  exact ⟨x / 2, by linarith, by linarith⟩ -- @at e2
```

`∃ ε > 0, ε < x` is short for `∃ ε, ε > 0 ∧ ε < x`, so the anonymous constructor takes three parts: the witness `x / 2`, a proof that it is positive, and a proof that it is below `x`.
:::

:::two-handed code name="the missing id"
A function `f` gives each record an id number. If no record gets the id `n`, then `n` is not in the range of `f`. `∉` is read "is not in" and typed `\notin`.

```lean
theorem not_in_range {α : Type} (f : α → ℕ) (n : ℕ) (h : ∀ a, f a ≠ n) : n ∉ Set.range f := by
  contrapose! h -- @at m1
  exact h -- @at m2
```

After `contrapose! h`, `h` says that `n` is in the range, and the goal asks for a record with id `n`. `exact h` closes it, because membership in `Set.range f` is that `∃` by definition ({{lesson 32-03}}).
:::

The ε squeeze, before and after `contrapose! h`:

:::state 32-sets-and-functions/examples/EpsSqueeze@e1 both

The long form of the new goal's binder:

```lean
/-- info: ∃ ε, ε > 0 ∧ ε < x : Prop -/
#guard_msgs in
set_option pp.mathlib.binderPredicates false in
#check ∃ ε > 0, ε < x
```

And the missing id. Lean prints `n ∉ Set.range f` as `¬n ∈ Set.range f`:

:::state 32-sets-and-functions/examples/MissingId@m1 both

The ε squeeze rests on {{fact 32-sets-and-functions/examples/EpsSqueeze axioms}}, and the missing id on {{fact 32-sets-and-functions/examples/MissingId axioms}}.

Sources for this section: `demos/PushNotShapes.lean`, `examples/NotSurjective.lean`, `demos/BoundedBinders.lean` and, in the fold below, `demos/ContraposeCost.lean`.

:::deeper
`contrapose!` is a classical move: getting `P → Q` back from `¬Q → ¬P` needs excluded middle ({{lesson 05-06}}). The missing id did not need it. Its goal was already a negation, and a negation is proved by assuming the opposite and reaching a clash ({{lesson 05-03}}). Proved both ways:

```lean
/--
info: 'ContraposeCost.by_contrapose' depends on axioms: [propext, Classical.choice, Quot.sound]
-/
#guard_msgs in
#print axioms by_contrapose
```

```lean
theorem by_intro {α : Type} (f : α → ℕ) (n : ℕ) (h : ∀ a, f a ≠ n) : n ∉ Set.range f := by
  rintro ⟨a, ha⟩
  exact h a ha

/-- info: 'ContraposeCost.by_intro' does not depend on any axioms -/
#guard_msgs in
#print axioms by_intro
```

Reach for `contrapose!` when the goal is not a negation, as in the ε squeeze, or when the turned-around statement is easier to read. When the goal starts with `¬`, `intro` or `rintro` is the first move, and it costs no axiom.
:::

:::paper
Every surjection has a right inverse. Let f : α → β be surjective. For each b in β, the set of a with f(a) = b is not empty, because f is surjective. Choose one element from each of these sets, for all b at once, and call the element chosen for b g(b). The axiom of choice says such a choice exists even when no rule describes it. Then g is a function from β to α, and f(g(b)) = b for every b, because g(b) was chosen among the a with f(a) = b.
:::

:::not-proved
`exists_right_inverse` proves that some `g` exists. It gives no algorithm and no particular `g`. A program that needs the inverse must construct one, for example by searching a finite domain, and prove that construction correct. The proof rests on {{fact 32-sets-and-functions/examples/RightInverse axioms}}. The account lookup is a model that no compiled program can call. It assumes that every number is the id of some account in the store, which no finite store satisfies, and `lookup_spec` does not say which of several accounts with one id it returns.
:::

:::from-code
`noncomputable` is like a function with a signature and no body, an `extern` declaration with nothing to link against. The type checker can reason about it: you can prove theorems that mention it. The linker cannot call it, so nothing that runs may depend on it. Lean enforces this when it compiles each definition, long before any program runs.
:::

:::from-math
<!-- lint-allow: number reason=publication years -->
In ZF, set theory without the axiom of choice, the statement "every surjection has a right inverse" is equivalent to the axiom of choice; see Thomas Jech, *The Axiom of Choice* (North-Holland, 1973). Lean states choice as {{name Classical.choice}}: from a proof that a type is nonempty, an element of it. Lean's excluded middle, `Classical.em`, is not an axiom but a theorem proved from choice, `propext` and function extensionality (itself a theorem from `Quot.sound`, {{lesson 32-01}}), by Diaconescu's argument (R. Diaconescu, "Axiom of choice and complementation", Proceedings of the AMS 51, 1975). That is why the classical proofs of chapter 05 list all three standard axioms.
:::

## IN YOUR EDITOR

Open `math/chapters/32-sets-and-functions/examples/RightInverse.lean` and put the cursor at the end of the `choose g hg using hf` line, line {{fact 32-sets-and-functions/examples/RightInverse#s1 line}}. The Infoview shows:

:::state 32-sets-and-functions/examples/RightInverse@s1 after

Move the cursor to the line before and compare: `hf` is in the context there, and `g` and `hg` are not. Then check this lesson's exercises from the repository root:

```sh
./prove check 32-04
```

To check the worked file on its own, run `./prove check math/chapters/32-sets-and-functions/examples/RightInverse.lean`. You should see:

:::expected 32-sets-and-functions/examples/RightInverse

## PRACTICE

**Warm-up** (`32-04-ex1`): the ε squeeze and the missing id are worked for you. Adapt each to a new statement: a real number at least `-ε` for every positive `ε`, and an id that must be in an image `f '' s`. Neither goal is a negation, and both GAPs must use `contrapose!`.

**Core** (`32-04-ex2`): from a blank proof, show that every surjection has a right inverse that is also injective: different points go back to different points.

**Read the proof state** (`32-04-st`, off the clock): a teammate turned a statement around with `contrapose!`, chose a witness with `use`, and got stuck. `use` is a CHOICE: a wrong witness turns a provable goal into one that no tactic can finish. Find the step where that happened, then prove the statement.

:::exercises

## EXPLAIN IT

Open `math/chapters/32-sets-and-functions/NOTES.md` (run `./prove notes 32` first if it does not exist yet) and answer the three prompts under 32-04, about the Core exercise `32-04-ex2`.

Compare your answers with "32-04 check your explanation" in `math/chapters/32-sets-and-functions/HINTS.md`.

## CARDS

```card
id: 32-04-a
q: Why does `def g b := Classical.choose (hf b)` need `noncomputable`, and what can you still do with `g`?
a: A definition is compiled to code, and `Classical.choose` has none. You can still state and prove theorems about `g` (with `Classical.choose_spec`), and those theorems need no keyword; you cannot run `g`.
```

```card
id: 32-04-b
q: Lean refuses a lookup that calls `Classical.choose`: it says it failed to compile the definition, suggests marking it `noncomputable`, and names `Classical.choose` as the reason. An assistant summarises: "Your proof uses an axiom Lean forbids; remove `Classical.choose`." Is the summary accurate?
a: No. Nothing is forbidden: the proofs about the lookup are fine, and `Classical.choice` is one of the standard axioms. The definition only lacks code; mark it `noncomputable`.
```
