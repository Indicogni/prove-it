---
id: 20-02
title: "`==` versus `=` in proofs: `BEq`, `LawfulBEq`, `DecidableEq`"
minutes: 38
track: core
branch: software
lane: none
for_paths: []
experimental: false
explain: proof
introduces: []
constructs: [LawfulBEq, LawfulBEq.eq_of_beq, ReflBEq, ReflBEq.rfl, List.contains, List.elem, List.mem_of_elem_eq_true, List.contains_iff_mem, List.contains_iff_exists_mem_beq, instBEqOfDecidableEq, instLawfulBEq, Float, beq_iff_eq, List.mem_cons_self, List.mem_cons_of_mem]
requires: []
lens: both
lab: tactic-predictor
lab_model: 20-programs-that-do-things/demos/AllowListMoves
figures: [I156, I2021]
recall: [02-05-a, 03-01-a, 10-02-b]
skills: [evidence, intent]
milestone: 0
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

Three cards come back: what `deriving Repr, BEq` gives a type ({{lesson 02-05}}), the difference between a `Bool` that computes and a statement that is proved ({{lesson 03-01}}), and what a `Decidable` instance carries ({{lesson 10-02}}). The first is today's starting point. `deriving BEq` gave your types `==`, and you have used it in tests ever since. This lesson asks what a proof may assume about that `==`.

## COMMIT

The web service has admin endpoints (the requests only administrators may make), such as the one that replaces the service's secret credentials. They let a request through only when the caller's user id is on an **allow-list**, a list of the ids that may call them. The check is a `Bool`: `contains` walks the list and compares each id with `u` using `==`. As in {{lesson 03-01}}, `==` is read "test-equals" (or "beq", after its class) and `=` is read "equals"; `u ∈ allow` is read "u is in allow".

A security review wants the check as a statement: if `isAllowed` says yes, the id is on the list. Here is the attempt, from `demos/DerivedBEqOnly.lean`:

```lean
structure UserId where
  n : Nat
  deriving BEq, Repr

def isAllowed (allow : List UserId) (u : UserId) : Bool :=
  allow.contains u

/-- info: true -/
#guard_msgs in
#eval isAllowed [⟨7⟩, ⟨12⟩] ⟨12⟩

theorem allowed_mem (allow : List UserId) (u : UserId) (h : isAllowed allow u = true) :
    u ∈ allow :=
  List.mem_of_elem_eq_true h
```

The proof is one library lemma. `isAllowed allow u` is `allow.contains u`, and `contains` is defined through {{name List.elem}}, read "is an element of, by `==`" (`demos/BeqCards.lean`):

```lean
/--
info: @[reducible] def List.contains.{u} : {α : Type u} → [BEq α] → List α → α → Bool :=
fun {α} [BEq α] as a => List.elem a as
-/
#guard_msgs in
#print List.contains
```

So `allow.contains u` is `List.elem u allow`, which is what the lemma takes. Its card:

```lean
/--
info: List.mem_of_elem_eq_true.{u} {α : Type u} [BEq α] [LawfulBEq α] {a : α} {as : List α} :
  List.elem a as = true → a ∈ as
-/
#guard_msgs (whitespace := lax) in
#check List.mem_of_elem_eq_true
```

Square brackets are instance-implicit arguments ({{lesson 02-05}}): Lean fills them by instance search. This lemma asks for two, `BEq α` and `LawfulBEq α`. You have not met the class {{name LawfulBEq}}; its name is all the question needs.

