---
id: 41-03
title: The three axioms
minutes: 42
track: mastery
branch: mastery
lane: none
for_paths: []
experimental: false
explain: proof
introduces: []
constructs: [propext, Quot.sound, Classical.choice, Quot, Quot.mk, Quot.lift, Quot.ind, Nonempty, Classical.choose, Classical.choose_spec, Quotient.lift₂]
requires: []
lens: both
lab: proof-theater
lab_model: 41-under-the-hood/examples/ChoiceGivesEm#em'
figures: [I37, I117, I4104]
recall: [03-03-a, 05-06-a, 07-04-b]
skills: [evidence]
milestone: 0
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

Three cards come back: what a `sorry` warning does and does not tell you ({{lesson 03-03}}), which of two "assume the opposite" proofs needs a classical axiom ({{lesson 05-06}}), and what goal `funext x` leaves between two functions ({{lesson 07-04}}). All three return today, from the inside. `sorry` gets an exact status in Lean's list of what a proof rests on. The classical axiom gets a name and an exact statement. And `funext`, which you have used as a tactic, gets a footprint: the list of what its own proof rests on.

## COMMIT

Excluded middle, `p ∨ ¬p` for every proposition `p`, is in Lean's library as `Classical.em`. So is `Classical.choice`, a name that picks an element out of a type. Why would a statement about truth be tied to a name that picks elements out of types? This lesson answers that.

An **axiom** is a statement Lean accepts without a proof. Every proof in this course has rested on the kernel and on, at most, a short list of them. This lesson reads the list one name at a time.

```commit
id: a
kind: choice
prompt: Lean's mathematics rests on three standard axioms, the ones the course's grader accepts. Which of these is one of them?
choice: x | `Classical.em`, excluded middle itself. | misc=em-is-axiom
choice: y | `propext`, which makes propositions that imply each other equal. | correct
choice: z | `funext`, which makes functions that agree at every input equal. | misc=funext-is-axiom
choice: w | `sorryAx`, which any finished proof may use. | misc=M7
feedback: x | `Classical.em` has a proof in the library. It is a theorem, and the reveal prints the axioms that proof uses. REASON rebuilds the proof.
feedback: y | Right. `propext` is one of the three; `Quot.sound` and `Classical.choice` are the others.
feedback: z | You have used `funext` since {{lesson 07-04}}, and it feels as basic as an axiom. It is a theorem, proved from a construction Lean has built in, and its own axiom list is shorter than you might expect. REASON prints it.
feedback: w | `sorryAx` is an axiom, but not one anybody agreed to: it is the trace of a `sorry`, and it proves any statement, false ones included. A finished proof never shows it. The M7 callout shows how it travels.
```

The second question is about programs. `Nonempty Nat` is the proposition "`Nat` has at least one element"; a proof `h` of it is a proof, not a number.

```commit
id: b
kind: choice
prompt: `Classical.choice` turns a proof `h : Nonempty α` into an element of `α`. A `def` returns `Classical.choice h` for `h : Nonempty Nat`. What does Lean do?
choice: x | It compiles: classical logic is free inside programs. | misc=M23
choice: y | It refuses: an axiom like choice would make Lean unsound. | misc=axioms-mean-cheating
choice: z | It compiles, and the function returns 0, the default `Nat`. | misc=M23
choice: w | An error: no code can be made for it, and Lean asks for `noncomputable`. | correct
feedback: x | Logic and code are different budgets. A proof may use choice, and Lean records it in the axiom list. A program has to run, and choice comes with no recipe for finding the element.
feedback: y | Choice is one of the three standard axioms, and Mathlib's real numbers rest on it; no contradiction from it is known. Lean accepts the definition as a definition. What it refuses is to compile it.
feedback: z | The axiom gives back some element, and says nothing about which. If Lean picked 0, the axiom would have a recipe, and it has none: there is no code to run at all.
feedback: w | Right. Lean has no code for an axiom, so a `def` whose value comes from one cannot run. Marked `noncomputable`, the definition is accepted, and only proofs can use it.
```

## LAB

The lab steps through Lean's version of the answer: excluded middle from choice. It is the proof REASON explains, line by line.

