---
id: 22-04
title: Sound and complete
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
lab_model: 22-hoare-triples/examples/BsearchComplete#bsearch_complete
figures: [I79, I2203]
recall: [22-03-a, 12-01-a, 08-05-a]
skills: [intent, evidence]
milestone: 0
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

Three cards come back. Loop invariants ({{lesson 22-03}}) return today in a new form: the statement that makes a recursive search provable is its invariant. A proof that a "sort" returns sorted lists ({{lesson 12-01}}) is the warning this lesson repeats for searches. And `fun_induction` ({{lesson 08-05}}) is the tactic that follows the search through its branches. The search also reads `arr[mid]`, a read that needs a proof that `mid` is in range ({{lesson 21-01}}), and it returns a `Fin arr.size`, an index together with that proof ({{lesson 21-03}}).

## COMMIT

The chapter opened with a teammate's speed-up. A log keeps request timestamps sorted, in milliseconds, and a service looks one up by **binary search**: compare the target with the middle cell of the part still to search, the *window*, and keep only the half where the target can be. Here are two runs from `demos/NoneIsNotAbsent.lean`, searching the log `stamps` for 40 and then for 8; the second ends the chapter's opening page:

```lean
/-- info: some 4 -/
#guard_msgs in
#eval bsearchFast stamps 40 0 5 (by decide)

/-- info: none -/
#guard_msgs in
#eval bsearchFast stamps 8 0 5 (by decide)
```

The arguments are the array, the target and the window, from 0 up to 5. `(by decide)` proves that the window's end, 5, is within the array; `bsearchFast` asks for that proof (REASON explains why).

The teammate's search, `bsearchFast`, is proved **sound**: if it returns `some idx`, then cell `idx` holds the target. The same file proves the same theorem, with the same proof, for the original search, `bsearch`.

```commit
id: a
kind: choice
prompt: `bsearchFast` is proved sound: an index it returns holds the target. On `stamps` it returns `some 4` for 40 and `none` for 8. What does the soundness theorem let you conclude from the two runs?
choice: x | Cell 4 holds 40, and 8 is not in `stamps`: a proved search answers correctly. | misc=none-means-absent
choice: y | Cell 4 holds 40; about 8 it lets you conclude nothing. | correct
choice: z | Cell 4 holds 40, and 8 is not in `stamps`, as long as `stamps` is sorted. | misc=M71
choice: w | The theorem is wrong: a sound search never misses a key. | misc=M71
feedback: x | Cell 4 is right: that run meets the theorem's hypothesis, `bsearchFast … = some idx`. The run for 8 returns `none` and never meets it, so the theorem has nothing to say about it. "Answers correctly" would need a second promise.
feedback: y | Right. The run for 40 meets the hypothesis "the search returned `some idx`", so cell 4 holds 40. The theorem is silent about every run that returned `none`. The reveal shows what is in `stamps`.
feedback: z | Cell 4 is right. But sortedness is not even a hypothesis of the soundness theorem, and adding it would not help: the theorem still speaks only about `some` answers. A promise about `none` is a different theorem.
feedback: w | The proof is fine; Lean checked it. A search that never misses a key is the second promise, completeness, and nobody proved that one. Soundness and missing a key fit together without any contradiction.
```

The second question asks which statement was missing.

```commit
id: b
kind: choice
prompt: Which statement, proved about `bsearchFast`, would have caught it, because it cannot be proved for `bsearchFast`?
choice: x | A returned index lies between `lo` and `hi - 1`, the window searched. | misc=M71
choice: y | In a sorted array, a target in a cell between `lo` and `hi - 1` is found. | correct
choice: z | The result is `none` or `some idx`: every answer has one of the two forms. | misc=type-is-the-spec
choice: w | In any array, sorted or not, a target in a cell between `lo` and `hi - 1` is found. | misc=sorted-not-needed
feedback: x | `bsearchFast` meets this one too: every answer it gives comes from a window inside the one it was asked about. It is still a promise about `some` answers only, so it is blind to a wrong `none`.
feedback: y | Right. The run on `stamps` contradicts it: the array is sorted, cell 1 holds 8, and the result is `none`. REASON shows the proof attempt and the exact goal where it breaks.
feedback: z | Every value of an `Option` is `none` or `some`, so this statement holds for every function of this type. A promise that every program keeps rules out no program.
feedback: w | That statement is false for `bsearch` as well: on values out of order, the search can throw away the half that holds the target. A false statement has no proof for either search, so it cannot tell the good search from the broken one.
```

