---
id: 25-03
title: Stuttering steps
minutes: 41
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
lab_model: 25-refinement/examples/Compaction
figures: [I87b, I2501b]
recall: [25-01-b, 08-04-a, 12-04-a]
skills: [abstraction, evidence]
milestone: 0
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

Three cards come back. From {{lesson 25-01}}: what one commuting square proves, and how induction on the list of operations turns squares into a theorem about every sequence. From {{lesson 08-04}}: what to change when the induction hypothesis is about one fixed value and the step needs another. From {{lesson 12-04}}: what a kill is; in this lesson's Core exercise, each wrong compaction your statement rejects is a kill. All three return today, in that order of importance: a new kind of square, an induction that only goes through when it is generalized, and a statement you write and the check tries on wrong versions.

## COMMIT

This lesson introduces no new tactic. It is about a step the implementation takes and the model never sees.

The write log of {{lesson 25-01}} only grows: every `put` and every `delete` adds an entry at the front, and nothing is ever removed. Old entries pile up behind newer ones for the same key, where no read can reach them. **Compaction** rewrites the log without them. Here is the version in `demos/CompactEffects.lean`:

```lean
/-- Keep the newest entry for each key; `seen` holds the keys already kept. -/
def compactLog (seen : List String) : List Entry → List Entry
  | [] => []
  | e :: rest =>
    if e.key ∈ seen then compactLog seen rest
    else e :: compactLog (e.key :: seen) rest

/-- Compaction: the same log with every shadowed entry removed. -/
def LogStore.compact (s : LogStore) : LogStore := ⟨compactLog [] s.log⟩
```

`compactLog` walks the log from the newest entry to the oldest. `seen` is the list of keys it has already kept an entry for; it starts empty. An entry whose key is already in `seen` is skipped. Any other entry is kept, and its key joins `seen` for the rest of the walk. An entry with a newer entry for the same key in front of it is **shadowed**: `replay` stops at the newer one, so no read ever reaches it.

The same file builds one store with four operations:

```lean
/-- Write `a`, write `b`, write `a` again, delete `b`. -/
def demo : LogStore := (((LogStore.empty.put "a" "1").put "b" "2").put "a" "3").delete "b"
```

```commit
id: a
kind: number
prompt: The log of `demo` has {{fact 25-refinement/demos/CompactEffects#before eval}} entries, one per operation. How many entries does `demo.compact.log` have?
answer: {{fact 25-refinement/demos/CompactEffects#after eval}}
band: exact | Right: one entry per key, the newest one. The newest entry for `b` is the delete marker, and it stays.
band: low | Too few. Zero would mean compaction empties the log; it keeps the newest entry of every key. | misc=tombstone-is-garbage
band: high | Too many. Compaction never adds entries, and here two of them are shadowed. | misc=tombstone-is-garbage
band: other | If you kept only the write to `a`, you let the delete marker for `b` go along with the older write it hides; `compactLog` never looks at the value of an entry, only at its key, so it keeps the newest entry for every key, marker or not. If you kept every entry, you read compaction as reordering: the older entries are skipped because their keys are already in `seen`. If you landed in between, you dropped only one of the two shadowed entries. | misc=tombstone-is-garbage
```

```commit
id: b
kind: choice
prompt: "`compact` changes the log and changes no read." Which statement should a team prove before shipping it?
choice: x | None: compaction is internal, so there is nothing to prove. | misc=stutter-needs-no-proof
choice: y | `s.compact.view = s.view` for every log `s`. | correct
choice: z | `s.compact.log = s.log` for every log `s`. | misc=refine-equal-states
feedback: x | Internal steps are where bugs hide, because no client watches them happen. A teammate's compaction in the same file walks the log oldest first and keeps the first entry it meets; afterwards key `"a"` reads differently, as the pair {{fact 25-refinement/demos/CompactEffects#oldest eval}} shows (before, after). "Changes no read" is a claim, and a claim can be false.
feedback: y | Right. It is a square whose model side does nothing: compact, then view; or view, and stay. REASON proves it.
feedback: z | That statement is false whenever compaction does its job: the whole point is a shorter log. What must not change is what the log stands for, the view. Two different logs may stand for one model state, as in {{lesson 25-01}}.
```

