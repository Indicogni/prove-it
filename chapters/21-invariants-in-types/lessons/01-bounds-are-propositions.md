---
id: 21-01
title: Bounds are propositions
minutes: 45
track: core
branch: software
lane: none
for_paths: []
experimental: false
explain: proof
introduces: ["cases (h : e)", "rcases (h : e)"]
constructs: ["xs[i]", "if h : … then … else"]
requires: []
lens: both
lab: proof-theater
lab_model: 21-invariants-in-types/examples/StatusField
figures: [I73, I2101, I2102]
recall: [09-06-a, 10-02-b, 12-03-b]
skills: [abstraction, adversarial-inputs]
milestone: 0
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

Three cards come back. The three ways to read an array ({{lesson 09-06}}) are today's starting point: this lesson is about the third, the read that Lean refuses without a proof. What a `Decidable` instance carries ({{lesson 10-02}}) explains why an `if` can run at all, and why a plain `if` hands its branches nothing. Guards against junk values ({{lesson 12-03}}) are the same move as today's: write the condition down where Lean can see it.

## COMMIT

This chapter follows one running system, **the edge service**: a small HTTP server that sits in front of a web application, receives every request, writes one line per request to an access log, and forwards the request to a backend server. Split on spaces, a log line becomes an array of fields, `fields : Array String`: the method at index 0, the path at index 1, the status at index 2. `fields[2]` is read "fields at 2".

:::familiar code
**How the edge service works, in four words: arrive, choose, forward, log.** A request arrives from a browser. The service chooses one of several identical copies of the application, called **backends**, and forwards the request to it. When the answer comes back, it appends one line to the **access log**, a text file with one line per request: method, path, status code. Its **configuration** (config), a text file of settings such as which **port** number to listen on, is read once, when the service starts. Everything else, every request and every log line, arrives while the service runs.
:::

That last sentence names the distinction this chapter rests on: two moments. **Lean checks the file once**, like a referee, before any program exists. The program it produces then runs many times, on data that nobody saw when Lean checked the file. "When Lean checks the file" always means the first moment in this chapter; "while the program runs" means the second.

The service wants the status of a line, and a placeholder when the line is too short.

```commit
id: a
kind: choice
prompt: Before reading the status, the edge service checks that the line is long enough: `if 2 < fields.size then fields[2] else "-"`. What does Lean do with this definition?
choice: y | It refuses it: the `if` decides the bound but keeps no proof of it. | correct
choice: x | It accepts it: the `if` checks the bound right before the read. | misc=plain-if-forgets
choice: z | It accepts it, and the read checks the bound again while it runs. | misc=index-checked-at-run-time
feedback: x | The check runs, and the right branch is taken. But its result is a decision, yes or no. Nothing named carries the fact `2 < fields.size` into the `then` branch, where the read asks for it.
feedback: z | Plain `fields[2]` has no check while the program runs; that is exactly why Lean asks for a proof when it checks the file. The reader that checks while the program runs is `fields[2]!` ({{lesson 09-06}}).
```

Round robin is how the service shares requests between its backends: request number `n` goes to backend number `n % backends.size` (`%` is the remainder, {{lesson 09-03}}), so the requests go round the pool, its list of backends, in turn. A teammate writes `if h : 0 < backends.size then …`. The `h :` after `if` gives the result of the check a name, `h`, inside the branches.