## LAB

:::lab proof-theater model=22-hoare-triples/examples/BsearchComplete#bsearch_complete caption="What you're looking at: the completeness proof of bsearch, one tactic at a time, with Lean's goals after each step. Each case that searches again hands the work on the cells to a lemma of the same file."
The lab opens on `BsearchComplete.bsearch_complete`, the completeness theorem of commit b, for the original `bsearch`. Its first line, `fun_induction` ({{lesson 08-05}}), opens one case for each way a call of the search can end. Before you pass it, predict how many cases appear and in which of them the order of the cells matters. Then read the hypothesis `ih` in each case that calls the search again: which window does it talk about?
:::

:::reveal a
Cell 4 holds 40, and nothing about 8. And 8 is there: `stamps` is `#[3, 8, 15, 21, 40]`, and the same demo file reads cell 1 and pins what Lean prints:

```lean
/-- info: 8 -/
#guard_msgs in
#eval stamps[1]
```

So the search missed a key that is in the array, and its soundness theorem still holds. That theorem's hypothesis is `hFound : bsearchFast arr target lo hi hHi = some idx`. A run that returns `none` never meets it, so the theorem makes no claim about that run. A search that always returns `none` is sound too.
:::

:::reveal b
The promise that a target in the window is found. In {{lesson 09-02}} a function is **complete** when nothing right is left out; for a search, it gives an answer whenever there is one to give. So this is completeness. The lab's file states it for `bsearch`, and Lean accepts the proof:

```lean
theorem bsearch_complete (arr : Array Nat) (target : Nat) (lo hi : Nat)
    (hHi : hi ≤ arr.size) :
    Findable arr target lo hi → bsearch arr target lo hi hHi ≠ none := by
```

`Findable arr target lo hi`, which REASON reads, says that the array is sorted and that the target sits in a cell `j` between `lo` and `hi - 1`. The symbol `≠` is read "is not equal to", typed `\ne`. The same theorem cannot be proved for `bsearchFast`, because it is false: `stamps` is sorted, cell 1 is between 0 and 4, it holds 8, and the result is `none`. REASON replays the proof on `bsearchFast` and shows where it gets stuck.
:::

:::misconception M71 src=chapters/22-hoare-triples/demos/NoneIsNotAbsent.lean
You met this in {{lesson 09-02}} with sorts and in {{lesson 12-01}} with a withdrawal; here it comes back with a search. "If it returns `some idx`, then cell `idx` holds the target" is one half of a search's specification. A search that returns `none` every time meets it. The other half, completeness, forces the search to do its work.
:::

## REASON

If you picked "8 is not in `stamps`", you read *sound* as *correct*. It is half of correct. A sound search may still say "not found" for a key that is there, as `bsearchFast` does.

### From a tiny language to a Lean function

This lesson leaves `Cmd` and `exec` behind. `bsearch` is an ordinary Lean function, checked to return on every call, so it needs no budget; a proof follows its calls with `fun_induction`. What carries over is a statement proved at the start, at each step and at the end.

| Program written as | Proved with | Start, step, finish are |
|---|---|---|
| a `Cmd` loop ({{lesson 22-03}}) | `loop_rule` and an invariant | its three obligations |
| a recursive function (this lesson) | `fun_induction` and a general statement | the first call; the cases that call again; the cases that return |

### Two promises, one search

{{lesson 09-02}} gave the two words. For a search that returns an `Option`:

- **Sound**: nothing wrong comes out. If the search returns `some idx`, then cell `idx` holds the target.
- **Complete**: nothing right is left out. If the target is in the array, the search returns something, not `none`.