:::lab proof-theater model=41-under-the-hood/examples/ChoiceGivesEm#em' caption="What you're looking at: excluded middle proved from choice, one tactic at a time. Watch where Classical.choose, funext and propext appear; each is where an axiom enters."
At each step, say which of the three axioms the step brings in, if any. Three steps are worth a stop: the `have hu` line, which writes `Classical.choose`; `funext x`; and `apply propext`. The rest is case analysis you have done since chapter 05.
:::

:::reveal a
`propext`. Lean's mathematics rests on `propext`, `Quot.sound` and `Classical.choice` (figure I37 in REASON). `Classical.em` and `funext` are theorems, and REASON proves both from the three. Here is what `Classical.em` rests on (`demos/EmHook.lean`):

```lean
/-- info: 'Classical.em' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms Classical.em
```

`sorryAx` is the axiom behind every `sorry`, and it is never part of a finished proof.
:::

:::misconception M7 src=chapters/41-under-the-hood/demos/SorryIsAnAxiom.lean
`sorry` is not a harmless placeholder, and a finished-looking theorem can still rest on one. `SorryIsAnAxiom.lean` leaves a helper as `sorry` and builds `main` on it. Lean warns once, at the helper. `main` has no `sorry` in its text and gets no warning, yet its axiom list carries the hole:

```lean
/-- info: 'SorryIsAnAxiom.main' depends on axioms: [sorryAx] -/
#guard_msgs in
#print axioms main
```

`sorryAx` proves every statement, so a theorem that reaches it is unproved. Read the axiom list, not the warnings.
:::

:::reveal b
An error. The read-the-error block in REASON shows Lean's message, which names `Classical.choice` and asks for `noncomputable`. The definition is not refused because choice is wrong. It is refused because there is nothing to run.
:::

:::misconception M23 src=chapters/41-under-the-hood/demos/ChoiceNoCode.lean
In a proof, classical logic costs a line in the axiom list; in a program, it costs the code. Choice hands back an element of a type with no way to compute it, so a definition that uses it gets no code: Lean asks for `noncomputable`, and only proofs may use the result. {{lesson 05-06}} showed the proof side: excluded middle is allowed, and the axiom list records it.
:::

## REASON

### What an axiom is

A theorem is a name, a statement and a proof, which the kernel checks against the statement. An axiom is a name and a statement with no proof, and the kernel trusts it. Here are the three, as Lean prints them (`demos/AxiomPrints.lean`):

```lean
/-- info: axiom propext : ∀ {a b : Prop}, (a ↔ b) → a = b -/
#guard_msgs in
#print propext

/--
info: axiom Quot.sound.{u} : ∀ {α : Sort u} {r : α → α → Prop} {a b : α}, r a b → Quot.mk r a = Quot.mk r b
-/
#guard_msgs in
#print Quot.sound

/-- info: axiom Classical.choice.{u} : {α : Sort u} → Nonempty α → α -/
#guard_msgs in
#print Classical.choice
```

Read them aloud. {{name propext}}: propositions that imply each other are equal. {{name Quot.sound}}: in a quotient, related elements become equal. {{name Classical.choice}}: from a proof that a type has an element, an element. `.{u}` means "at every universe `u`" ({{lesson 41-01}}).

Two kinds of thing are taken without proof. The **rules of the type theory** are built into the kernel: how functions apply, what a recursor computes ({{lesson 41-02}}), the quotient primitives below, and the equality of two proofs of one proposition ({{lesson 41-04}}); `#print axioms` never lists them. **Axioms** are named constants with a statement and no proof, like the three above; `#print axioms` lists every one a proof reaches.

`#print axioms` follows a theorem through every lemma and definition it uses and lists the axioms it reaches: the theorem's **footprint**:

:::figure I37 caption="What you're looking at: the layers a theorem rests on, from its hypotheses down to the kernel. The axioms of the definitions and library proofs it uses show up in its axiom list, the layer #print axioms reports." misread="no axioms means no assumptions at all"

If you picked "choice would make Lean unsound", you read every axiom as a warning sign. The three are the agreed base, the counterparts of what set theory with choice assumes, and the grader accepts them. The warning signs are `sorryAx`, an axiom a file declares, and `native_decide`'s per-proof axiom ({{lesson 12-05}}).

### `propext`: equivalent propositions are equal

