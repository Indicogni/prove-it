---
id: 20-03
title: Arrays, hash maps and the cost model
minutes: 39
track: core
branch: software
lane: none
for_paths: []
experimental: false
explain: proof
introduces: []
constructs: [Std.HashMap, Std.HashMap.insert, Std.HashMap.getD, Std.HashMap.getD_insert_self, Std.HashMap.getD_insert, EquivBEq, LawfulHashable, Array.modify, Array.size_modify, Array.size_push, Array.set, Array.replicate, dbgTraceIfShared, Array.toList_modify, instEquivBEqOfLawfulBEq, instLawfulHashableOfLawfulBEq, PartialEquivBEq]
requires: []
lens: both
lab: tactic-predictor
lab_model: 20-programs-that-do-things/demos/BumpMoves
figures: [I71, I2031, I2032]
recall: [09-06-a, 20-02-a, 11-03-a]
skills: [search, abstraction]
milestone: 0
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

Three cards come back: the three ways to read an element of an array ({{lesson 09-06}}), what `deriving BEq` gives you and what it does not ({{lesson 20-02}}), and why a library search can fail on a goal the library does cover ({{lesson 11-03}}). Today an array gets a second face, the one it has in a running program; the `==` of a key type decides whether a hash map's lemmas apply; and the search ladder finds two facts about array sizes.

## COMMIT

<!-- lint-allow: number reason=2xx, 4xx and 5xx name classes of status codes, not counts -->
The web service of this chapter answers each request with a response, and each response carries a **status code**: a number from 100 to 599 whose first digit gives its class. 2xx means success, 3xx a redirection, 4xx a client error (the request was wrong) and 5xx a server error: a code `c` with `c ≥ 500`, read "c is at least 500" and typed `\ge`. The operations team keeps a **status histogram**: an array of counters, one **bucket** per class, so bucket 5 counts the 5xx responses.

A running program keeps its values in memory, a long row of numbered slots. An array is a run of neighbouring slots, a **block**, and a part of the program that **holds** the array refers to that block; it does not contain a copy.

:::figure I2032 caption="What you're looking at: memory as a row of slots. One array is a block of neighbouring slots, and two holders refer to the same block." misread="each holder has its own copy of the array"

Here is the update and two ways to use it, from `demos/SharedCopy.lean`:

```lean
def bumpBucket (hist : Array Nat) (i : Nat) : Array Nat :=
  (dbgTraceIfShared "copied" hist).modify i (· + 1)

def bumpTwice (n : Nat) : Array Nat :=
  let hist := Array.replicate n 0
  bumpBucket (bumpBucket hist 1) 1

def keepOld (n : Nat) : Array Nat × Array Nat :=
  let hist := Array.replicate n 0
  (hist, bumpBucket hist 1)
```

`Array.replicate n 0` is an array of `n` zeros. `(· + 1)` is the function that adds one ({{lesson 01-03}}), so `hist.modify i (· + 1)` is read "hist with one added at index i". `dbgTraceIfShared "copied" hist` is a debugging aid from the library: it hands back `hist` unchanged, and while the program runs it prints a line when `hist` is **shared**, that is, when some other part of the running program still holds the same array. An update of a shared array must copy it before it writes, so the line marks a copy.

```commit
id: a
kind: choice
prompt: Lean runs `#eval bumpTwice 4` and `#eval keepOld 4`. `dbgTraceIfShared` prints a line when the array it is handed is still held elsewhere. Which run prints that line?
choice: x | Only `keepOld 4`: its pair still needs the old array while the update runs. | correct
choice: y | Both: a pure function cannot change an array, so every update copies. | misc=pure-update-always-copies
choice: z | Neither: `modify` always updates the array in place. | misc=M64
choice: w | Only `bumpTwice 4`: it updates the same array twice, so the second update finds it shared. | misc=update-twice-copies
feedback: x | Right. `keepOld` returns `hist` itself beside the bumped histogram, so while `bumpBucket` runs, the old array is still needed: it has two holders. In `bumpTwice` each array is used once and then never again.
feedback: y | In the logic every update gives a new array value, so that half is right. The running program is another matter: when nothing else holds the old array, nobody can tell whether its memory was reused, and the update reuses it. The reveal shows `bumpTwice` printing no line.
feedback: z | Writing in place destroys the old contents. When something else still holds the array, as the pair in `keepOld` does, writing in place would change what that holder sees, so the update copies first.
feedback: w | The second update receives the array the first one returned, and nothing else holds that array: `hist` was handed to the inner call and is not used again. An array is not shared because it was updated twice; it is shared when it is held twice.
```

The second question is about counting. A **client** is a program that sends requests to the service; it sends an id number with each request, its **client id**. A rate limiter, which refuses a client that sends too many requests, counts the requests of each client in a **hash map**: a table that stores one value per key. The counter is from `examples/ClientCounts.lean`:

```lean
def bump (m : Std.HashMap ClientId Nat) (c : ClientId) : Std.HashMap ClientId Nat :=
  m.insert c (m.getD c 0 + 1)