## LAB

`demos/CompactEffects.lean` settles both commits. Before and after compaction, the log of `demo` has {{fact 25-refinement/demos/CompactEffects#before eval}} and {{fact 25-refinement/demos/CompactEffects#after eval}} entries, and `demo.compact` prints as {{fact 25-refinement/demos/CompactEffects#compacted eval}}. Reading `"a"` and `"b"` gives {{fact 25-refinement/demos/CompactEffects#readsBefore eval}} before and {{fact 25-refinement/demos/CompactEffects#readsAfter eval}} after. The teammate's compaction, `compactOldest`, which walks the log oldest first, gives the pair {{fact 25-refinement/demos/CompactEffects#oldest eval}} at `"a"`, before and after. Which statement of commit b does each compaction meet?

The second step of the lab is the proof. The key lemma, `replay_compactLog`, says: for every list of kept keys `seen` and every key `k` not in `seen`, `replay (compactLog seen log) k = replay log k`. Reading the compacted log answers as reading the original does, for a key the walk has not kept yet.

:::lab proof-theater model=25-refinement/examples/Compaction caption="What you're looking at: the key lemma replay_compactLog, proved by induction on the log with seen generalized, then view_compact and view_exec. Before each step, say which list of kept keys the goal mentions."
Step through `replay_compactLog`. Before each step, predict whether the goal is about `compactLog seen …` or about `compactLog (e.key :: seen) …`, and whether `ih` starts with `∀ (seen : List String)`. Watch the two branches after the first `split`: in one the entry is skipped, in the other it is kept. Which branch needs the induction hypothesis at a different list of kept keys? Then step through `view_exec` and find the case where the model side does not move.
:::

The branches carry the tags `isTrue` and `isFalse` of {{lesson 09-01}}. `next he =>` picks the next goal and names its unnamed hypothesis `he`, so the proof can use it.

:::reveal a
{{fact 25-refinement/demos/CompactEffects#after eval}} entries, as LAB showed: the delete marker for `b`, then the newest write to `a`. The older write to `b` and the older write to `a` are gone, and every read is unchanged. The delete marker had to stay: it is the only thing that hides the older write to `b`.
:::

:::reveal b
`s.compact.view = s.view`. The log must change and the view must not. "Nothing to prove" ships whatever compaction someone wrote, including the teammate's oldest-first one, which brings back the older value of `"a"`. Equal logs is the statement of a compaction that does nothing.
:::

## REASON

If you picked "nothing to prove", you read "internal" as "harmless". Compaction is code, it rewrites every entry a read depends on, and nobody watches it run. If you picked "equal logs", you compared the two states directly; refinement compares what they stand for.

### Why logs get compacted

:::familiar code
Log-structured storage engines add every change to a log, because adding is cheap and never damages what is already written. The price is space and slower reads: a key written a thousand times has a thousand entries, and a read scans past the shadowed ones. So the engine compacts in the background: it rewrites the log and keeps the newest entry for each key. No client asked for it.
:::

That last sentence is the new part. Every step in {{lesson 25-01}} was a client's operation, with a model operation to match. Compaction is a step only the implementation takes.

### A step the model does not see

A **stuttering step** is a step of the implementation that the abstraction function maps to no change at all: the state before and the state after have the same view. The name is Leslie Lamport's. TLA+, his specification language, describes a system by its behaviours, the traces of states it can pass through, and requires every specification to allow a trace to repeat a state, like a stutter. For compaction the square has a model side that does nothing:

:::figure I87b caption="What you're looking at: the square for put, shaded, taught in 25-01; outlined, the stuttering step. compact moves the log; both view arrows land on one model state, and there is no model step." misread="a stuttering step needs no proof"

The square for `put` has `Model.put` on its bottom edge; the square for `compact` has the identity there: `s.compact.view = s.view`. It is still a theorem, and it can still be false. "Stutter" names what the model does; the code did real work.

:::fold Write something before opening: the stuttering step draws one model card where the square for put has two. Why one?
Both view arrows end at the same model state, `s.view`, so there is only one thing to draw. A stuttering step is a square whose bottom edge has length zero: start and end of the model side coincide.
:::

### The key lemma, and its accumulator

Induction on the log cannot prove a statement about `compactLog [] log` alone: after the first kept entry, the recursive call runs with `seen = [e.key]`. So the lemma is about every `seen`, with a hypothesis:

```lean
/-- For a key not yet kept, the compacted log answers as the original log does. -/
theorem replay_compactLog (seen : List String) (log : List Entry) (k : String)
    (hk : k ∉ seen) : replay (compactLog seen log) k = replay log k := by
  induction log generalizing seen with -- @at c1
  | nil => rfl -- @at c2
  | cons e rest ih =>
    unfold compactLog -- @at c3
    split -- @at c4
    · next he =>
      have hne : k ≠ e.key := fun h => hk (h ▸ he) -- @at d1
      simp only [replay] -- @at d2
      rw [ite_eq_right hne] -- @at d3
      exact ih seen hk -- @at d4
    · next he =>
      simp only [replay] -- @at k1
      split -- @at k2
      · rfl -- @at k3
      · next hne =>
        exact ih (e.key :: seen) (by simp [hne, hk]) -- @at kept
```

`k ∉ seen` is read "`k` is not in `seen`" (typed `\notin`); the Infoview prints it as `¬k ∈ seen`, the same statement. In this chapter's exercises, write it the second way, `¬ k ∈ seen`. Why must the key be new? For a key already in `seen`, the walk has kept its newest entry earlier, and from here on it skips every entry for that key on purpose. The compacted tail answers `none` for such a key while the original tail may hold an old value.

Here is how the walk goes on `demo`, entry by entry, newest first, from `demos/CompactEffects.lean`. The column "the rest runs with" is the list of kept keys passed to the recursive call:

| Entry | Kept keys before | Kept or skipped | The rest runs with |
|---|---|---|---|
| {{fact 25-refinement/demos/CompactEffects#entry1 eval}} | {{fact 25-refinement/demos/CompactEffects#before1 eval}} | {{fact 25-refinement/demos/CompactEffects#fate1 eval}} | **{{fact 25-refinement/demos/CompactEffects#after1 eval}}** |
| {{fact 25-refinement/demos/CompactEffects#entry2 eval}} | {{fact 25-refinement/demos/CompactEffects#before2 eval}} | {{fact 25-refinement/demos/CompactEffects#fate2 eval}} | **{{fact 25-refinement/demos/CompactEffects#after2 eval}}** |
| {{fact 25-refinement/demos/CompactEffects#entry3 eval}} | {{fact 25-refinement/demos/CompactEffects#before3 eval}} | {{fact 25-refinement/demos/CompactEffects#fate3 eval}} | {{fact 25-refinement/demos/CompactEffects#after3 eval}} |
| {{fact 25-refinement/demos/CompactEffects#entry4 eval}} | {{fact 25-refinement/demos/CompactEffects#before4 eval}} | {{fact 25-refinement/demos/CompactEffects#fate4 eval}} | {{fact 25-refinement/demos/CompactEffects#after4 eval}} |

In the bold rows an entry was kept, and the recursive call runs with a longer list than the one the walk started with. An induction hypothesis about the starting `seen` alone says nothing about those calls. Here is the first attempt, from `demos/CompactStuck.lean`. It runs `induction log with`, without generalizing `seen`, and the last line fails:

:::read-the-error 25-refinement/demos/CompactStuck
- Lean underlines the last `exact ih`, line {{fact 25-refinement/demos/CompactStuck first_error_line}}: the branch where the entry is kept and `k` is not its key.
- The message is a type mismatch, and it names two types: first the type `ih` has, then the type the goal expects. `exact` was handed a proof of one equation where the goal is another. They differ in one place: `ih` is about `compactLog seen rest`, the goal about `compactLog (e.key :: seen) rest`.
- The real cause is the `induction` line, not the `exact` line. `seen` was fixed before the induction, so `ih` speaks about that one list. Keeping the entry put its key into `seen`, and the recursive call moved on with the longer list.
- The fix is {{lesson 08-04}}'s: `induction log generalizing seen`. Then `ih` starts with `∀ (seen : List String)`, and the kept branch uses it at `e.key :: seen`.
:::

The state Lean shows at that line puts the two side by side:

:::state 25-refinement/demos/CompactStuck@stuck before

:::lean src=chapters/25-refinement/examples/Compaction.lean
`induction x generalizing y` keeps `y` universally quantified in the induction hypothesis, so `ih` can be used at any value of `y`, not only at the one fixed when the proof started. Any hypothesis about `y`, here `hk`, comes along: `ih` takes a new proof of `k ∉ e.key :: seen`.
:::

In the kept branch that proof is `by simp [hne, hk]`: `k` is not `e.key` (the `if` failed) and not in `seen` (`hk`), so it is not in `e.key :: seen`. In the skipped branch, `k` cannot be `e.key`, because `e.key` is in `seen` and `k` is not. Then {{name ite_eq_right}}, which says that an `if` whose `then` branch can never be taken equals its `else` branch, takes the `else` side of the reading of `e :: rest`, and `ih seen hk` finishes.

### From one key to every run

With `seen = []` the hypothesis holds for every key, and the square follows. Unlike the squares of {{lesson 25-01}}, the two sides do not compute to the same body, so the proof compares them key by key with `funext`, then uses the lemma:

```lean
/-- Compaction is a stuttering step: the model the log stands for does not change. -/
theorem view_compact (s : LogStore) : s.compact.view = s.view := by
  funext k -- @at v1
  exact replay_compactLog [] s.log k (by simp) -- @at v2
```

A store runs client operations and compactions in any order. `examples/Compaction.lean` gives both a type and a run:

```lean
/-- What the store's own code may do: a client operation, or a compaction. -/
inductive Cmd where
  | op (o : Op)
  | compact
  deriving Repr

/-- One step of the store. -/
def LogStore.step (s : LogStore) : Cmd → LogStore
  | .op o => s.apply o
  | .compact => s.compact

/-- Run a list of steps on the log, first step first. -/
def LogStore.exec (s : LogStore) : List Cmd → LogStore
  | [] => s
  | c :: cs => (s.step c).exec cs

/-- The operations a run sent, with every compaction left out: what the model sees. -/
def Cmd.toOps : List Cmd → List Op
  | [] => []
  | .op o :: cs => o :: Cmd.toOps cs
  | .compact :: cs => Cmd.toOps cs
```

`Cmd.toOps` erases the compactions: the model's trace is the client's operations alone. The theorem is {{lesson 25-01}}'s `view_run` with stutters allowed anywhere, the ladder of squares with a stutter cell wherever a compaction ran:

:::figure I2501b caption="What you're looking at: the ladder of 25-01 with a compaction in it. Shaded cells are squares (view_apply); the outlined cell is a stutter (view_compact). Induction on the run glues them: view_exec." misread="a compaction breaks the ladder, so runs with compactions need a new proof from scratch"


```lean
theorem view_exec (cs : List Cmd) (s : LogStore) :
    (s.exec cs).view = s.view.run (Cmd.toOps cs) := by
  induction cs generalizing s with -- @at e1
  | nil => rfl -- @at e2
  | cons c cs ih =>
    cases c with -- @at e3
    | op o =>
      simp only [LogStore.exec, LogStore.step, Cmd.toOps, Model.run] -- @at e4
      rw [ih, view_apply] -- @at e5
    | compact =>
      simp only [LogStore.exec, LogStore.step, Cmd.toOps] -- @at e6
      rw [ih, view_compact] -- @at e7
```

The `op` case is the old square. In the `compact` case the right side does not move, and `view_compact` turns `s.compact.view` into `s.view`. For the six-step run in the file, write, write, compact, write, delete, compact, the model sees {{fact 25-refinement/examples/Compaction#runOps eval}}, and the store reads {{fact 25-refinement/examples/Compaction#runReads eval}} at `"a"` and `"b"`. That is **refinement with stuttering steps**: every run of the implementation, seen through the abstraction function, is a run of the model in which some steps repeat a state.

### What only the log knows

Compaction exists to shorten the log, and the square says nothing about that: `view_compact` holds for a "compaction" that returns the log unchanged, and for a duplicating compaction that writes every kept entry twice, which doubles the log and changes no read. Length is a property of the implementation alone. `compactLog_length` says it: `(compactLog seen log).length ≤ log.length`, for every list of kept keys `seen` and every log. The model cannot even state it: a function from keys to values has no length. Such properties live below the abstraction function, and you state them about the implementation. The Warm-up proves this one, with the same generalizing move.

### A compaction that breaks the square

The teammate's `compactOldest` reverses the log, compacts, and reverses back:

```lean
/-- The teammate's compaction: walk the log oldest first, and keep the first entry seen. -/
def LogStore.compactOldest (s : LogStore) : LogStore := ⟨(compactLog [] s.log.reverse).reverse⟩
```

It keeps one entry per key and never grows the log. Its walk goes over the reversed log, oldest entry first:

| Entry, oldest first | Kept or skipped |
|---|---|
| {{fact 25-refinement/demos/CompactEffects#oldEntry1 eval}} | {{fact 25-refinement/demos/CompactEffects#oldFate1 eval}} |
| {{fact 25-refinement/demos/CompactEffects#oldEntry2 eval}} | {{fact 25-refinement/demos/CompactEffects#oldFate2 eval}} |
| {{fact 25-refinement/demos/CompactEffects#oldEntry3 eval}} | {{fact 25-refinement/demos/CompactEffects#oldFate3 eval}} |
| {{fact 25-refinement/demos/CompactEffects#oldEntry4 eval}} | {{fact 25-refinement/demos/CompactEffects#oldFate4 eval}} |

The first entry it meets for `a` is the oldest, and it survives: the result is {{fact 25-refinement/demos/CompactEffects#oldestLog eval}}. Its square is false: on `demo`, key `"a"` reads {{fact 25-refinement/demos/CompactEffects#oldest eval}} (before, after). Key `"b"` fares worse. The walk meets the old write {{fact 25-refinement/demos/CompactEffects#oldEntry2 eval}} before the tombstone, keeps it, and skips the tombstone, so `"b"` reads {{fact 25-refinement/demos/CompactEffects#oldestB eval}} (before, after): the deleted value is back. That is the resurrected delete of {{lesson 25-01}}, made this time by a compaction. One key at one store refutes the square, as in {{lesson 25-01}}.

### Same shape, two worlds

Both halves have the same shape: a step that changes the representation and leaves the meaning alone.

:::two-handed math name="the cancelled walk"
A walk on the integers is a list of steps, `true` for a step up and `false` for a step down. `pos` is where it ends, starting from zero: the abstraction function. `cancel` removes the first two neighbouring steps that point opposite ways. From `examples/CancelledWalk.lean`:

```lean
/-- One step: `true` is a step up (+1), `false` a step down (−1). -/
def step (b : Bool) : Int := if b then 1 else -1

/-- Where a walk that starts at 0 ends: the sum of its steps. -/
def pos : List Bool → Int
  | [] => 0
  | b :: rest => step b + pos rest

/-- Remove the first two neighbouring steps that point opposite ways, if there are any. -/
def cancel : List Bool → List Bool
  | [] => []
  | [b] => [b]
  | a :: b :: rest => if a = b then a :: cancel (b :: rest) else rest

/-- Cancelling changes the walk, never where it ends. -/
theorem pos_cancel (xs : List Bool) : pos (cancel xs) = pos xs := by
  fun_induction cancel xs <;> grind [pos, step] -- @at w1
```

`fun_induction` ({{lesson 08-05}}) follows the recursion of `cancel`, one case per equation. The only fact the cases use is `step a + step b = 0` when `a ≠ b`: two opposite steps add to nothing. Up, up, down, up cancels to {{fact 25-refinement/examples/CancelledWalk#cancelled eval}}, and the end positions before and after are {{fact 25-refinement/examples/CancelledWalk#ends eval}}. `cancel` is a stuttering step for `pos`. Repeating it until nothing cancels gives a normal form, the shortest walk with the same end, as reducing a word in a free group gives its reduced word.
:::

:::two-handed code name="the compacted log"
`compactLog` is the cancellation of the write log: it removes entries that no read can reach. `view` plays the part of `pos`, and `view_compact` the part of `pos_cancel`. The proof is harder only because `compactLog` carries `seen`, which grows on the way down the list, so the lemma must be about every `seen`, with the hypothesis `k ∉ seen` saying when the tail still matters.
:::

:::familiar math
If you know free groups: a word and its reduced word stand for the same element, and cancelling a letter next to its inverse is a step the group never sees. The free group on one generator is ℤ, so a reduced walk only goes up or only goes down. `pos` is the map to ℤ, and `pos_cancel` is the statement that cancellation respects it.
:::

:::paper
Claim: for every log `s`, the compacted log and `s` give the same reading at every key `k`. We prove more, by induction on the log: for every list `seen` not containing `k`, `compactLog seen log` reads `k` as `log` does. Empty: both read `none`. A first entry `e` with its key in `seen` is skipped; `k` is not `e.key`, so `log` reads past `e` too, and the claim for the rest applies with the same `seen`. Otherwise `e` is kept: if `k = e.key`, both read `e.val`; if not, both read the rest, and the claim applies with `e.key :: seen`, which still lacks `k`. Take `seen` empty.
:::

:::not-proved
`view_exec` covers every starting store, run by one client with no concurrency, and every finite list of client operations and compactions, run one after the other. It says nothing about a compaction running at the same time as writes, or about a crash in the middle of a compaction, with the old and the new log both on disk. It says nothing about time or space beyond `compactLog_length`, and nothing about compiled code that may run in place of these definitions ({{lesson 25-04}}). It rests on {{fact 25-refinement/examples/Compaction axioms}}.
:::

:::from-code
"Read your own writes" is the promise a client most often relies on: after a `put` returns, a `get` sees it. Compaction must keep it, which is what `view_exec` says for this store. A real engine also wants to drop delete markers, or deleted keys cost space for ever; a marker may go only once no older entry for its key is left behind it. The Stretch proves one order of the two clean-ups safe and the other unsafe. {{lesson 25-05}} hunts for mistakes of this kind by testing instead.
:::

:::from-math
Two traces that differ only by repeated states are **stuttering equivalent**: remove every immediate repetition from each, and they become the same sequence. That is an equivalence relation on traces, and a specification written with stuttering in mind cannot tell equivalent traces apart. Applied to every prefix of a run, `view_exec` says that the sequence of views is the model's trace with one repeated state wherever a compaction ran: the two traces are stuttering equivalent.
:::

:::deeper
Why must a refinement mapping allow stuttering at all? An implementation usually takes more steps than the specification it implements: it splits one abstract step into several concrete ones, or adds housekeeping such as compaction. If every concrete step had to map to a model step, almost no real implementation would refine anything. Martín Abadi and Leslie Lamport, "The existence of refinement mappings" (Theoretical Computer Science 82, 1991), make specifications closed under stuttering and require each concrete step to map either to a step of the specification or to no change. <!-- lint-allow: number reason=publication year and volume -->

Their main result is about when a mapping exists. Sometimes the concrete state has forgotten something the abstract state still records; then they add a **history variable** that remembers it, without changing what the implementation does. Sometimes the specification decides something earlier than the code does; then a **prophecy variable** guesses the future. With both added, a refinement mapping exists under the conditions they state. The write log needs neither, because its log already records everything the model needs. Chapters 04 and 11 of the sibling course [Every Possible Future: Hands-On Mastery of TLA+](https://indicogni.com/learn/tla-plus/) treat stuttering and refinement with a model checker. <!-- lint-allow: number reason=chapter numbers of the sibling course -->
:::

## IN YOUR EDITOR

Open `chapters/25-refinement/examples/Compaction.lean` and put the cursor at the start of the `exact ih (e.key :: seen) …` line in `replay_compactLog`, line {{fact 25-refinement/examples/Compaction#kept line}}. The Infoview shows:

:::state 25-refinement/examples/Compaction@kept before

Compare `ih` with the stuck state in REASON: what does `ih` start with here, and at which list does the goal ask for it? Now delete `generalizing seen` from the `induction` line and watch the same line fail as `demos/CompactStuck.lean` does. Put it back.

Then move to `view_exec` and put the cursor at the end of the `simp only` line of the `compact` case, line {{fact 25-refinement/examples/Compaction#e6 line}}:

:::state 25-refinement/examples/Compaction@e6 after

This is the stutter in Lean. The left side has moved on to `s.compact`; the right side is the model's run from `s.view`, with no step added for the compaction. One rewrite with `ih` and one with `view_compact` make the two sides meet.

Run this lesson's checks from the repository root:

```sh
./prove check 25-03
```

Each exercise reports "starter state" until you fill its GAPs. The worked example checks clean:

:::expected 25-refinement/examples/Compaction

## PRACTICE

**Warm-up** (`25-03-ex1`, 5 minutes): prove that compaction never makes the log longer, then prove the square for `compact` from the supplied key lemma.

**Core** (`25-03-ex2`, 8 minutes): write `spec`, the statement every safe compaction must meet, prove it for `LogStore.compact`, and let the check try it on five compactions a teammate might write.

**Stretch** (`25-03-ex3`, off the clock): two compactions that also drop delete markers. Prove that deduplicating first and dropping markers after is a stuttering step, and that the other order is not.

**Read the proof state** (`25-03-st`, off the clock): a teammate stamps every log entry with a sequence number and proves that stamping keeps every entry; the proof gets stuck at an `omega`. Read the state and the list of unknowns in `demos/StampStuck.lean` and say what would have to change.

:::exercises

## EXPLAIN IT

Open `chapters/25-refinement/NOTES.md` (run `./prove notes 25` first if it does not exist yet) and answer the three prompts under 25-03, about the Core exercise `25-03-ex2`. For the second prompt, name the clause of your `spec` that rejects the duplicating compaction of "What only the log knows", and the wrong version a statement about reads alone lets through. For the third, say what your statement does not say about a compaction that runs while clients write.

Compare your answers with "25-03 check your explanation" in `chapters/25-refinement/HINTS.md`.

## CARDS

```card
id: 25-03-a
q: What is a stuttering step, and what must you prove about one?
a: A step that changes the implementation and maps to the same model state; prove view (step s) = view s, because a wrong compaction breaks it.
```

```card
id: 25-03-b
q: Why may compaction not drop a delete marker whenever it likes?
a: The marker hides older writes to its key; drop it only when no older entry for that key remains, or the old value comes back.
```
