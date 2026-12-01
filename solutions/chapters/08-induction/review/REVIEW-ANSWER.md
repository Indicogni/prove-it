<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Review 08: model answer

**What the tools say.** `./prove check 08-review` reports "unsolved goals" in `case cons`, with the
goal `append buf b = []` and, in the context, `h0 : buf = []`. The file does not build, so the
theorem is not proved; nothing a toolchain bump does will change that.

**The flaw.** The helper `key` carries the premise `buf = []`. Because `key` is proved by
induction on the batches with that premise inside the statement, the induction hypothesis `ih`
says: for every `buf`, *if `buf = []`*, then `length (flushLoop rest buf) = countAll rest +
length buf`. After `rw [flushLoop]`, the step's goal is about `flushLoop rest (append buf b)`: the
loop has already joined the first batch onto the buffer. To use `ih` there, the proof must show
`append buf b = []`, and `rw [ih (append buf b)]` leaves exactly that as a second goal. With
`buf = []` it says `b = []`, which is false for every batch that holds an event. The hypothesis
covers one buffer, the empty one, and the step needs another. The description's "holds because
the loop starts empty" is true of the first call only.

The quantifier `∀ buf` was the right instinct (lesson 08-04: generalize the argument that changes
in the recursive call); the premise `buf = []` took the generality back. A stronger statement gives
a stronger hypothesis, and here the stronger statement is the one without the premise.

**The fix.** Drop the premise, and with it `h0`, the argument `(append buf b)` and `(by rfl)`:

```lean
  have key : ∀ buf, length (flushLoop bs buf) = countAll bs + length buf := by
    induction bs with
    | nil =>
      intro buf
      rw [flushLoop, countAll]
      omega
    | cons b rest ih =>
      intro buf
      rw [flushLoop, ih, countAll, length_append]
      omega
  rw [flush, key [], length]
  omega
```

The `intro buf` comes inside each case, after `induction`, so `ih` keeps its `∀ buf`, and
`rw [ih]` finds the buffer `append buf b` by itself.

**The review comment (three sentences).**

> The helper `key` assumes `buf = []`, so its induction hypothesis only speaks about an empty
> buffer, while the step needs it at `append buf b`; the premise it then asks for,
> `append buf b = []`, is false whenever the first batch has an event, which is the unsolved goal
> CI reports. Lean does not discharge a false side goal, and no tactic or toolchain bump can,
> because the claim holds for every buffer and the premise threw that generality away. Drop the
> premise so that `key` holds for every starting buffer, introduce `buf` inside each case, and read
> the induction hypothesis next to the step's goal before you ship.

**Why the PR description did not help.** It describes the proof the agent meant to write: "the
buffer quantified so that the induction hypothesis covers the buffer after each join". The
premise one line later undoes that, and the leftover goal is explained away as a toolchain issue.
