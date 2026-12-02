---
id: 26-04
title: Safety on real data
minutes: 45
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
lab_model: 26-state-machines/examples/FencedStore
figures: [I93, I2606]
recall: [12-02-a, 12-04-a, 26-03-a]
skills: [intent, acceptance]
milestone: 0
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

Three cards come back first: from {{lesson 12-02}} on the witness that shows a theorem's hypotheses can hold, from {{lesson 12-04}} on kills, the proofs that a statement rejects a wrong version, and from {{lesson 26-03}} on counterexamples to induction, and why one that no run reaches calls for a stronger statement. This lesson needs all three.

## COMMIT

In {{lesson 26-02}} the model checker found a run in which two nodes both believe they lead. A lease cannot prevent that, so the storage protects itself with **fencing tokens** ({{lesson 26-00}}, if your path took it): each new lease carries a **token**, a number one larger than the last, and the storage refuses a write whose token is below the newest one it accepted.

A teammate modelled the storage after the fix. A state of the storage, a `Store`, has five fields: `issued`, the newest token handed out; `sent`, the tokens of the writes sent so far; `fence`, the token of the newest accepted write; `accepted`, the tokens of the accepted writes, newest first; and `stale`, a flag the old code raised when an old write landed. These are the teammate's rules and safety theorem, from `demos/GhostFlag.lean`:

```lean
/-- The teammate's storage after the fix. -/
inductive Step : Store → Act → Store → Prop where
  | lease (s : Store) :
      Step s Act.lease { s with issued := s.issued + 1, sent := (s.issued + 1) :: s.sent }
  | write (s : Store) (k : Nat) (hk : k ∈ s.sent) :
      Step s (Act.deliver k) { s with fence := k, accepted := k :: s.accepted }
```

```lean
/-- The teammate's safety theorem: the stale flag is never set. -/
theorem never_stale (t : Store) (h : Reachable t) : t.stale = false := by
  induction h with
  | start => rfl
  | step s u a hs ha ih =>
    cases ha with
    | lease => exact ih
    | write k hk => exact ih
```

```commit
id: a
kind: choice
prompt: `never_stale` builds with no warning. Does this storage refuse old writes?
choice: x | Yes: the theorem proves the stale flag stays false in every reachable state. | misc=ghost-flag-is-safety
choice: y | Not shown: no rule sets the flag, so the theorem holds whatever is accepted. | correct
choice: z | Yes, as long as the network never delivers the same write twice. | misc=stale-needs-duplicates
feedback: x | The theorem is about the field `stale`. Look for the rule that sets it: neither `lease` nor `write` does. A flag that no rule touches stays `false` in every run, whether the storage accepts old writes or not.
feedback: y | Right. Both rules copy `stale` unchanged, so the proof is `exact ih` in each case, and it never looks at what was accepted.
feedback: z | No duplicate is needed. One late delivery is enough: the old holder's write arrives once, after the newer one, and `write` has no guard that compares its token with the fence.
```

```commit
id: b
kind: choice
prompt: The storage checks tokens. Node A gets token 1 and pauses; its lease expires; node B gets token 2 and writes. A wakes up and still believes it leads. What does fencing promise?
choice: x | Only one of A and B believes it leads. | misc=fencing-stops-two-leaders
choice: y | Once the storage accepts B's write, it refuses A's. | correct
choice: z | Nothing more: A's lease has ended, so A sends no more writes. | misc=lease-expiry-stops-holder
feedback: x | Fencing changes nothing on the nodes. A was paused when its lease ended and nobody told it, so A still believes it leads. What changes is the storage's answer to A's write.
feedback: y | Right. After B's write the fence is 2, and A's write carries token 1, which is below it.
feedback: z | A cannot know its lease ended: it was paused, and an expiry is a timeout on the lock service, not a message to A ({{lesson 26-00}}). A wakes up and sends its write. Fencing exists for exactly that write.
```

## LAB