```commit
id: a
kind: choice
prompt: The lemma asks for `BEq UserId` and `LawfulBEq UserId`; `UserId` says `deriving BEq`. What does Lean do with `allowed_mem`?
choice: x | It accepts it: `deriving BEq` makes `==` agree with `=`, which is what the lemma needs. | misc=M92
choice: y | It refuses it: nothing promises that the derived `==` agrees with `=`. | correct
choice: z | It refuses it: `isAllowed` returns a `Bool` and `u ∈ allow` is a statement, so no lemma can connect them. | misc=M4
choice: w | It accepts it: Lean derives a `LawfulBEq` instance whenever it derives `BEq`. | misc=derived-beq-lawful
feedback: x | `deriving BEq` writes a function that compares the fields. It computes the right answer for `UserId`, but it is a function; nothing in it is a statement about `=` that a proof could use.
feedback: y | Right. Instance search finds `BEq UserId` and no `LawfulBEq UserId`, so the lemma cannot be applied. REASON reads Lean's message and the one-word fix.
feedback: z | A lemma can connect a `Bool` to a statement: the statement `isAllowed allow u = true` says the `Bool` came out `true`, and lemmas like this one turn it into another statement. The refusal is about the second bracket, not about `Bool` versus `Prop`.
feedback: w | `deriving` writes only the classes you name, and `LawfulBEq` is not among them here. Instance search finds no `LawfulBEq UserId`; the LAB shows Lean's message.
```

Many service metrics are floating-point numbers, {{name Float}} in Lean: a request's latency (how long the service took to answer it), for example. **IEEE 754** is the standard for floating-point arithmetic that most hardware follows. It reserves special values called **NaN**, "not a number", for results that have no numeric answer, such as zero divided by zero. A latency report that averages an empty batch divides zero by zero. From `demos/FloatEquality.lean`:

```lean
def nan : Float := 0.0 / 0.0
```

```commit
id: b
kind: choice
prompt: A monitoring program compares a latency with itself using `==`. What does `#eval nan == nan` print?
choice: x | `true`: every value is `==` to itself. | misc=beq-always-reflexive
choice: y | `false`: this `==` is the IEEE 754 comparison, and it can disagree with `=`. | correct
choice: z | `true`, but `decide (nan = nan)` is `false`, because NaN is not equal to anything. | misc=beq-eq-swapped
feedback: x | Every `UserId` you try is `==` to itself, so the habit is natural. `Float`'s `==` follows IEEE 754, which says a NaN compares unequal to everything, itself included.
feedback: y | Right. `Float`'s `==` follows IEEE 754, where a NaN is not `==` to itself. The reveal shows that `=` disagrees.
feedback: z | You have `==` and `=` the other way round. `==` is the IEEE 754 test, and it says `false`; `=` is equality of values in Lean's logic, and one NaN value is equal to itself.
```

## LAB

The lab runs commit a as a proof. `demos/AllowListMoves.lean` states the allow-list theorem twice, word for word: once for `DerivedId`, which derives `BEq`, and once for `DecidedId`, which derives `DecidableEq`, a class from {{lesson 10-02}}. `isAllowed` there works for any key type with `==`.

:::lab tactic-predictor model=20-programs-that-do-things/demos/AllowListMoves caption="What you're looking at: the same allow-list goal for two key types, one deriving BEq and one deriving DecidableEq, with the same five first moves. Lean ran each move on each goal."
Start with the key type that derives `BEq`. For each move, predict: does it close the goal or fail? Then switch to `DecidableEq` and predict again before you look.
:::

:::reveal a
Lean refuses it. On the `BEq` key type, no move closes the goal. The two moves that use a lemma from membership tests to membership, {{name List.mem_of_elem_eq_true}} and {{name List.contains_iff_mem}}, fail, and the message names the missing instance: `LawfulBEq`. On the `DecidableEq` key type, `exact List.mem_of_elem_eq_true h` and `simpa [isAllowed] using h` close the goal in one line, and the `rw` turns `h` into `u ∈ allow`, the goal itself, so `exact h` would finish. The statement and the moves are the same; only the deriving clause differs. The last move, `simp` with {{name List.contains_iff_exists_mem_beq}}, rewrites `h` on both sides and closes neither goal: on the `BEq` side `h` becomes "some element of `allow` is `==` to `u`", which is all that a function with no promise tells you.
:::

The check of commit a's file shows the refusal:

:::expected 20-programs-that-do-things/demos/DerivedBEqOnly

:::reveal b
`false`. All four comparisons of `demos/FloatEquality.lean`:

```lean
def nan : Float := 0.0 / 0.0