Two facts about plain reads settle the next question. For a read `xs[i]`, Lean's index check tries to prove `i < xs.size` by itself, with three closing moves: linear arithmetic (sums, numerals, comparisons), the tactic {{tactic omega}} of {{lesson 07-05}}, on what is in scope, including bounds that some values carry ({{lesson 21-02}} shows which); the simplifier, {{tactic simp}}, with its standard set of lemmas; and {{tactic trivial}}. When none of them works, you write the proof yourself after a quote mark: `xs[i]'h`, read "xs at i, by h".

```commit
id: b
kind: choice
prompt: `pickStuck` checks the pool and names the check: `if h : 0 < backends.size then some backends[n % backends.size] else none`. Does Lean accept the read?
choice: x | Yes: `h` is in scope, and from it, arithmetic shows the remainder is below the size. | misc=index-tactic-knows-lemmas
choice: z | Yes, as for `backends[…]!`: Lean checks that index when it checks the file. | misc=bang-checked-at-compile
choice: y | No: `h` is in scope, but the remainder bound does not follow from it by linear arithmetic. | correct
feedback: x | The check sees `h`. But `n % backends.size < backends.size`, for a size that is a variable, is beyond its moves: `omega` cannot reason about `%` by a variable, and the lemma that gives this bound, `Nat.mod_lt` of {{lesson 09-03}}, needs the side condition `0 < backends.size` and is not one of the simplifier's standard lemmas.
feedback: z | `backends[…]!` is accepted with no proof because its check runs while the program runs, not when Lean checks the file ({{lesson 09-06}}). Plain `xs[i]` has no check while the program runs, so Lean wants the proof first.
```

## LAB

Settle commit a by running Lean on it. `demos/PlainIfForgets.lean` holds commit a's definition, word for word. From the repository root, run

```sh
./prove check chapters/21-invariants-in-types/demos/PlainIfForgets.lean
```

or open the file in your editor and look for a red underline. Did Lean accept the definition? If not, which part does it underline? Then, in the editor, write `h :` after `if`, so that the line starts `if h : 2 < fields.size`, and watch the underline. Undo the edit before you go on.

That edit is the fix: `if h : 2 < fields.size then fields[2] else "-"`. Read it "if 2 is less than fields.size, calling its proof h, then fields at 2, else dash". The Lean reference manual calls this form a **dependent `if`**; this course also calls it "an `if` that names its proof". The lab below defines `statusOr` that way and proves two facts about it: a line with at most two fields gets `"-"`, and a longer line gets its field at index 2.

:::lab proof-theater model=21-invariants-in-types/examples/StatusField caption="What you're looking at: statusOr_short and statusOr_full proved one tactic at a time, with Lean's goals after each step. Step with Next and Previous, or the arrow keys."
Step through `statusOr_short`. Before each step, say what the goal will be. After `split`, look at the hypotheses of each goal: one line is new in each, and they are not the same.
:::

:::reveal a
Lean refuses it, and it underlines the read, not the `if`: the error is on line {{fact 21-invariants-in-types/demos/PlainIfForgets first_error_line}} of `demos/PlainIfForgets.lean`, it asks for a proof of `2 < fields.size`, and the context it prints holds `fields` and nothing else. The `if` decided the bound; it handed the branch no proof. REASON reads the whole message. With `if h :`, your edit in the editor and the version in the lab, the same read is accepted.
:::

:::reveal b
No. Here is the definition with Lean's answer pinned above it (`demos/RoundRobin.lean`):

```lean
/--
error: failed to prove index is valid, possible solutions:
  - Use `have`-expressions to prove the index is valid
  - Use `a[i]!` notation instead, runtime check is performed, and 'Panic' error message is produced if index is not valid
  - Use `a[i]?` notation instead, result is an `Option` type
  - Use `a[i]'h` notation instead, where `h` is a proof that index is valid
backends : Array String
n : Nat
h : 0 < backends.size
⊢ n % backends.size < backends.size
-/
#guard_msgs in
def pickStuck (backends : Array String) (n : Nat) : Option String :=
  if h : 0 < backends.size then some backends[n % backends.size] else none
```

`h` is there, in the context. What is missing is the step from "the pool is not empty" to "the remainder is below the size". That step is a lemma you met in {{lesson 09-03}}:

```lean
/-- info: Nat.mod_lt (x : Nat) {y : Nat} (hy : 0 < y) : x % y < y -/
#guard_msgs in
#check Nat.mod_lt
```

Give {{name Nat.mod_lt}} the number `n` and the proof `h`, and it returns a proof of exactly the goal Lean printed. `pick` writes that proof into the read with `'`:

```lean
def pick (backends : Array String) (n : Nat) : Option String :=
  if h : 0 < backends.size then some (backends[n % backends.size]'(Nat.mod_lt n h)) else none
```

On a pool of three backends, request 7 goes to the backend at index 7 % 3, which is 1; on an empty pool there is no backend to pick:

```lean
/-- info: some "b" -/
#guard_msgs in
#eval pick #["a", "b", "c"] 7

/-- info: none -/
#guard_msgs in
#eval pick #[] 7
```

Lean was right that the read is safe; it needed you to say why.
:::

## REASON

### Two moments

:::figure I2101 caption="What you're looking at: the life of a file. Lean checks every proof once; the compiler then drops the proofs; the program runs many times, where only if, ? and ! act on data." misread="proofs are checked again each time the program runs"

A proof lives in the first moment: Lean checks it once, for every input the program will ever see. An `if`, a `?` read or a `!` read acts in the last, on the data in front of it, every time the program runs. This lesson connects the two.

### A check is not a proof

If you picked "it accepts it: the `if` checks the bound right before the read", you read the `if` as most languages do: inside `then`, the condition holds, so the read is safe. The read *is* safe. What Lean lacks is a proof it can see.

A plain `if c then a else b` needs a `Decidable c` instance ({{lesson 10-02}}): while the program runs, it decides `c` and takes one branch. Lean's own types for the two forms show what each branch is given (`demos/DependentIf.lean`):

```lean
/-- info: @ite : {α : Sort u_1} → (c : Prop) → [h : Decidable c] → α → α → α -/
#guard_msgs in
#check @ite

/-- info: @dite : {α : Sort u_1} → (c : Prop) → [h : Decidable c] → (c → α) → (¬c → α) → α -/
#guard_msgs in
#check @dite
```

`ite` is the plain `if`. After the condition `c` and its decision it takes two values of the result type `α`: each branch is a value, and receives nothing. `dite` is the `if` that names its proof. Its branches are functions: the `then` branch takes a proof of `c` and returns an `α`, the `else` branch takes a proof of `¬c` (`¬` is read "not"). It is called **dependent** because the type of each branch's argument, `c` or `¬c`, mentions the condition, so the type of the branch, `c → α` or `¬c → α`, depends on it. A type that mentions a value is said to depend on that value; {{lesson 21-05}} uses the word the same way. Ignore `Sort u_1`; it says `α` may be any type.

:::figure I2102 caption="What you're looking at: a plain if, whose branches are two values, beside a dependent if, whose branches each take a proof card about the condition before they produce a value." misread="the two forms differ only in the letter h"

You can watch the difference: leave each branch as a hole `_`, and Lean prints what the hole knows (`demos/BranchFacts.lean`):

```lean
/--
error: don't know how to synthesize placeholder for argument `e`
context:
fields : Array String
⊢ String
---
error: don't know how to synthesize placeholder for argument `t`
context:
fields : Array String
⊢ String
-/
#guard_msgs in
def plainHoles (fields : Array String) : String :=
  if 2 < fields.size then _ else _
```

Both branches know `fields`, and nothing about its size. Now name the proof:

```lean
/--
error: don't know how to synthesize placeholder
context:
fields : Array String
h : ¬2 < fields.size
⊢ String
---
error: don't know how to synthesize placeholder
context:
fields : Array String
h : 2 < fields.size
⊢ String
-/
#guard_msgs in
def namedHoles (fields : Array String) : String :=
  if h : 2 < fields.size then _ else _
```

In the `then` branch, `h : 2 < fields.size`; in the `else` branch, `h : ¬2 < fields.size`. The dependent `if` runs the same decision while the program runs, and also gives each branch a proof of what the decision found.

