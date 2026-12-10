---
id: 26-02
title: Your own model checker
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
lab_model: 26-state-machines/examples/LeaseChecker#replay_cons
figures: [I63b, I2604]
recall: [09-04-b, 26-01-a, 12-05-b]
skills: [evidence, abstraction]
milestone: 0
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

Three cards come back: why a fuel function says `outOfFuel` instead of `none` ({{lesson 09-04}}), how the rules of `Step` differ from a function `next` that runs ({{lesson 26-01}}), and what you trust when compiled code decides a goal ({{lesson 12-05}}). This lesson writes a search with a budget, runs it on a function, and asks which part of its answer you must believe.

## COMMIT

In {{lesson 26-01}} the lease handoff was a transition system. A **state** counts the copies of the lease at the server, in flight and at leaders; an **event** is `grant`, `deliver`, `release` or `drop`; a **trace** is a list of events; a **run** is a trace that can happen from `start`; a state is **reachable** when some run ends in it. `decide` could not tell you whether a state is reachable. This lesson writes a program that looks: a **model checker** visits the reachable states one at a time and reports whether any is bad. Here, bad means two leaders.

It looks with a budget. **Fuel**, as in {{lesson 09-04}}, is the number of looks the search may spend; one look takes one state from its to-do list and checks it.

It runs on the handoff, and on the handoff with **expiry**: the lock service's timer runs out and it takes the lease back. Nobody tells the leader. If you read {{lesson 26-00}}, you know the story this allows: node A gets the lease and pauses; the lease expires; node B gets the lease; A wakes up, still believing it leads.

The checker comes in two versions. One answers one of three reports. The other answers an `Option`, as `FuelBlind` did in {{lesson 09-04}}: `some trace` when it finds two leaders, `none` otherwise.

```commit
id: a
kind: choice
prompt: The checker gets a budget of six looks on the handoff with expiry. The `Option` version answers `none`. What does that `none` tell you?
choice: y | Nothing about the states past the budget: the search stopped. | correct
choice: x | No run of the protocol reaches two leaders. | misc=M66
choice: z | Nothing yet: only a `complete` from the `Report` version would prove that no run reaches two leaders. | misc=complete-is-a-proof
choice: w | The same as any budget would: more fuel only makes the search take longer. | misc=more-fuel-same-answer
feedback: x | `none` is also what the search answers when its budget runs out before it gets to a bad state. One value covers "safe" and "I stopped looking". The reveal raises the budget, and the same search finds two leaders.
feedback: y | Right. Six looks cover the start and the few states near it; whatever lies past them was never checked, and `none` cannot say so.
feedback: z | The first half is right: the search stopped. The second is not. `complete` is the checker's word too: "this code stopped with an empty queue". It becomes a proof only with theorems that the code lists every step the rules allow, that the list of events is complete, and that the search keeps every successor it finds. REASON names them.
feedback: w | More fuel can change the answer, not only the running time. The search stops where the budget ends; with a larger one it looks further and can reach a bad state. The reveal shows the answer change between eight looks and nine.
```

```commit
id: b
kind: number
prompt: With enough fuel, the checker finds two leaders in the handoff with expiry and reports a trace from the start. How many events long is that trace? Count with the story of A and B.
answer: {{fact 26-state-machines/examples/LeaseChecker#traceLength eval}}
band: exact | Right: A gets the lease (a grant and its delivery), the lease expires, and B gets it (a grant and its delivery).
band: low | Too few. Each leader needs a grant and a delivery of its own, and the first leader must still lead when the second one starts. | misc=grant-is-delivery
band: high | Too many. The budget counts looks at states, and the trace counts events: it lists only the events from the start to the bad state, and the checker finds one of the shortest such lists. | misc=fuel-counts-events
band: other | If you said four, you counted a grant and its delivery as one event, or left out the expiry: without it, the lease is never free while A leads. If you said nine or so, you counted the looks the search needed, not the events of the trace. | misc=grant-is-delivery
```

## LAB