:::lab proof-theater model=26-state-machines/examples/FencedStore caption="What you're looking at: the proofs of FencedStore, step by step, with Lean's goals. Watch the accept case of tokensIssued_reachable use the bound on sent."
Step through `noStaleWrite_reachable` first. At each `show` line, say which of the rules the case came from before you look. Then step through `tokensIssued_reachable` and stop at the `show k ≤ s.issued` line: which hypothesis will close it, and why does `hf` not help?
:::

:::reveal a
Not shown. Both rules copy `stale` from `s` unchanged, so the flag is `false` at the start and stays `false` in every run; the proof is `exact ih` in each case. It never looks at the tokens. The same file, which builds with {{fact 26-state-machines/demos/GhostFlag warnings}} warnings, builds a reachable state from four events: two leases, the write under token 2, then the late write under token 1.

```lean
/-- Two leases, then the newer write, then the older one. -/
def late : Store :=
  { issued := 2, sent := [2, 1], fence := 1, accepted := [1, 2], stale := false }
```

```lean
/-- In `late`, the storage accepted token 2 and then token 1: the fence went down. -/
example : late.accepted = [1, 2] ∧ late.fence = 1 ∧ late.stale = false := by decide
```

`decide` checks all three facts: token 2 was accepted, then token 1; the fence went from 2 down to 1; the flag is still down. The teammate deleted the flag's branch with the bug and never added the fence check: `write` has no guard on the token. The theorem was about the flag, not the data.
:::

:::reveal b
Once the storage accepts B's write, it refuses A's. Fencing does not stop A from believing it leads, and it does not stop A from sending: A was paused, and a paused node cannot notice that its lease ended. It changes what the storage does with A's write.
:::

## REASON

If you picked "yes" in the first prediction, you read `never_stale` as a statement about stale writes. It is a statement about a field named `stale`, and nothing in the rules connects the field to the tokens. If you picked "only one believes it leads" in the second, you expected fencing to repair the lease. It does not. It moves the safety property from the nodes, which cannot know the time, to the storage, which sees every write.

### Two believers are possible; old data is not

The run that {{lesson 26-02}} found is not a flaw in the model. A lease ends on the lock service's clock, and a paused node cannot know that time passed. So "at most one node believes it leads" is out of reach. What the system can have: **the storage never goes back to an older lease's data.** Every write passes through the storage, so the check goes there.

The storage as a transition system, from `examples/FencedStore.lean`:

```lean
structure Store where
  issued : Nat
  sent : List Nat
  fence : Nat
  accepted : List Nat
  deriving Repr, DecidableEq
```

`issued` is the newest token the lock service handed out. `sent` lists the token of every write ever sent. The network may deliver any of them, late, many times, or never, so a delivered write stays in `sent`, a list that only grows. `fence` is the token of the newest accepted write, and `accepted` lists the tokens of the accepted writes, newest first. The values that writes carry are left out on purpose: the safety question is about which write wins, and the token decides that.

Two events, `lease` and `deliver k`, and two rules:

```lean
inductive Step : Store → Act → Store → Prop where
  | lease (s : Store) :
      Step s Act.lease { s with issued := s.issued + 1, sent := (s.issued + 1) :: s.sent }
  | accept (s : Store) (k : Nat) (hk : k ∈ s.sent) (hf : s.fence ≤ k) :
      Step s (Act.deliver k) { s with fence := k, accepted := k :: s.accepted }
```

A `lease` issues the next token, and its holder sends a write under it. An `accept` takes a write that was sent (`hk`), and its guard `hf` is the fence check: `s.fence ≤ k` says the fence is at most the write's token. Now follow the timeline of the second prediction in the model: lease, lease, deliver 2. The fence is 2. For `deliver 1` the guard asks for `2 ≤ 1`, which is false, so no rule applies: the storage refuses. `demos/FenceRuns.lean` runs the same four events, one line per state, on the fenced storage and on one with the check left out.

:::fold Write something before opening: after `deliver 2`, what does each storage do with `deliver 1`, and what are its fence and log then?
```lean
/--
info: lease: issued 1, sent [1], fence 0, accepted []
lease: issued 2, sent [2, 1], fence 0, accepted []
deliver 2: issued 2, sent [2, 1], fence 2, accepted [2]
deliver 1: refused
-/
#guard_msgs in
#eval Lines.mk (rows fenced start timeline)
```