:::fold Write something before opening: the read was safe anyway. Why insist on the proof?
Because code changes. Suppose a teammate later edits the check to `1 < fields.size`. With `if h :`, the read `fields[2]` now needs `2 < fields.size` from `h : 1 < fields.size`, which is false for a line of two fields, so no proof exists. Lean refuses the edited definition at the read, with the message of this lesson's read-the-error and `h : 1 < fields.size` in its context (`statusEdited` in `demos/DropTheProof.lean`). With `fields[2]!`, the edit is accepted, and the first two-field line in production takes the panic path. The proof ties the read to the check that justifies it.
:::

### A bound is a proposition

In chapter 03 you met the idea this chapter rests on: a statement is a type, and a proof of it is a value of that type. `i < xs.size` is a statement about two numbers, so it is a type, and a proof of it is a value, as real as the number `i`.

The plain read `xs[i]`, "xs at i", takes three things: the array, the index, and a proof of `i < xs.size`. You usually write only the first two, and Lean tries to build the third from what is in scope. When it cannot, you write it yourself after a quote mark: `xs[i]'h`, read "xs at i, by h".

:::figure I73 caption="What you're looking at: the three readers of an array. The plain read takes an index and a proof card and needs no check at run time; the ? and ! readers take no proof, so they check while the program runs." misread="`xs[i]!` is safe because it compiles"

Because the proof is checked when Lean checks the file, before the program exists, the compiled read needs no check. That is the whole trade: you supply a value of type `i < xs.size`, and the program skips the work and the failure path.

### Four places the proof comes from

**A hypothesis of the function.** In {{lesson 09-06}}, `thirdOf (h : 2 < a.size)` read `a[2]`: the caller must hand over the proof. The same holds for any field.

**Lean's index check, on what is in scope.** The hypothesis does not have to be the bound itself (`demos/IndexSources.lean`):

```lean
/-- The second field of a line that has at least three. -/
def secondOf (fields : Array String) (h : 3 ≤ fields.size) : String := fields[1]
```

Nothing says `1 < fields.size`. The check's `omega` move derives it from `h` by arithmetic, so the read is accepted; the caller still pays, with `(by decide)` on a concrete line. The simplifier move needs no hypothesis when one of its lemmas gives the bound. The edge service appends each request id to an array, then reads the entry it added last (`demos/IndexCheck.lean`):

```lean
/-- The request id appended last: the entry at the old size of the array. -/
def lastPushed (ids : Array Nat) (id : Nat) : Nat := (ids.push id)[ids.size]
```

Lean accepts it. `omega` alone cannot prove `ids.size < (ids.push id).size`, because it does not know what `push` does to a size (the demo pins its message); `simp` proves it with a standard lemma, `Array.size_push`: pushing adds one to the size.

**An `if` that names its proof.** `statusOr`, as in the lab, takes the proof from the check itself (`demos/DependentIf.lean`). A full line takes the `then` branch, a short one the `else` branch, and the definition rests on no axiom:

```lean
/-- info: "200" -/
#guard_msgs in
#eval statusOr #["GET", "/health", "200"]

/-- info: "-" -/
#guard_msgs in
#eval statusOr #["GET"]

/-- info: 'DependentIf.statusOr' does not depend on any axioms -/
#guard_msgs in
#print axioms statusOr
```

**A lemma, written in place.** When the bound follows from a fact Lean does not look for, give the read the proof term yourself: `pick`'s `'(Nat.mod_lt n h)` from commit b.

:::fold Write something before opening: with the same `h : 3 ≤ fields.size`, could `secondOf` read `fields[3]`?
No. The read would need `3 < fields.size`, and that does not follow from `3 ≤ fields.size`: a line of exactly three fields satisfies `h` and has indices 0, 1 and 2 only. A false claim has no proof, so no search, however clever, finds one. The four sources only deliver true bounds; which bound is true is your design.
:::

:::fold Write something before opening: the `?` reader of 09-06 also checks the bound. How is it related to the dependent `if`?
It is this lesson's dependent `if`, packaged (`demos/IndexSources.lean`):

```lean
/-- The `?` reader, written out. -/
theorem readOpt (fields : Array String) (i : Nat) :
    fields[i]? = if h : i < fields.size then some fields[i] else none := rfl
