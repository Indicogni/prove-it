---
id: 21-02
title: Subtypes
minutes: 42
track: core
branch: software
lane: none
for_paths: []
experimental: false
explain: proof
introduces: [ext, subst]
constructs: ["{x : α // p x}", ".val", ".property", abbrev]
requires: []
lens: both
lab: proof-theater
lab_model: 21-invariants-in-types/examples/PortCheck
figures: [I33, I2105]
recall: [21-01-a, 03-01-b, 12-03-b]
skills: [abstraction, adversarial-inputs]
milestone: 0
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

Three cards come back: why a plain `if` before `fields[2]` fails and what fixes it ({{lesson 21-01}}), how to read `h : P` when `P` is a statement ({{lesson 03-01}}), and why a guard such as `0 < a` belongs in a statement ({{lesson 12-03}}). The first matters most. In {{lesson 21-01}} the proof `h` of a check lived inside one branch of an `if`. Today the proof moves into the value itself.

## COMMIT

The edge service from {{lesson 21-01}} listens on a TCP port, and a TCP port is a number below 65536. This lesson gives ports a type of their own, `Port`. A value of `Port` is a number together with a proof that the number is below 65536, like the pairs of {{lesson 02-01}}, where the second part is a proof. For a port `p`, `p.val` is its number.

```commit
id: a
kind: choice
prompt: You hold two ports `p q : Port` and `h : p.val = q.val`, "their numbers are equal". The goal is `p = q`. Does `rw [h]` close it?
choice: x | Yes: `h` says the ports have the same number, and `rw` replaces one by the other. | misc=rw-closes-subtype-eq
choice: y | No: the goal mentions `p`, not `p.val`, so `rw` finds nothing to replace. | correct
choice: z | No: two ports with the same number may differ in their proofs, so they need not be equal. | misc=subtype-eq-needs-proofs
feedback: x | `rw [h]` looks for the left side of `h`, `p.val`, in the text of the goal ({{lesson 07-02}}). The goal `p = q` talks about ports, and `p.val` does not occur in it. A rewrite never steps from a pair to its parts.
feedback: z | The two ports are equal, so the claim is true. Lean treats any two proofs of the same statement as equal, so the proof part can never tell two ports apart. The trouble is only that `rw` cannot see it: REASON shows the move that can.
```

The edge service reads its port from its config file once, when it starts, with a parser `Port.parse?` that checks the bound and returns a `Port`. Then it serves a thousand requests on that port.

```commit
id: b
kind: choice
prompt: How many times is the bound `n < 65536` checked while the edge service runs, for that one port?
choice: y | Once, inside `Port.parse?`; after that, the proof travels with the number. | correct
choice: x | A thousand times: once per request, before each use of the port. | misc=subtype-rechecked
choice: z | Never: Lean proves the bound when it checks the file, for any number. | misc=bound-proved-for-input
feedback: x | Nothing in a request handler checks the port again. The value carries a proof of the bound, built once, and a proof needs no checking while the program runs: Lean checked it when it checked the file.
feedback: z | The number comes from a config file, so nobody knows it when Lean checks the file. What Lean proves then is weaker: "if the check passes, the number is below 65536". The check itself, the `if h :` inside `Port.parse?`, runs while the service runs, once for this number.
```

## LAB

Settle commit a first. The predictor below holds the goal of commit a, `p = q` with `h : p.val = q.val`, and four first moves; Lean ran each one on that goal.

:::lab tactic-predictor model=21-invariants-in-types/examples/PortEq caption="What you're looking at: commit a's goal p = q about two ports, with h saying their numbers are equal, and four first moves; Lean ran each one on this goal."
Before you reveal each move, say whether it closes the goal, leaves a goal, or fails. Here is what each move does. `rw [h]`, commit a's move, finds the left side of `h`, `p.val`, in the goal and replaces it by the right side ({{lesson 07-02}}). `exact h` offers `h` itself as the proof of the goal. `subst h`, new in this lesson, takes an equation with a variable standing alone on one side and replaces that variable everywhere. `ext`, also new, turns an equation between two values built from parts into an equation between the parts that hold data.
:::

Then the second lab, about the parser of commit b.

:::lab proof-theater model=21-invariants-in-types/examples/PortCheck caption="What you're looking at: the proof that a parsed port carries the number it was parsed from, one tactic at a time, with Lean's own goals after each step."
Step through `parse_val`. Before each step, say what will change. Two moments matter: after `split at hp`, what does each case know about `n`? And after `subst hp`, which variable has disappeared from the context?
:::