/-- info: false -/
#guard_msgs in
#eval nan == nan

/-- info: true -/
#guard_msgs in
#eval decide (nan = nan)

/-- info: true -/
#guard_msgs in
#eval (0.0 : Float) == (-0.0 : Float)

/-- info: false -/
#guard_msgs in
#eval decide ((0.0 : Float) = (-0.0 : Float))
```

`==` and `=` disagree on `Float` in both directions. NaN is not `==` to itself, yet it is equal to itself. `0.0` and `-0.0`, zero with a minus sign, are `==` (IEEE 754 says so), yet they are two different values.
:::

## REASON

### A function, not a promise

:::misconception M92 src=chapters/20-programs-that-do-things/demos/DecidableEqLaws.lean
If you picked "it accepts it: `deriving BEq` makes `==` agree with `=`", you read `==` as equality with a different spelling. It is a function someone wrote or derived. `deriving BEq` gives you the function and nothing about it, so a lemma that needs `==` to agree with `=` cannot be used. `demos/DecidableEqLaws.lean` derives `DecidableEq` instead, and the same proof goes through.
:::

`BEq` is a class with one field, `beq`, a function from two values to a `Bool` (the fold "the two classes, as Lean prints them" shows it). `a == b` is notation for `BEq.beq a b`. `deriving BEq` writes that function for you: it compares the fields one by one, each with its own `==` ({{lesson 02-05}}). An `instance BEq` written by hand can put any function there, and Lean accepts it, because the class asks for nothing else.

`a = b` is different in kind. It is a statement, a `Prop` ({{lesson 03-01}}): nothing runs, and you prove it.

:::misconception M4 src=chapters/20-programs-that-do-things/demos/DecidableEqLaws.lean
If you picked "no lemma can connect them", you were right that `isAllowed allow u` is a `Bool` and `u ∈ allow` a statement, and wrong about the gap between them. `isAllowed allow u = true` is a statement about the `Bool`, and lemmas connect it to others all the time. What they cannot do without help is assume that `==` means `=`.
:::

### The promise: `LawfulBEq`

`LawfulBEq α` is a class with two fields, and both are proofs, not functions: every value is `==` to itself (`rfl`, from its parent class `ReflBEq`), and `eq_of_beq : (a == b) = true → a = b`. Together they say `==` is `=`, computed. The class is a `Prop`, so an instance is a proof, and a proof of a class whose fields are proofs is a bundle of proofs: given `h : LawfulBEq α`, `h.eq_of_beq` takes the second field out, as field access does on any structure ({{lesson 02-05}}). Note `[BEq α]` in the class: the promise is about one particular `==`, not about the type.

:::deeper the two classes, as Lean prints them
`demos/BeqCards.lean` prints `BEq`, and `demos/DecidableEqLaws.lean` prints `LawfulBEq`:

```lean
/--
info: class BEq.{u} (α : Type u) : Type u
number of parameters: 1
fields:
  BEq.beq : α → α → Bool
constructor:
  BEq.mk.{u} {α : Type u} (beq : α → α → Bool) : BEq α
-/
#guard_msgs in
#print BEq
```

```lean
/--
info: class LawfulBEq.{u} (α : Type u) [BEq α] : Prop
number of parameters: 2
parents:
  LawfulBEq.toReflBEq : ReflBEq α
fields:
  ReflBEq.rfl : ∀ {a : α}, (a == a) = true
  LawfulBEq.eq_of_beq : ∀ {a b : α}, (a == b) = true → a = b
constructor:
  LawfulBEq.mk.{u} {α : Type u} [BEq α] [toReflBEq : ReflBEq α]
    (eq_of_beq : ∀ {a b : α}, (a == b) = true → a = b) : LawfulBEq α
field notation resolution order:
  LawfulBEq, ReflBEq