Equality has one rule of use: if `x = y`, anything true of `x` is true of `y`. That rule is `rw` ({{lesson 07-02}}), and it works inside any context, even one you know nothing about. An equivalence `a ↔ b` has no such rule of its own; it moves a fact only through connectives you open up and prove by hand. `propext` closes the gap by turning `↔` into `=`.

Hand `rw` an `↔` and it makes that turn for you. In `examples/RestateByIff.lean`, before `rw [← e]`:

:::state 41-under-the-hood/examples/RestateByIff@w1 before

and after it:

:::state 41-under-the-hood/examples/RestateByIff@w1 after

The rewrite went through `P`, a property nothing is known about. The file never writes `propext`, yet its footprint is {{fact 41-under-the-hood/examples/RestateByIff axioms}}: `rw` used it to turn the `↔` into an equation. `simp` often lists it for the same reason.

### Quotients, and `Quot.sound`

A quotient glues values together: {{lesson 41-00}} or {{lesson 32-05}}, whichever your path took, built a new type with one value per class of a relation. The kernel has four quotient constants built in, `Quot`, `Quot.mk`, `Quot.lift` and `Quot.ind`, and Lean prints them as primitives, not axioms:

```lean
/--
info: Quotient primitive Quot.lift.{u, v} : {α : Sort u} →
  {r : α → α → Prop} → {β : Sort v} → (f : α → β) → (∀ (a b : α), r a b → f a = f b) → Quot r → β
-/
#guard_msgs in
#print Quot.lift
```

`Quot r` is the quotient by any relation `r`, and `Quot.mk r a` is the class of `a`. `Quot.lift f h` turns a function `f` that respects `r` (`h`) into a function on classes, and on the class of `a` the kernel computes it as `f a`, which `rfl` proves with no axiom:

```lean
/-- `Quot.lift` computes on `Quot.mk`: the kernel's rule for quotients. -/
theorem lift_mk (f : Nat → Nat) (h : ∀ a b : Nat, a % 5 = b % 5 → f a = f b) :
    Quot.lift f h (Quot.mk (fun a b : Nat => a % 5 = b % 5) 7) = f 7 := rfl

/-- info: 'AxiomPrints.lift_mk' does not depend on any axioms -/
#guard_msgs in
#print axioms lift_mk
```

What the primitives cannot do is make two classes equal; `Quot.sound` adds that step. `Quotient`, which you used, is `Quot` with a `Setoid`, and `Quotient.sound` is proved from `Quot.sound`.

A function of two classes must respect both arguments: `a₁ ≈ a₂` and `b₁ ≈ b₂` give `f a₁ b₁ = f a₂ b₂`. `Quotient.lift₂`, the two-argument lift ({{lesson 41-00}} or {{lesson 32-05}} showed one argument), takes `f` and that proof (`demos/QuotientCards.lean`; `≈` is read "is related to", typed `\approx`):

```lean
/--
info: @Quotient.lift₂ : {α : Sort u_1} →
  {β : Sort u_2} →
    {φ : Sort u_3} →
      {s₁ : Setoid α} →
        {s₂ : Setoid β} →
          (f : α → β → φ) →
            (∀ (a₁ : α) (b₁ : β) (a₂ : α) (b₂ : β), a₁ ≈ a₂ → b₁ ≈ b₂ → f a₁ b₁ = f a₂ b₂) →
              Quotient s₁ → Quotient s₂ → φ
-/
#guard_msgs in
#check @Quotient.lift₂
```

In `examples/BucketProofs.lean`, `add5` adds classes modulo 5: one member of each, then the class of the sum. After `intro`, its obligation reads:

:::state 41-under-the-hood/examples/BucketProofs@p1 after

`apply Quotient.sound` turns it into `a₁ + b₁ ≈ a₂ + b₂`; two `have` lines and `omega` finish.

:::fold Write something before opening: for multiplication of classes modulo 5, what would the obligation ask?
From `a₁ ≈ a₂` and `b₁ ≈ b₂`, that the classes of `a₁ * b₁` and `a₂ * b₂` are equal: in remainders, `a₁ % 5 = a₂ % 5` and `b₁ % 5 = b₂ % 5` give `(a₁ * b₁) % 5 = (a₂ * b₂) % 5`. It is true, and a step harder than addition, since `omega` does not multiply two unknowns.
:::