Here is the search one look at a time. `demos/CheckerLooks.lean` writes one line per unit of fuel: the state the look takes from the queue, as (server, in flight, leaders), what it does with it, how many states it has seen, and the queue after it. `looks` is `bfs` with a printout: `1` is the number of the first look, `20` the fuel, `[]` the seen list, and the queue starts with the start state and an empty path, `[(start, [])]`; `Lines.mk` prints one line per look. The demo also checks, with `#guard`, that `check` stops at the same looks.

Predict first: the handoff without expiry has four reachable states, so how many looks before `complete`?

:::fold Write something before opening: your count of looks before `complete`
```lean
/--
info: look 1: (1, 0, 0) new; seen 1; queue (0, 1, 0)
look 2: (0, 1, 0) new; seen 2; queue (0, 0, 1) (0, 0, 0)
look 3: (0, 0, 1) new; seen 3; queue (0, 0, 0) (1, 0, 0)
look 4: (0, 0, 0) new; seen 4; queue (1, 0, 0)
look 5: (1, 0, 0) seen before, skipped
look 6: queue empty: complete
-/
#guard_msgs in
#eval Lines.mk (looks handoff allActs twoLeaders 1 20 [] [(start, [])])
```
:::

Six looks for four states: look 5 takes the start again, which a release put back in the queue, and skips it; look 6 finds the queue empty, which costs a unit of fuel too. Now the handoff with expiry. How many looks before two leaders?

:::fold Write something before opening: your count of looks before two leaders
```lean
/--
info: look 1: (1, 0, 0) new; seen 1; queue (0, 1, 0)
look 2: (0, 1, 0) new; seen 2; queue (0, 0, 1) (0, 0, 0)
look 3: (0, 0, 1) new; seen 3; queue (0, 0, 0) (1, 0, 0) (1, 0, 1)
look 4: (0, 0, 0) new; seen 4; queue (1, 0, 0) (1, 0, 1)
look 5: (1, 0, 0) seen before, skipped
look 6: (1, 0, 1) new; seen 5; queue (0, 1, 1) (2, 0, 0)
look 7: (0, 1, 1) new; seen 6; queue (2, 0, 0) (0, 0, 2) (1, 1, 0) (0, 0, 1) (1, 1, 1)
look 8: (2, 0, 0) new; seen 7; queue (0, 0, 2) (1, 1, 0) (0, 0, 1) (1, 1, 1) (1, 1, 0)
look 9: (0, 0, 2) bad: violation
-/
#guard_msgs in
#eval Lines.mk (looks withExpiry allActs twoLeaders 1 20 [] [(start, [])])
```
:::

Find the look at which a budget of six stops, and read what the queue still holds there.