-/
#guard_msgs (whitespace := lax) in
#print LawfulBEq
```

`BEq` lives in `Type`: an instance is data, a function. `LawfulBEq` lives in `Prop`: an instance is a proof.
:::

The library's bridges between the two worlds ask for it (`demos/BeqCards.lean`):

```lean
/--
info: List.contains_iff_mem.{u_1} {α : Type u_1} [BEq α] [LawfulBEq α] {a : α} {as : List α} :
  as.contains a = true ↔ a ∈ as
-/
#guard_msgs (whitespace := lax) in
#check List.contains_iff_mem

/--
info: beq_iff_eq.{u_1} {α : Type u_1} [BEq α] [LawfulBEq α] {a b : α} :
  (a == b) = true ↔ a = b
-/
#guard_msgs (whitespace := lax) in
#check beq_iff_eq
```

`↔` is read "if and only if" ({{lesson 05-04}}). The first half of the promise matters as much as the second. Without it, `simp` cannot even show that a list starting with `t` contains `t` (`demos/ReflNotPromised.lean`, where `TxId` derives only `BEq`):

```lean
structure TxId where
  n : Nat
  deriving BEq, Repr

/--
error: unsolved goals
t : TxId
ids : List TxId
⊢ (t == t) = true ∨ ids.contains t = true
-/
#guard_msgs in
example (t : TxId) (ids : List TxId) : (t :: ids).contains t = true := by
  simp
```

Now the message from commit a, in full:

:::read-the-error 20-programs-that-do-things/demos/DerivedBEqOnly
- Lean underlines the lemma application, `List.mem_of_elem_eq_true h`, on line {{fact 20-programs-that-do-things/demos/DerivedBEqOnly first_error_line}}: the statement is fine; the lemma cannot be used.
- "failed to synthesize instance of type class" means instance search ran and found nothing. What it looked for is `LawfulBEq UserId`, the promise for this type's `==`. `BEq UserId` exists; the promise does not.
- The cause is the structure at the top of the file: `deriving BEq` wrote a function and no theorem.
- The fix is one word: `deriving DecidableEq` in place of `BEq` (`demos/DecidableEqLaws.lean`), next.
:::

### Two `==` that are meant to differ

Sometimes `==` should not be `=`. Here are two, of the same shape.

:::two-handed code name="dedupe by job id"
A job queue drops duplicate jobs. A job that is retried keeps its id and counts its attempts, so "duplicate" means "same id", and someone wrote `==` that way (`demos/JobById.lean`):

```lean
structure Job where
  id : Nat
  attempts : Nat
  deriving Repr

instance : BEq Job where
  beq a b := a.id == b.id

/-- info: true -/
#guard_msgs in
#eval ({ id := 7, attempts := 0 } : Job) == { id := 7, attempts := 3 }

theorem same_id_not_equal : ({ id := 7, attempts := 0 } : Job) ≠ { id := 7, attempts := 3 } := by
  intro h
  cases h

theorem job_not_lawful : ¬ LawfulBEq Job := by
  intro h
  exact same_id_not_equal (h.eq_of_beq (by decide))
```

The two jobs are `==` and not equal (`≠` is read "is not equal to", typed `\ne`). In `same_id_not_equal`, `cases h` closes the goal by itself: two values built by the same constructor are equal only if their fields are, and 0 is not 3 ({{lesson 02-02}}). The last theorem says that this `==`, by id only, can have no `LawfulBEq` instance.
:::

:::two-handed math name="hours on a clock"
On a clock face, 13 o'clock and 1 o'clock are the same position. `Hour` stores a count of hours, and its `==` compares positions: the counts modulo 12, that is, their remainders after division by 12 (`demos/HourMod12.lean`):

```lean
structure Hour where
  count : Nat
  deriving Repr

instance : BEq Hour where
  beq a b := a.count % 12 == b.count % 12

/-- info: true -/
#guard_msgs in
#eval (⟨13⟩ : Hour) == ⟨1⟩

theorem thirteen_ne_one : (⟨13⟩ : Hour) ≠ ⟨1⟩ := by
  intro h
  cases h