```lean
/--
info: lease: issued 1, sent [1], fence 0, accepted []
lease: issued 2, sent [2, 1], fence 0, accepted []
deliver 2: issued 2, sent [2, 1], fence 2, accepted [2]
deliver 1: issued 2, sent [2, 1], fence 1, accepted [1, 2]   <- a token above the fence
-/
#guard_msgs in
#eval Lines.mk (rows unfenced start timeline)
```
:::

The fenced storage refuses `deliver 1`. The unfenced one accepts it, and its last row is the stale write: token 2 sits in the log above a fence of 1.

:::figure I93 caption="What you're looking at: leases with tokens 1 and 2, A's pause, B's accepted write, then A's late write refused by the fence; below, a storage without the check accepts it." misread="a lease alone prevents stale writes"

### A flag that only the bug sets

The flag records whether one code path ran, as that path reports about itself. A second path that skips it (a batch write, a retry after a restart), a refactor that forgets it, or a fix that deletes it with the bug: each keeps the theorem true while old writes land. So the rule for this lesson and for {{lesson 26-05}}: **state safety over data that every write records, never over a flag that one code path sets; and when a property reads a summary field, every path that changes the data must keep that field up to date, or state the property over the data alone.** A summary field is a value code computes from the data; the fence is one.

:::figure I2606 caption="What you're looking at: three write paths into the storage; a theorem about the flag sees only the path that sets it; a property of the accepted log reads the log itself." misread="a flag that stays false shows that no stale write happened"

:::fold Write something before opening: which fields of the storage show that an old write landed, without asking any code path?
`accepted`, and with care `fence`. Every accepted write in this model puts its token at the front of `accepted`, and the one rule that accepts a write also sets the fence to it. If an accepted token is above the fence, the fence went down after that write was accepted: an older token won over a newer one. The care is about the fence, which code writes; REASON comes back to it once the first theorem is proved.
:::

### Safety over the data

The first data property compares two moments: **the fence never goes down**. As a theorem about one step, `fence_monotone (s t : Store) (a : Act) (ha : Step s a t) : s.fence ≤ t.fence`. You prove it in the Warm-up; the `accept` case is the guard itself.

The second is a property of one state, and the log makes that possible:

```lean
/-- No accepted write carries a token above the fence. -/
def NoStaleWrite (s : Store) : Prop := ∀ j ∈ s.accepted, j ≤ s.fence
```

The log remembers the past. If the fence ever dropped below a token it once accepted, the state right after that stale accept shows it: the token is in `accepted`, above the fence. The theorem covers every reachable state, so it covers that one too. A property of two moments became a property of one state.

`NoStaleWrite` is inductive as it stands. A lease leaves both fields alone. In the accept case, after `cases ha`, the goal still names the new state as a structure literal; `show` restates it in plain fields:

:::state 26-state-machines/examples/FencedStore@n2 both

The new log is `k :: s.accepted`, and the new fence is `k`. {{name List.mem_cons}} splits membership in `k :: s.accepted` into `j = k` or `j ∈ s.accepted`. In the first case `j ≤ k` is immediate. In the second, the induction hypothesis gives `j ≤ s.fence`, and the guard `hf` gives `s.fence ≤ k`; `omega` chains the two. The guard is the whole proof: delete it and the step fails.

```lean
    | accept k hk hf =>
      show ∀ j ∈ k :: s.accepted, j ≤ k -- @at n2
      intro j hj
      rcases List.mem_cons.mp hj with h1 | h1 -- @at n3
      · omega
      · have hj' := ih j h1 -- @at n4
        omega
```

### A summary field, and a statement over the log alone

`NoStaleWrite` leans on `fence`, a summary field. It holds here because the model has exactly one rule that accepts a write, and that rule writes both the log and the fence. `demos/SneakPath.lean` adds a second path, as a batch import might, that logs a token below the fence and leaves the fence alone:

```lean
  | sneak (s : Store) (k : Nat) (hk : k ∈ s.sent) (hlt : k < s.fence) :
      Step s (Act.deliver k) { s with accepted := k :: s.accepted }
```

`noStaleWrite_reachable` still goes through for that model, yet `stale_reached` is a reachable state of it whose log holds token 1, accepted after token 2. The theorem survives a stale write.

A statement over the log alone leans on no path. `NewestFirst` says each token in the log is at least every token accepted before it, a `Prop` by recursion on the list, as `AllPos` was in {{lesson 26-01}}:

```lean
def NewestFirst : List Nat → Prop
  | [] => True
  | k :: rest => (∀ j ∈ rest, j ≤ k) ∧ NewestFirst rest
```

`newestFirst_reachable` proves it for every reachable state of the fenced storage, leaning on `noStaleWrite_reachable`, a fact proved first, as in {{lesson 26-03}}.

:::fold Write something before opening: in the accept case, what must hold of every token already logged, and which theorem gives it?
Every logged token must be at most the new token `k`, which `NewestFirst` alone does not give. `noStaleWrite_reachable` bounds each one by the fence, and the guard `hf` bounds the fence by `k`:

```lean
    | accept k hk hf =>
      show (∀ j ∈ s.accepted, j ≤ k) ∧ NewestFirst s.accepted -- @at f1
      constructor
      · intro j hj
        have hj' := noStaleWrite_reachable s hs j hj -- @at f2
        omega
      · exact ih
```
:::

In the sneak model, `stale_breaks_newestFirst` refutes `NewestFirst` for the log of `stale_reached`. For this lesson's storage, with one accept rule, the statement over the log and the fence is right, and the Core asks for it. Keep the statement over the log alone for code where you do not control every path.

### The broken storages fail `NoStaleWrite`

The teammate's `late` state fails it: token 2 is in its log, above its fence of 1. So does the unfenced storage of `demos/FenceRuns.lean` on the timeline, and the model checker of {{lesson 26-02}} finds that run; it cannot prove the fenced storage safe.

:::fold Write something before opening: what can the model checker of lesson 26-02 say about the unfenced storage, and about the fenced one?
On the unfenced storage, with `staleWrite`, which is `NoStaleWrite` written as a `Bool`, as its bad state, the checker reports the timeline's run, and `decide` confirms the report:

```lean
theorem unfenced_violation :
    check unfenced acts staleWrite start 200 =
      Report.violation [Act.lease, Act.lease, Act.deliver 2, Act.deliver 1] := by
  decide
```

The checker tries only the events in `acts`:

```lean
/-- The events the checker tries: a new lease, and the delivery of the first three tokens. -/
def acts : List Act := [Act.lease, Act.deliver 1, Act.deliver 2, Act.deliver 3]
```

It never delivers a write under token 4 or later, so on any storage an `outOfFuel`, or even a `complete`, would say nothing about later tokens: a `complete` would need a theorem that `acts` lists every event.

On the fenced storage it answers `outOfFuel`:

```lean
/-- info: FenceRuns.Report.outOfFuel -/
#guard_msgs in
#eval check fenced acts staleWrite start 200
```

Each lease issues a new token, so the reachable states never run out, and no budget of looks ends in `complete`. Plain `decide` evaluates in the elaborator, which has a recursion limit, and hits it on that equation; `decide +kernel` ({{lesson 23-05}}) hands the computation to the kernel, which proves it:

```lean
theorem fenced_out_of_fuel' : check fenced acts staleWrite start 200 = Report.outOfFuel := by
  decide +kernel
```

The checker can only say "no stale write within this budget and these four events". `noStaleWrite_reachable` covers every number of leases and every token.
:::

:::lean src=chapters/26-state-machines/demos/FenceRuns.lean
The demo pins both outcomes on the fenced storage: plain `decide` stops at the recursion limit, and `decide +kernel` proves the equation, which says the search stopped, not that the storage is safe.
:::

### The newest lease can always write

Fencing must not lock out the current leader: the fence should never be above the newest token.