:::reveal a
The two versions of the checker, side by side, on the same budget. The `Report` version says {{fact 26-state-machines/examples/LeaseChecker#fuel6 eval}}; the `Option` version says {{fact 26-state-machines/examples/LeaseChecker#blind6 eval}}. With `8` looks the `Report` version still says {{fact 26-state-machines/examples/LeaseChecker#fuel8 eval}}. With `9` it finds two leaders: {{fact 26-state-machines/examples/LeaseChecker#fuel9 eval}}.

The LAB shows why: after six looks the queue still held (0, 1, 1), one delivery away from two leaders, and the bad state was found at look 9. The `none` at six looks was about the budget, not the protocol.
:::

:::misconception M66 src=chapters/26-state-machines/demos/CheckerRuns.lean
You met this in {{lesson 09-04}} with a count; here it is a model checker. A search that finds nothing within its budget says nothing about the states past the budget. A checker's answer type needs three outcomes: every reachable state looked at, a bad state with a trace, or the budget ran out.
:::

:::reveal b
{{fact 26-state-machines/examples/LeaseChecker#traceLength eval}} events: `grant`, `deliver`, `expire`, `grant`, `deliver`. REASON reads them against the story of A and B. The checker searches breadth first, so no shorter trace reaches two leaders.
:::

## REASON

### From rules to code

A search needs moves it can run. `Step` from {{lesson 26-01}} is a `Prop`: it says which moves are allowed, and Lean cannot run it. So the checker works on a function, `next : S → A → Option S`, for any type of states `S` and events `A`. It answers `some t` when event `a` can happen in state `s` and leads to `t`, and `none` when the event's **guard**, the condition under which it can happen, fails. Here is the handoff as code, with the new event `expire`:

```lean
def handoff (s : Lease) : Act → Option Lease
  | Act.grant =>
    if 0 < s.server then some { s with server := s.server - 1, inFlight := s.inFlight + 1 } else none
  | Act.deliver =>
    if 0 < s.inFlight then some { s with inFlight := s.inFlight - 1, leaders := s.leaders + 1 }
    else none
  | Act.release =>
    if 0 < s.leaders then some { s with server := s.server + 1, leaders := s.leaders - 1 } else none
  | Act.drop => if 0 < s.inFlight then some { s with inFlight := s.inFlight - 1 } else none
  | Act.expire => none
```

Each branch is one rule of `Step`: the guard becomes the `if`, and the new state is the same `{ s with … }`. The Core exercise proves that a function like `handoff`, without expire, and the rules agree in both directions. Expiry adds one branch:

```lean
def withExpiry (s : Lease) : Act → Option Lease
  | Act.expire => if s.server = 0 ∧ 0 < s.leaders then some { s with server := s.server + 1 } else none
  | a => handoff s a
```

Read the new state: the server gets a copy back, and `leaders` does not change. That one unchanged field is "nobody tells the leader". This chapter writes no `Step` rule for expire: from here on, the model is the code `withExpiry` itself, and you trust that it says what the lock service does.

### The search

The checker is a breadth-first search. It keeps a **queue**: the states still to look at, oldest first, each with the **path** of events that reached it. It keeps a `seen` list of the states it has already looked at. `successors` lists the states one event away, each with its path (its code is in the fold below). The search itself, where each unit of fuel is one look:

```lean
def bfs {S A : Type} [DecidableEq S] (next : S → A → Option S) (acts : List A) (bad : S → Bool) :
    Nat → List S → List (S × List A) → Report A
  | 0, _, _ => Report.outOfFuel
  | _ + 1, _, [] => Report.complete
  | fuel + 1, seen, (s, path) :: queue =>
    if s ∈ seen then bfs next acts bad fuel seen queue
    else if bad s then Report.violation path
    else bfs next acts bad fuel (s :: seen) (queue ++ successors next s path acts)
```

Read it line by line. No fuel left: report `outOfFuel`. Fuel left and an empty queue: every state the search could reach was looked at, so report `complete`. Otherwise take the first entry: the pattern `(s, path) :: queue` names the state, its path and the rest of the queue. A state already seen is skipped. A bad state ends the search with its path, the trace. Any other state goes into `seen`, and its **successors**, the states one event away with their paths, join the end of the queue. `[DecidableEq S]` asks for a way to compare two states, which `s ∈ seen` needs. The answer type has three constructors, one per way the search can stop, like `Outcome` in {{lesson 09-04}}:

```lean
inductive Report (A : Type) where
  | complete
  | violation (trace : List A)
  | outOfFuel
  deriving Repr, DecidableEq
```

:::fold Write something before opening: besides bfs, what does the checker need, and what does each piece do?
`successors` lists the states one event away from `s`, each with its path; `path ++ [a]` is the path with `a` added at the end (`++` joins two lists):

```lean
/-- The states one event away from `s`, each with the events that reached it (`path`, then `a`). -/
def successors {S A : Type} (next : S → A → Option S) (s : S) (path : List A) :
    List A → List (S × List A)
  | [] => []
  | a :: rest =>
    match next s a with
    | some t => (t, path ++ [a]) :: successors next s path rest
    | none => successors next s path rest
```

`check` starts the search from one state with an empty path, and the handoff supplies its list of events and its bad states:

```lean
/-- Search from `start` with a budget of `fuel` looks. -/
def check {S A : Type} [DecidableEq S] (next : S → A → Option S) (acts : List A) (bad : S → Bool)
    (start : S) (fuel : Nat) : Report A :=
  bfs next acts bad fuel [] [(start, [])]
```

```lean
/-- Every event, in the order the checker tries them. -/
def allActs : List Act := [Act.grant, Act.deliver, Act.release, Act.drop, Act.expire]
```

```lean
/-- The bad states: two or more leaders. -/
def twoLeaders (s : Lease) : Bool := 2 ≤ s.leaders
```
:::

:::figure I63b caption="What you're looking at: the three ways a breadth-first search over states can stop: a trace to a bad state, every reachable state looked at, or the fuel cut, past which nothing was looked at." misread="no violation found means safe"

### Three runs

On the handoff without expiry, with `20` looks, the checker reports {{fact 26-state-machines/examples/LeaseChecker#complete20 eval}}: the queue emptied, and no state it reached has two leaders. With `5` looks it reports {{fact 26-state-machines/examples/LeaseChecker#handoff5 eval}}, with `6` {{fact 26-state-machines/examples/LeaseChecker#handoff6 eval}}, as the LAB counted.

With expiry, the same budget is not enough, and the reveal of commit a showed both versions of the answer. `demos/CheckerRuns.lean` pins the run with a budget of fifty. Lean prints each name with its namespace, the file's prefix, so `CheckerRuns.Act.grant` is the `Act.grant` of that file:

```lean
/--
info: CheckerRuns.Report.violation
  [CheckerRuns.Act.grant,
   CheckerRuns.Act.deliver,
   CheckerRuns.Act.expire,
   CheckerRuns.Act.grant,
   CheckerRuns.Act.deliver]
-/
#guard_msgs in
#eval check withExpiry allActs twoLeaders start 50
```

Put the trace on the story of A and B. `grant`, `deliver`: A gets the lease and leads. `expire`: A pauses, the lease runs out, and the server takes it back; A is not told. `grant`, `deliver`: B gets the lease and leads. A still believes it leads. Two leaders.

:::fold Write something before opening: why is a breadth-first trace a shortest one?
The queue holds states in the order they were found: first the start, then every state one event away, then every state two events away, and so on. The first bad state the search takes from the queue is therefore one with the fewest events before it. A depth-first search, which follows one path as far as it goes before trying another, can report a longer trace first. Short traces are easier to read, which is one reason explicit-state checkers often search breadth first.
:::

### Is the trace real?

The trace came from `bfs`, `successors` and `check`: ordinary code that no theorem covers. A bug in `successors` could report a trace the model never allows.

`decide` can run the checker inside a proof. `found_with_fifty` in the worked file is `check withExpiry allActs twoLeaders start 50 = Report.violation […]`, proved by `decide`. That is a fact about the checker's output, not yet about the model. And `decide` is honest about it: `demos/CheckerDecideFalse.lean` claims the same report with six looks.

:::read-the-error 26-state-machines/demos/CheckerDecideFalse
- Lean underlines `decide`, on line {{fact 26-state-machines/demos/CheckerDecideFalse first_error_line}}: the tactic ran, and its answer is the error.
- "`decide` proved that the proposition … is false": `decide` computed both sides of the equation. The left side, the checker with six looks, does not equal the right side.
- The real cause is the budget: with six looks the checker reports `outOfFuel`, as the reveal of commit a showed. `decide` did not fail to run the checker; it ran it and refuted the claim.
- The fix: more fuel, as in `found_with_fifty`, or a statement about the answer the checker does give with six looks.
:::

To make the trace a fact about the model `withExpiry`, you need two small pieces. `replay` runs the events of a trace one after another and stops with `none` at the first event that cannot happen:

```lean
def replay {S A : Type} (next : S → A → Option S) : S → List A → Option S
  | s, [] => some s
  | s, a :: rest =>
    match next s a with
    | some t => replay next t rest
    | none => none
```

Replayed from the start, the checker's trace gives {{fact 26-state-machines/examples/LeaseChecker#replayed eval}}. And `Reach` says what reachable means for code, with the two rules of `Reachable` from {{lesson 26-01}}. It takes the code `next` and the start state as arguments, so one definition serves every model:

```lean
inductive Reach {S A : Type} (next : S → A → Option S) (start : S) : S → Prop where
  | start : Reach next start start
  | step (s t : S) (a : A) (hs : Reach next start s) (ha : next s a = some t) : Reach next start t
```

`replay_reach` connects the two: if replaying a path from a reachable state ends in a state, that state is reachable. Its proof takes the path one event at a time, so first a lemma about one event. `replay_cons` says what a replay of `a :: rest` that ends in `t` tells you: the event `a` happened from `s`, and replaying `rest` from where it led ends in `t`.

```lean
theorem replay_cons {S A : Type} (next : S → A → Option S) (s t : S) (a : A) (rest : List A)
    (h : replay next s (a :: rest) = some t) :
    ∃ u, next s a = some u ∧ replay next u rest = some t := by
  unfold replay at h -- @at r6
  split at h -- @at r7
  next u hu =>
    exact ⟨u, hu, h⟩ -- @at r8
  next hu =>
    cases h -- @at r9
```

:::lab proof-theater model=26-state-machines/examples/LeaseChecker#replay_cons caption="What you're looking at: replay_cons, step by step, with Lean's goals. After split at h, pick `h_1` in the case menu to read that goal by itself, then the case where the event could not happen."
Step to `split at h` in `replay_cons`. Before you step past it: how many goals will it leave, and what will `h` say in each? One case closes with `cases h`. Why is there nothing to prove there?
:::

`unfold replay at h` shows the `match` inside `replay`, and `split at h` splits on it: one goal where the first event happened, and one where it could not. In the first, the `next u hu =>` line names the state the event led to `u` and the equation `hu : next s a = some u`. Here `next` is the tactic of {{lesson 05-04}}, which names the new hypotheses of the next goal; it has nothing to do with the function argument that happens to be called `next` too. There `h` is the replay of `rest` from `u`, and `⟨u, hu, h⟩` is the answer. In the other goal, `h` says `none = some t`; no constructor of `Option` makes those equal, so `cases h` closes it.

Now `replay_reach` itself:

```lean
theorem replay_reach {S A : Type} (next : S → A → Option S) (start : S) (path : List A) :
    ∀ s t, Reach next start s → replay next s path = some t → Reach next start t := by
  induction path with
  | nil =>
    intro s t hs h -- @at r1
    unfold replay at h -- @at r2
    cases h -- @at r3
    exact hs -- @at r4
  | cons a rest ih =>
    intro s t hs h -- @at r5
    obtain ⟨u, hu, hrest⟩ := replay_cons next s t a rest h -- @at r10
    exact ih u t (Reach.step s u a hs hu) hrest -- @at r11
```

It is an induction on the path, for all `s` and `t` at once. In the `nil` case, `replay next s []` is `some s`, so `h` says `some s = some t`; `cases h` makes `t` into `s`, and `hs` closes it. Here is the `cons` case after `intro`:

:::state 26-state-machines/examples/LeaseChecker@r5 after

`replay_cons` takes the first event off the path: `obtain` names the state it led to `u`, the equation `hu : next s a = some u`, and `hrest`, the replay of `rest` from `u`. `hu` gives one `Reach.step`, and `ih` handles the rest of the path.

Now the certificate. `two_leaders_real` names the bad state, then lets `replay_reach` carry the trace:

```lean
theorem two_leaders_real : ∃ s, Reach withExpiry start s ∧ twoLeaders s = true := by
  refine ⟨{ server := 0, inFlight := 0, leaders := 2 }, ?_, by decide⟩ -- @at w1
  exact replay_reach withExpiry start [Act.grant, Act.deliver, Act.expire, Act.grant, Act.deliver] -- @at w2
    start _ Reach.start (by decide)
```

After `refine`, one goal is left, the reachability of that state: {{goals 26-state-machines/examples/LeaseChecker@w1}}. The `exact` line gives `replay_reach` its arguments in order: the model `withExpiry`, its start state `start`, the path of five events, the state `s` to replay from (`start` again), the end state `t` (`_`, which Lean fills in from the goal), the proof `Reach.start` that `start` is reachable, and the proof `by decide` that the replay ends in `t`, which runs `replay` on the five events.

:::figure I2604 caption="What you're looking at: the search proposes a trace; inside the dashed box, which the kernel checks, replay_reach and decide confirm it or fail; what you trust is the statement on the theorem card." misread="the model checker's own code must be trusted"

What must you trust? Not `bfs`, `successors` or `check`, and not `replay` either: the kernel checked `replay_reach` and the `decide`, so a bug in them would stop the proof, not falsify it. What remains is the statement: `Reach` says what reachable means, `withExpiry` is the model, `twoLeaders` names the bad states, and the kernel itself. It is the pattern of `bv_decide` in {{lesson 23-03}}: an untrusted search proposes, and a small checker confirms its certificate.

### What `complete` would need

A trace can be certified. A `complete` cannot, yet: it is the checker's word.

:::not-proved
`two_leaders_real` shows that the code `withExpiry` reaches two leaders. That code is the model: no rules tie it to the lock service, and it says nothing about how often a real pause outlasts a lease. A `complete` report is not a theorem at all. It would need three more: that `handoff` lists every step the rules of `Step` allow (the Core exercise proves this for its own copy), that `acts` lists every event, and that `bfs` puts every successor of every state it looks at into its queue. Without them, `complete` means "this code stopped with an empty queue". Axioms of the worked file: {{fact 26-state-machines/examples/LeaseChecker axioms}}.
:::

`CONCEPTS.md` sketches a certificate for `complete`. It needs the states to run out, and they often do not: `demos/FenceRuns.lean` shows the checker answering `outOfFuel` at a budget of 200 on the storage of {{lesson 26-04}}, and no budget can do better, because its tokens grow without end.

### Same shape, two worlds

:::two-handed code name="the expiry trace"
The checker proposed a trace; `replay` and `replay_reach` turned it into a theorem. The proof never mentions the search: a buggy `bfs` leaves `two_leaders_real` standing, and a wrong trace from it fails at the `decide`.
:::

:::two-handed math name="a witness found by search"
Take the counter of {{lesson 26-01}} that starts at 0 and moves up by four or six, as code: `bump n Bump.four = some (n + 4)`, `bump n Bump.six = some (n + 6)`. Is 10 reachable? The search answers {{fact 26-state-machines/examples/LeaseChecker#ten eval}}: a witness. The proof of the existential uses it and checks it:

```lean
theorem ten_reachable : ∃ n, Reach bump 0 n ∧ isTen n = true := by
  refine ⟨10, ?_, by decide⟩ -- @at t1
  exact replay_reach bump 0 [Bump.four, Bump.six] 0 10 Reach.start (by decide) -- @at t2
```

Is 7 reachable? The search answers {{fact 26-state-machines/examples/LeaseChecker#seven eval}}. The counter has infinitely many reachable numbers, so no budget empties the queue. The real answer is no, and its proof is not a search: every reachable number is even, which holds at 0 and survives each move. That is the inductive invariant of {{lesson 26-03}}.
:::

:::paper
**Claim.** For every trace and all states s and t: if s is reachable and replaying the trace from s ends in t, then t is reachable. **Proof**, by induction on the trace, for all s and t at once. Empty trace: t is s, which is reachable. Trace a followed by the rest: replaying it from s first applies a to s. If a cannot happen, the replay ends in no state at all, which contradicts the assumption. Otherwise a leads to a state u, and u is reachable by one more step from s. Replaying the rest from u ends in t, so by the induction hypothesis, applied to u and t, t is reachable.
:::

:::from-code
Industrial explicit-state model checkers work as `bfs` does, with three changes: the `seen` list becomes a hash set of states, often stored as fingerprints to save memory; the search checks the seen set when it finds a state, not when it takes one from the queue, so the queue never holds duplicates (the LAB's queue held (1, 1, 0) twice); and the search runs on many cores. The number of states grows fast with the size of the model, which is why models count copies, as this one does, instead of naming nodes. The sibling course [Every Possible Future: Hands-On Mastery of TLA+](https://indicogni.com/learn/tla-plus/) uses a production checker on protocols like this one. Most such checkers print a trace without a proof; replaying it on a model you can reason about is the habit this lesson adds.
:::

:::from-math
Write F(X) for the start state together with every state one event away from a state in X. The reachable set is the least fixed point of F: the smallest set X with F(X) contained in X, which is the union of F applied n times to the empty set, over all n. Breadth-first search computes those iterates in order, and fuel stops it after a fixed amount of work. `complete` is the moment an iterate stops growing. Any set that contains the start and is closed under steps contains the reachable set; that is why an inductive invariant proves safety ({{lesson 26-03}}).
:::

## IN YOUR EDITOR

Open `chapters/26-state-machines/examples/LeaseChecker.lean`. Put the cursor on the `#eval` lines first, from the top, and read each report in the Infoview. Then put the cursor at the end of line {{fact 26-state-machines/examples/LeaseChecker#w1 line}}, the `refine` line of `two_leaders_real`. The Infoview shows the one goal left, the reachability of the state with two leaders:

:::state 26-state-machines/examples/LeaseChecker@w1 after

Move up to the `split at h` line of `replay_cons`, line {{fact 26-state-machines/examples/LeaseChecker#r7 line}}, and the Infoview shows two goals, one per branch of the `match`. Lean names their new hypotheses with a `✝` (`x✝`, `t✝`, `heq✝`): you cannot refer to them until the `next u hu =>` line names them. `x✝` is the value the `match` was on; nothing uses it. Then check this lesson's exercises from the repository root:

```sh
./prove check 26-02
```

To check the worked file on its own, run `./prove check chapters/26-state-machines/examples/LeaseChecker.lean`. You should see:

:::expected 26-state-machines/examples/LeaseChecker

## PRACTICE

**Warm-up** (`26-02-ex1`): the server grants the lease again when it hears nothing back. Run the checker, then certify its trace.

**Core** (`26-02-ex2`): write the handoff as a function `next` and prove it agrees with the rules of `Step` in both directions.

**Stretch** (`26-02-ex3`, off the clock, the chapter's one Stretch): prove that every trace the checker reports replays to a bad state.

**Read the proof state** (`26-02-st`, off the clock): replay a teammate's run one event at a time and find where it goes wrong.

**AI** (`26-ai2`, off the clock): an assistant model-checked a work queue with visibility timeouts. Check its search.

:::exercises

## EXPLAIN IT

Open `chapters/26-state-machines/NOTES.md` (run `./prove notes 26` first if it does not exist yet) and answer the three prompts under 26-02, about `replay_reach` or about the Core exercise.

Compare your answers with "26-02 check your explanation" in `chapters/26-state-machines/HINTS.md`.

## CARDS

```card
id: 26-02-a
q: What is the difference between the checker's `outOfFuel` and `complete`?
a: `outOfFuel`: the budget ran out, and nothing is known about the states past it. `complete`: the queue emptied, so every state the search could reach was looked at and none was bad. Even then it is the checker's word, until theorems show that the code finds every step and the search keeps every successor.
```

```card
id: 26-02-b
q: For a `decide` proof that the checker with six looks reports the expiry trace, Lean says "Tactic `decide` proved that the proposition … is false". An assistant summarises: "decide could not evaluate the model checker, so the claim is unknown." Is the summary accurate?
a: No. `decide` evaluated both sides and found them different: with six looks the checker reports `outOfFuel`, so the claim is false, not unknown. The fix is more fuel, or a claim about the answer the checker does give.
```