theorem hour_not_lawful : ¬ LawfulBEq Hour := by
  intro h
  exact thirteen_ne_one (h.eq_of_beq (by decide))
```

This `==` is congruence modulo 12. It is reflexive (every hour is `==` to itself), symmetric (if `a == b` then `b == a`) and transitive (if `a == b` and `b == c` then `a == c`): an equivalence relation, but not equality.
:::

Dedupe by job id and hours on a clock are both useful tests, and both are coarser than `=`: they lump together values that `=` keeps apart.

:::figure I2021 caption="What you're looking at: a clock face. The counts 1 and 13 sit at the same position, so the Hour == says yes; = compares the counts, and they differ." misread="a coarse == makes 13 and 1 equal"

For each type, a theorem says that *this* `==` can have no `LawfulBEq` instance. The refutation is about the instance, not the type: a different `==` on the same type, for example the one `deriving DecidableEq` brings, compares every field and is lawful.

:::paper
Claim: this `==` on hours (equal remainders mod 12) is not lawful; no `LawfulBEq Hour` instance can exist alongside it. Suppose one did. Its second field says that two hours that are `==` are equal. The hours 13 and 1 leave the same remainder after division by 12, so they are `==`, and the field makes them equal. But two `Hour` values are equal only if their counts are, and 13 is not 1. That is a contradiction, so no such instance exists. A `==` that compared the counts themselves would be lawful.
:::

### `DecidableEq` gives both

With `deriving DecidableEq`, `#synth` finds both instances:

```lean
/-- info: instBEqOfDecidableEq -/
#guard_msgs in
#synth BEq UserId

/-- info: instLawfulBEq -/
#guard_msgs in
#synth LawfulBEq UserId
```

Where does this `==` come from? A `DecidableEq` instance decides `a = b` for every pair: it computes a `Bool`, `decide (a = b)`, together with evidence that the `Bool` tells the truth ({{lesson 10-02}}). The library builds `==` from it, as `fun a b => decide (a = b)`, so the evidence proves the promise once for every type, and `instLawfulBEq` is that proof.

:::deeper the library's definition of this `==`
`demos/BeqCards.lean` prints it:

```lean
/--
info: @[instance_reducible] def instBEqOfDecidableEq.{u_1} :
  {α : Type u_1} → [DecidableEq α] → BEq α :=
fun {α} [DecidableEq α] => { beq := fun a b => decide (a = b) }
-/
#guard_msgs (whitespace := lax) in
#print instBEqOfDecidableEq
```
:::

`deriving DecidableEq` is the cheapest way to get a `LawfulBEq` instance, not the only one. Anyone can prove the instance for an `==` that does agree with `=`.

:::deeper proving the promise yourself
The derived `==` on `UserId` compares the one field with `Nat`'s `==`, so it does agree with `=`, and `demos/ProveTheLaw.lean` proves it as an instance, one field at a time:

```lean
instance : LawfulBEq UserId where
  rfl {a} := by
    rw [UserId.beq_def]
    exact beq_self_eq_true a.n
  eq_of_beq {a b} h := by
    rw [UserId.beq_def] at h
    cases a
    cases b
    simp at h
    rw [h]
```

`UserId.beq_def` is the file's `rfl` lemma that `a == b` is `a.n == b.n`. After the instance, `#synth LawfulBEq UserId` finds `instLawfulBEqUserId`, and the one-line `allowed_mem` of commit a compiles. On this version of Lean you can also ask `deriving` for the proof: `deriving BEq, ReflBEq, LawfulBEq` (`demos/DeriveTheLaw.lean`).
:::

:::figure I156 caption="What you're looking at: three kinds of ==. An == that compares every field has no bridge until someone proves LawfulBEq; DecidableEq brings the proof; a coarser == can never have one." misread="`deriving BEq` gives lemmas about `==`"

### The trap: deriving both

A common repair keeps `deriving BEq` and adds `DecidableEq` beside it (`demos/DerivingBoth.lean`):