```

`rfl` proves `readOpt`, so the two sides are the same term once Lean unfolds the definitions: `fields[i]?` checks the bound, keeps the proof, reads with it, and wraps the answer in `some`.
:::

### Rewriting inside a read

A read that carries a proof changes one thing in proofs about it. Round robin starts a new round after every `backends.size` requests: request `n + backends.size` goes where request `n` went, because adding the divisor does not change a remainder, `(x + z) % z = x % z`. The library calls that lemma `Nat.add_mod_right`. `demos/IndexRewrite.lean` tries to use it inside `pick` with `rw`, and Lean refuses:

{{output 21-invariants-in-types/demos/IndexRewrite}}

Read the first lines of the error, down to `backends[_a]`, and the goal at the end; the paragraph that starts "Explanation:" describes the general mechanism, and you can skip it for now. `rw` tried to replace the index `(n + backends.size) % backends.size` by a placeholder `_a` everywhere. The line under the message, `fun _a => …`, is read "the function that takes `_a` to …": the goal with a hole where the index was. `pick._proof_1 backends (n + backends.size) h✝` is the proof `Nat.mod_lt (n + backends.size) h✝` that `pick` stored in its read, under a name Lean made up. Its type mentions the old index, so it cannot sit in a read at `_a`. "Motive is not type correct" says that. `next_round`, in the same file, uses {{tactic simp}}, which rewrites the index and the proof that mentions it together, and has the remainder lemma among its standard lemmas:

```lean
theorem next_round (backends : Array String) (n : Nat) :
    pick backends (n + backends.size) = pick backends n := by
  unfold pick
  simp
```

The general rule, and the motive behind the message, come back in {{lesson 21-05}}.

### Read the error

Back to commit a's definition, with its message in full.

:::read-the-error 21-invariants-in-types/demos/PlainIfForgets
- Lean underlines the read `fields[2]`, on line {{fact 21-invariants-in-types/demos/PlainIfForgets first_error_line}}, not the `if`: the `if` is fine; the read has no proof.
- "failed to prove index is valid" means Lean's index check tried its closing moves and none worked. The four "possible solutions" are four ways out: prove the bound with `have`, switch to `!` (a check at run time) or `?` (an `Option`), or pass the proof with `'`. The lines under them are the goal the check could not close: the context holds only `fields`, and the goal is `2 < fields.size`.
- The real cause is earlier on the same line: the `if` has no name after it, so its result never reaches the branch as a proof.
- The fix is `if h : 2 < fields.size`. Of the suggestions, `?` and `!` also make the error go away, but they give up what the proof bought: one returns an `Option` the caller must unpack, the other moves the check to run time.
:::

### A dependent `if` still needs a decision

Naming the proof does not let an `if` branch on any proposition you like.

:::misconception M48 src=chapters/21-invariants-in-types/demos/DecideTheCheck.lean
The program still has to decide the condition while it runs, so `if h : c` needs `Decidable c`, exactly as `if c` does. Three ways to ask whether a log line holds the field `"ERROR"`:

```lean
/--
error: failed to synthesize instance of type class
  Decidable (∃ i, fields[i]? = some "ERROR")

Hint: Type class instance resolution failures can be inspected with the `set_option trace.Meta.synthInstance true` command.
-/
#guard_msgs in
def hasErrorAnywhere (fields : Array String) : Bool :=
  if h : ∃ i : Nat, fields[i]? = some "ERROR" then true else false

def hasError (fields : Array String) : Bool :=
  if "ERROR" ∈ fields then true else false

def hasErrorBefore (fields : Array String) : Bool :=
  if ∃ i < fields.size, fields[i]? = some "ERROR" then true else false
```