The integers are the standard example, and the gate builds them. A pair `(a, b)` of natural numbers stands for the integer `a − b`, which `Nat`'s subtraction cannot compute: it stops at 0, so `1 - 4` and `0 - 0` are both 0, although `(1, 4)` should stand for −3 and `(0, 0)` for 0. So the relation that says when two pairs stand for the same integer has to compare them without subtracting; writing it down is the gate's first step.

:::figure I117 caption="What you're looking at: pairs (a, b) of natural numbers as dots; each diagonal joins the pairs with the same a − b and is one class, labelled by the integer it stands for." misread="a quotient forgets nothing"

The quotient keeps the difference, not the pair.

`Quotient.exact`, which turns equal classes back into related elements, is proved from these pieces too, and its footprint is `propext` ({{lesson 41-00}} or {{lesson 32-05}}, whichever your path took, met it).

:::fold Write something before opening: how could `Quotient.exact` be proved?
Given `Quotient.mk s a = Quotient.mk s b`, it must produce `a ≈ b`. Lift the function `fun x => a ≈ x`, which returns a proposition for each member, to the quotient. The obligation of that lift says that related members `x` and `y` give equal propositions: `(a ≈ x) = (a ≈ y)`. By symmetry and transitivity the two propositions imply each other, and turning "imply each other" into "equal" is exactly `propext`. On the class of `a` the lifted function gives `a ≈ a`, which holds; the hypothesis says the class of `a` is the class of `b`, so on it the function also gives `a ≈ b`, which therefore holds.
:::

**`funext` from quotients.** Two functions that agree at every input are equal: that is function extensionality, and Lean proves it as a theorem, not an axiom. Its footprint (`demos/FunextFromQuot.lean`):

```lean
/-- info: 'funext' depends on axioms: [Quot.sound] -/
#guard_msgs in
#print axioms funext
```

:::fold Write something before opening: how could a quotient prove that two functions are equal?
Take the quotient of all functions by "agree at every input". Applying a class to an input `x` is well defined, because related functions give the same value at `x`: that is a `Quot.lift`. If `f` and `g` agree everywhere, `Quot.sound` makes their classes equal, so "the class of `f`, applied" equals "the class of `g`, applied". By the kernel's rule for `Quot.lift`, the first is `f` itself and the second is `g`. Lean prints its proof (`demos/FunextFromQuot.lean`):

```lean
/--
info: theorem funext.{u, v} : ∀ {α : Sort u} {β : α → Sort v} {f g : (x : α) → β x}, (∀ (x : α), f x = g x) → f = g :=
fun {α} {β} {f g} h =>
  let eqv := fun f g => ∀ (x : α), f x = g x;
  let extfunApp := fun f x => f.liftOn (fun f => f x) fun x_1 x_2 h => h x;
  congrArg extfunApp (Quot.sound h)
-/
#guard_msgs in
#print funext
```

`liftOn` is `Quot.lift` with the class written first; `congrArg` applies one function to both sides of an equation.
:::

### Two rules that move a fact

Both extensionality principles let a fact cross from one thing to another through any property `P` at all (`demos/SwapAnywhere.lean`).

:::two-handed math name="the restatement rule"
A statement and an equivalent restatement can stand in for each other anywhere. Here `a ∧ b` and `b ∧ a`:

```lean
/-- The restatement rule: equivalent propositions can be swapped inside any property. -/
theorem restate (P : Prop → Prop) (a b : Prop) (h : P (a ∧ b)) : P (b ∧ a) := by
  have e : (a ∧ b) = (b ∧ a) := by
    apply propext
    constructor
    · intro hab
      exact ⟨hab.2, hab.1⟩
    · intro hba
      exact ⟨hba.2, hba.1⟩
  rw [← e]
  exact h
```

The equivalence is the familiar proof; `apply propext` turns it into an equation, and `rw` carries `h` across. Footprint:

```lean
/-- info: 'SwapAnywhere.restate' depends on axioms: [propext] -/
#guard_msgs in
#print axioms restate
```
:::

:::two-handed code name="the refactor rule"
Two implementations that agree at every input can stand in for each other anywhere. Here `2 * n` and `n + n`:

```lean
/-- The refactor rule: two implementations that agree at every input can be swapped inside any
property. -/
theorem refactor (P : (Nat → Nat) → Prop) (h : P (fun n => 2 * n)) : P (fun n => n + n) := by
  have e : (fun n : Nat => 2 * n) = (fun n => n + n) := by
    funext n
    omega
  rw [← e]
  exact h
```

`funext n` reduces an equation of functions to one input, `omega` does the arithmetic, and `rw` carries `h` across. Footprint:

```lean
/-- info: 'SwapAnywhere.refactor' depends on axioms: [propext, Quot.sound] -/
#guard_msgs in
#print axioms refactor
```

`funext` alone brings `Quot.sound`, as its own list showed. The arithmetic can bring axioms too, so a footprint names the axioms a proof reaches, not the steps that reached them.
:::

Without them you could prove "agree at every input" and still be stuck: only an equation lets `rw` carry a fact through a `P` you cannot open.

### `Classical.choice`: data from a proof

`Nonempty α` is a proposition, "`α` has an element", whose proof carries no element you can get back. `Classical.choice` returns one anyway, a step from proof to data that nothing computes, so a program that uses it gets no code:

:::read-the-error 41-under-the-hood/demos/ChoiceNoCode
- Lean underlines the name `someNat` on line {{fact 41-under-the-hood/demos/ChoiceNoCode first_error_line}}: the whole definition is refused, as `sizeRec` was in {{lesson 41-02}}, and the message names `Classical.choice` as the part it cannot compile.
- "not supported by code generator": after checking a definition, Lean compiles it so `#eval` and programs can run it. An axiom has no definition, so there is nothing to compile.
- The cause is the meaning of choice: it promises an element and gives no way to find one. The type checker accepted the definition.
- The fix is the one Lean suggests: `noncomputable def someNat …`. Proofs may then use it; programs may not.
:::

The library wraps choice for the common case, a predicate with a witness (`demos/Diaconescu.lean`):

```lean
/-- info: Classical.choose.{u} {α : Sort u} {p : α → Prop} (h : ∃ x, p x) : α -/
#guard_msgs in
#check Classical.choose

/-- info: Classical.choose_spec.{u} {α : Sort u} {p : α → Prop} (h : ∃ x, p x) : p (Classical.choose h) -/
#guard_msgs in
#check Classical.choose_spec
```

`Classical.choose h` is some `x` with `p x`, and `Classical.choose_spec h` says so; nothing else is known about the pick. It depends only on the predicate and the proof `h`, so equal predicates give equal picks. The lab's file proves that as `choose_congr`:

```lean
/-- Choice looks only at the predicate: equal predicates get equal picks. -/
theorem choose_congr {α : Type} (P Q : α → Prop) (hPQ : P = Q) (hP : ∃ x, P x)
    (hQ : ∃ x, Q x) : Classical.choose hP = Classical.choose hQ := by
  cases hPQ
  rfl
```

`cases hPQ` replaces `Q` by `P`, so both sides apply `Classical.choose` to one predicate, with two proofs `hP` and `hQ` of one proposition. `rfl` accepts that because Lean treats any two proofs of the same proposition as equal ({{lesson 41-04}} names that rule).

### Diaconescu's argument

Now the chapter's question. Fix any proposition `p`. Consider two predicates on propositions:

- `U x`: "`x = True`, or `p`". It holds at `True`.
- `V x`: "`x = False`, or `p`". It holds at `False`.

Both have a witness, so choice picks `u` for `U` and `v` for `V`. After the lab's `have hu` line, the pick is a term:

:::state 41-under-the-hood/examples/ChoiceGivesEm@c1 after

If `p` holds, both predicates hold at every `x`, so they are the same predicate and the picks agree. "Same predicate" is where the other two axioms enter. After `apply choose_congr` the goal is an equation between functions, {{goals 41-under-the-hood/examples/ChoiceGivesEm@m3}}. `funext x` reduces it to one input, {{goals 41-under-the-hood/examples/ChoiceGivesEm@f1}}, and `apply propext` turns that equation of propositions into {{goals 41-under-the-hood/examples/ChoiceGivesEm@p1}}, which `p` settles both ways.

:::figure I4104 caption="What you're looking at: the two predicates, the two picks choice makes, why the picks agree when p holds, and the case split that ends in p ∨ ¬p." misread="choice alone gives excluded middle"