```lean
structure UserId where
  n : Nat
  deriving BEq, DecidableEq, Repr

/-- info: instBEqUserId -/
#guard_msgs in
#synth BEq UserId
```

`==` is still the derived function, `instBEqUserId`, and `#synth LawfulBEq UserId` fails, as the demo pins. Two instances fit `BEq UserId`: the derived one and the library's `instBEqOfDecidableEq`. Instance search tries instances by priority, highest first, and the library gives its generic instance a priority below the default that a derived instance gets (the fold "how instance search picks between the two" shows the order). So with both clauses, `instLawfulBEq` gives the promise for the `==` built from `decide`, and that is not the `==` this type uses. The rule for code you prove things about: derive `DecidableEq` and not `BEq`, or prove `LawfulBEq` for the `BEq` you keep.

:::deeper how instance search picks between the two
`demos/DerivingBoth.lean` turns the order around. For a third type, `TicketId`, `DecidableEq` is derived and a hand-written `==` is declared with `(priority := low)`, a priority below the library's generic instance. There `#synth BEq TicketId` finds `instBEqOfDecidableEq`: with its own instance pushed down, the library's comes first.
:::

### `Float`: an `==` that is not `=`

`Float` has both a `DecidableEq` instance and its own `==`, and `==` uses its own (`demos/FloatInstances.lean`):

```lean
/-- info: instBEqFloat -/
#guard_msgs in
#synth BEq Float
```

That `==` is the IEEE 754 comparison of commit b, and it is meant to differ from `=`: it is not even reflexive. The same demo pins that `#synth LawfulBEq Float` fails. So no lemma that asks for `LawfulBEq` applies to a list of latencies, and none should: a NaN in the list would make it false. A lemma that asks only for `[BEq α]`, such as the one in the next section, does apply to `Float`. Never reason about `Float`'s `==` with equality lemmas. On this version of Lean, `#print Float` shows a structure with one field, of type `Float.Model`: a model of IEEE 754 inside the logic. So a fixed comparison can even be a theorem: `demos/FloatEquality.lean` proves `nan_ne`, that NaN `==` NaN is `false`, by `decide`. That is a fact about Lean's model of floats. The hardware that runs compiled code is not the model, and no theorem connects the two.

### When `==` is meant to be coarser

For `Job` and `Hour`, state facts in the relation the code uses, not in `=`. The library's `List.contains_iff_exists_mem_beq` does it for `contains` with only `[BEq α]`: `l.contains a = true` holds exactly when the list holds some element that is `==` to `a`, which is what `contains` checks. And a theorem that assumes `[LawfulBEq Job]` can be stated and proved, yet `job_not_lawful` shows its hypothesis never holds, so it can never be used. The chapter's review (`20-review`) builds on this.

:::deeper the card for `List.contains_iff_exists_mem_beq`
From `demos/BeqCards.lean`:

```lean
/--
info: List.contains_iff_exists_mem_beq.{u_1} {α : Type u_1} [BEq α] {l : List α} {a : α} :
  l.contains a = true ↔ ∃ a', a' ∈ l ∧ (a == a') = true
-/
#guard_msgs (whitespace := lax) in
#check List.contains_iff_exists_mem_beq
```
:::

:::from-code
Other languages state the same promise without a proof. Rust's `Eq` trait has no methods: implementing it asserts that `PartialEq` is an equivalence relation, and the compiler does not check it; `f64` implements `PartialEq` but not `Eq`, because of NaN. Java's contract for `equals` (reflexive, symmetric, transitive) is written in the documentation of `Object`; the compiler does not check it. `LawfulBEq` asks for more, agreement with `=`, and an instance cannot exist without a proof.
:::

:::from-math
Read `==` as a relation R on a type. `LawfulBEq` says R is the identity relation: reflexive, and R a b implies a = b. Congruence modulo 12 is an equivalence relation that is not the identity. To treat the classes themselves as values, so that 13 and 1 become one element, mathematics forms the quotient by R; Lean has quotient types for exactly this, taught in {{lesson 41-00}}.
:::