`∃ i : Nat, …` is read "there is a natural number `i` such that …" (typed `\exists`); `"ERROR" ∈ fields` is read "`"ERROR"` is an element of `fields`" (typed `\in`). Lean finds a `Decidable` instance by the shape of the statement, and the library has none for "some natural number, with no bound, has this property". Restate it in a shape that has an instance: membership, as in `hasError`, or an `∃` bounded by the size, as in `hasErrorBefore`. A proof may split on any statement, classically ({{lesson 10-02}}); a program must compute its branch.
:::

### Proving things about a dependent `if`

{{tactic split}} takes an `if` in the goal apart into one goal per branch, as it did for plain `if` in chapter 09. After `unfold statusOr` and `split` in `statusOr_short`:

:::state 21-invariants-in-types/examples/StatusField@s2 after

Each goal has the side of the check that holds there, under the name `h✝`. The mark `✝` is read "inaccessible": Lean made the name up. You can type the mark (`\dag`), but writing `h✝` in a proof does not refer to this hypothesis. Tactics that search the context, such as `omega`, still see the hypothesis: the first goal closes by `omega`, because `h✝ : 2 < fields.size` and `hs : fields.size ≤ 2` cannot both hold. The second goal is `"-" = "-"`, and `rfl` closes it. To use the hypothesis by name, rename it: `next h =>` in place of the bullet ({{lesson 05-04}}), or `rename_i h` ({{lesson 11-06}}).

Statements read arrays too, and the same sources serve them. The conclusion of `statusOr_full` is `statusOr fields = fields[2]`, and that `fields[2]` takes its proof from the theorem's own hypothesis `hs : 2 < fields.size`. Without `hs`, Lean refuses the statement itself, at that read, before any proof starts (`statusOr_full_noHyp` in `demos/DropTheProof.lean`).

### Splitting on a result and keeping the equation

`cases h :` does for a case split what `if h :` does for a check. The edge service routes requests with commit b's `pick` (`demos/KeepTheEquation.lean`):

```lean
/-- Request `n` goes to the backend `pick` chooses, or to `fallback` when the pool is empty. -/
def route (backends : Array String) (fallback : String) (n : Nat) : String :=
  match pick backends n with
  | some b => b
  | none => fallback
```

`route_mem`: every request goes to a backend of the pool or to the fallback.

```lean
theorem route_mem (backends : Array String) (fallback : String) (n : Nat) :
    route backends fallback n ∈ backends ∨ route backends fallback n = fallback := by
  cases h : pick backends n with
  | none =>
    right
    simp [route, h]
  | some b =>
    left
    simp [route, h]
    exact pick_mem backends n b h
```

`cases h : e with` is read "cases on e, calling the equation h". Each case holds its equation, `h : pick backends n = none` or `h : pick backends n = some b`. `simp [route, h]` uses it to choose the `match` arm, and the demo's lemma `pick_mem` turns it into `b ∈ backends`. Plain `cases pick backends n` forgets, like a plain `if`: `simp [route]` then cannot decide the `match` (`routeForgets` in the demo). `rcases h : e with …` and, in a definition, `match h : e with` name the equation the same way; use them when a later step needs the result a call gave.

:::fold Write something before opening: `fields[2]!` needs no proof. Why not read with `!` everywhere?
`fields[2]!` is accepted with no proof because its check moved to the moment the program runs; out of range it reports a panic and carries on with the type's default value ({{lesson 09-06}}). That default is a junk value in the sense of {{lesson 12-03}}: a theorem about `fields[2]!` may hold for a reason that has nothing to do with log lines, because every short line reads as the same default. When a value must be in range, ask for the proof.
:::

:::paper
Claim: if an access-log line has at most two fields, `statusOr` returns "-". Proof. `statusOr` checks whether 2 is less than the number of fields; take both outcomes. If the check succeeds, the line has more than two fields, which contradicts the assumption that it has at most two; this case cannot occur. If the check fails, `statusOr` returns "-" by its definition. In every case that can occur, the result is "-".
:::