The theorem says: if `Port.parse? n` returned `some p`, then the number inside `p` is `n`. The proof opens the parser with `unfold … at hp` ({{lesson 07-01}}) and splits its `if` with `split at hp` ({{lesson 09-01}}), which gives one case where the check passed and one where it failed. In each case the new fact appears as `h✝`, read "h, inaccessible": a name made up by Lean, which a proof cannot refer to by typing it ({{lesson 21-01}}). The two tactics new in this lesson are `subst`, which you meet in this lab, and `ext`, which REASON explains.

:::reveal a
No. Lean refuses, and the message says why: it looked for `p.val` in the goal and did not find it.

{{output 21-invariants-in-types/demos/RwNotExt}}

The goal is about ports. To use `h`, first turn it into a goal about their numbers. In the predictor, `ext` did that and left the goal `p.val = q.val`, which `exact h` closes; `exact h` alone and `subst h` failed. REASON explains each.
:::

:::reveal b
Once. `Port.parse?` runs its `if h : n < 65536` when the config is read; if the check passes, the port it returns holds the number and the proof `h`. Every later use takes the proof from the value, and nothing checks the bound again. In the lab, the case `isTrue` after `split at hp` shows the proof as `h✝`, and it is the second part of the pair `⟨n, h✝⟩`.
:::

## REASON

### A proof stored with its value

In {{lesson 21-01}}, `if h : i < fields.size then fields[i] else fallback` gave you a proof `h`, but only inside the `then` branch. Once the `if` ended, so did `h`. A function that wants the fact later must check again, or ask its caller for a hypothesis. A **subtype** keeps the proof: it stores it with the value.

That a proof can be stored at all follows from {{lesson 03-01}}: a statement is a type, and a proof of it is a value of that type. A structure field can have any type, so it can have a statement as its type, and then the value in that field is a proof.

`{n : Nat // n < 65536}` is read "the `n` of type `Nat` such that `n < 65536`". The `//` is typed as two slashes, and reads "such that". In general `{x : α // p x}` is the subtype of `α` cut out by the property `p`. It is a type, so you can name it:

```lean
abbrev Port := {n : Nat // n < 65536}
```

Ask Lean what the braces stand for:

```lean
/--
info: structure Subtype.{u} {α : Sort u} (p : α → Prop) : Sort (max 1 u)
number of parameters: 2
fields:
  Subtype.val : α
  Subtype.property : p self.val
constructor:
  Subtype.mk.{u} {α : Sort u} {p : α → Prop} (val : α) (property : p val) : Subtype p
-/
#guard_msgs in
#print Subtype
```

`Subtype` is a structure ({{lesson 02-01}}) with two fields. {{name Subtype.val}} is the value, here a number. {{name Subtype.property}} is a proof that the value has the property `p`. Its type, `p self.val`, mentions the first field: the second field's type depends on the first one's value. `self` is the value being taken apart. So a value of `Port` is a pair `⟨n, h⟩`, built with the anonymous constructor of {{lesson 02-01}}, where `h : n < 65536`. You take it apart with the two fields; `p.val` is read "the value of `p`", and `p.property` is read "its proof":

```lean
/-- info: Subtype.val.{u} {α : Sort u} {p : α → Prop} (self : Subtype p) : α -/
#guard_msgs in
#check Subtype.val

/-- info: Subtype.property.{u} {α : Sort u} {p : α → Prop} (self : Subtype p) : p self.val -/
#guard_msgs in
#check Subtype.property
```

Ignore `.{u}` and `Sort u`: they say the definition works for any type `α` (chapter 41 returns to them).

:::figure I33 caption="What you're looking at: the type Nat; the same type with a predicate marking some of its values; and a subtype, a separate type whose values are pairs, entered through Port.parse? and left through .val." misread="a set is a smaller type"

:::from-math
On paper, {x ∈ ℕ | x < 65536} is a subset: its elements are natural numbers. A subtype is a new type, and its elements are pairs ⟨x, proof that x < 65536⟩, a dependent pair whose second component is a proof. `.val` is the inclusion back into ℕ. It is injective because the proof component carries no information; the section on two ports with the same number shows how Lean uses that. Lean's sets are predicates instead: a `Set α` is a function `α → Prop`, true on the members, so a set is a property of elements of `α`, while a subtype is a new type. Chapter 32 meets sets.
:::

### One door in: the smart constructor

The edge service builds ports in one place, where a number enters from outside:

```lean
/-- Check the bound once; on success, return the number together with the proof `h`. -/
def Port.parse? (n : Nat) : Option Port :=
  if h : n < 65536 then some ⟨n, h⟩ else none

/-- info: some 8080 -/
#guard_msgs in
#eval Port.parse? 8080

/-- info: none -/
#guard_msgs in
#eval Port.parse? 70000
```

