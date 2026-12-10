---
id: 21-03
title: "`Fin` and indices"
minutes: 43
track: core
branch: software
lane: none
for_paths: []
experimental: false
explain: proof
introduces: [push_cast, norm_cast, exact_mod_cast]
constructs: ["Fin n", "↑", Coe, Fin.ext, Fin.val_inj]
requires: []
lens: both
lab: tactic-predictor
lab_model: 21-invariants-in-types/examples/SameSlot
figures: [I75, I2103]
recall: [21-02-a, 21-01-b, 12-03-a]
skills: [abstraction, adversarial-inputs]
milestone: 0
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

Three cards come back: a value of a subtype ({{lesson 21-02}}), a read whose index needs a proof ({{lesson 21-01}}), and junk values ({{lesson 12-03}}). The first matters most today. This lesson meets a type with the same shape as a subtype, which the library defines for you because indices are everywhere.

## COMMIT

The edge service keeps the ids of its most recent requests in a *ring buffer*: a fixed row of slots and a cursor. Each new id goes into the slot under the cursor, and the cursor moves one slot on; after the last slot it goes back to the first, so the oldest id is overwritten. Slots are numbered from 0, so a buffer with 5 slots has slots 0 to 4.

Lean has a type for exactly those numbers. `Fin 5`, read "fin five", is the type of the natural numbers below 5. In this lesson it is the type of a slot number.

```commit
id: a
kind: choice
prompt: Remember `(7 : Mod5)` from {{lesson 02-05}}: a numeral at a type means what that type's `OfNat` instance says. A ring buffer has 5 slots, and its slot numbers have type `Fin 5`, the numbers 0 to 4. You write the numeral 7 at that type. What does `#eval (7 : Fin 5)` do?
choice: x | It prints 7: the value keeps the number you wrote. | misc=M59
choice: z | Lean refuses the line: 7 is not below 5. | misc=fin-literal-refused
choice: w | It prints 4: the count stops at the last slot. | misc=M59
choice: y | It prints a slot number below 5: the numeral is taken modulo 5. | correct
feedback: x | 7 is not a slot of this buffer, so a value of `Fin 5` cannot be 7. You read `Fin 5` as `Nat` with a label, or as a machine word that keeps whatever you store.
feedback: z | Lean accepts the numeral without a word. That is convenient for a ring buffer and a trap elsewhere; the reveal shows both sides.
feedback: w | Nothing in `Fin` stops at an edge. Count 7 steps from 0 round a clock with 5 positions: 0, 1, 2, 3, 4, then 0 again.
```

The buffer's first slot is slot 0. A teammate writes a function that returns it, for a buffer of any number of slots `cap`:

```lean
def firstSlot (cap : Nat) : Fin cap := 0
```

```commit
id: b
kind: choice
prompt: What does Lean do with `firstSlot`?
choice: x | It accepts it: slot 0 exists in every buffer. | misc=zero-in-every-fin
choice: y | It refuses it: for some `cap` there is no slot 0. | correct
choice: z | It accepts it; with no slots, 0 is a junk value. | misc=fin-has-junk-value
feedback: x | A buffer of `cap` slots has the slots 0 to `cap - 1`. For `cap = 0` there are none, and `firstSlot` claims a slot for every `cap`.
feedback: z | A junk value such as `7 % 0` is still a natural number ({{lesson 12-03}}). A value of `Fin 0` would be a natural number below 0, and there is none, junk or otherwise.
```

## LAB

Settle both commits with Lean. For commit a, open `chapters/21-invariants-in-types/demos/FinArithmetic.lean` in your editor. Its first command is `#eval (7 : Fin 5)`; put the cursor at the end of that line and read the value in the Infoview. For commit b, `demos/FirstSlotZero.lean` holds the teammate's `firstSlot`, word for word. From the repository root, run

```sh
./prove check chapters/21-invariants-in-types/demos/FirstSlotZero.lean
```

Does Lean accept it? If not, what does its message ask for?