:::not-proved
`statusOr_short` and `statusOr_full` are about an array of strings, not about a log file. Nothing here models how the raw line was split on spaces (a quoted field that contains a space would shift every later field), that index 2 holds the status in the service's real log format, or the parser that runs in production. The theorems hold for whatever array reaches `statusOr`. Axioms of `examples/StatusField.lean`: {{fact 21-invariants-in-types/examples/StatusField axioms}}.
:::

:::from-code
Rust has the same three readers: `slice.get(i)` returns an `Option`, like `?`; `slice[i]` panics out of range, like `!`; `slice.get_unchecked(i)` skips the check and is `unsafe`, because the compiler takes your word for the bound. Lean's plain `xs[i]` also skips the check, but only after you hand over a proof, so nothing is taken on trust. In Rust, `if i < v.len() { v[i] }` still checks inside `v[i]` (the optimizer may remove it): nothing in the language ties the read to the condition. Lean's dependent `if` ties them, and the read needs no check.
:::

:::from-math
An indexed term aᵢ of a sequence of length n is defined only for i < n. On paper an out-of-range aᵢ is ill-formed, and a careful reader rejects a proof that uses one; Lean asks you to show the range condition instead: the read takes a proof of `i < xs.size` as an argument, and Lean checks it. The dependent `if` is proof by cases on a decidable condition in which each case keeps its case hypothesis, as you would on paper ("suppose i < n; … otherwise i ≥ n; …").
:::

## IN YOUR EDITOR

Open `chapters/21-invariants-in-types/examples/StatusField.lean` and put the cursor at the end of the `split` line in `statusOr_short` (line {{fact 21-invariants-in-types/examples/StatusField#s2 line}}). The Infoview shows:

:::state 21-invariants-in-types/examples/StatusField@s2 after

Now delete `h` from `if h :` in `statusOr`, so that the line reads `if 2 < fields.size then …`. The red underline moves to the read, with the message of REASON's read-the-error block. Put `h` back before you go on.

Check the file, then this lesson's exercises, from the repository root:

```sh
./prove check chapters/21-invariants-in-types/examples/StatusField.lean
./prove check 21-01
```

The file reports this:

:::expected 21-invariants-in-types/examples/StatusField

## PRACTICE

**Warm-up** (`21-01-ex1`, 7 minutes): rewrite a teammate's `fields[i]!` as a read that carries its proof, check five real lines, then split on the port of a config line with `cases h :`.

**Core** (`21-01-ex2`, 8 minutes): prove three facts about round robin. The last one needs a fact about remainders that you find yourself with `exact?` ({{lesson 11-03}}), and the rewrite of REASON's "Rewriting inside a read".

**Off the clock.** `21-01-st` asks you to read the state after `split` in a proof about `statusOr`, then to name the inaccessible hypothesis and use it. The AI item `21-ai2` (in `ai/2-bang-is-safe/`) gives you an assistant's status reader and its claim that the read is safe because Lean accepts the file. Judge the claim with evidence before you change anything.

:::exercises

## EXPLAIN IT

Open `chapters/21-invariants-in-types/NOTES.md` (run `./prove notes 21` first if it does not exist yet) and answer the three prompts under 21-01, about the Core exercise. For the second prompt, say what breaks if `h` is dropped from `pick`'s `if`, and what breaks if the hypothesis of `pick_second_round` is dropped.

Compare your answers with "21-01 check your explanation" in `chapters/21-invariants-in-types/HINTS.md`.

## CARDS

```card
id: 21-01-a
q: Why does `if 2 < fields.size then fields[2] else "-"` fail, and what fixes it?
a: A plain `if` decides the bound but keeps no proof of it, so the read `fields[2]` has nothing to show. `if h : 2 < fields.size` names the proof `h : 2 < fields.size` in the `then` branch, and the read uses it.
```

```card
id: 21-01-b
q: Name four places the proof of `i < xs.size` can come from.
a: A hypothesis of the function; Lean's index check on what is in scope (`omega` on the hypotheses, the simplifier's standard lemmas); an `if h :` around the read; a lemma written in place with `xs[i]'h` (round robin: `Nat.mod_lt n h`).
```