:::deeper Sound and complete, in logic
In logic, *sound* and *complete* describe a proof system: sound when everything it proves is true, complete when everything true can be proved. `wp_sound` of {{lesson 22-02}} is soundness in that sense, and Cook (1978) showed that Hoare logic is complete relative to the arithmetic it uses. Here, as in {{lesson 09-02}}, the words describe a search's answers instead. <!-- lint-allow: number reason=a publication year -->
:::

Each promise alone lets a lazy search through: `fun _ => none` is sound and not complete, and a search that always answers cell 0 is complete and not sound.

:::figure I79 caption="What you're looking at: searches placed by the two promises they keep. bsearch is in both regions; bsearchFast, dashed, keeps soundness and breaks completeness." misread="“found means correct” is enough"

### The search and its four branches

Here is `bsearch`, from `examples/BsearchComplete.lean`. It searches the cells `lo` to `hi - 1`, written `[lo, hi)`, the half-open interval: from `lo` up to, but not including, `hi`.

```lean
/-- Binary search for `target` in the cells `lo` to `hi - 1` of a sorted array. -/
def bsearch (arr : Array Nat) (target : Nat) (lo hi : Nat) (hHi : hi ≤ arr.size) :
    Option (Fin arr.size) :=
  if hLo : lo < hi then
    let mid := lo + (hi - lo) / 2
    have hMid : mid < arr.size := by omega
    if arr[mid] == target then
      some ⟨mid, hMid⟩
    else if arr[mid] < target then
      bsearch arr target (mid + 1) hi hHi
    else
      bsearch arr target lo mid (by omega)
  else
    none
termination_by hi - lo
decreasing_by
  all_goals omega
```

Every piece is from an earlier lesson. `if hLo : lo < hi then` names the fact its branch learned, `hLo` ({{lesson 21-01}}). `==` computes a `Bool`, the test the program runs; `=` states a proposition, which a proof proves. `hHi` says the window ends inside the array. The read `arr[mid]` needs a proof that `mid` is in range, and `have hMid` supplies it ({{lesson 21-01}}). The answer `⟨mid, hMid⟩` is a `Fin arr.size`: an index together with that proof ({{lesson 21-03}}). `termination_by hi - lo` says that the window shrinks at each call, so the function always returns ({{lesson 09-03}}).

`fun_induction bsearch arr target lo hi hHi` follows the function ({{lesson 08-05}}): it opens one case for each way a call can end, named after the order of the branches.

| Case | Branch of `bsearch` | What happens | Hypothesis `ih` |
|---|---|---|---|
| `case1` | the middle cell is the target | returns `some ⟨mid, hMid⟩` | none |
| `case2` | the middle cell is too small | searches `mid + 1` to `hi - 1` | the claim for that window |
| `case3` | the middle cell is too big | searches `lo` to `mid - 1` | the claim for that window |
| `case4` | the window is empty | returns `none` | none |

The lab's file also proves `bsearch_sound`, with the window: `arr[idx] = target ∧ lo ≤ idx.val ∧ idx.val < hi`. Sortedness appears nowhere in its proof: an answer is read from a cell and compared, so it is right whatever the other cells hold. The Warm-up asks for its `case1`, with another midpoint.

### Completeness is an invariant

`bsearch_complete`, in reveal b, does not say "searching the whole array finds every key"; it talks about any window `lo` to `hi - 1`. Why?

:::fold Write something before opening: what would the hypothesis `ih` say if the theorem only spoke about the whole array, from 0 to `arr.size`?
Nothing useful. The search calls itself on a smaller window, and `ih` is the theorem for that call. A theorem only about the whole array has nothing to say about the window from `mid + 1` to `hi - 1`, so the induction has no hypothesis to use. It is the lesson of {{lesson 08-04}}: state the claim for every value the recursion visits.
:::

The general statement is binary search's **invariant**, and the file gives it a name:

```lean
/-- The search can still answer on the window `lo` to `hi - 1`: the array is sorted, and the
target sits in a cell `j` of the window. -/
def Findable (arr : Array Nat) (target lo hi : Nat) : Prop :=
  SortedArr arr ∧ ∃ j, ∃ hj : j < arr.size, lo ≤ j ∧ j < hi ∧ arr[j] = target
```

The inner `∃ hj : j < arr.size` names a proof that `j` is in range, so that `arr[j]` can read the cell. `SortedArr` is sortedness, from the same file:

```lean
/-- The array is sorted: an earlier cell is at most a later one. -/
def SortedArr (arr : Array Nat) : Prop :=
  ∀ i j (hi : i < arr.size) (hj : j < arr.size), i ≤ j → arr[i] ≤ arr[j]
```

For a recursive function the invariant is the generalized induction hypothesis of {{lesson 08-04}}; the parallel with `loop_rule` is an analogy, not the same theorem. Read each recursive call as one pass of a loop ({{lesson 22-03}}), and the invariant has the same three jobs:

- **start**: the first call searches the whole array, so in a sorted array a target anywhere makes the window findable;
- **step**: `case2` and `case3` show that the window they hand on is still findable, where `ih` applies;
- **finish**: `case1` returns an answer, and `case4` cannot happen: an empty window holds no `j`.

Here is `case2` after `intro hF`:

:::state 22-hoare-triples/examples/BsearchComplete@c2 before

Two marks are new. `mid : Nat := lo + (hi - lo) / 2` is a local definition, shown with its value after `:=`. `hi✝` is an older `hi` that the case shadowed: Lean marks a hidden variable with ✝, read "dagger" ({{lesson 06-02}}). `ih` says: if the window from `mid + 1` to `hi - 1` is findable, the next call returns something. The step is a lemma of its own:

```lean
theorem findable_right (arr : Array Nat) (target lo hi mid : Nat) (hMid : mid < arr.size)
    (hLt : arr[mid] < target) (hF : Findable arr target lo hi) :
    Findable arr target (mid + 1) hi := by
  obtain ⟨hSorted, j, hj, hlo, hhi, hval⟩ := hF
  refine ⟨hSorted, j, hj, ?_, hhi, hval⟩ -- @at c3
  by_cases hjm : j ≤ mid
  · have := hSorted j mid hj hMid hjm -- @at c4
    omega
  · omega
```

`obtain` takes the invariant apart, and `refine` builds it again for the new window, with the same `j`. One goal is left, {{goals 22-hoare-triples/examples/BsearchComplete@c3}}, and it is where order matters: the middle cell is smaller than the target, and if `j ≤ mid`, sortedness gives `arr[j] ≤ arr[mid] < target = arr[j]`, a contradiction. `by_cases` splits on where `j` is. `hSorted j mid hj hMid hjm` takes `i := j` and `j := mid`, the in-range proofs `hj` and `hMid`, and `hjm : j ≤ mid`, and gives `arr[j] ≤ arr[mid]`. `have :=` without a name adds that fact as `this`, and `omega` finds the contradiction among `this`, `hLt` and `hval`. `case2` then hands the step's result to `ih`.

`case3`, the middle cell too big, is not the mirror image, and the difference is this lesson's point. Read its step lemma line by line against `findable_right`:

```lean
theorem findable_left (arr : Array Nat) (target lo hi mid : Nat) (hMid : mid < arr.size)
    (hNe : ¬(arr[mid] == target) = true) (hGe : ¬arr[mid] < target)
    (hF : Findable arr target lo hi) : Findable arr target lo mid := by
  obtain ⟨hSorted, j, hj, hlo, hhi, hval⟩ := hF
  refine ⟨hSorted, j, hj, hlo, ?_, hval⟩ -- @at c10
  by_cases hjm : mid ≤ j -- @at c8
  · have := hSorted mid j hMid hj hjm
    have hEq : arr[mid] = target := by omega
    simp [hEq] at hNe -- @at c6
  · omega
```