:::reveal a
`#eval (7 : Fin 5)` prints {{fact 21-invariants-in-types/demos/FinArithmetic#seven eval}}. A numeral at type `Fin 5` is taken *modulo 5*: divided by 5, with the remainder kept. 7 is one 5 and 2 more. Addition and subtraction on `Fin 5` wrap the same way. The demo file has more lines; above each `#guard_msgs` is the output Lean printed, locked in:

```lean
/-- info: 2 -/
#guard_msgs in
#eval (3 : Fin 5) + 4

#eval (0 : Fin 5) - 1 -- @at belowZero
```

`3 + 4` is 7, which wraps to 2 again. `(0 : Fin 5) - 1` evaluates to {{fact 21-invariants-in-types/demos/FinArithmetic#belowZero eval}}: one step back from the first slot is the last slot. For a ring buffer, that is what you want. Compare `(0 : Nat) - 1`, which is {{fact 12-honest-statements/demos/JunkValues#natZeroSubOne eval}}: subtraction on `Nat` stops at 0 instead of wrapping ({{lesson 12-03}}).

The same rule is a trap anywhere else. `(70 : Fin 64)` is accepted without a warning and evaluates to {{fact 21-invariants-in-types/demos/FinArithmetic#seventy eval}}: a value in range, and not the number anyone wrote. A `Fin` value is always *in range*; nothing makes it the value you *intended*. A wrapped numeral is a junk value in the sense of {{lesson 12-03}}: a total answer where the honest one does not exist. When the number matters, build the value with its proof, `⟨70, by decide⟩`, which Lean refuses because 70 is not below 64, or state the result you intend as a theorem.
:::

:::misconception M59 src=chapters/21-invariants-in-types/demos/FinArithmetic.lean
`Fin 5` is not a machine word of some fixed width, and it is not a `Nat` that remembers 7. A value of `Fin 5` is a natural number together with a proof that the number is below 5, and the library's numerals and arithmetic on `Fin 5` wrap modulo 5, so every result comes with its proof. REASON shows the definition, and the same demo file shows a `Fin` value far larger than any 64-bit word can hold.
:::

:::reveal b
Lean refuses it. The message asks for an *instance*, `OfNat (Fin cap) 0`: a registered answer to "what does the numeral `0` mean at the type `Fin cap`?", the kind of instance `Mod5` had in {{lesson 02-05}}, which Lean looks up by type, as it looks up `Decidable` ({{lesson 10-02}}). The library's `Fin` has an instance of that kind, but it asks for one more thing: a proof, also found by instance search, that the bound is not zero. For an arbitrary `cap` Lean finds none, and none can exist for every `cap`, because `Fin 0` has no values at all. REASON reads the message line by line and shows three fixes.
:::

## REASON

### What a value of `Fin` is

If you picked "it prints 7" in commit a, you treated `Fin 5` as a number type that keeps what you write in it. Ask Lean what `Fin` is:

```lean
/--
info: structure Fin (n : Nat) : Type
number of parameters: 1
fields:
  Fin.val : Nat
  Fin.isLt : ↑self < n
constructor:
  Fin.mk {n : Nat} (val : Nat) (isLt : val < n) : Fin n
-/
#guard_msgs in
#print Fin
```

`Fin` is a structure ({{lesson 02-01}}) with one parameter, the bound `n`, and two fields: `Fin.val`, the number, and `Fin.isLt`, a proof that the number is below `n`. So a value of `Fin 8` is a pair such as `⟨5, h⟩`, where `h` proves `5 < 8`, written with angle brackets as for the ports of {{lesson 21-02}}.

That is the shape of a subtype: `{x : Nat // x < 8}` also holds a number and a proof that it is below 8. Indices are needed so often that the library gives them their own structure, with its own lemmas and its own arithmetic.

The second field shows a new symbol. `↑` is read "cast" (also called a *coercion*; mathematically, the inclusion) and typed `\u`. A cast turns a value of one type into a value of another; `↑self` is the number inside `self`, `self.val`. Goals print the arrow even where you wrote `.val`:

```lean
/-- info: fun i => ↑i + 1 : Fin 8 → Nat -/
#guard_msgs in
#check fun (i : Fin 8) => i.val + 1
```

You wrote `i.val + 1`; Lean prints `↑i + 1`, the same term.

### The bound moves into the return type

In {{lesson 21-02}}, `shardOf` returned a `Nat`, and a separate theorem, `shardOf_lt`, said the result is below the shard count. With `Fin`, the result type says it:

```lean
/-- The shard that stores `key` when the cache has `n` shards: the remainder of `key` divided by
`n`, returned with its proof that it is below `n`. It models the choice of shard only, not hashing
or moving keys when `n` changes. -/
def shardOf (n : Nat) (hn : 0 < n) (key : Nat) : Fin n := ⟨key % n, Nat.mod_lt key hn⟩
```

The body builds the pair: the number `key % n`, and the proof that it is below `n`, from {{name Nat.mod_lt}} ({{lesson 09-03}}). Every caller receives the bound with the value. When the shards are an array of cache nodes and the count is the array's own size, the read needs nothing more (`examples/RingSlots.lean`):

```lean
def nodeFor (nodes : Array String) (hn : 0 < nodes.size) (key : Nat) : String :=
  nodes[shardOf nodes.size hn key]
```

The index is a `Fin nodes.size`, so its proof of range comes with it. With three nodes, key 7 goes to {{fact 21-invariants-in-types/examples/RingSlots#node eval}}; with 8 shards, key 1234 goes to shard {{fact 21-invariants-in-types/examples/RingSlots#shard eval}}.

:::fold Write something before opening: `shardOf` now needs `hn : 0 < n`. What goes wrong without it?
With `n = 0`, the type `Fin 0` has no values at all: no natural number is below 0. There is no pair to return. The arithmetic shows the same thing from the other side: `key % 0` is a junk value, `key` itself (`7 % 0` is {{fact 12-honest-statements/demos/JunkValues#natModZero eval}}, {{lesson 12-03}}), not a number below 0, and {{name Nat.mod_lt}} asks for `0 < n` before it says anything. The bound that 21-02 proved in a theorem is now a cost every caller pays up front, by supplying `hn`.
:::

### A ring-buffer cursor

The cursor of the ring buffer is a slot number, `cur : Fin cap`. The slot after it:

```lean
/-- The slot after `cur` in a ring buffer with `cap` slots: one further on, or slot 0 after the
last slot. `hCap` says the buffer has at least one slot, which is what makes slot 0 exist. It
models the cursor only, not the request ids stored in the slots. -/
def nextSlot (cap : Nat) (hCap : 0 < cap) (cur : Fin cap) : Fin cap :=
  if h : cur.val + 1 < cap then ⟨cur.val + 1, h⟩ else ⟨0, hCap⟩
```

Each branch builds a pair. In the `then` branch, the `if` that names its proof ({{lesson 21-01}}) supplies `h : cur.val + 1 < cap`, exactly the proof the pair needs. In the `else` branch, the cursor goes back to slot 0, and the pair needs a proof that 0 is below `cap`: that is `hCap`. With 5 slots, the slot after slot 2 is {{fact 21-invariants-in-types/examples/RingSlots#middle eval}}, and the slot after slot 4 is {{fact 21-invariants-in-types/examples/RingSlots#last eval}}.

Why not write `0` in the `else` branch, and drop `hCap`? That is commit b's `firstSlot`:

:::read-the-error 21-invariants-in-types/demos/FirstSlotZero
- Lean underlines the numeral `0` on line {{fact 21-invariants-in-types/demos/FirstSlotZero first_error_line}}, the body of `firstSlot`: the header is fine, the value is not.
- "failed to synthesize instance … `OfNat (Fin cap) 0`": a numeral such as `0` has a meaning only at a type with an *instance* of the class `OfNat` for it, a registered answer that Lean looks up by type, as for `Mod5` in {{lesson 02-05}}. The library's `Fin` has such an instance, `Fin.instOfNat`, but only for a `Fin n` where Lean can also find an instance of `NeZero n`, a registered proof that `n` is not zero (`demos/FinZero.lean` pins its type). For an arbitrary `cap`, Lean finds none.
- The cause is the type, not the search: `cap` may be 0, and `Fin 0` has no values. No `0` can exist for every `cap`. If you picked "with no slots, 0 is a junk value", that is the difference from `7 % 0`: a junk value is still a value of its type, and `Fin 0` has none to give.
- Three fixes. Give the type a value by construction, `Fin (cap + 1)`, for which Lean finds `NeZero (cap + 1)` by itself; or ask the caller for the instance, `(cap : Nat) [NeZero cap]`, with the square brackets of {{lesson 02-05}} (both in `demos/FinZero.lean`); or take a proof `hCap : 0 < cap` and build the pair `⟨0, hCap⟩`, as `nextSlot` does.
:::

:::fold Write something before opening: `Fin` has its own `+`, which wraps. Why does `nextSlot` not return `cur + 1`?
For the same reason as `firstSlot`. `cur + 1` needs the numeral `1` at type `Fin cap`, and for `cap = 0` there is no such value, so Lean refuses it at `Fin cap`. At `Fin (n + 1)`, a type with at least one value, the same expression is accepted, and it wraps (`demos/FinNext.lean`):

```lean
/-- The slot after `cur` in a buffer of `n + 1` slots, by `Fin`'s own addition. -/
def nextSucc (n : Nat) (cur : Fin (n + 1)) : Fin (n + 1) := cur + 1

/-- info: 0 -/
#guard_msgs in
#eval nextSucc 4 4
```

`nextSlot` keeps the type `Fin cap` with a hypothesis `hCap`, and builds each pair by hand; `nextSucc` puts the "at least one slot" into the type, where Lean finds the `NeZero (n + 1)` that `Fin`'s numerals ask for. A third version, `nextNZ` in the same file, keeps `Fin cap` and takes `[NeZero cap]`, as `firstSlotNZ` in `demos/FinZero.lean` does. All are honest; they put the fact in different places.
:::

Now a theorem about the cursor: if the slot after `cur` is slot 0, then `cur` was the last slot.

```lean
theorem nextSlot_wraps (cap : Nat) (hCap : 0 < cap) (cur : Fin cap)
    (hWrap : (nextSlot cap hCap cur).val = 0) : cur.val + 1 = cap := by
  unfold nextSlot at hWrap -- @at w1
  split at hWrap -- @at w2
  · simp at hWrap -- @at w3
  · have := cur.isLt -- @at w4
    omega -- @at w5
```

`unfold` opens `nextSlot` inside `hWrap`, and `split at hWrap` takes its `if` apart, one goal per branch, as in {{lesson 21-01}}:

:::state 21-invariants-in-types/examples/RingSlots@w2 after

Every `cur.val` you wrote prints as `↑cur`. Each case holds the check of the `if` as `h✝`, where `✝` is read "inaccessible" ({{lesson 21-01}}), and `hWrap` holds the pair that branch built.

:::fold Write something before opening: in the first case, why can `hWrap` never hold?
In the first case, the pair is `⟨cur.val + 1, h⟩`, so `hWrap` says `cur.val + 1 = 0`. A natural number plus one is never 0. `simp at hWrap` simplifies the cast of the pair to its number and finds the statement false; a false hypothesis closes the goal. That branch could not have produced slot 0.
:::

In the second case, `have := cur.isLt` brings out the proof stored inside `cur`, its second field, as a hypothesis named `this`; IN YOUR EDITOR shows the state it gives. With the negated check, that pins `↑cur + 1` to `cap`, and {{tactic omega}} closes the goal, reading `↑cur` as one more number.

:::fold Write something before opening: is the `have` line needed?
No. `omega` knows that the number of a `Fin cap` value is below `cap`, and finds the bound by itself: `nextSlot_wraps'`, in the same file, closes the second case with `omega` alone. The `have` shows where the fact lives. When a tactic does not know it, `cur.isLt` is how you hand it over.
:::

### Not a machine word

A *machine word* is a number stored in a fixed number of bits, commonly 64, so it has a largest value. Is a value of `Fin` one of those? The demo for commit a ends:

```lean
/-- info: 1180591620717411303424 -/
#guard_msgs in
#eval (2 ^ 70 : Fin (2 ^ 80))

/-- info: 18446744073709551615 -/
#guard_msgs in
#eval (2 ^ 64 - 1 : Nat)
```

`2 ^ 70` is read "2 to the power 70". The first value has type `Fin (2 ^ 80)`. The second is the largest number a 64-bit word holds. The `Fin` value is larger: its number is a `Nat`, which has no largest value, and the bound is a proof obligation, not a width.

:::figure I75 caption="What you're looking at: a value of Fin 8 as a number, 5, beside a proof card that 5 is below 8; a clock of five positions for the wrapping arithmetic; and, set apart, a machine word." misread="`Fin` values are small integers in memory"

Lean has fixed-width words too, `UInt64` and `BitVec`, which {{lesson 23-01}} meets.

### When two slots are equal

Two values of `Fin` are equal when their numbers are, and the library says so twice:

```lean
/-- info: Fin.ext {n : Nat} {a b : Fin n} (h : ↑a = ↑b) : a = b -/
#guard_msgs in
#check Fin.ext

/-- info: Fin.val_inj {n : Nat} {a b : Fin n} : ↑a = ↑b ↔ a = b -/
#guard_msgs in
#check Fin.val_inj
```

{{name Fin.ext}} turns a proof that the numbers are equal into a proof that the slots are. {{name Fin.val_inj}} states both directions as an "if and only if" ({{lesson 05-04}}), so `Fin.val_inj.mp h` works too (`demos/ModCastFin.lean`). The tactic `ext` ({{lesson 21-02}}) applies `Fin.ext` for you. The proofs inside the two slots cannot tell them apart: any two proofs of the same proposition are equal ({{lesson 21-02}}), so a `Fin` value is fixed by its number.

:::lab tactic-predictor model=21-invariants-in-types/examples/SameSlot caption="What you're looking at: the goal a = b about two slots, with h saying their numbers are equal, and five first moves; Lean ran each one on this goal."
Before you reveal each move, say whether it closes the goal, leaves a goal, or fails. Two of them are the ports of {{lesson 21-02}} again, with slots in place of ports.
:::

`rw [h]` fails for the reason it failed on ports: the goal `a = b` contains no `↑a` to replace. `exact h` fails because `h` is about numbers and the goal about slots. `ext` leaves `↑a = ↑b`, which `h` closes; `exact Fin.ext h` and `omega` close the goal outright. `omega` can: it treats a `Fin` value as its number with that number's bound, so `a = b` is `↑a = ↑b`, which `h` states. {{lesson 21-04}} says which bounds `omega` reads by itself.

### Casts between `Nat` and `Int`

Why a second number type? Some numbers the edge service reports are changes: a queue held 5 requests and now holds 3. On `Nat`, `3 - 5` is {{fact 21-invariants-in-types/examples/ReportedMetrics#natDelta eval}}, the subtraction that stops at 0 of {{lesson 12-03}}; on `Int`, the signed integers, it is {{fact 21-invariants-in-types/examples/ReportedMetrics#intDelta eval}}. The service's monitoring API (an API is the set of requests a program accepts from other programs) reports counts and changes in one type, so a dashboard, a page of charts, can subtract any two; so every count arrives as an `Int`. Writing `(len : Int)` for `len : Nat` inserts a cast, printed `↑len`, the same arrow as for `Fin`: one number type included in a larger one.

:::figure I2103 caption="What you're looking at: Fin n, Nat and Int joined by cast arrows; push_cast moves the arrows inward onto the variables, while norm_cast gathers them outward and compares the two sides." misread="a cast changes the number"

Why can a tactic move casts at all? The cast from `Nat` to `Int` keeps sums, products and comparisons, and two numbers with equal casts are equal. Each of those facts is a lemma in the library (`demos/CastLemmas.lean`):

```lean
/-- info: Int.natCast_add (n m : Nat) : ↑(n + m) = ↑n + ↑m -/
#guard_msgs in
#check Int.natCast_add
```

The cast tactics work from a list of such lemmas, which their documentation calls `norm_cast` lemmas. {{tactic push_cast}} rewrites with them from left to right, moving casts inward onto the variables. The card above is for reading: the exercises use `push_cast`, never `rw [Int.natCast_add]`. {{tactic norm_cast}} and {{tactic exact_mod_cast}} move them the other way, outward, until each side has as few casts as possible, and then compare. For `Fin`, core has the lemma, `Fin.val_inj`, but does not register it as a `norm_cast` lemma, so `exact_mod_cast` never tries it (`demos/ModCastFin.lean` pins its refusal); `Fin.ext` (or `Fin.val_inj.mp`) does the job.

Four ways to bridge `Nat` and `Int`, in the order to try them (`examples/ReportedMetrics.lean`):

```lean
theorem room_left (len cap : Nat) (h : (len : Int) < (cap : Int)) : len < cap := by
  omega -- @at m1
```

{{tactic omega}} reads casts from `Nat` to `Int` in linear facts (sums, numerals, comparisons). When the facts it needs are plain hypotheses like `h`, prefer it.

```lean
theorem lengths_below (lengths : List Nat) (cap : Nat)
    (h : ∀ x ∈ lengths, (x : Int) < (cap : Int)) : ∀ x ∈ lengths, x < cap := by
  exact_mod_cast h -- @at m2
```

`exact_mod_cast` closes the goal with `h` when the two differ only by casts, and it moves casts under a `∀`. `omega` fails on this goal, because it does not use a hypothesis that starts with `∀`; `demos/CastsUnderBinder.lean` pins its message.

```lean
theorem batch_bytes' (count size : Nat) :
    ((count * size : Nat) : Int) = (count : Int) * (size : Int) := by
  norm_cast -- @at m5
```

`norm_cast` closes a goal that becomes true once its casts are moved outward: here, the cast of a product is the product of the casts.

`push_cast` moves the casts inward and leaves the goal for another tactic. A batch holds `count` records of `size` bytes and a header; the dashboard subtracts the payload from the reported total:

:::state 21-invariants-in-types/examples/ReportedMetrics@m3 both

After `push_cast` every cast sits on a variable, and the goal is arithmetic that {{tactic omega}} finishes (`batch_header`). `omega` would also have moved these casts itself (`batch_header'` in the same file); `push_cast` shows you the goal it works on, and it is the move when the next step is not `omega`.

### Where the arrow comes from

When a term has the wrong type for its place, Lean looks for a *coercion*: a function it may insert to repair the mismatch. An instance of the class {{name Coe}}, written `Coe α β`, says which function turns an `α` into a `β`:

```lean
/-- info: Coe.{u, v} (α : semiOutParam (Sort u)) (β : Sort v) : Sort (max (max 1 u) v) -/
#guard_msgs in
#check Coe
```

Ignore the universe levels (`.{u, v}`, chapter 41) and `semiOutParam`. For `Fin n` to `Nat`, the function Lean inserts is `Fin.val`, and `↑i` is how it prints that call, as the `#check` of `fun (i : Fin 8) => i.val + 1` showed. A type of your own can get an instance too: `CONCEPTS.md` ("More from the lesson") gives the edge service's durations one, and `#print` shows the field access Lean wrote in. Lean chooses the function when it checks the file and writes the call into the definition. Nothing is decided while the program runs.

:::deeper Two more coercion classes
`CoeFun` lets a value be applied as if it were a function; `CoeSort` lets a value be used as a type. `demos/CoeKinds.lean` gives the edge service one of each. A `Route` holds a path pattern, and is applied to a path; `==` is Boolean equality, which answers `true` or `false`:

```lean
/-- A route: a path pattern that a request path matches or not. -/
structure Route where
  pattern : String

instance : CoeFun Route (fun _ => String → Bool) := ⟨fun r path => r.pattern == path⟩

/-- The health-check route. -/
def health : Route := { pattern := "/health" }

/-- info: true -/
#guard_msgs in
#eval health "/health"

/-- info: (fun path => health.pattern == path) "/admin" : Bool -/
#guard_msgs in
#check health "/admin"
```

A `CodeSet` holds a number of codes and is used as a type, so `serverError` is a value of the `Fin` that the instance names:

```lean
/-- A closed set of codes, numbered from 0. -/
structure CodeSet where
  size : Nat

instance : CoeSort CodeSet Type := ⟨fun c => Fin c.size⟩

/-- The five classes of HTTP status codes: 1xx to 5xx, numbered 0 to 4. -/
def statusClasses : CodeSet := { size := 5 }

/-- The class of server errors, 5xx. -/
def serverError : statusClasses := ⟨4, by decide⟩

/-- info: CoeKinds.serverError : Fin statusClasses.size -/
#guard_msgs in
#check serverError
```

Mathematicians use both moves without a name: `CoeSort` is writing G for the carrier of a group G, and `CoeFun` is applying a homomorphism φ to an element as φ(x). In each case Lean makes the choice once, while it checks the file.
:::

:::paper
The wrap theorem, as you would write it. Suppose the slot after `cur` is slot 0. `nextSlot` has two branches. If `cur + 1 < cap`, the next slot is `cur + 1`, which is at least 1, so it is not 0; that branch did not run. So `cur + 1 < cap` is false: `cur + 1 ≥ cap`. Also `cur < cap`, because `cur` is a slot of the buffer, so `cur + 1 ≤ cap`. Hence `cur + 1 = cap`: `cur` was the last slot.
:::

:::not-proved
`nextSlot_wraps` is about the cursor alone. It says nothing about the request ids stored in the slots, about two requests that move the cursor at the same moment, or about how a `Fin` value is stored once compiled. The theorem assumes `hCap : 0 < cap`, so it says nothing about a buffer with no slots. `shardOf` says nothing about how keys are hashed. Axioms of the worked file: {{fact 21-invariants-in-types/examples/RingSlots axioms}}.
:::

:::from-code
`Fin n` is an index type that cannot be out of range. Ada's range subtypes (`subtype Slot is Natural range 0 .. 4`) are a close relative, but they insert a range check where a value enters the subtype; `Fin` asks for a proof instead, checked when Lean checks the file. Liquid Haskell's refinement types (`{v:Int | 0 <= v && v < n}`) are closer still: a solver checks the bound at compile time. Unsigned arithmetic in C wraps at a power of two fixed by the type's width; `Fin n` wraps at `n`, whatever `n` is.
:::

:::from-math
`Fin n` is the set {0, …, n − 1} with two structures that do not fit together. Its `+`, `-` and `*` are those of ℤ/nℤ on the usual representatives, for n > 0; its `<` is the order of the representatives in ℕ. In ℤ/nℤ no order is compatible with addition, and Lean shows the seam: in `Fin 5`, `3 < 3 + 1` is {{fact 21-invariants-in-types/demos/FinArithmetic#orderMid eval}} and `4 < 4 + 1` is {{fact 21-invariants-in-types/demos/FinArithmetic#orderTop eval}}. Its `/` is division of the representatives in ℕ, not division in a field: `(3 : Fin 5) / 2` is {{fact 21-invariants-in-types/demos/FinArithmetic#half eval}}. The arrow `↑` is the inclusion into ℕ, which paper leaves unwritten; `Fin.ext` says it is injective. Casts between number systems, from ℕ to ℤ to ℝ, are a constant companion on the mathematics path ({{lesson 31-02}}, on that path).
:::

## IN YOUR EDITOR

Open `chapters/21-invariants-in-types/examples/RingSlots.lean` and put the cursor at the end of the `split at hWrap` line, line {{fact 21-invariants-in-types/examples/RingSlots#w2 line}}: the Infoview shows the two cases from REASON. Move it to the end of the `have := cur.isLt` line, line {{fact 21-invariants-in-types/examples/RingSlots#w4 line}}. The Infoview shows:

:::state 21-invariants-in-types/examples/RingSlots@w4 after

`this` is the second field of `cur`, with the number written `↑cur`. Then check this lesson's exercises from the repository root:

```sh
./prove check 21-03
```

To check the worked file on its own, run `./prove check chapters/21-invariants-in-types/examples/RingSlots.lean`. You should see:

:::expected 21-invariants-in-types/examples/RingSlots

## PRACTICE

**Warm-up** (`21-03-ex1`): write `prevSlot`, the slot before the cursor, as a `Fin cap` built with its proofs, and check it on real buffers, one of them with a single slot.

**Core** (`21-03-ex2`): four facts: the cursor wraps after the last slot; keys with the same remainder share a shard, where the step from equal numbers to equal slots is the point; a bound on the lengths as signed integers gives the same bound on them as natural numbers (if the casts satisfy ≤, so do the numbers); and a bound on reported frame sizes holds with the cast moved onto the payload and the header.

**Read the proof state** (`21-03-st`, off the clock): read where the casts appear in the states of `nextSlot_wraps`, then close its last case.

**AI** (`21-ai1`, off the clock, in `ai/1-get-bang/`): an assistant replaced a backend read with `!` by a read with a `Fin` index. Decide whether its message is right, and collect the evidence a reviewer would accept.

:::exercises

## EXPLAIN IT

Open `chapters/21-invariants-in-types/NOTES.md` (run `./prove notes 21` first if it does not exist yet) and answer the three prompts under 21-03, about the Core exercise (`21-03-ex2`).

Compare your answers with "21-03 check your explanation" in `chapters/21-invariants-in-types/HINTS.md`.

## CARDS

```card
id: 21-03-a
q: What is a value of `Fin n`, and what happens to a numeral that is not below `n`?
a: A natural number together with a proof that it is below `n`. Numerals and arithmetic at type `Fin n` wrap modulo `n`, so an out-of-range numeral becomes some value in range, silently: in range, but not necessarily the value intended.
```

```card
id: 21-03-b
q: `exact_mod_cast h` fails on a goal `a = b` about two `Fin` slots, with `h : ↑a = ↑b` in the context (`demos/ModCastFin.lean`). An assistant summarises: "a and b are different slots." Is the summary accurate?
a: No. The slots are equal, since their numbers are. Core has the lemma, `Fin.val_inj`, but does not register it as a `norm_cast` lemma, so `exact_mod_cast` never tries it; `Fin.ext h` (or `Fin.val_inj.mp h`, or `ext`) proves it.
```