:::not-proved
`DecidableEqLaws.allowed_mem` holds for lists of that file's `UserId`, whose `==` is `decide (a = b)`; a key type with a different `==` needs its own instance, and for `Job`, `Hour` or `Float` none exists. It says nothing about how the allow-list is stored, updated or read by the endpoint. The `#eval` results on `Float` are runs of compiled code on this machine. `nan_ne` is a theorem, but about Lean's model of floats, which the hardware is trusted to follow; nothing here proves that it does. Axioms of `nan_ne`: {{fact 20-programs-that-do-things/demos/FloatEquality axioms}}. Axioms of `demos/DecidableEqLaws.lean`: {{fact 20-programs-that-do-things/demos/DecidableEqLaws axioms}}.
:::

## IN YOUR EDITOR

Open `chapters/20-programs-that-do-things/demos/AllowListMoves.lean` and put the cursor at the end of line {{fact 20-programs-that-do-things/demos/AllowListMoves#m2 line}}, the `unfold isAllowed at h` line of `decided_mem`. The Infoview shows:

:::state 20-programs-that-do-things/demos/AllowListMoves@m2 after

The next line, `exact List.mem_of_elem_eq_true h`, closes it. Now change `DecidableEq` to `BEq` in the deriving clause of `DecidedId`: that line turns red with the message of REASON's read-the-error block. Undo the change. The warm-up, `chapters/20-programs-that-do-things/exercises/02-ex1-allowed-means-listed/AllowList.lean`, starts from a goal of the same shape, before any `unfold`.

From the repository root, check this lesson's exercises:

```sh
./prove check 20-02
```

Each starts in starter state, with a `sorry` where your proof goes. The warm-up, for example:

:::expected 20-programs-that-do-things/exercises/02-ex1-allowed-means-listed/AllowList

## PRACTICE

**Warm-up** (`20-02-ex1`, about 5 minutes): both directions between the allow-list check and membership, for a `UserId` that derives `DecidableEq`.

**Core, code** (`20-02-ex2`, about 8 minutes): a package resolver's `==` ignores patch numbers. Show that it cannot be lawful, and that `contains` can say yes for a release that is not in the list.

**Core, math** (`20-02-ex2m`, about 8 minutes): day counts compared by weekday, congruence modulo 7. Prove it reflexive and symmetric, and not equality, and show that `contains` disagrees with `∈`.

Do either Core variant; both count.

**Read the proof state** (`20-02-st`, off the clock): a key type that derives both comparisons. Ask Lean which instances it finds, then prove a revocation check sound for the fixed type.

**Stretch** (`20-02-ex3`, off the clock): a payment server replays its write-ahead log after a crash. Prove that applying an entry twice is the same as applying it once, and that it never creates or loses money.

:::exercises

## EXPLAIN IT

Open `chapters/20-programs-that-do-things/NOTES.md` (run `./prove notes 20` first if it does not exist yet) and answer the three prompts under 20-02, about the Core exercise you did (`20-02-ex2` or `20-02-ex2m`). For the second prompt, say what would change if the instance compared every field.

Compare your answers with "20-02 check your explanation" in `chapters/20-programs-that-do-things/HINTS.md`.

## CARDS

```card
id: 20-02-a
q: Which deriving clause gives a type `LawfulBEq`, and which does not?
a: `deriving DecidableEq` does: `==` comes through `instBEqOfDecidableEq`, and `instLawfulBEq` proves the promise. `deriving BEq` alone gives a function and no theorem until someone proves `LawfulBEq` for it. Deriving both keeps the derived `==`, which has no instance.
```

```card
id: 20-02-b
q: On `allowed_mem`, Lean says: {{output 20-programs-that-do-things/demos/DerivedBEqOnly lean}} An assistant summarises: "UserId has no equality; add an == for it." Is the summary accurate?
a: No. `UserId` has `==`, from `deriving BEq`. What is missing is `LawfulBEq`, the promise that `==` agrees with `=`. Derive `DecidableEq` instead of `BEq`.
```