```

`m.getD c 0` is read "m's value at c, or 0": `getD` gets the value stored under the key `c`, or the default `0` when `c` is missing. `m.insert c v` is read "m with v stored under c". `{}` is the empty map, and `⟨1⟩` is the client with id 1; the file defines the key type with the two instances a hash map asks for, by deriving them:

```lean
structure ClientId where
  n : Nat
  deriving DecidableEq, Hashable, Repr
```

```commit
id: b
kind: number
prompt: Start from the empty map and count three requests, from client 1, then client 2, then client 1 again: `bump (bump (bump {} ⟨1⟩) ⟨2⟩) ⟨1⟩`. What does `getD ⟨1⟩ 0` return for that map?
answer: {{fact 20-programs-that-do-things/examples/ClientCounts#count1 eval}}
band: exact | Right: client 1 sent two requests. The second bump for client 1 read the stored count and stored one more in its place.
band: low | Too small. If you said 0, you read the default as the answer: `getD` returns its default only when the key is missing, and the first bump stored client 1. | misc=getd-always-default
band: high | Too large: three requests were counted in all, and only some were from client 1. The map keeps one count per key. | misc=bump-counts-all
band: =1 | If you said 1, you expected `insert` to keep the value already stored under client 1, or to store a second entry beside it that `getD` never finds. `insert` replaces the stored value. | misc=insert-keeps-old-value
band: =3 | If you said 3, you counted every request, from both clients. The map keeps one count per key, and `getD ⟨1⟩ 0` reads client 1's count only. | misc=bump-counts-all
band: other | If you said 4, you counted more requests than the map was given. Count the bumps whose client is client 1, one per request. | misc=bump-counts-all
```

## LAB

:::reveal a
"Only `keepOld 4`". `demos/SharedCopy.lean` pins what each run prints:

```lean
/-- info: #[0, 2, 0, 0] -/
#guard_msgs in
#eval bumpTwice 4

/--
info: shared RC copied
---
info: (#[0, 0, 0, 0], #[0, 1, 0, 0])
-/
#guard_msgs in
#eval keepOld 4
```

`bumpTwice 4` prints only its result. `keepOld 4` prints the trace first (the library puts `shared RC` before your message; RC stands for reference count, explained below), then the pair: the old histogram, still all zeros, and the new one with bucket 1 bumped. The copy is what kept the old one intact.
:::

:::reveal b
{{fact 20-programs-that-do-things/examples/ClientCounts#count1 eval}}. The same map gives {{fact 20-programs-that-do-things/examples/ClientCounts#count2 eval}} for client 2: one count per key, and `insert` replaced client 1's count instead of adding a second entry.
:::

Now commit b as a theorem: after a bump, the count for that client is one more. `demos/BumpMoves.lean` states it twice, word for word, for two client id types: `DerivedClient` derives `BEq, Hashable`, and `DecidedClient` derives `DecidableEq, Hashable`. Both counters run and count the same.

:::lab tactic-predictor model=20-programs-that-do-things/demos/BumpMoves caption="What you're looking at: the bump_count goal for two client id types, one deriving BEq and one deriving DecidableEq, with the same five moves. Lean ran each move on each goal."
Start with `DerivedClient`. For each move, say whether it closes the goal, fails, or leaves a goal. Then switch to `DecidedClient` and predict again before you look.
:::

## REASON

:::misconception M64 src=chapters/20-programs-that-do-things/demos/SharedCopy.lean
If you picked "neither", you read `modify` (and `Array.set`, which replaces one element) as a write into memory that always happens in place. It happens in place only when nothing else holds the array. `keepOld` held it twice, so the update copied it first. Either way the result is the same array value, and so is everything a proof can say about it.
:::

Three threads follow: an array's two faces, in a proof and in the running program; a hash map and the two promises its lemmas ask of a key type; and a search for two size facts.

### What a proof sees

{{lesson 09-06}} asked Lean what an `Array` is (`demos/ArrayIsAList.lean`): a structure with one field, `Array.toList : List α`. To the logic, an array is a list in a wrapper, and its operations are list operations. `Array.set` makes a new array whose list is the old list with element `i` replaced: its definition is one line, `{ toList := xs.toList.set i v }` (`demos/ArraySetModel.lean`; the fold "the definitions, as Lean prints them" shows both cards). `Array.push` is a list operation in the same way; {{name Array.modify}} is defined through `Array.modifyM`, which calls `set` (both printed in the same demo). `CONCEPTS.md` shows `push` and the theorem `Array.toList_modify`.

:::deeper the definitions, as Lean prints them
```lean
/--
info: structure Array.{u} (α : Type u) : Type u
number of parameters: 1
fields:
  Array.toList : List α
constructor:
  Array.mk.{u} {α : Type u} (toList : List α) : Array α
-/
#guard_msgs in
#print Array
```

```lean
/--
info: def Array.set.{u_1} : {α : Type u_1} →
  (xs : Array α) → (i : Nat) → α → autoParam (i < xs.size) Array.set._auto_1 → Array α :=
fun {α} xs i v h => { toList := xs.toList.set i v }
-/
#guard_msgs (whitespace := lax) in
#print Array.set
```

The last line of `Array.set` is the whole definition.
:::

Nothing here mentions memory, sharing or copies. That is why a proof about arrays can work on lists and use induction.

### What the running program does

The compiled program stores an array as one block of memory, elements side by side, and a list as one cell per element, each pointing to the next.

:::deeper lists and arrays in memory
The compiled program stores the two types differently. The [reference manual's page on lists](https://lean-lang.org/doc/reference/4.36.0/Basic-Types/Linked-Lists/) says they are linked lists, "with a pointer indirection for each element"; its [page on arrays](https://lean-lang.org/doc/reference/4.36.0/Basic-Types/Arrays/) describes one block of memory with the elements side by side, with room to grow at the end.

| | `List` | `Array` |
|---|---|---|
| In the logic | the constructors `[]` and `::` | a structure around a `List` |
| In memory | one cell per element, each pointing to the next | one block, elements side by side |
| Reading element `i` | walks from the front | goes to position `i` directly |
| Cheap to add | at the front: `x :: xs` reuses `xs` | at the end: `a.push x`, while the block has room |
| Proofs | induction on the list | the same, through `toList` |
:::

### In place, or copied

How does an update of an array, in a language where values never change, avoid copying the whole block every time? The runtime (the support code inside every compiled Lean program) keeps, for each value it allocated, a **reference count**: the number of places that still hold it ([reference manual, reference counting](https://lean-lang.org/doc/reference/4.36.0/Run-Time-Code/Reference-Counting/); Ullrich and de Moura, "Counting Immutable Beans", IFL 2019). When an update such as `modify`, `set` or `push` receives an array whose count is one, it holds the only reference. No one else can ever look at the old contents, so it writes into the same block. When the count is more than one, writing there would change what the other holder sees, so the update **allocates** (reserves) a new block, copies the elements, and then writes. The manual's arrays page puts it in one line: "Updating a shared array rules out mutation, and requires time linear in the size of the array." The rule belongs to the runtime that compiled code uses (the reference-counting page above), so a built executable copies `keepOld`'s array as the `#eval` run did.

:::figure I71 caption="What you're looking at: the same update of a histogram twice. Held once, it writes into block A itself. Held twice, it copies to a new block B first, and block A stays as it was." misread="`Array.set` always takes the same time, whatever the size of the array"

`bumpTwice` is the top panel: `hist` goes into the inner `bumpBucket` and is never used again, and the inner result goes into the outer one the same way. `keepOld` is the bottom panel: the first slot of the pair it returns still needs `hist`, so the update had two holders and copied.

This matters for real code. A service that keeps yesterday's histogram for comparison holds an old version on purpose, and each update of that version copies the array. A loop that passes its array from pass to pass, as `let mut` does ({{lesson 20-01}}), keeps one holder and writes in place. So the claim "this **ring buffer** never allocates" (never reserves a new block of memory), said of a fixed-size array buffer that overwrites its oldest entry, holds only while no caller keeps an old buffer; {{lesson 25-02}} says the same.

None of this reaches the logic. Both panels of I71 end with the same array value, and a theorem about `bumpBucket` holds for both.

### A hash map with your own key

What does a proof see of a hash map? Not an abstract table from keys to values. Underneath {{name Std.HashMap}}, two structures down, is a raw map: a size and an array of **buckets** (the fold "the structure under `Std.HashMap`" prints it).

:::deeper the structure under `Std.HashMap`
`Std.HashMap` is a structure around a `Std.DHashMap`, which pairs a raw map with a proof that it is well formed. The raw map, from `demos/HashMapRaw.lean`:

```lean
/--
info: structure Std.DHashMap.Raw.{u, v} (α : Type u) (β : α → Type v) : Type (max u v)
number of parameters: 2
fields:
  Std.DHashMap.Raw.size : Nat
  Std.DHashMap.Raw.buckets : Array (Std.DHashMap.Internal.AssocList α β)
constructor:
  Std.DHashMap.Raw.mk.{u, v} {α : Type u} {β : α → Type v} (size : Nat)
    (buckets : Array (Std.DHashMap.Internal.AssocList α β)) : Std.DHashMap.Raw α β
-/
#guard_msgs in
#print Std.DHashMap.Raw
```

An `AssocList` is a list of key-value pairs.
:::

Each bucket is a short list of entries. To find a key `k`, `getD` computes `hash k`, a number, and searches only the bucket that number picks, comparing the keys there with `==` (read "test-equals", {{lesson 20-02}}). So `Std.HashMap α β` asks for both, `[BEq α] [Hashable α]` (card in `demos/CostModelCards.lean`).

:::figure I2031 caption="What you're looking at: getD searches only the bucket hash k picks. If two == keys hash to different buckets, the lookup misses. getD_insert_self asks for both promises below." misread="a hash map lookup compares the key with every stored key"

A teammate's counter (`demos/HashMapDerivedBEq.lean`) is the `DerivedClient` of the LAB: it gives `ClientId` the two instances by `deriving BEq, Hashable`. The counter runs, and the demo pins the same count as commit b. Then the teammate asks `simp` for the theorem:

```lean
theorem bump_count (m : Std.HashMap ClientId Nat) (c : ClientId) :
    (bump m c).getD c 0 = m.getD c 0 + 1 := by
  simp [bump]
```

:::read-the-error 20-programs-that-do-things/demos/HashMapDerivedBEq
- Lean underlines the `by` at the end of the statement, on line {{fact 20-programs-that-do-things/demos/HashMapDerivedBEq first_error_line}}: the proof ran to its end with a goal still open, and the message lists that goal.
- The goal still shows `insert` and `getD` at the same key. `simp` unfolded `bump` and then stopped. It did not fail loudly: `simp` raised no error of its own, and the only sign is the leftover goal.
- The cause is in the card of the lemma for this shape: {{name Std.HashMap.getD_insert_self}} asks for `[EquivBEq α] [LawfulHashable α]` (below). `deriving BEq, Hashable` gives neither, so `simp` cannot use the lemma.
- The fix is `deriving DecidableEq, Hashable` (`demos/HashMapLawful.lean`): with no other change, `simp [bump]` closes the goal.
:::

```lean
/--
info: Std.HashMap.getD_insert_self.{u, v} {α : Type u} {β : Type v} {x✝ : BEq α}
  {x✝¹ : Hashable α} {m : Std.HashMap α β} [EquivBEq α] [LawfulHashable α] {k : α}
  {fallback v : β} : (m.insert k v).getD k fallback = v
-/
#guard_msgs (whitespace := lax) in
#check Std.HashMap.getD_insert_self
```

Read it: for any map, looking up a key right after storing `v` under that same key gives `v`, provided the key type's `==` is an equivalence ({{name EquivBEq}}) and equal keys hash alike ({{name LawfulHashable}}). Two arguments print in braces with made-up names, `{x✝ : BEq α}` and `{x✝¹ : Hashable α}`. Braces mark an argument Lean fills from the types of the others (here from the type of `m`), not by instance search; `x✝` is a name Lean made up, which you cannot type. The square brackets, `[EquivBEq α] [LawfulHashable α]`, are found by instance search, as in {{lesson 20-02}}.

Where do those two come from after the fix? `#synth` asks Lean to find an instance and print its name; from `demos/HashMapLawful.lean`:

```lean
/-- info: instEquivBEqOfLawfulBEq -/
#guard_msgs in
#synth EquivBEq ClientId

/-- info: instLawfulHashableOfLawfulBEq -/
#guard_msgs in
#synth LawfulHashable ClientId
```

Both are built from `LawfulBEq ClientId`, which `deriving DecidableEq` brings and `deriving BEq` does not. This is {{lesson 20-02}} one level up, and it is the whole story of the LAB: on `DerivedClient`, the two moves that name `Std.HashMap.getD_insert_self` fail because instance search finds no `EquivBEq` (the `rw` also finds no `LawfulHashable`), and the three `simp` moves stop at the goal with `insert` and `getD` at the same key. On `DecidedClient`, every move closes the goal except `simp only [bump]`, which only unfolds.

In the worked file, `bump_count` takes two steps. After `simp only [bump]` the goal is the leftover goal of the error, and `Std.HashMap.getD_insert_self` closes it:

:::state 20-programs-that-do-things/examples/ClientCounts@c1 after

For a lookup at another key, the Core exercise uses {{name Std.HashMap.getD_insert}}; `CONCEPTS.md` ("More from the lesson") reads its card.

:::from-math
`EquivBEq` asks that `==` be reflexive, symmetric and transitive, an equivalence relation on keys (`#print EquivBEq` in `demos/CostModelCards.lean`), and `LawfulHashable` that `a == b` imply `hash a = hash b`: the hash is constant on each class, so it factors through the quotient. That is what a lookup needs, since any stored key equal to `k` then sits in the bucket `hash k` picks. With a lawful `==`, the classes are single values and both conditions hold for free. With `EquivBEq` and a hash that respects `==` (`LawfulHashable`; for the `Hour` of {{lesson 20-02}}, a hash of `count % 12`), the lemmas hold for a coarser `==`, with keys read up to the equivalence. `demos/HourBuckets.lean` stores `"one"` under hour 1 and looks up hour 13: with a derived hash it gets {{fact 20-programs-that-do-things/demos/HourBuckets#derived eval}}, a miss; with the hash of `count % 12` and both instances proved, {{fact 20-programs-that-do-things/demos/HourBuckets#position eval}}.
:::

:::from-code
Java's documentation of `Object.hashCode` states the same contract: objects equal under `equals` must return the same hash code, and `HashMap` relies on it. Rust's `Hash` trait documents `k1 == k2 -> hash(k1) == hash(k2)`. In both languages it is a documented rule that the compiler does not check. In Lean it is a class with a proof field, and a lemma that needs it asks for an instance.
:::

### Find the size lemma

Back to the histogram, and the ladder of {{lesson 11-03}}. Counting a response must never lose a bucket: in `examples/BucketSizes.lean`, `bumpBucket` is the update without the trace, and the goal is `(bumpBucket hist i).size = hist.size`. No library lemma mentions `bumpBucket`, a name of this file, so a search on the goal as written finds nothing. After `unfold bumpBucket` the goal shows `Array.modify`:

:::state 20-programs-that-do-things/examples/BucketSizes@p1 after

There `exact?` closes it and prints the lemma it used (`demos/SizeSearch.lean`):

```lean
/--
info: Try this:
  [apply] exact Array.size_modify
-/
#guard_msgs in
example (hist : Array Nat) (i : Nat) : (hist.modify i (· + 1)).size = hist.size := by
  exact?
```

Its card reads "the size of a modify is the size":

```lean
/--
info: Array.size_modify.{u_1} {α : Type u_1} {xs : Array α} {i : Nat} {f : α → α} :
  (xs.modify i f).size = xs.size
-/
#guard_msgs (whitespace := lax) in
#check Array.size_modify
```

Every argument is in braces, so `exact Array.size_modify` needs none. A new bucket at the end is a push; guess the name, "size of a push", and check it:

```lean
/-- info: Array.size_push.{u} {α : Type u} {xs : Array α} (v : α) : (xs.push v).size = xs.size + 1 -/
#guard_msgs in
#check Array.size_push
```

Its value `v` is explicit, so a proof writes it: `Array.size_push 0` for an empty bucket. The Warm-up proves both facts.

:::paper
`bump_count`, as you would write it. By definition, `bump m c` is `m` with the value `m(c) + 1` stored under `c`, where `m(c)` means the count stored for `c`, or 0. Looking up a key right after storing a value under it gives that value. That fact holds for any key type whose `==` is an equivalence and whose equal keys hash alike, and `ClientId` meets both because its `==` is equality. So the count of `c` after the bump is `m(c) + 1`.
:::

:::not-proved
`bump_count` is about `insert` and `getD` as the library defines them on its bucket array. It says nothing about where entries sit in memory, how well `hash` spreads the client ids over the buckets, how long a lookup takes, or whether an update copied. In-place updates, hash quality, time and memory are properties of the compiled program and the runtime, which are trusted here, not proved. Axioms of the worked file: {{fact 20-programs-that-do-things/examples/ClientCounts axioms}}.
:::

## IN YOUR EDITOR

Open `chapters/20-programs-that-do-things/examples/ClientCounts.lean` and put the cursor at the end of line {{fact 20-programs-that-do-things/examples/ClientCounts#c1 line}}, the line `simp only [bump]` in `bump_count`. The Infoview shows the goal before and after that line:

:::state 20-programs-that-do-things/examples/ClientCounts@c1 both

Change `deriving DecidableEq, Hashable` to `deriving BEq, Hashable` and read what Lean says at the next line; then undo the change, so that the file matches the course again. Now open this lesson's Core file, `chapters/20-programs-that-do-things/exercises/03-ex2-count-per-client/RateCounter.lean`, and check the lesson's exercises from the repository root:

```sh
./prove check 20-03
```

Each item reports its starter state until you fill its GAPs. For the Core file you should see:

:::expected 20-programs-that-do-things/exercises/03-ex2-count-per-client/RateCounter

## PRACTICE

**Warm-up** (`20-03-ex1`, about 5 minutes): find and name the two size facts for the histogram, `bumpBucket_size` and `addBucket_size`. `simp`, `grind` and the search tactics are turned off in the check, so your finished file names its lemmas.

**Core** (`20-03-ex2`, about 8 minutes): the rate limiter's counter. Prove that a bump adds one to the bumped client's count and leaves every other client's count alone, and show that the second theorem applies to a real pair of clients.

**Read the proof state** (`20-03-st`, off the clock): ask Lean which `==` the counter of `demos/HashMapDerivedBEq.lean` uses, derive the promise in a copy of your own and see what changes, read the goal after unfolding two bumps, then prove that two bumps add two.

:::exercises

## EXPLAIN IT

Open `chapters/20-programs-that-do-things/NOTES.md` (run `./prove notes 20` first if it does not exist yet) and answer the three prompts under 20-03, about the Core exercise. In the third answer, name one property of the running program that `bump_other` does not cover.

Compare your answers with "20-03 check your explanation" in `chapters/20-programs-that-do-things/HINTS.md`.

## CARDS

```card
id: 20-03-a
q: When does an update to an `Array` copy it?
a: When another part of the program still holds the array; then the runtime copies before it writes. The logic sees a new array either way.
```

```card
id: 20-03-b
q: Which two instances do the `Std.HashMap` lemmas need of the key type, and how do you get them?
a: `EquivBEq` and `LawfulHashable`; `deriving DecidableEq, Hashable` gives both through `LawfulBEq`.
```