`Port.parse?` is a **smart constructor**: a function that checks an invariant and is the intended way to build a value. Its `if h :` from {{lesson 21-01}} hands the proof `h` to `⟨n, h⟩`, and the proof stays in the pair after the `if` ends. When a port prints, only its number shows, because a proof has nothing to print:

```lean
/-- The well-known HTTPS port, built with its proof. -/
def https : Port := ⟨443, by decide⟩

/-- info: 443 -/
#guard_msgs in
#eval https
```

Lean does not hide the constructor. Anyone may write `⟨443, by decide⟩`, but only with a proof, and the proof is the check. For a literal, `decide` runs when Lean checks the file. For 70000 there is no proof to give:

```lean
/--
error: Tactic `decide` proved that the proposition
  70000 < 65536
is false
-/
#guard_msgs in
def tooBig : Port := ⟨70000, by decide⟩
```

The `Option` in the result type is the door's second exit, and it moves the decision to the one place where a bad number can arrive. The code that reads the config gets `some p` or `none`, and must say what `none` means, for example "refuse to start, and name the bad line". Every function past that point takes a `Port`, not a `Nat`, so it never meets an unchecked number and never needs an `Option` of its own.

So there are two places where a bound is established. For a number in the source, a proof is checked when Lean checks the file. For a number from a config or a request, the `if h :` inside `Port.parse?` runs while the program runs, once per number. If you picked "never" in commit b, you merged the two. If you picked "a thousand times", you missed that, after the door, the proof rides along: nothing downstream checks it again.

:::from-code
This is "parse, don't validate" (Alexis King, 2019): a validator returns `Bool` and forgets what it learned, while a parser returns a value of a narrower type that remembers. Rust's `NonZeroU32` and the newtype with a validating constructor, or TypeScript's branded types, follow the same pattern. There the invariant is a convention the constructor promises to keep. Here it is a proof inside the value, and Lean checks it.
:::

### The proof travels

