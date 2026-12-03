---
id: 25-02
title: Ring buffer refines `List`
minutes: 41
track: core
branch: software
lane: none
for_paths: []
experimental: false
explain: proof
introduces: []
constructs: [Array.replicate, Array.set!, List.range_succ_eq_map, Option.map, Nat.mod_eq_of_lt, Nat.mod_eq_sub_mod, inferInstance]
requires: []
lens: both
lab: proof-theater
lab_model: 25-refinement/examples/WrapAddProofs
figures: [I88, I88b]
recall: [25-01-a, 09-06-a, 07-05-a]
skills: [abstraction, evidence, adversarial-inputs]
milestone: 0
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

Three cards come back: what the commuting square of {{lesson 25-01}} says, what `a[i]!` does when `i` is outside the array ({{lesson 09-06}}), and what `omega` does with a product of two unknowns ({{lesson 07-05}}). All three return today. The square gets a precondition, out-of-range reads are what that precondition rules out, and `omega` meets a remainder it cannot see into.

## COMMIT

The chapter's hook ran a bounded queue two ways, a fast one in an array and a slow one as a list, and they agreed on every test. This lesson proves they agree on every sequence of pushes and pops, from every buffer that satisfies an invariant the operations keep. The fast queue keeps its items in a fixed array and wraps its index around the end, so it needs "the slot `n` places after slot `i`" in an array of `cap` slots.

```commit
id: a
kind: choice
prompt: A ring buffer computes its next slot as `(i + n) % cap`. From `hi : i < cap` and `hn : n < cap`, can `omega` prove `(i + n) % cap < cap`?
choice: x | Yes: `omega` handles `%`. | misc=omega-knows-mod
choice: y | No: `omega` cannot look inside `% cap` when `cap` is a variable. | correct
choice: z | No: the bound is false for some values the hypotheses allow. | misc=false-not-unproved
feedback: x | `omega` handles `%` by a number, such as `% 60` in {{lesson 12-04}}. By a variable, describing `% cap` would need `cap` times an unknown quotient, a product of two unknowns, and products of unknowns are outside its territory ({{lesson 07-05}}).
feedback: y | Right. `% cap` with a variable `cap` is a black box to `omega`: one more unknown number, about which it knows nothing. The statement is true, and the lesson proves it two other ways.
feedback: z | A remainder is always below a positive divisor, and `i < cap` makes `cap` positive, so the bound holds for every value the hypotheses allow. The real reason `omega` fails is that it cannot see into `% cap`; it does print values that seem to break the bound, and REASON shows why they are not a counterexample.
```

The buffer in this lesson uses a faster function instead of `%`:

```lean
def wrapAdd (cap i n : Nat) : Nat :=
  if i + n < cap then i + n else i + n - cap
```

It makes one comparison and no division. It is meant for `i < cap` and `n ≤ cap`, where adding `n` passes the end of the array at most once.

```commit
id: b
kind: number
prompt: `wrapAdd 8 6 13`: one comparison, no division. It is meant for `i < cap` and `n ≤ cap`; here `n` is outside that range. What does it return?
answer: {{fact 25-refinement/demos/WrapAddMod#fastOutside eval}}
band: exact | Right. `6 + 13` is not below `8`, so `wrapAdd` takes `8` off once and stops. It does not know it should have taken it off twice.
band: close | Close. Follow the definition: is `6 + 13 < 8`? If not, the answer is `6 + 13 - 8`, with one subtraction.
band: low | Too low. If you said {{fact 25-refinement/demos/WrapAddMod#modOutside eval}}, you computed the remainder `(6 + 13) % 8`, which is what `wrapAdd` stands for inside its range. Outside it, the definition subtracts `8` once and stops, and the two differ. | misc=fast-equals-spec-everywhere
band: high | Too high. `wrapAdd` never returns more than `i + n`; here it subtracts `8` once from `6 + 13`. | misc=fast-equals-spec-everywhere
band: other | If you said `6 + 13` itself, you added without wrapping: the sum is not below `8`, so the definition takes the `else` branch and subtracts `8` once. Otherwise, follow the definition: one comparison, then at most one subtraction. | misc=fast-equals-spec-everywhere
```