```lean
/-- The holder of the newest lease can still write: the fence is not above the newest token. -/
def LeaderNotFenced (s : Store) : Prop := s.fence ≤ s.issued
```

Every run keeps this. The direct induction still fails, in `demos/FenceCti.lean`:

:::read-the-error 26-state-machines/demos/FenceCti
- Lean underlines the `omega` of the `accept` case, line {{fact 26-state-machines/demos/FenceCti first_error_line}}. The `lease` case went through.
- `omega` names three numbers and lists the constraints it had left on them:

| Line | Reads | Comes from |
|---|---|---|
| `a := ↑s.issued`, `b := ↑s.fence`, `c := ↑k` | the three counts, as integers | the context |
| `a ≥ 0`, `b ≥ 0`, `c ≥ 0` | each is a natural number | the type `Nat` |
| `b - c ≤ 0` | fence at most `k` | the guard `hf` |
| `a - b ≥ 0` | fence at most issued | the induction hypothesis |
| `a - c ≤ -1` | `k` above `s.issued` | the failed goal `k ≤ s.issued`, negated |
- The real cause is a line earlier: the hypothesis says nothing about `sent`. `omega` describes a write under a token nobody has issued yet, a write from the future. No run sends one, because a token enters `sent` only through the lease that raised `issued` to it. The state is a **counterexample to induction** (CTI), and an unreachable one: it satisfies the statement, one step leads out of it, and no run reaches it ({{lesson 26-03}}).
- The fix is to strengthen the statement with a fact every run keeps: every token in `sent` is at most `issued`, a bound on the writes in flight.
:::

```lean
/-- The fence is not above the newest token, and no write in the network carries a token above
the newest one. -/
def TokensIssued (s : Store) : Prop := s.fence ≤ s.issued ∧ ∀ k ∈ s.sent, k ≤ s.issued
```

In the accept case, the bound on `sent` does the work:

:::state 26-state-machines/examples/FencedStore@t4 both

The new fence is `k`, and `issued` did not change, so the goal is `k ≤ s.issued`. The guard `hf` points the wrong way: it bounds `k` from below. The bound `hsent` with `hk : k ∈ s.sent` gives exactly `k ≤ s.issued`. The property you wanted is the first half: `leader_not_fenced` takes `.1` of `tokensIssued_reachable`.

### The same shape twice

A log plus an inductive bound is a shape you will meet again.

:::two-handed code name="the fenced storage"
The storage keeps a fence and a log. Its one accept path extends the log and sets the fence, and the guard says the new token is at least the old fence. "Every logged token is at most the fence" is inductive while every path that logs a write also moves the fence; "the fence never goes down" compares two moments. A database row with a version column that no update may lower has the same shape.
:::

:::two-handed math name="the running maximum"
Read a sequence of natural numbers one value at a time, keeping `m`, the largest so far, and `seen`, the values read, newest first. Reading `x` has two rules:

```lean
/-- Reading `x`: a value at least `m` becomes the new maximum; a smaller one leaves `m` alone. -/
inductive Read : Running → Nat → Running → Prop where
  | larger (r : Running) (x : Nat) (h : r.m ≤ x) : Read r x { m := x, seen := x :: r.seen }
  | smaller (r : Running) (x : Nat) (h : x < r.m) : Read r x { r with seen := x :: r.seen }
```

`ReadFrom` collects the states reachable from the empty one, as `Reachable` does. The invariant:

```lean
/-- Every value read is at most the running maximum. -/
theorem seen_le_max (q : Running) (h : ReadFrom q) : ∀ v ∈ q.seen, v ≤ q.m
```

Its proof, in `examples/FencedStore.lean`, is the induction of `noStaleWrite_reachable` again. "`m` never decreases" (`max_monotone`, in the same file) compares two moments. The maximum plays the fence, and `seen` plays the log.
:::

