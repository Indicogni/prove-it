---
id: 25-01
title: Abstraction functions and the commuting square
minutes: 43
track: core
branch: software
lane: none
for_paths: []
experimental: false
explain: proof
introduces: []
constructs: []
requires: []
lens: both
lab: proof-theater
lab_model: 25-refinement/examples/LogStoreSquare
figures: [I87, I2501]
recall: [09-01-a, 08-04-a, 12-04-a]
skills: [abstraction, evidence]
milestone: 0
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

Three cards come back. From {{lesson 09-01}}: why a spec too slow to run is still a good spec. From {{lesson 08-04}}: what to do when the induction hypothesis is about one fixed value and the step needs another. From {{lesson 12-04}}: what a kill is; in this lesson's Core exercise, each wrong version of the code that your statement rejects is a kill. This lesson puts all three to work: a slow, simple definition next to fast code, a statement about every input instead of a few, and an induction that only goes through when it is generalized.

## COMMIT

This lesson introduces no new tactic. It is about connecting two programs that store the same thing in different ways.

The running example is a key-value store: `put k v` stores the value `v` under the key `k`, `delete k` removes the key, and `get k` reads it back. Users are promised something simple, which this lesson calls the model: for each key, `get` returns the last value put there, or nothing if the key was never written or was deleted since.

A fast way to build it is a **write log**: a list of entries, newest first. `put` adds an entry at the front and never changes the old ones, and `get` reads from the front and returns the first entry for its key. A teammate wrote `delete` by removing the newest entry for the key, and added three tests. In `demos/DeleteResurrects.lean`:

```lean
/-- Remove the newest entry for `k`, and leave the rest of the log alone. -/
def dropNewest : List Entry → String → List Entry
  | [], _ => []
  | e :: rest, k => if e.key = k then rest else e :: dropNewest rest k

/-- A delete that removes an entry instead of writing a tombstone. -/
def LogStore.delete (s : LogStore) (k : String) : LogStore := ⟨dropNewest s.log k⟩

-- Three tests of `delete`. Each one passes.
#guard ((LogStore.empty.put "a" "1").delete "a").get "a" == none
#guard (((LogStore.empty.put "a" "1").put "b" "2").delete "a").get "b" == some "2"
#guard (((LogStore.empty.put "a" "1").put "b" "2").delete "b").get "a" == some "1"
```

```commit
id: a
kind: choice
prompt: This `delete` removes the newest entry for the key instead of writing a delete marker. All three tests pass. After any sequence of `put` and `delete`, does `get` return what the model says?
choice: y | No: some sequence of operations makes `get` disagree with the model. | correct
choice: x | Yes: the tests cover deleting a key, keeping other keys, and both orders. | misc=M73
choice: z | Not settled: each operation can be checked on its own, but every sequence needs its own test. | misc=square-per-op-is-enough-alone
feedback: x | The tests sample three sequences, and each key in them is written once. A key written twice is in none of them, so none of them can see what happens to the older write. Passing tests say the code agrees with the model on those three sequences.
feedback: y | Right. The reveal shows the sequence, and REASON shows how one statement per operation, plus induction, covers every sequence.
feedback: z | There are infinitely many sequences, so testing them one by one never ends. It is also unnecessary: one statement per operation, proved for every state, plus an induction on the list of operations, covers every sequence. That is the plan of this lesson, and here a single sequence already settles the question.
```

The honest way to delete writes a new entry for the key with no value: `⟨k, none⟩` at the front of the log. Such an entry is called a **tombstone**: it marks the key as deleted and hides every older write to it. The model is a function from keys to optional values, `Model : Type := String → Option String` (`Option String` is `some v` or `none`, as in chapter 02). Here are the pieces the next question needs, from `examples/LogStoreSquare.lean`: reading a log, the model `s.view` that a log `s` stands for, the model's delete, and the tombstone `delete`:

```lean
/-- Read `k` from a log: the newest entry for `k` decides. -/
def replay : List Entry → String → Option String
  | [], _ => none
  | e :: rest, k => if k = e.key then e.val else replay rest k

/-- The abstraction function: the model a log stands for. -/
def LogStore.view (s : LogStore) : Model := replay s.log

/-- The model after deleting `k`. -/
def Model.delete (m : Model) (k : String) : Model :=
  fun k' => if k' = k then none else m k'

/-- Delete by writing a tombstone: a newer entry for `k` with no value. -/
def LogStore.delete (s : LogStore) (k : String) : LogStore := ⟨⟨k, none⟩ :: s.log⟩
```

The claim for `delete` reads `(s.delete k).view = s.view.delete k`: delete, then view; or view, then delete in the model.

```commit
id: b
kind: choice
prompt: With the tombstone `delete`, the claim is `(s.delete k).view = s.view.delete k`, for every log `s` and key `k`. What does its proof need?
choice: y | Induction on the log, because `view` reads the whole log. | misc=square-needs-induction
choice: x | Nothing beyond `rfl`: both sides compute to the same function. | correct
choice: z | `funext`, then a case split on whether the key asked about is `k`, because `rfl` cannot see inside an `if`. | misc=rfl-stops-at-if
feedback: x | Right. Both sides compute to the same function of the key; LAB shows `rfl` closing it, and REASON shows the computation.
feedback: y | `view` reads the whole log, but `delete` changes only its front, and the reading looks at the front first. Lean computes both sides one step and meets the same `if`, with the old log untouched in both. Induction is for statements about every sequence of operations, later in this lesson.
feedback: z | That proof would work, but nothing forces the split. `rfl` unfolds both sides; here both become the same `if` with the same branches, and an `if` that appears identically on both sides needs no case split. REASON follows the unfolding.
```

## LAB

:::lab proof-theater model=25-refinement/examples/LogStoreSquare caption="What you're looking at: the write log's squares, each closed by rfl, then view_run, every list of operations, by induction. Step with Next and Previous or the arrow keys."
Start at `view_delete`, the claim of commit b, and step once: does `rfl` close the goal, and what was left to split? Then come back here for commit a.
:::

Commit a asked about the teammate's `delete`. `demos/DeleteResurrects.lean` runs the sequence put `"1"` under `"a"`, put `"2"` under `"a"`, delete `"a"` on both stores, prints each log after each step, newest entry first, and then reads `"a"`. In a log, `(a, 1)` is an entry for key `"a"` with value `"1"`, and `(a, none)` is a tombstone.

The teammate's `delete` (`dropNewest`):