Now the goal left is {{goals 22-hoare-triples/examples/BsearchComplete@c10}}: `j` must land in the left window, so the branch to rule out is `mid ≤ j`, which includes `j = mid`. Sortedness gives `arr[mid] ≤ arr[j] = target`, and `hGe` says `arr[mid]` is not less than the target, so `arr[mid] = target`, named `hEq`. That contradicts `hNe`, which says the test `arr[mid] == target` came out false. `demos/MiddleCellClash.lean` adds one line to the same lemma, a `clear` of the hypotheses this branch no longer needs, so the state before the last step shows what clashes:

:::state 22-hoare-triples/demos/MiddleCellClash@k1 before

`simp [hEq] at hNe` rewrites `hNe` with `hEq`, and `hNe` becomes `False`; a hypothesis that is `False` closes the goal. Without sortedness, neither step lemma goes through: the search keeps one half on the evidence of one cell, and only order makes one cell speak for its neighbours.

:::fold Write something before opening: neither `case1` nor `case4` calls a step lemma, so neither uses sortedness. Why not?
`case1` found the target in the middle cell and returns it, whatever the other cells hold. In `case4` the window is empty, but `hF` puts `j` inside it; after `obtain` takes `hF` apart, the facts that put `j` inside contradict the empty window before any cell is read. Order matters only where the search throws half the window away.
:::

### The off-by-one, caught

`bsearchFast` differs from `bsearch` in one place, the call when the middle cell is too big:

```text
bsearch      …  bsearch arr target lo mid (by omega)
bsearchFast  …  bsearchFast arr target lo (mid - 1) (by omega)
```

`hi` is exclusive: the window `[lo, hi)` stops one cell before `hi`. Whoever wrote `mid - 1` read it as inclusive, "search up to the cell before `mid`", and so the new window ends two cells before `mid`. The demo `demos/OffByOneCaught.lean` replays the completeness proof on `bsearchFast`, with the same cases and step lemmas; the step lemma of `case3` must now reach the window `lo` to `mid - 2`. One goal stays open.

:::read-the-error 22-hoare-triples/demos/OffByOneCaught
- Lean underlines line {{fact 22-hoare-triples/demos/OffByOneCaught first_error_line}}, the bullet that starts the `¬mid ≤ j` branch of `findable_left_fast`, the step lemma of `case3`. The demo removes the hypotheses this branch does not need, so the list is short.
- The message says that this branch ended with a goal still open. Its tag, `neg`, says it is the second branch of `by_cases`.
- The goal `j < mid - 1` is what `Findable` needs for the new window: the target's cell must be in it. `hjm : ¬mid ≤ j` gives only `j < mid`, which gives `j < mid - 1` in every case but `j = mid - 1`: the cell left of the middle, which the new window leaves out. That case is a real counterexample, not a weak proof.
- The fix is in the program, not the proof: search `lo` to `mid - 1`, with `hi := mid`, as `bsearch` does.
:::