The edge service keeps a response cache: stored answers, each looked up by a **key**, a number computed from the request. The cache is split into **shards**, separate stores numbered from 0, and each key goes to the shard `key % count`. In {{lesson 12-03}}, `(7 : Nat) % 0` was the junk value {{fact 12-honest-statements/demos/JunkValues#natModZero eval}}: with a count of zero, a "shard index" would be the key itself. Make the count a number that carries its proof (`examples/ShardCount.lean`):

```lean
/-- A positive natural number, stored together with a proof that it is not zero. The edge service
uses it for its shard count. -/
abbrev PosNat := {n : Nat // 0 < n}

/-- The shard that stores `key`: the remainder of `key` divided by the shard count. It models the
choice of shard only. -/
def shardOf (key : Nat) (shards : PosNat) : Nat := key % shards.val

/-- Every key lands on a shard that exists. Where does the fact that the count is positive come
from? There is no hypothesis about `shards`. -/
theorem shardOf_lt (key : Nat) (shards : PosNat) : shardOf key shards < shards.val :=
  Nat.mod_lt key shards.property
```

{{name Nat.mod_lt}} needs a proof that the divisor is positive ({{lesson 21-01}} used it for round robin). There, the proof came from a check at the call site. Here `shards.property` supplies it: the theorem has no hypothesis, and no caller can pass a count of zero, because a `PosNat` of zero cannot be built. With four shards, key 10 goes to shard {{fact 21-invariants-in-types/examples/ShardCount#ten eval}}.

:::fold Write something before opening: what would shardOf_lt need if shards were a plain Nat?
A hypothesis, `(h : 0 < shards)`, and every caller would have to prove it before using the theorem. Without one, the statement is false: at `shards = 0`, `key % 0` is `key` ({{lesson 12-03}}), and no `key` is below 0. With `PosNat` the hypothesis has not disappeared; it has moved into the value, where it is proved once, by whoever built the count.
:::

So far you have met three places where a fact about a value can live:

| Where the fact lives | Example | Who proves it, and how often |
|---|---|---|
| one branch of an `if h :` | `statusOr` ({{lesson 21-01}}) | the check, on every call; the proof ends with the branch |
| a hypothesis of a function | `secondOf (h : 3 ≤ fields.size)` ({{lesson 21-01}}) | every caller, at every call |
| a field of the value | `shards : PosNat` | whoever builds the value, once |

The same move would let round robin over a pool of type `{a : Array String // 0 < a.size}` return a backend without an `Option`.

### Back to the chapter's first read

The chapter's README opened with `statusOfLine`, which reads index 2 of a log line with no `if`, no `?` and no `!`. Its argument is a value of a subtype (`demos/StatusLine.lean`):

```lean
/-- An access-log line split on spaces, stored with a proof that it has at least three fields. -/
abbrev FullLine := {fields : Array String // 2 < fields.size}

/-- The status of a full line: no `if`, no `!`, no `?`. -/
def statusOfLine (line : FullLine) : String := line.val[2]

/-- The same read, with the proof written in place after the quote mark. -/
def statusOfLine' (line : FullLine) : String := line.val[2]'line.property
```

The read needs `2 < line.val.size`, and the only fact about the line in scope is the one the value carries. `statusOfLine'` writes it in place: `line.property`, the second half of the pair. `statusOfLine` does not even name it: the index check's `omega` move ({{lesson 21-01}}) also reads the bound that a subtype value carries, so `line.property` is used without being named. Who paid for it? Whoever built the `FullLine`: a literal with `by decide`, or a smart constructor that checked the length once, as `Port.parse?` does for ports. Every read after that pays nothing.

### Two ports with the same number

Are two ports with the same number the same port? Each is a pair, and the second parts are proofs. One proof of `80 < 65536` might come from `decide`, another from `omega` (the Core exercise builds both, for port 80), and as terms they look different. Lean's logic has a rule for this: **any two proofs of the same proposition are equal**, by definition. Logicians call it **proof irrelevance**. It is a choice made in the foundations of Lean's logic, not a theorem derived from something else, and it is why `rfl` proves the equation knowing nothing about how either proof was built (`demos/DefHidesSubtype.lean`):

```lean
/-- Two proofs of the same proposition, built in any way at all. -/
theorem proofs_agree (h1 h2 : 443 < 65536) : h1 = h2 := rfl
```

So a value of a subtype is fixed by its value part, and equal numbers give equal ports.

:::figure I2105 caption="What you're looking at: two ports built from 80, one proof by decide and one by omega; ext compares the numbers, and the two proof cards count as equal, so the ports are equal." misread="two ports with the same number can differ in their proofs"

:::lean src=chapters/21-invariants-in-types/demos/DefHidesSubtype.lean
Two values of a subtype are equal as soon as their `.val` parts are equal; the proof parts never get in the way. The tactic `ext` uses this: `eq_of_val_a` proves `p = q` from `h : p.val = q.val` with `ext`, then `exact h`.
:::

{{tactic ext}} (short for extensionality: equal parts make equal wholes) turns the goal `p = q` into `p.val = q.val`. Commit a tried `rw [h]` on `p = q` instead:

:::read-the-error 21-invariants-in-types/demos/RwNotExt
- Lean underlines `h` inside `rw [h]`, on line {{fact 21-invariants-in-types/demos/RwNotExt first_error_line}}: the rewrite with `h` failed, not the theorem.
- "Did not find an occurrence of the pattern" names what `rw` searched for, the left side of `h`, `p.val`; "in the target expression" names where it searched, the goal `p = q`.
- The cause: the goal talks about the ports themselves. `rw` finds and replaces text ({{lesson 07-02}}); it never takes a pair apart to find its parts.
- The fix is `ext` first. The goal becomes `p.val = q.val`, which `exact h` closes.
:::

`exact h` on the goal `p = q` fails for a plainer reason: `h` is a statement about numbers, and the goal is a statement about ports, so `h` is not a proof of the goal until `ext` has turned the goal into one about numbers.

The alias matters. `demos/DefHidesSubtype.lean` names the same subtype twice:

```lean
def PortD := {n : Nat // n < 65536}

abbrev PortA := {n : Nat // n < 65536}

/--
error: No applicable extensionality theorem found for type
  PortD

Note: Extensionality theorems can be registered by marking them with the `[ext]` attribute
-/
#guard_msgs in
theorem eq_of_val_d (p q : PortD) (h : p.val = q.val) : p = q := by
  ext
  exact h
```

`def` makes a new name that `ext` does not look through, so it finds no rule for `PortD`. `abbrev` (short for abbreviation) also names a type, but lets Lean see through the name, so `ext` finds the rule for subtypes. Write subtype aliases with `abbrev`; in this course they come in the supplied code.

### subst: replace a variable everywhere

Back to the lab. After `simp at hp` the hypothesis reads `hp : ⟨n, h✝⟩ = p`: the port `p` is the pair built from `n`. ({{tactic simp}} removed the `some` on both sides, since `some a = some b` holds exactly when `a = b`.) The tactic {{tactic subst}} takes an equation `h : a = e` or `h : e = a` in which `a` is a local variable that does not occur in `e`. It replaces `a` by `e` everywhere, in the goal and in every hypothesis, types included, then removes `a` and `h`. That is why `subst h` refused commit a's `h : p.val = q.val` in the predictor: neither side is a variable alone. Here it applies:

:::state 21-invariants-in-types/examples/PortCheck@p4 both

`p` is gone, and so is `hp`. Every place that mentioned `p`, here the goal, now shows the pair `⟨n, h✝⟩` instead. The goal asks for the value of that pair, which is `n` by computation, so `rfl` closes it. In the case `isFalse`, `hp : none = some p` equates two different constructors of `Option`, one of the shapes {{tactic contradiction}} recognises ({{lesson 05-03}}).

:::fold Write something before opening: hp is ⟨n, h✝⟩ = p. Why does subst remove p and not n?
`subst` removes the variable that the equation defines, and a variable is defined by an equation only when it stands alone on one side. Here `p` stands alone on the right. `n` is not alone: it sits inside a pair, so the equation does not have the shape `n = …` or `… = n` that `subst` needs. If the equation had been `p.val = n`, with `n` alone on the right, `subst` would remove `n` instead and write `p.val` wherever `n` was. The read-the-state item of this lesson does that.
:::

Compare `rw`. `rw [h]` rewrites by a pattern, in the goal or in the hypotheses named after `at`. `subst h` eliminates a variable from the whole context at once. Use it when an equation says what a variable *is*.

:::paper
Let n be a natural number and p a port, and suppose that parsing n gave p. Parsing checks whether n < 65536. If it is not, the parser returns nothing, which contradicts the assumption that it returned p. If it is, the parser returns the port built from n and that proof, so p is that port, and its value is n.
:::

:::not-proved
`parse_val` says that a parsed port carries the number it was parsed from. It says nothing about how that number was read from the text of the config file, nor that 65536 matches the real limit of TCP ports beyond our own definition, nor that the socket layer uses the value it is given. The proofs in `examples/PortCheck.lean` rest on {{fact 21-invariants-in-types/examples/PortCheck axioms}}; those in `examples/ShardCount.lean` on {{fact 21-invariants-in-types/examples/ShardCount axioms}}.
:::

## IN YOUR EDITOR

Open `chapters/21-invariants-in-types/examples/PortCheck.lean` and put the cursor at the end of the `subst hp` line, line {{fact 21-invariants-in-types/examples/PortCheck#p4 line}}. The Infoview shows:

:::state 21-invariants-in-types/examples/PortCheck@p4 after

Move the cursor one line up and compare: `p` and `hp` are still there. Then check this lesson's exercises from the repository root:

```sh
./prove check 21-02
```

To check the worked file on its own, run `./prove check chapters/21-invariants-in-types/examples/PortCheck.lean`. You should see:

:::expected 21-invariants-in-types/examples/PortCheck

## PRACTICE

**Warm-up** (`21-02-ex1`): a teammate's shard function divides by a plain `Nat`. Write `shardOf` over `PosNat`, so the count can never be zero, and prove that every key lands on a shard that exists.

**Core** (`21-02-ex2`): prove three facts about the port parser: two ports with the same number are equal, parsing a port's own number gives it back, and two numbers that parse to the same port are equal. You may state a helper lemma of your own first; the lab's theorem is a good one.

**Read the proof state** (`21-02-st`, off the clock): the parser read the other way, a port's number parses back to that port. Read which variable `subst` removes this time, and close the case the proof left.

:::exercises

## EXPLAIN IT

Open `chapters/21-invariants-in-types/NOTES.md` (run `./prove notes 21` first if it does not exist yet) and answer the three prompts under 21-02, about the Core exercise, `21-02-ex2`.

Compare your answers with "21-02 check your explanation" in `chapters/21-invariants-in-types/HINTS.md`.

## CARDS

```card
id: 21-02-a
q: What is a value of `{n : Nat // n < 65536}`, how do you take it apart, and who pays for its proof?
a: A pair: a number and a proof that it is below 65536. `.val` gives the number, `.property` the proof. Whoever builds the value proves the bound, once; later uses take the proof from the value, as the read `line.val[2]` of `statusOfLine` does.
```

```card
id: 21-02-b
q: In `demos/RwNotExt.lean`, with `h : p.val = q.val` in the context, `rw [h]` fails on the goal `p = q`: it did not find the left side of `h` in the goal. An assistant summarises: "ports cannot be compared with `=`". Is the summary accurate?
a: No. Ports compare with `=` like any values; the goal is about ports, while `h` is about their numbers. `ext` turns the goal into `p.val = q.val`, which `h` proves.
```