:::paper
Claim: in every reachable state, the fence and every sent token are at most the newest token issued. By induction on how the state was reached. At the start all three are zero or empty, so the claim holds. Assume it for a state `s`. A lease raises `issued` by one and adds the new token, `issued + 1`, to `sent`; the fence was at most `issued`, and so was every older sent token, so all are at most `issued + 1`. An accept of token `k` sets the fence to `k` and leaves `issued` and `sent` alone; `k` was sent, so by the assumption `k ≤ issued`. Hence the fence is at most the newest token in every reachable state.
:::

:::not-proved scope=system
These theorems are about the model, not the storage's code. They leave out the values, clocks and lease lengths, crashes of the storage itself, and a network that forges or alters tokens. They say nothing about liveness: a write may never arrive. Two nodes may still act as leaders elsewhere: a side effect outside this storage, an email or a payment, carries no fence. Axioms used: {{fact 26-state-machines/examples/FencedStore axioms}}.
:::

:::from-code
Fencing tokens are the standard answer to a lease holder that pauses (Martin Kleppmann, *Designing Data-Intensive Applications*, chapter 8). The same idea appears as monotonic version numbers and compare-and-set: a write states the version it expects, and the store refuses it if a newer version is already there. In each case the store, not the client, enforces the order.
:::

:::from-math
`accepted` is a history variable, in the sense of Abadi and Lamport's refinement mappings: a field that records the past so that a property of two moments becomes a property of one state. "The fence never went below an accepted token" needs the whole run; "every token in the log is at most the fence" needs only the current state, because the log carries the run. It also leans on `fence`, a summary that code maintains; `NewestFirst`, "the log is sorted, newest first", leans on the history alone.
:::

## IN YOUR EDITOR

Open `chapters/26-state-machines/examples/FencedStore.lean` and put the cursor at the end of line {{fact 26-state-machines/examples/FencedStore#f2 line}}, the `have` line in the accept case of `newestFirst_reachable`. The Infoview shows:

:::state 26-state-machines/examples/FencedStore@f2 after

`hj'` comes from `noStaleWrite_reachable`, and `hf` is the guard; `omega` chains them into `j ≤ k`. Then check this lesson's exercises from the repository root:

```sh
./prove check 26-04
```

The example file itself reports this:

:::expected 26-state-machines/examples/FencedStore

## PRACTICE

**Warm-up** (`26-04-ex1`): prove `fence_monotone`, the fence never goes down, for one step.

**Core** (`26-04-ex2`): write `NoStale`, the storage holds no stale write, over a `Store` that still has the old `stale` flag. Three models test it: the fenced storage, the old storage that raises the flag on its stale path, and the teammate's storage from this lesson's first prediction. A statement about the flag passes some of the theorems. It does not pass all of them.

**Off the clock.** `26-04-st`: turn omega's counterexample in `demos/AcceptedIssued.lean` into a concrete counterexample to induction. `26-ai1` (in `ai/1-ghost-flag/`): judge an agent's proof that a config replica "never rolls back", stated over a flag, and restate it over the data.

:::exercises

## EXPLAIN IT

Open `chapters/26-state-machines/NOTES.md` (run `./prove notes 26` first if it does not exist yet) and answer the three prompts under 26-04, about the Core exercise. For the first prompt, say why your `NoStale` says what was meant and why `s.stale = false` does not. For the second, name the rule whose guard the proof of `holds_fenced` needs. For the third, use the system-level list in this lesson.

Compare your answers with "26-04 check your explanation" in `chapters/26-state-machines/HINTS.md`.

## CARDS

```card
id: 26-04-a
q: Why is "the stale flag stays false" a weak safety statement?
a: The flag is set by one code path, as that path reports about itself. A path that skips it, or a fix that deletes it, keeps the theorem true for a storage that accepts old writes. State safety over data every write records, such as the accepted log itself; a summary field like the fence is only as good as every path that writes it.
```

```card
id: 26-04-b
q: Why is `fence ≤ issued` not inductive for the fenced storage, and what fixes it?
a: Its accept case has a counterexample to induction: a state with a sent token above `issued`, which no run reaches. Adding `∀ k ∈ sent, k ≤ issued` (every sent token was issued) makes the induction go through.
```