On `stamps` the skipped cell holds 8. The first call has `mid` = {{fact 22-hoare-triples/examples/BsearchComplete#m1 eval}}, and that cell holds {{fact 22-hoare-triples/examples/BsearchComplete#m2 eval}}, more than 8.

:::figure I2203 caption="What you're looking at: each search for 8 in stamps, call by call, with j marking cell 1, which holds 8. bsearch keeps cell 1 and finds it; bsearchFast drops it and ends with an empty window." misread="an off-by-one bound changes only the speed of a search, not its answers"

Soundness could not see this bug; the completeness proof finds the exact cell.

### Same shape, two worlds

The timestamp search and the partition point are two searches over a window, each with two promises, and in each only one promise needs order.

:::two-handed math name="the partition point"
A predicate `p` on the numbers `lo` to `hi - 1` that stays true once it is true splits them in two: first a part where `p` fails, then a part where it holds. The **partition point** is where the parts meet, the least `n` in the range with `p n`. Bisection finds it, in `examples/PartitionPoint.lean`. For "`n * n` is at least 50", searched among 0 to 19:

```lean
#eval partitionPoint (fun n => decide (50 ≤ n * n)) 0 20 -- @at p1
```

It prints {{fact 22-hoare-triples/examples/PartitionPoint#p1 eval}}, the least integer at or above the square root of 50. Its two halves: **hit**, if the point `r` is below `hi` then `p r` holds; **nothing missed**, every `n` from `lo` to `r - 1` fails `p`. Only the second needs `p` to stay true. A first fact needs nothing at all, the point stays in the window:

```lean
theorem partitionPoint_bounds (p : Nat → Bool) (lo hi : Nat) (hLe : lo ≤ hi) :
    lo ≤ partitionPoint p lo hi ∧ partitionPoint p lo hi ≤ hi := by
  fun_induction partitionPoint p lo hi with
  | case1 lo hi hLo mid hp ih =>
    have h := ih (by omega) -- @at b1
    omega
  | case2 lo hi hLo mid hp ih =>
    have h := ih (by omega)
    omega
  | case3 lo hi hLo =>
    omega -- @at b2
```

Each recursive case asks `ih` for the smaller window (`by omega` proves its `lo ≤ hi`), and `omega` widens the bounds. The bounds are the analogue of soundness with the window: nothing about `p` is needed. The analogue of completeness is "nothing missed", the half that matches the bisection proof of the intermediate value theorem: there too, halving keeps a sign change inside the interval only because of a hypothesis on the function, continuity there, monotonicity here.
:::

:::two-handed code name="the timestamp search"
`bsearch` on the log. Soundness needs nothing about the array: the answer was read from a cell and compared. Completeness needs `SortedArr`. The lab's file shows why with one run, the log's values out of order, with 8 in cell 0:

```lean
#eval bsearch shuffled 8 0 5 shuffled_size -- @at u1
```

`shuffled` is `stamps` out of order, `#[8, 3, 40, 15, 21]`, and `shuffled_size` is the proof that 5 is within it. It prints {{fact 22-hoare-triples/examples/BsearchComplete#u1 eval}}. The middle cell holds 40, so the search keeps the left half; there it reads 3 and keeps the right half of that, and the window is empty. The search was handed a broken assumption, not a broken program.
:::

:::deeper Why "complete" means something here
`bsearch` is a Lean function, and `termination_by` made Lean check that every call returns. So "not `none`" means "returns `some`", and completeness is a strong promise. A triple about a `Cmd` loop is different: it speaks only about runs that finish ({{lesson 22-03}}), and a loop that never stops returns nothing.

**Total correctness.** For a search written as a `Cmd` loop, "complete" would have to say that the loop finishes: for every start state meeting the precondition, some budget `fuel` gives `exec fuel c s = some s'`. That is the extra half of *total* correctness. The usual proof is the one `termination_by hi - lo` made: a *variant*, a natural number that every pass of the body makes smaller while the invariant holds. Hoare logic adds it as a separate obligation next to the invariant's three. Lean's own functions carry it in their definition, which is why `bsearch` needs no fuel.
:::

:::paper
*Soundness.* By induction along the calls. If the middle cell is the target, the answer is the middle index, which holds the target and lies in `[lo, hi)`. If the search recurses, the answer of the smaller call holds the target and lies in its window, which is inside `[lo, hi)`. An empty window returns no answer.

*Completeness.* Assume the array is sorted and cell `j` of `[lo, hi)` holds the target; by induction along the calls, the result is not `none`. If the middle cell is the target, the result is `some`. If it is smaller than the target, then `j > mid`, for otherwise sortedness gives `arr[j] ≤ arr[mid] < target = arr[j]`; so `j` is in the right window and the smaller call answers. If the middle cell is bigger than the target, then `j < mid`: otherwise sortedness gives `target = arr[j] ≥ arr[mid]`, so with "not smaller" the middle cell equals the target, which the first test ruled out. So `j` is in the left window. The window cannot be empty, since it contains `j`.
:::

:::not-proved scope=system
`bsearch_complete` assumes the array is sorted; nothing checks that at run time, and on an unsorted log the search can miss. Indices here are unbounded `Nat`, so no midpoint can overflow; with fixed-width integers, the Warm-up's `(lo + hi) / 2` overflows once `lo + hi` passes the largest value (chapter 23). The deployed service runs other code, perhaps in another language; these theorems are about this Lean function. Axioms: {{fact 22-hoare-triples/examples/BsearchComplete axioms}}.
:::

:::from-code
In production code the sortedness assumption is usually a comment above the function. Binary search over an unsorted buffer is a classic silent bug: no crash, a wrong "not found". J. Bloch's 2006 note "Nearly all binary searches and mergesorts are broken", on a midpoint that overflowed in a widely used standard library, is the other classic; Lean's `Nat` hides it, and chapter 23 brings it back. <!-- lint-allow: number reason=a publication year -->
:::

:::from-math
`SortedArr` is monotonicity of the map from index to value, and completeness is the statement that bisection never discards the half containing a preimage. The partition point is the discrete form of the bisection method: monotone `p : Nat → Bool` has a single switch point in `[lo, hi]`, and halving finds it in about log₂(hi − lo) probes.
:::

## IN YOUR EDITOR

Open `chapters/22-hoare-triples/examples/BsearchComplete.lean` and put the cursor at the start of line {{fact 22-hoare-triples/examples/BsearchComplete#s4 line}}, the first `show` in `case1` of `bsearch_sound`. The Infoview shows:

:::state 22-hoare-triples/examples/BsearchComplete@s4 before

The goal is about the answer as returned, `mid` packed with its range proof `hMid`; `show` restates it about the midpoint itself, and `omega` then proves it. Next, put the cursor on the `exact ih` line of `case2` in `bsearch_complete`, line {{fact 22-hoare-triples/examples/BsearchComplete#c2 line}}, and read `ih`, the invariant at the next window. Then try the bug yourself: in `bsearch`, change `bsearch arr target lo mid (by omega)` to search `lo` to `mid - 1`, and watch which case of `bsearch_complete` turns red. Change it back.

Run this lesson's checks from the repository root:

```sh
./prove check 22-04
```

Each exercise reports "starter state" until you fill its GAPs. The worked example checks clean:

:::expected 22-hoare-triples/examples/BsearchComplete

## PRACTICE

**Warm-up** (`22-04-ex1`, about 5 minutes): the binary search with the textbook midpoint `(lo + hi) / 2` and its soundness theorem with the window; every case but one is done, and you prove the case that finds the target.

**Core** (`22-04-ex2`, about 8 minutes): a different search on the same log, the first index whose timestamp is at least a given time. It never returns `none`, so its two promises are about an index: it stays in the window, and, in a sorted array, every cell before it is earlier than the time asked for.

**Read the proof state** (`22-04-st`, off the clock): read two states of the completeness proof in the Infoview, then use the theorem to show that every timestamp of a sorted log can be found.

:::exercises

## EXPLAIN IT

Open `chapters/22-hoare-triples/NOTES.md` (run `./prove notes 22` first if it does not exist yet) and answer the three prompts under 22-04, about the Core exercise `22-04-ex2`.

Compare your answers with "22-04 check your explanation" in `chapters/22-hoare-triples/HINTS.md`.

## CARDS

```card
id: 22-04-a
q: A search is proved sound. It returns `none` for a key. What do you know about the key?
a: Nothing. Soundness says that a `some idx` answer holds the key; its hypothesis is a `some` answer, so it is silent about `none`. Only a completeness theorem says that `none` means absent, and `bsearchFast` returns `none` for 8, which is in `stamps`.
```

```card
id: 22-04-b
q: Why does binary search's completeness need the array sorted, and where in the proof is it used?
a: The search keeps one half of the window on the evidence of the middle cell; only order lets that cell speak for its neighbours. In the proof, the step lemmas of the two recursive cases use sortedness to show the target's cell is in the half the search keeps (`j ≤ mid` would give `arr[j] ≤ arr[mid] < target`, a contradiction).
```