## LAB

Commit a first. `demos/ModOpaque.lean` asks `omega` for the bound with `%`, and, in a second theorem, for the same bound with `wrapAdd`. Lean's report on the file:

{{output 25-refinement/demos/ModOpaque}}

Which of the two theorems failed? Commit b next. `demos/WrapAddMod.lean` puts `wrapAdd` beside `%` on three inputs:

```lean
#eval (wrapAdd 8 1 1, (1 + 1) % 8) -- @at inside
#eval (wrapAdd 8 6 3, (6 + 3) % 8) -- @at wraps
#eval (wrapAdd 8 6 13, (6 + 13) % 8) -- @at outside
```

The pairs are {{fact 25-refinement/demos/WrapAddMod#inside eval}}, {{fact 25-refinement/demos/WrapAddMod#wraps eval}} and {{fact 25-refinement/demos/WrapAddMod#outside eval}}. On which inputs do the two agree?

:::lab proof-theater model=25-refinement/examples/WrapAddProofs caption="What you're looking at: three facts about wrapAdd, each proved by unfolding it, splitting on its comparison and closing every case with omega. In wrapAdd_inj, count the cases before you step past the split."
Now the proofs that do work. Start at `wrapAdd_inj`. Before you press Next on `split at h <;> split at h`, write down how many goals it will leave and why. `h` has an `if` on each side, and each `if` has two branches. Then step through the cases one by one. For each, ask: can all of its hypotheses hold at once? Which cases use `ha` or `hb`?
:::

:::reveal a
`omega` fails on `(i + n) % cap < cap`: in LAB, Lean reports an error at the `omega` line of `mod_slot_lt`, and the `wrapAdd` version passes. In the list of unknowns `omega` prints, the remainder appears as one unknown number of its own, `d`, standing for `↑(i + n) % ↑cap` (`↑` is read "cast": `omega` works over the integers, so it casts each `Nat`). It knows nothing about `d`, so it cannot rule out `d ≥ cap`. REASON reads the whole message.
:::

:::reveal b
`wrapAdd 8 6 13` is {{fact 25-refinement/demos/WrapAddMod#fastOutside eval}}, and `(6 + 13) % 8` is {{fact 25-refinement/demos/WrapAddMod#modOutside eval}}. Inside its range the fast function and the remainder agree; outside, they do not. The buffer never calls it outside: the invariant, later in this lesson, keeps every call inside.
:::

## REASON

### A queue in a fixed array

:::familiar code
A **ring buffer** is a queue stored in an array of fixed size, the **capacity** `cap`. It never moves its items. It keeps `head`, the **slot** (array position) of the oldest item, and `size`, how many items it holds. A push writes the new item `size` slots after `head`; a pop reads slot `head` and moves `head` on by one. An index that passes the last slot continues at slot 0, so the used slots go round the array like a ring. A full buffer (`size = cap`) refuses a push. Ring buffers sit between a fast producer and a slow consumer: the receive buffers of network cards, the in-memory ring of a logging library.
:::

Here is the one from the hook, in Lean. `data` holds the slots, and the capacity is the array's size:

```lean
structure RingBuf where
  data : Array Nat
  head : Nat
  size : Nat
  deriving Repr

/-- The capacity is the size of the backing array. -/
def RingBuf.cap (rb : RingBuf) : Nat := rb.data.size

/-- An empty buffer of capacity `cap`, every slot holding `0`. -/
def RingBuf.new (cap : Nat) : RingBuf := ⟨Array.replicate cap 0, 0, 0⟩
```

`new` makes an empty buffer: `cap` slots holding `0`, `head` at slot 0, no items. Push and pop use `slot t`, the slot `t` places after `head`, defined a little further on:

```lean
/-- Add `x` at the back. A full buffer refuses it and stays as it is. -/
def RingBuf.push (rb : RingBuf) (x : Nat) : RingBuf :=
  if rb.size < rb.cap then
    { rb with data := rb.data.set! (rb.slot rb.size) x, size := rb.size + 1 }
  else rb

/-- Take the item at the front, if there is one. The old slot is not cleared. -/
def RingBuf.pop (rb : RingBuf) : Option (Nat × RingBuf) :=
  if rb.size = 0 then none
  else some (rb.data[rb.head]!, { rb with head := rb.slot 1, size := rb.size - 1 })
```

`set!` writes one array slot ({{lesson 20-03}}). A pop does not clear the slot it read, so old values stay in the array until a push overwrites them.

### The model is the list queue

What should a ring buffer do? You might expect it to need a specification of its own, written in slots, wrap-around and `head`. It does not. Its users want a bounded queue, and the simplest bounded queue is a `List`, oldest first: push appends when there is room, pop takes the front.

```lean
def Model.push (cap : Nat) (q : List Nat) (x : Nat) : List Nat :=
  if q.length < cap then q ++ [x] else q

/-- The model of `pop`. -/
def Model.pop : List Nat → Option (Nat × List Nat)
  | [] => none
  | x :: rest => some (x, rest)
```

This is the **model**: the simple definition the users are promised, short enough to read in one look. The ring buffer is the **implementation**. As in {{lesson 25-01}}, the **abstraction function** `view` turns an implementation state into the model state it stands for: it reads the items at offsets `0`, `1`, …, `size - 1` from `head`.

```lean
def RingBuf.slot (rb : RingBuf) (t : Nat) : Nat := wrapAdd rb.cap rb.head t

/-- The abstraction function: the queue the buffer stands for, oldest first. -/
def RingBuf.view (rb : RingBuf) : List Nat :=
  (List.range rb.size).map (fun t => rb.data[rb.slot t]!)
```

`List.range n` is the list `[0, 1, …, n - 1]`, and `map` applies the function to each element:

```lean
/-- info: List.range (n : Nat) : List Nat -/
#guard_msgs in
#check List.range
```

:::figure I88 caption="What you're looking at: an 8-slot buffer with head 6, wrapping from slot 7 to slot 0, view reading it as one list, and one push as a square: x goes to slot size." misread="the ring buffer needs its own spec"

Slots and wrap-around appear in `view`, never in the model: the model says what, `view` says how the fast state encodes it.

### Slots without division

`slot` uses `wrapAdd`, not `%`: on most processors an integer division takes many more cycles than a comparison and a subtraction. The same idea, two ways:

:::two-handed code name="the slot computation"
Every index the buffer computes is `slot t = wrapAdd cap head t`, with `head < cap` and `t ≤ cap`; a push writes `slot size`. One comparison decides whether the index passes the end, and one subtraction brings it back. In the figure, the push writes slot `wrapAdd 8 6 4`, which is {{fact 25-refinement/examples/RingBuffer#pushSlot eval}}. No call has `t > cap`, so the input of commit b never happens.
:::

:::two-handed math name="remainders without division"
For `i < cap` and `n ≤ cap`, the sum `i + n` is below `2 · cap`, so its remainder by `cap` is either the sum itself or the sum minus `cap`, and one comparison decides which. That is the theorem `wrapAdd_eq_mod` in `demos/WrapAddMod.lean`: `wrapAdd cap i n = (i + n) % cap` under those two bounds. The Deeper box at the end of REASON proves it from two facts about remainders.
:::

:::figure I88b caption="What you're looking at: the sum i + n on a number line from 0 to 2 · cap. Below cap it is already a slot; from cap up to 2 · cap, one subtraction of cap brings it back." misread="wrap-around needs a division"

`wrapAdd_eq_mod` is a commuting square in miniature: fast code, a simple model, and a theorem that they are equal where the precondition holds. Outside it they differ (commit b), so something must keep the calls inside.

### When omega meets a remainder

Why prove things about `wrapAdd` instead of `%`? Because `omega` can, and with `%` by a variable it cannot:

:::read-the-error 25-refinement/demos/ModOpaque
- Lean underlines `omega` in `mod_slot_lt`, line {{fact 25-refinement/demos/ModOpaque first_error_line}}: the tactic failed, not the statement's syntax.
- "a possible counterexample may satisfy the constraints" lists inequalities over unknowns `a`, `b`, `c`, `d`, which the `where` block names. `a`, `b` and `c` are `cap`, `i` and `n`. The last one, `d := ↑(i + n) % ↑cap`, is the remainder, treated as one more unknown number.
- Read the constraints: `a - b ≥ 1` is `i < cap`, `a - c ≥ 1` is `n < cap`, and `a - d ≤ 0` says `cap ≤ d`. `omega` found values for its unknowns where the remainder is at least `cap`. Those values are not a real counterexample: no remainder by `cap` reaches `cap`. `omega` does not know that, because `%` by a variable is outside its territory.
- The fix is to avoid the remainder. `wrapAdd_slot_lt`, in the same file, unfolds `wrapAdd` and `split`s on its comparison; each of the {{fact 25-refinement/demos/ModOpaque#w2 goals_after}} goals is plain linear arithmetic, and `omega` closes each one.
:::

If you picked "the bound is false", read the constraints again: a failed tactic found no proof in its territory, which does not mean none exists (the Deeper box at the end of REASON proves the bound with a library lemma). The buffer keeps `wrapAdd`: the version that is faster to run is also the one `omega` can reason about.

### The invariant the square needs

`view` is defined on every `RingBuf` value, including ones no program would build, such as `head` past the end of the array. There `view` reads outside the array and gets default values (compiled code also reports an error, as {{lesson 09-06}} shows). The squares need not hold there. They are proved for states that satisfy a **representation invariant**: a property that holds for the start state and is preserved by every operation, so it holds for every state the operations can reach.

```lean
def RingBuf.Inv (rb : RingBuf) : Prop := rb.head < rb.cap ∧ rb.size ≤ rb.cap
```

Three theorems show the program's states satisfy it: a new buffer with a slot starts in it; push and pop keep it.

```lean
theorem new_inv (n : Nat) : (RingBuf.new (n + 1)).Inv := by
  simp [RingBuf.new, RingBuf.Inv, RingBuf.cap]
```

```lean
theorem push_inv (rb : RingBuf) (x : Nat) (h : rb.Inv) : (rb.push x).Inv := by
  unfold RingBuf.push
  split
  · grind [RingBuf.Inv, RingBuf.cap]
  · exact h
```

```lean
theorem pop_inv (rb : RingBuf) (h : rb.Inv) (a : Nat) (rb' : RingBuf)
    (hp : rb.pop = some (a, rb')) : rb'.Inv := by
  unfold RingBuf.pop at hp
  split at hp
  · contradiction
  · cases hp
    grind [RingBuf.Inv, RingBuf.cap, RingBuf.slot, wrapAdd]
```

Each splits on the operation's `if`.

`new_inv` is also the witness that `Inv` can hold at all: a square whose hypothesis no state satisfies would say nothing ({{lesson 12-02}}).

### The arithmetic of slots

Two facts about `wrapAdd` carry the squares, proved as in LAB:

```lean
theorem wrapAdd_lt (cap i n : Nat) (hi : i < cap) (hn : n < cap) : wrapAdd cap i n < cap := by
  unfold wrapAdd
  split <;> omega

theorem wrapAdd_inj (cap i a b : Nat) (ha : a < cap) (hb : b < cap)
    (h : wrapAdd cap i a = wrapAdd cap i b) : a = b := by
  unfold wrapAdd at h
  split at h <;> split at h <;> omega
```

`wrapAdd_lt`: a slot plus an offset below `cap` is a slot. `wrapAdd_inj`: two different offsets below `cap` land on two different slots, wherever `head` is; its mixed cases, one side wrapped and the other not, are impossible because both offsets are below `cap`.

Where does the square for push use `Inv`? Through `wrapAdd_lt`, which needs `head < cap`: it keeps every read and write inside the array. `wrapAdd_inj` needs nothing from `Inv`: the old items sit at offsets below `size`, and push's room check, `size < cap`, puts the new offset below `cap` too. Without `Inv`, a push can compute a slot past the end of the array; `set!` ignores a write there, so the item is silently lost. The other half of `Inv`, `size ≤ cap`, serves the square for pop.

### Reading the square for push

`view_push` is the square of {{lesson 25-01}}: push, then view; or view, then push on the model. Here is the whole proof:

```lean
theorem view_push (rb : RingBuf) (x : Nat) (h : rb.Inv) :
    (rb.push x).view = Model.push rb.cap rb.view x := by
  unfold RingBuf.push Model.push RingBuf.Inv RingBuf.cap at * -- @at vp1
  rw [view_length] -- @at vp2
  split -- @at vp3
  · simp [RingBuf.view, RingBuf.slot, RingBuf.cap, List.range_succ] -- @at vp4
    grind [wrapAdd_inj, wrapAdd_lt] -- @at vp5
  · rfl -- @at vp6
```

After the first line, each side has its own `if`: the buffer asks `rb.size < rb.data.size`, the model `rb.view.length < rb.data.size`. `view_length`, proved in the same file, says `rb.view.length = rb.size`, so after the rewrite one `split` decides both `if`s. In the full case both sides are `rb.view`, and `rfl` closes it. In the case with room, `simp` unfolds `view`, and the library lemma {{name List.range_succ}} splits the new offsets into the old ones followed by `size`:

```lean
/-- info: List.range_succ {n : Nat} : List.range n.succ = List.range n ++ [n] -/
#guard_msgs in
#check List.range_succ
```

The goal becomes a statement about each offset:

:::state 25-refinement/examples/RingBuffer@vp4 after

`rb.cap` appears as `rb.data.size`, and `set!` as the function it is defined with, `setIfInBounds`. `h✝` is push's room check, from the `split`. The first half says every old item is still in its slot: the write went to the slot of offset `size`, which differs from the slot of every smaller offset `a`, by `wrapAdd_inj`. The second half says that slot now holds `x`; `setIfInBounds` writes only inside the array, so this needs `wrapAdd_lt`, from `head < cap`, the first half of `h`. `grind`, given both lemmas, closes it.

The exercises give you `view_push`; the course does not ask you to find its library lemmas yet. The square for pop is in the fold at the end of the next section.

### Gluing the squares, inside the invariant

{{lesson 25-01}} glued squares into `view_run` by induction on the list of operations. The hook's check is the same shape. A client's operation is a push or a pop, and `agree` runs the buffer and the list queue side by side, as the hook's tests do:

```lean
/-- An operation of a client of the queue. -/
inductive QOp where
  | push (x : Nat)
  | pop

/-- Run the buffer and the list side by side; `true` when every pop gives the same answer. -/
def agree (cap : Nat) : RingBuf → List Nat → List QOp → Bool
  | _, _, [] => true
  | rb, q, .push x :: ops => agree cap (rb.push x) (Model.push cap q x) ops
  | rb, q, .pop :: ops =>
    match rb.pop, Model.pop q with
    | none, none => agree cap rb q ops
    | some (a, rb'), some (b, q') => a == b && agree cap rb' q' ops
    | _, _ => false
```

One line per case. No operations left: the queues agree. A push runs on both sides, and the check goes on. A pop runs on both sides and matches the pair of answers, `rb.pop, Model.pop q`: both empty, go on; both return an item, the items must be equal (`a == b`, Boolean equality) and the rest must agree (`&&`); one empty and one not, they disagree.

`agree_all` says the check passes for every sequence, from every buffer that satisfies `Inv`, with the list queue started at that buffer's view. The square for the next operation holds only on a buffer that satisfies `Inv`, so the induction carries `Inv` along. It uses one helper from the file, `push_cap rb x : (rb.push x).cap = rb.cap`: a push never changes the capacity. Here is the proof up to its push case:

```lean
theorem agree_all (ops : List QOp) (rb : RingBuf) (h : rb.Inv) :
    agree rb.cap rb rb.view ops = true := by
  induction ops generalizing rb with
  | nil => rfl
  | cons op ops ih =>
    cases op with
    | push x =>
      simp only [agree]
      rw [← view_push rb x h, ← push_cap rb x]
      exact ih (rb.push x) (push_inv rb x h)
```

`simp only [agree]` runs one step of `agree`: the rest runs from the buffer `rb.push x` and the list `Model.push rb.cap rb.view x`. The `rw` line reads `view_push` and `push_cap` right to left, so the list becomes `(rb.push x).view` and the capacity `(rb.push x).cap`. The goal is now the theorem's own statement for `rb.push x`, which `ih` gives for every buffer that satisfies `Inv`; that is why the induction generalizes `rb`, as `view_run` generalized `s`. `push_inv` supplies the proof that `rb.push x` satisfies `Inv`. Without it the induction stops after one step: the invariant theorems are what let the squares be glued.

:::fold Write something before opening: after a pop, which buffer does the rest run from, and what must `ih` be given?
It runs from `rb'`, the buffer `pop` returned, so `ih` needs `rb'.Inv`, which `pop_inv` gives. The pop case also needs the square for pop. `pop` returns `none` or `some (item, buffer)`, and the model's pop returns `none` or `some (item, list)`. To compare them, the left side views the buffer inside the `some`: {{name Option.map}} applies a function inside `some` and leaves `none` alone.

```lean
theorem view_pop (rb : RingBuf) (h : rb.Inv) :
    rb.pop.map (fun p => (p.1, p.2.view)) = Model.pop rb.view := by
  unfold RingBuf.pop RingBuf.Inv RingBuf.cap at *
  split
  · next h0 => simp [RingBuf.view, h0, Model.pop]
  · next h0 =>
    obtain ⟨n, hn⟩ : ∃ n, rb.size = n + 1 := ⟨rb.size - 1, by omega⟩
    simp [RingBuf.view, hn, List.range_succ_eq_map, Model.pop, RingBuf.slot, RingBuf.cap]
    grind [wrapAdd_zero, wrapAdd_succ, wrapAdd_lt]
```

Its proof shifts every offset by one: `wrapAdd_succ` says that `t` places after the slot one past `head` is `t + 1` places after `head`. The pop case of `agree_all` uses two more helpers from the file: `pop_cap rb a rb' hp : rb'.cap = rb.cap`, given `hp : rb.pop = some (a, rb')` (a pop never changes the capacity either), and `pop_cases rb : rb.pop = none ∨ ∃ a rb', rb.pop = some (a, rb')` (a pop finds the buffer empty or returns an item and a buffer). Here is the pop case:

```lean
    | pop =>
      have hv := view_pop rb h
      simp only [agree]
      rcases pop_cases rb with hp | ⟨a, rb', hp⟩
      · rw [hp] at hv
        rw [hp, ← hv]
        exact ih rb h
      · rw [hp] at hv
        rw [hp, ← hv]
        simp only [Option.map, beq_self_eq_true, Bool.true_and]
        rw [← pop_cap rb a rb' hp]
        exact ih rb' (pop_inv rb h a rb' hp)
```

`rcases` splits on the two outcomes of `pop_cases`; the pattern `⟨a, rb', hp⟩` names the item, the buffer and the equation in the second. In the empty case, `view_pop` with `hp` says the model's pop is `none` too, so the rest runs from the same `rb`. In the other case it says the model's pop returns the same item `a` and the list `rb'.view`, so `agree` compares `a == a`. The library lemma `beq_self_eq_true` turns that into `true`, and `Bool.true_and` drops `true &&`. Then `pop_cap` fixes the capacity, and `pop_inv` gives `ih` its proof that `rb'` satisfies `Inv`.
:::

:::paper
Claim: for every buffer `rb` with `head < cap` and `size ≤ cap`, and every item `x`, viewing `rb.push x` gives the model's push of `rb.view`. If `size = cap`, both sides are `rb.view`. Otherwise the model side is `rb.view ++ [x]`, of length `size + 1`, and so is the left side. Lists of equal length are equal when they agree at every index. At an index `a < size`, the left side reads the slot of offset `a` after the write to the slot of offset `size`; by `wrapAdd_inj` (both offsets are below `cap`) those slots differ, so the entry is `rb.view`'s entry at `a`. At index `size`, it reads the slot the push wrote, which is inside the array by `wrapAdd_lt`, so the entry is `x`.
:::

:::not-proved
Every square assumes `Inv`. `new_inv`, `push_inv` and `pop_inv` cover the operations, not a caller who builds a `RingBuf` by hand: the fields are public (any code can build a `RingBuf` value directly), and `junk` in the worked file breaks `Inv` (`junk_not_inv`). Indices are `Nat`, which never overflow; 32-bit indices need chapter 23's methods. Nothing about threads, time or memory: {{name Array.set!}} copies an array that another part of the program still holds ({{lesson 20-03}}), so this buffer may allocate a new array on a push. Axioms: {{fact 25-refinement/examples/RingBuffer axioms}}.
:::

:::from-code
Many ring buffers fix the capacity to a power of two and compute a slot as `(head + t) & (cap - 1)`, a bit mask instead of a comparison. It is faster still, and it needs its own proof that the mask equals the remainder for that capacity, with the bit-vector methods of chapter 23. The course does not prove it here; it is a good exercise once chapter 23 is behind you.
:::

:::from-math
The slots are the residues ℤ/capℤ, and `wrapAdd cap i n` adds `i`, a representative in [0, cap), to `n` in [0, cap], then reduces once. Since `i + n < 2 · cap`, one reduction suffices. `wrapAdd_inj` is the cancellation law `i + a ≡ i + b ⇒ a ≡ b`, restricted to representatives, where congruence is equality.
:::

:::deeper Why an invariant beside the type, and not a subtype?
{{lesson 21-05}} weighed the two places an invariant can live. Inside the type, `RingBuf` would carry proofs of `head < cap` and `size ≤ cap`, and no junk value could exist; but every operation would then build those proofs as it runs, and every lemma would carry them around. Beside the type, as here, the operations stay plain code and the obligations move to a few theorems: `new_inv`, `push_inv`, `pop_inv`. For a structure with two operations and an invariant of two inequalities, beside is cheaper. The price is the first entry of the not-proved block: a caller can still build a junk buffer by hand.
:::

:::deeper Remainders without division, in Lean
`wrapAdd_eq_mod`, the theorem of "remainders without division", is proved in `demos/WrapAddMod.lean`:

```lean
theorem wrapAdd_eq_mod (cap i n : Nat) (hi : i < cap) (hn : n ≤ cap) :
    wrapAdd cap i n = (i + n) % cap := by
  unfold wrapAdd
  split
  · rw [Nat.mod_eq_of_lt (by omega)]
  · rw [Nat.mod_eq_sub_mod (by omega), Nat.mod_eq_of_lt (by omega)]
```

It uses two facts about remainders: a number below the divisor is its own remainder, and taking the divisor off once does not change the remainder.

```lean
/-- info: Nat.mod_eq_of_lt {a b : Nat} (h : a < b) : a % b = a -/
#guard_msgs in
#check Nat.mod_eq_of_lt

/-- info: Nat.mod_eq_sub_mod {a b : Nat} (h : a ≥ b) : a % b = (a - b) % b -/
#guard_msgs in
#check Nat.mod_eq_sub_mod
```

The bound that `omega` could not prove with `%` is true, and a library lemma about remainders proves it, with `omega` left only the step "`cap` is positive" (`demos/ModSlotLemma.lean`):

```lean
theorem mod_slot_lt (cap i n : Nat) (hi : i < cap) : (i + n) % cap < cap :=
  Nat.mod_lt (i + n) (by omega)
```

{{name Nat.mod_lt}} says a remainder is below a positive divisor; it does not even need `n < cap`.
:::

## IN YOUR EDITOR

Open `chapters/25-refinement/examples/WrapAddProofs.lean` and put the cursor at the end of the line `split at h <;> split at h` in `wrapAdd_inj`, line {{fact 25-refinement/examples/WrapAddProofs#i2 line}}. The Infoview shows every case. As in {{lesson 09-01}}, `split` tags the goal where the condition of the `if` held `isTrue` and the goal where it failed `isFalse`; after two splits, a case name records both outcomes. The dagger `✝` marks the unnamed hypotheses `split` added, one per comparison:

:::state 25-refinement/examples/WrapAddProofs@i2 after

Find the two cases whose name mixes `isTrue` and `isFalse`. In each, which of `ha` and `hb` makes the hypotheses contradict each other? Then delete `ha` from the theorem's statement and see which case `omega` can no longer close. Undo the change, and run this lesson's checks from the repository root:

```sh
./prove check 25-02
```

Each exercise reports "starter state" until you fill its GAPs or answers. The worked example checks clean:

:::expected 25-refinement/examples/WrapAddProofs

## PRACTICE

**Warm-up** (`25-02-ex1`, 5 minutes): blank proofs of `wrapAdd_succ`, the slot arithmetic of pop; of the start condition `view_new` (a new buffer stands for the empty queue); and of one push into a buffer with no items, by applying the square for push.

**Core** (`25-02-ex2`, 8 minutes): write the contract every correct `push` must meet, for buffers that satisfy `Inv`, and prove it for `RingBuf.push`. The check runs it on wrong versions of `push`, among them an unwrapped write, an off-by-one slot, a lossy ring, and one that gives the right view and breaks `Inv`.

**Read the proof state** (`25-02-st`, off the clock): the cases of `wrapAdd_inj`, which of them need a bound on the offsets, and which of them can happen.

:::exercises

## EXPLAIN IT

Open `chapters/25-refinement/NOTES.md` (run `./prove notes 25` first if it does not exist yet) and answer the three prompts under 25-02, about the Core exercise `25-02-ex2`.

Compare your answers with "25-02 check your explanation" in `chapters/25-refinement/HINTS.md`.

## CARDS

```card
id: 25-02-a
q: Why does `view_push` need the hypothesis `rb.Inv`?
a: For `head < cap`: through `wrapAdd_lt` it keeps every write inside the array. Without it a push can write past the end, where `set!` does nothing, so the item is lost. (Distinct offsets below `cap` give distinct slots wherever `head` is; push's room check keeps the new offset below `cap`.)
```

```card
id: 25-02-b
q: What does `wrapAdd 8 6 13` return, and why does the buffer never call it that way?
a: `6 + 13 - 8`: it takes `cap` off once, so it is not the remainder `(6 + 13) % 8`. The invariant keeps every call at `i < cap` and `n ≤ cap`, where `wrapAdd` equals the remainder (`wrapAdd_eq_mod`).
```