| Step | Log, then the read |
|---|---|
| put `"a"` `"1"` | {{fact 25-refinement/demos/DeleteResurrects#drop1 eval}} |
| put `"a"` `"2"` | {{fact 25-refinement/demos/DeleteResurrects#drop2 eval}} |
| delete `"a"` | {{fact 25-refinement/demos/DeleteResurrects#drop3 eval}} |
| read `"a"` | {{fact 25-refinement/demos/DeleteResurrects#twoPuts eval}} |

The tombstone `delete`:

| Step | Log, then the read |
|---|---|
| put `"a"` `"1"` | {{fact 25-refinement/examples/LogStoreSquare#tomb1 eval}} |
| put `"a"` `"2"` | {{fact 25-refinement/examples/LogStoreSquare#tomb2 eval}} |
| delete `"a"` | {{fact 25-refinement/examples/LogStoreSquare#tomb3 eval}} |
| read `"a"` | {{fact 25-refinement/examples/LogStoreSquare#tombRead eval}} |

The model says `"a"` is gone. Which store agrees with it?

The second part of the lab is `view_run`, the claim for every list of operations. REASON defines its pieces under "Every sequence": `Op`, a put or a delete as a value; `LogStore.run` and `Model.run`, which run a list of operations one after the other, first operation first; and `view_apply`, the squares for `put` and `delete` packed into one statement. Step through `view_run`. Before you step past `simp only [LogStore.run, Model.run]`, predict: which store does the rest of the operations, `ops`, run from on the left side? Which of the next two lines handles the rest of the list, and which handles the first operation?

:::reveal a
No. The table in LAB is the sequence: put `"1"` under `"a"`, put `"2"` under `"a"`, delete `"a"`. The model says `"a"` is gone. The teammate's store answers {{fact 25-refinement/demos/DeleteResurrects#twoPuts eval}}: `dropNewest` removed the newest write, and the older write came back. Systems that delete this way have a name for it: a resurrected delete. None of the three tests writes a key twice, so none of them could see it.
:::

:::reveal b
`rfl` alone. Both sides compute to the same function: reading a log that starts with the tombstone `⟨k, none⟩` asks "is the key `k`?" first, and so does `Model.delete`. The theorem `view_delete` in `examples/LogStoreSquare.lean` is exactly this statement, proved by `rfl`; the file's verdict is {{fact 25-refinement/examples/LogStoreSquare verdict}}. No split is needed: the same `if` appears on both sides.
:::

:::misconception M73 src=chapters/25-refinement/demos/DeleteResurrects.lean
Three passing tests said the store and the model agree on three sequences. The resurrected delete needs a fourth sequence, one that writes a key twice. Refinement is a statement about every sequence, proved once, through a function from the fast state to the model.
:::

## REASON

If you picked "the tests cover it", you read three passing tests as a statement about every sequence of operations. Each test is one sequence. The bug needs a key written twice before the delete, and no test did that. A statement about every sequence has a different shape, and Lean can check it.

### Two states, one meaning

A **model** is the simple definition users are promised, short enough to read in one look. Here it is `Model`, a function from keys to optional values, with `Model.delete` from COMMIT and two more pieces:

```lean
/-- The model with no keys. -/
def Model.empty : Model := fun _ => none

/-- The model after writing `v` under `k`. -/
def Model.put (m : Model) (k v : String) : Model :=
  fun k' => if k' = k then some v else m k'
```

`Model.put m k v` is a new function: asked about `k`, it answers `some v`; asked about any other key `k'`, it asks the old model `m`. Nothing here is fast, and nothing needs to be.

The **implementation** is the code that runs. Here it is the write log:

:::familiar code
An append-only log is how log-structured storage engines and many databases record writes. Appending is cheap, nothing already written is changed, and after a crash the log can be read again from the start. Reads pay instead: they scan for the newest entry of their key.
:::

```lean
/-- One write in the log: a value, or `none` for a delete (a tombstone). -/
structure Entry where
  key : String
  val : Option String
  deriving Repr, DecidableEq

/-- The implementation: an append-only log of writes, newest first. -/
structure LogStore where
  log : List Entry
  deriving Repr
```

```lean
def LogStore.empty : LogStore := ⟨[]⟩
def LogStore.put (s : LogStore) (k v : String) : LogStore := ⟨⟨k, some v⟩ :: s.log⟩
def LogStore.get (s : LogStore) (k : String) : Option String := replay s.log k
```

With `replay`, `view` and the tombstone `delete` from COMMIT, that is the whole store.

### The abstraction function

`LogStore.view` is the **abstraction function**: it maps a state of the implementation to the model state it stands for. It is `replay` with the log filled in and the key left open, so `s.view` is a `Model`, a function from keys to optional values. It goes one way, from implementation to model. It never needs to go back, and it could not: many logs stand for the same model. `examples/LogStoreSquare.lean` builds two:

```lean
/-- Two writes to `"a"`; the older one is shadowed. -/
def twoWrites : LogStore := (LogStore.empty.put "a" "1").put "a" "2"

/-- One write to `"a"`. -/
def oneWrite : LogStore := LogStore.empty.put "a" "2"
```

Lean prints `twoWrites` as {{fact 25-refinement/examples/LogStoreSquare#logTwo eval}} and `oneWrite` as {{fact 25-refinement/examples/LogStoreSquare#logOne eval}}. The logs differ; every read agrees, because the older entry for `"a"` is never reached. The file checks both with `#guard`.

:::fold Write something before opening: a teammate proposes the inverse, a function from a model to "its" log. Which log would it pick?
There is no single answer: `twoWrites` and `oneWrite` both stand for the same model, and so do infinitely many longer logs. Worse, some models have no log at all: a model may give a value for infinitely many keys, and a log is finite. The refinement argument never needs this inverse. It only ever moves from the log down to the model.
:::

### The commuting square

There are two ways to go from a log `s` to a model state. Run the implementation's operation, then view the result. Or view first, then run the model's operation. Draw the four states as the corners of a square, and the two ways as its two paths from the top left corner to the bottom right. In mathematics a diagram **commutes** when every path between the same two corners gives the same result. The **commuting square** for an operation says that the two paths give the same model state, for every state and every argument. (`s.view.put k v` uses dot notation on a `Model`: it is `Model.put s.view k v`.)

:::figure I87 caption="What you're looking at: the square for put. Right then down, or down then right: both paths end at the same model state. The dotted sketch is a step that leaves the model unchanged, taught in 25-03." misread="refinement means equal outputs on tests"

Squares for the operations are most of refinement, but not all of it. Two more conditions tie the start and the reads:

:::math src=https://doi.org/10.1007/BF00289507
**Definition.** An implementation refines a model through an abstraction function `α`, from implementation states to model states, when three conditions hold.

1. Start: `α` maps the implementation's start state to the model's start state.
2. Squares: for every operation, every argument and every state `s`, `α` of the operation applied to `s` equals the model's operation applied to `α s`. ({{lesson 25-02}} weakens "every state" to every state that satisfies an invariant.)
3. Reads: for every state `s`, what the implementation answers equals what the model answers at `α s`.

This is C. A. R. Hoare's method (1972, cited in the Deeper box at the end of REASON). Conditions 1 and 2 make the model states follow the implementation states step by step; condition 3 makes the answers clients see agree. <!-- lint-allow: number reason=publication year -->
:::

For the write log, all three, from `examples/LogStoreSquare.lean`:

```lean
/-- Where both start: the empty log stands for the empty model. -/
theorem view_empty : LogStore.empty.view = Model.empty := by
  rfl -- @at e0

/-- The square for `put`: put then view, or view then the model's put. -/
theorem view_put (s : LogStore) (k v : String) : (s.put k v).view = s.view.put k v := by
  rfl -- @at p1

/-- The square for `delete`. -/
theorem view_delete (s : LogStore) (k : String) : (s.delete k).view = s.view.delete k := by
  rfl -- @at d1

/-- The square for reads: what `get` answers is what the model holds. -/
theorem get_eq_view (s : LogStore) (k : String) : s.get k = s.view k := by
  rfl -- @at g1
```

Why does `rfl` close `view_put`? Lean computes both sides, as a function of a key `k'`. The left side reads the log `⟨k, some v⟩ :: s.log`: the first entry is the new one, so `replay` asks `if k' = k then some v else replay s.log k'`. The right side is `Model.put` applied to `s.view`: `if k' = k then some v else s.view k'`, and `s.view k'` is `replay s.log k'`. The same `if` with the same branches. Each operation touches only the front of the log, where reading starts.

:::lean src=chapters/25-refinement/examples/LogStoreSquare.lean
`rfl` closes an equation when unfolding definitions makes both sides the same expression ({{lesson 07-01}}). Here each side is a function, and both unfold to the same function: the same `if` on the key, with the same branches.
:::

The On paper proof at the end of REASON compares the two functions key by key. `rfl` needs no such step here, because unfolding already makes both sides the same expression. When the two sides do not unfold to the same body, the proof compares them key by key with `funext` ({{lesson 07-04}}), as {{lesson 25-03}} does.

`get_eq_view` is condition 3, the square for reads. It is `rfl` because `get` and `view` both call `replay`; once `get` takes a shortcut, such as a cache, it needs a real proof, and this chapter's review is about one.

In the Core exercise, a check tries your square on sample inputs, so its arguments are bundled into one pair `p`, with `p.1` the store and `p.2` the key. Here is `view_delete` in that form:

```lean
theorem view_delete_pair : ∀ p : LogStore × String, (p.1.delete p.2).view = p.1.view.delete p.2 :=
  fun p => view_delete p.1 p.2
```

### One point refutes it

The teammate's `delete` has a square too, and it is false. `demos/DeleteResurrects.lean` asks Lean about one corner of it: one store, built by the three operations of the reveal, and one key.

:::read-the-error 25-refinement/demos/DeleteResurrects
- Lean marks the `decide` line, line {{fact 25-refinement/demos/DeleteResurrects first_error_line}}, the last proof of the file. The three `#guard` lines above it passed.
- "Tactic `decide` proved that the proposition … is false": `decide` evaluated both sides at that store and that key. The left side reads the log after the delete; the `#eval` in the file shows it answers {{fact 25-refinement/demos/DeleteResurrects#twoPuts eval}}. The right side is `Model.delete`, which answers `none` at `"a"`.
- The real cause is in `dropNewest`, not in the proof: it removes the newest entry for `"a"` and leaves the older one, which `replay` then finds.
- In the statement, `(… .view.delete "a") "a"` is the model after deleting `"a"`, asked about `"a"`: the first `"a"` is the key deleted, the second the key read.
- The fix is in the code: write a tombstone. With `⟨k, none⟩ :: s.log`, the square is `view_delete`, and `rfl` proves it for every store and key.
:::

One point where the two paths differ refutes a square; no number of agreeing points proves one.

### Every sequence

An operation is a value, and running a list runs its operations one after the other, first operation first:

```lean
/-- One operation a client can send. -/
inductive Op where
  | put (k v : String)
  | delete (k : String)
  deriving Repr
```

```lean
/-- Run a list of operations on the log, first operation first. -/
def LogStore.run (s : LogStore) : List Op → LogStore
  | [] => s
  | op :: ops => (s.apply op).run ops

/-- Run a list of operations on the model, first operation first. -/
def Model.run (m : Model) : List Op → Model
  | [] => m
  | op :: ops => (m.apply op).run ops
```

`s.apply op` runs one operation on the log, and `m.apply op` on the model. `view_apply` packs the squares for `put` and `delete` into one statement, `(s.apply op).view = s.view.apply op`; `view_run`, stepped through in LAB, covers every list. Right after its `induction` step, each goal carries a tag naming the constructor of `List` it comes from. In the goal for a nonempty list the names end in `✝`, as in {{lesson 07-03}}: Lean made them up, and you cannot type them. The line `case cons op ops ih =>` picks that goal and names its parts: `op` for the first operation, `ops` for the rest, and `ih` for the induction hypothesis.

With the start square and the read square, the three conditions give what a client sees:

```lean
theorem get_run (ops : List Op) (k : String) :
    (LogStore.empty.run ops).get k = (Model.empty.run ops) k := by
  rw [get_eq_view, view_run, view_empty] -- @at gr1
```

The goal before that one line:

:::state 25-refinement/examples/LogStoreSquare@gr1 before

`get_eq_view` turns the read into a view, `view_run` moves the view past the whole list, and `view_empty` turns the start into the empty model. Here is the picture of `view_run`, one square per operation, stacked side by side:

:::figure I2501 caption="What you're looking at: logs on top, model states below, view arrows down. The first cell is one square (view_apply); the shaded rest is ih, the same claim from s₁, so the induction generalizes s. Glued: view_run." misread="each square is a separate test of one sequence"

A **trace** is the sequence of states a system passes through as it runs. `view_run`, applied to every prefix of the list, says that every trace of the log, seen through `view` state by state, is a trace of the model. Many-to-one does no harm: two different logs on the way may stand for the same model state, and the reads never see the difference.

### Same shape, two worlds

The binary counter and the write log share a picture: a representation, an operation on it, and an abstraction function down to something simpler.

:::two-handed math name="the binary counter"
A natural number can be stored as a list of bits, least significant bit first, and incremented on the bits with a carry. `val` reads the number back: it is the abstraction function. In `examples/BinaryCounter.lean`:

```lean
def val : List Bool → Nat
  | [] => 0
  | false :: bs => 2 * val bs
  | true :: bs => 2 * val bs + 1

/-- Add one on the bits: a 0 bit becomes 1 and the carry stops; a 1 bit becomes 0 and carries. -/
def inc : List Bool → List Bool
  | [] => [true]
  | false :: bs => true :: bs
  | true :: bs => false :: inc bs
```

`val [true, true, false, true]` is {{fact 25-refinement/examples/BinaryCounter#v11 eval}}; `inc` turns that list into {{fact 25-refinement/examples/BinaryCounter#inc11 eval}}, which `val` reads as {{fact 25-refinement/examples/BinaryCounter#v12 eval}}. The square says `val (inc bs) = val bs + 1` for every list: increment, then read, or read, then add one. Here one operation already needs induction, because the carry can run through the whole list:

```lean
theorem val_inc (bs : List Bool) : val (inc bs) = val bs + 1 := by
  induction bs with -- @at c1
  | nil => rfl -- @at c0
  | cons b bs ih =>
    cases b with -- @at c2
    | false =>
      simp only [inc, val] -- @at c3
    | true =>
      simp only [inc, val, ih] -- @at c4
      omega -- @at c5
```

A 0 bit absorbs the carry, and both sides become `2 * val bs + 1`. A 1 bit passes it on, and `ih`, the square for the shorter list, finishes the job. `val` is many-to-one as well: `[true]` and `[true, false]` both stand for one, and the file checks it.
:::

:::two-handed code name="the write log"
Each square of the write log is `rfl`; the induction is on the list of operations:

```lean
/-- Both squares, as one statement about any operation. -/
theorem view_apply (s : LogStore) (op : Op) : (s.apply op).view = s.view.apply op := by
  cases op with -- @at a1
  | put k v => rfl -- @at a2
  | delete k => rfl -- @at a3

/-- Every sequence: run the log then view, or view then run the model. Which store does the
step case need the hypothesis for? -/
theorem view_run (ops : List Op) (s : LogStore) : (s.run ops).view = s.view.run ops := by
  induction ops generalizing s -- @at r1
  case nil =>
    rfl -- @at r0
  case cons op ops ih =>
    simp only [LogStore.run, Model.run] -- @at r2
    rw [ih] -- @at r3
    rw [view_apply] -- @at r4
```

After `simp only`, the left side runs the rest, `ops`, from `s.apply op`, not from `s`. That is why the induction generalizes `s`, as in {{lesson 08-04}}: `ih` must hold for every store. `rw [ih]` handles the rest of the list, and `rw [view_apply]`, one square, handles the first operation. Squares glued by induction: that is refinement.
:::

In the binary counter the work is in the single operation; in the write log each operation is free, and the work is in the sequence.

:::paper
Claim: for every log `s` and keys `k` and `k'`, reading `k'` in `s.delete k` gives what the model `s.view.delete k` gives at `k'`. The new log starts with the tombstone for `k`. If `k'` is `k`, the reading meets the tombstone first and answers `none`, as `Model.delete` does. Otherwise it skips the tombstone and reads the old log at `k'`, which is `s.view k'`, the answer `Model.delete` gives too. The two functions agree at every key, so they are equal.
:::

:::not-proved scope=system
`view_run` and `get_run` say: for every starting store, run by one client with no concurrency, and every finite list of `put` and `delete`, reads agree with the model. It does not say the model is what users want. Nothing here covers two clients at once, a crash in the middle of a write, what reaches the disk, how long the log grows (compaction, {{lesson 25-03}}), or how long a read takes. It is about these Lean definitions, not about compiled code that may run in their place ({{lesson 25-04}}). Its axioms: {{fact 25-refinement/examples/LogStoreSquare axioms}}.
:::

:::from-code
`view` is the function you write when you compare a value object by what it means rather than how it is stored, an `equals` that ignores internal layout, made into a real function and then proved about. A property-based test samples the square: it draws random stores and operations and checks both paths. The theorem quantifies over all of them. Tests remain the right tool for code the proof does not cover; {{lesson 25-05}} uses the model as a test oracle.
:::

:::from-math
`List Op` is the free monoid on the operations: words in the letters `put k v` and `delete k`, multiplied by concatenation. `run` is an action of that monoid on logs, and another on models: running a concatenation runs the first word, then the second. `view_apply` says that `view` is equivariant on the generators, `view ∘ put = put' ∘ view`; `view_run` extends this to every word, by the usual induction on its length. Because of the squares, two logs with the same view still have the same view after any word: "same view" is a congruence for the action, so the quotient of logs by it inherits the operations, and the model states that logs reach are its classes. `view` is not onto: a model may give values at infinitely many keys, and no finite log does.
:::

:::deeper
The abstraction function comes from C. A. R. Hoare, "Proof of correctness of data representations" (Acta Informatica 1, 1972). Hoare pairs it with a **representation invariant**, a property every well-formed concrete state satisfies; the abstraction function needs to be defined only on those states. The write log needs no invariant, since every list of entries is a valid log; the ring buffer of {{lesson 25-02}} does. <!-- lint-allow: number reason=publication year and volume -->

For systems that run forever and take steps the model does not see, M. Abadi and L. Lamport, "The existence of refinement mappings" (Theoretical Computer Science 82, 1991), use a refinement mapping: a function from concrete states to abstract states such that every concrete step maps to an abstract step or to no change (a stuttering step, 25-03). Proving that each step maps correctly is a forward simulation; induction on the trace then gives trace inclusion. Their paper also shows when the mapping needs extra history or prophecy variables. <!-- lint-allow: number reason=publication year and volume -->

When one concrete state can stand for several model states, for example because the model has made a choice the code makes only later, no function from concrete to abstract states works; a relation between them takes its place (a simulation relation), and the prophecy variables of Abadi and Lamport answer the same problem. The sibling course [Every Possible Future: Hands-On Mastery of TLA+](https://indicogni.com/learn/tla-plus/) checks refinement with a model checker in its chapters on stuttering and refinement.
:::

## IN YOUR EDITOR

Open `chapters/25-refinement/examples/LogStoreSquare.lean` and put the cursor at the end of the `simp only [LogStore.run, Model.run]` line of `view_run`, line {{fact 25-refinement/examples/LogStoreSquare#r2 line}}. The Infoview shows:

:::state 25-refinement/examples/LogStoreSquare@r2 after

Which store does the rest of the operations run from on the left side? Then move the cursor to the two `rw` lines: what does each one change, and when does the goal close? Now try deleting `generalizing s` from the `induction` line. `demos/ViewRunStuck.lean` keeps that version, and this is its report:

{{output 25-refinement/demos/ViewRunStuck}}

`ih` is now about the store `s` only, and the goal needs it at `s.apply op`, so `rw [ih]` finds nothing to rewrite. Put `generalizing s` back.

Run this lesson's checks from the repository root:

```sh
./prove check 25-01
```

Each exercise reports "starter state" until you fill its GAPs. The worked example checks clean:

:::expected 25-refinement/examples/LogStoreSquare

## PRACTICE

**Warm-up** (`25-01-ex1`, 5 minutes): prove the squares for `delete`, reads and `modify` (which needs a case split), then compose two squares with `rw` for a `put` followed by a `delete`.

**Core** (`25-01-ex2`, 8 minutes): a web server's byte meter keeps every response size; its abstraction function is the total. Write the square for `record` as a statement, prove it, and let the check try it on wrong versions of `record`.

**Read the proof state** (`25-01-st`, off the clock): the proof states of `view_run`: how many goals the induction leaves, where the rest of the sequence starts, and which earlier result each step uses.

:::exercises

## EXPLAIN IT

Open `chapters/25-refinement/NOTES.md` (run `./prove notes 25` first if it does not exist yet) and answer the three prompts under 25-01, about the Core exercise `25-01-ex2`. For the second prompt, name a wrong `record` your statement rejects and a weaker statement that would let it through. For the third, say what the total does not tell a dashboard.

Compare your answers with "25-01 check your explanation" in `chapters/25-refinement/HINTS.md`.

## CARDS

```card
id: 25-01-a
q: Which way does an abstraction function go, and can two implementation states map to one model state?
a: From implementation to model; yes, many logs stand for the same reads, so it never needs to go back.
```

```card
id: 25-01-b
q: What does one commuting square prove, which two other conditions complete refinement, and what turns squares into a theorem about every sequence?
a: For every state and argument, operation-then-view equals view-then-model-operation. With the start square (view_empty) and the read square (get_eq_view), these are the three conditions of refinement; induction on the operation list (view_run) glues the squares into every sequence.
```