Then split on what choice promised. If either promise gives `p`, answer `p`. Otherwise `u = True` and `v = False`, and if `p` held, the picks would agree. After `rw [hu, hv] at h`:

:::state 41-under-the-hood/examples/ChoiceGivesEm@k6 after

`True = False` is false, so `p` does not hold: the answer is `¬p`.

:::paper
Let p be any proposition. The predicate U (x is True, or p) holds of True, and V (x is False, or p) holds of False, so choice picks u with U u and v with V v. Suppose p holds. Then U and V hold of every x, so by function and propositional extensionality U = V, and since choice depends only on the predicate, u = v. Now use what choice promised. If U u holds because p holds, or V v holds because p holds, then p holds. Otherwise u = True and v = False. If p held, we would have u = v, that is True = False, which is false. So p does not hold. In every case, p or not p.
:::

The argument is Radu Diaconescu's (1975; the deeper fold on excluded middle gives the source), and Lean's library proves `Classical.em` this way ([Theorem Proving in Lean 4, "Axioms and Computation"](https://lean-lang.org/theorem_proving_in_lean4/Axioms-and-Computation/)). The same proof, pinned in `demos/Diaconescu.lean`, uses all three:

```lean
/-- info: 'Diaconescu.em'' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms em'
```

This proof also needs `funext` and `propext`: without them, "the predicates agree at every input" never becomes "the predicates are equal", and the step that makes the picks agree has nothing to stand on.

### Footprints: constructive and classical

Gate 41's audit sorts footprints into six kinds: **none** (an empty list); **constructive** (within `propext` and `Quot.sound`); **classical** (`Classical.choice` present); **sorry** (`sorryAx`); **declared** (an axiom the file declares); **compiler** (`native_decide`'s per-proof axiom, {{lesson 12-05}}). `demos/Footprints.lean` has a theorem of each kind but `sorry` and compiler:

```lean
/-- An axiom declared in this file: Lean accepts it without proof. -/
axiom fastPath : ∀ n : Nat, n * 0 = 0

theorem by_rfl (n : Nat) : n + 0 = n := rfl

theorem by_simp (n : Nat) : 0 + n = n := by simp

theorem by_funext : (fun n : Nat => n + 0) = (fun n => n) := funext (fun _ => rfl)

theorem by_em (p : Prop) : p ∨ ¬p := Classical.em p

theorem by_decide : ∀ n : Nat, n < 5 → n * n < 25 := by decide

theorem by_declared (n : Nat) : n * 0 = 0 := fastPath n
```

:::built-but 41-under-the-hood/demos/Footprints prompt="The file builds with no error and no warning, and every theorem in it looks finished. One of them rests on a statement nobody proved. Which one, and what does only the axiom list show about it?"
`by_declared` rests on `fastPath`, which the file declared with `axiom`: accepted without proof, and nothing warned. This one is true, but the same line could declare a false statement as quietly. Only the axiom list names it, and the grader refuses any axiom outside the standard three.
:::

:::fold Write something before opening: write a kind next to each theorem, then compare
`./prove axioms` prints one line per declaration, with the course's verdict against the standard allow-list:

{{output 41-under-the-hood/demos/Footprints.axioms}}
:::

:::fold Write something before opening: can a definition, not only a theorem, carry a footprint?
A definition can carry axioms too. A definition by **well-founded recursion** is accepted because a measure, a number computed from the arguments, shrinks at every call, not because each call takes a constructor apart. You wrote one: `gcdSub`, which subtracts the smaller number from the larger until one is 0, if your path took {{lesson 09-03}}, or `euclid`, which replaces `a, b` by `b` and the remainder of `a` on division by `b`, if your path took {{lesson 33-02}}. On this toolchain such a definition has a footprint of its own, and a structurally recursive version with a fuel argument has none (`demos/WellFoundedAxioms.lean` holds all three):

```lean
/-- info: 'WellFoundedAxioms.gcdSub' depends on axioms: [propext, Quot.sound] -/
#guard_msgs in
#print axioms gcdSub
```

```lean
/-- info: 'WellFoundedAxioms.euclid' depends on axioms: [propext, Quot.sound] -/
#guard_msgs in
#print axioms euclid
```

```lean
/-- info: 'WellFoundedAxioms.gcdFuel' does not depend on any axioms -/
#guard_msgs in
#print axioms gcdFuel
```

Every theorem about `gcdSub` or `euclid` inherits that list. This fact is version-scoped: other releases may differ ([Lean release notes](https://lean-lang.org/doc/reference/latest/releases/)).
:::

:::not-proved
`em'` is proved for every proposition, but only from the three axioms: {{fact 41-under-the-hood/examples/ChoiceGivesEm axioms}}. A reader who rejects excluded middle, as constructive mathematicians do, must by this argument reject choice, or one of propositional and function extensionality, and the footprint is how you tell which theorems that touches. Nothing here shows that the three axioms are consistent together, and Lean cannot prove its own consistency (Gödel's second incompleteness theorem); that is a theorem about Lean's type theory, proved outside it (the deeper fold). The kernel, which checks every step and trusts the axioms, stays part of the trusted base.
:::

:::deeper
Why trust the three axioms together? Mario Carneiro's master's thesis, [The Type Theory of Lean](https://github.com/digama0/lean-type-theory/releases/download/v1.0/main.pdf) (Carnegie Mellon University, April 2019; read on 2026-12-08), writes out Lean's type theory with propositional extensionality, quotient types and the axiom of choice, and builds a model of it in set theory. Its abstract states the result:

> we prove unique typing of the definitional equality, and use this to construct the expected set-theoretic model, from which we derive consistency of Lean relative to ZFC + {there are n inaccessible cardinals | n < ω} (a relatively weak large cardinal assumption).

The abstract also records limits: "type checking is undecidable, and the type checking as implemented by the Lean theorem prover is a decidable non-transitive underapproximation of the typing judgment". The thesis was written before Lean 4, so it describes the type theory as Lean 3 had it; the three axioms it models are the ones this lesson prints, and no published result of the same kind covers Lean 4's kernel as of {{date build}}.
:::

:::from-math
**The real footprint.** Over the natural numbers, `2 + 2 = 4` by `rfl` uses no axiom and `norm_num` uses `propext`. Over the real numbers, the same `norm_num` proof lists all three (`math/chapters/41-under-the-hood/demos/RealFootprint.lean`):

```lean src=math/chapters/41-under-the-hood/demos/RealFootprint.lean
/-- info: 'RealFootprint.four_real' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms four_real
```

`four_real` says nothing about order or division: it is about addition and numerals on ℝ. Those already rest on choice, because Mathlib's ℝ does, from its construction up: a fact about how Mathlib builds ℝ, with classically written proofs inside its definitions, not about the real numbers, which can be built constructively. Mathlib builds ℝ from Cauchy sequences of rationals: the type of Cauchy sequences, `CauSeq`, stays constructive, but the completion that identifies sequences with the same limit, `CauSeq.Completion.Cauchy`, already lists `Classical.choice`, and so do the addition and the ring structure defined on top of it:

```lean src=math/chapters/41-under-the-hood/demos/RealFootprint.lean
/-- info: 'CauSeq' depends on axioms: [propext, Quot.sound] -/
#guard_msgs in
#print axioms CauSeq

/-- info: 'CauSeq.Completion.Cauchy' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms CauSeq.Completion.Cauchy

/-- info: 'Real.instAdd' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms Real.instAdd

/-- info: 'Real.commRing' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms Real.commRing
```

The order, `Real.linearOrder`, and the field structure, `Real.instField`, show the same list (the demo prints both): they are further examples, not the cause. Any proof about Mathlib's real numbers, even one as small as `four_real`, reaches choice through Mathlib's ℝ itself.

That is agreed, not a defect: Mathlib does the classical analysis you learned, in which every real number is either zero or not, and the footprint says so openly.
:::

:::deeper Excluded middle, choice and the quotient's universal property
**Where excluded middle lives.** In ZFC, excluded middle is part of the logic, and choice is a separate axiom about sets. Lean's base logic is intuitionistic: `p ∨ ¬p` is not a rule, and the argument above derives it, as Diaconescu showed for toposes ("Axiom of choice and complementation", *Proceedings of the American Mathematical Society* 51, 1975) and Goodman and Myhill for constructive set theory ("Choice implies excluded middle", *Zeitschrift für mathematische Logik und Grundlagen der Mathematik* 24, 1978). `Classical.choice` works as a global choice operator, Hilbert's ε (Bourbaki's τ): `Classical.choose` picks a witness, `Classical.choose_spec` says it is one. With excluded middle, `propext` makes `Prop` two truth values: every proposition equals `True` or `False`.

**The quotient's universal property.** For the quotient `Quot r` and the map `Quot.mk r`: every function `f` that respects `r` factors through it, as `Quot.lift f h` (existence); the factor computes, `Quot.lift f h (Quot.mk r a)` reducing to `f a` (the commuting triangle, `lift_mk` above); and two functions out of the quotient that agree on every class `Quot.mk r a` are equal, by `Quot.ind` and `funext` (uniqueness). Lean makes quotients primitive because the set-theoretic construction, classes as predicates `α → Prop`, needs `propext` and `funext` to make equal classes equal, and a function on such classes does not compute.
:::

:::from-code
`Classical.choice` is like a function `unsafeGet : Nonempty α → α` in a language whose type checker accepts its signature but which ships no implementation. Proofs may call it, since a proof is never run. `noncomputable` is the marker that keeps it out of anything compiled, the way a linker refuses a symbol with no body.
:::

## IN YOUR EDITOR

Open `chapters/41-under-the-hood/examples/ChoiceGivesEm.lean` and put the cursor at the end of line {{fact 41-under-the-hood/examples/ChoiceGivesEm#f1 line}}, the `funext x` line. The Infoview shows:

:::state 41-under-the-hood/examples/ChoiceGivesEm@f1 after

Move to the next line, `apply propext`, and watch `=` become `↔`. Then list the footprint of every theorem in the file, and check this lesson's exercises, from the repository root:

```sh
./prove axioms chapters/41-under-the-hood/examples/ChoiceGivesEm.lean
./prove check 41-03
```

To check the worked file on its own, run `./prove check chapters/41-under-the-hood/examples/ChoiceGivesEm.lean`. You should see:

:::expected 41-under-the-hood/examples/ChoiceGivesEm

## PRACTICE

**Warm-up** (`41-03-ex1`): three blank proofs under the constructive allow-list: excluded middle cannot be refuted, the restatement rule for `∨`, and the refactor rule for a counter step. Predict each footprint first.

**Core, code** (`41-03-ex2`): a loop with a running total equals its specification as a function, and every property of the specification moves to the loop.

**Core, math** (`41-03-ex2m`): two definitions of the even numbers are one predicate, and every statement about the set moves across.

Do either Core variant; both count.

**Stretch, math lens, Mathlib** (`41-03-ex4m`, off the clock, for the mathematics path): addition on the integers modulo 3, a function of two classes written with `Quotient.lift₂` as `add5` was, then associativity for every three classes. It is the place to practise a two-argument lift before Gate 41. It lives in the math package, `math/chapters/41-under-the-hood/exercises/03-ex4m-sums-of-classes/`.

**Stretch** (`41-03-ex3`, off the clock): Diaconescu's argument in two pieces, written by you from the paper proof.

**Read the proof state** (`41-03-st`, off the clock): a teammate's proof splits on a flag and picks up `Classical.choice`. Find the step, then prove the statement again with no choice.

:::exercises

## EXPLAIN IT

Open `chapters/41-under-the-hood/NOTES.md` (run `./prove notes 41` first if it does not exist yet) and answer the three prompts under 41-03, about the Core exercise you did (`41-03-ex2` or `41-03-ex2m`).

Compare your answers with "41-03 check your explanation" in `chapters/41-under-the-hood/HINTS.md`.

## CARDS

```card
id: 41-03-a
q: Is function extensionality one of Lean's axioms? What does `#print axioms funext` list?
a: No, it is a theorem in Lean's library. Its footprint is the quotient axiom `Quot.sound` alone (pinned in `demos/FunextFromQuot.lean`): the proof goes through a quotient, and no axiom of its own is needed.
```

```card
id: 41-03-b
q: Why does a `def` that uses `Classical.choice` need `noncomputable`?
a: Choice turns a proof that a type has an element into an element, with no recipe for finding it. An axiom has no definition, so the code generator has nothing to compile and refuses the `def` (`demos/ChoiceNoCode.lean`). Marked `noncomputable`, it is accepted, and only proofs may use it.
```
