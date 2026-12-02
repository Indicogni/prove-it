<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 35-ai2 · Answer

**Verdict: flawed** (`spec-mismatch`, revealed by the kills).

**Evidence.**

- The assistant's definition is `∃ N, ∀ ε > 0, ∀ n ≥ N, |a n - L| < ε`: the threshold comes
  first and must serve every tolerance at once. It is the second definition of the chapter
  README's hook, `TendsTo'`. The spec asks for the order `∀ ε > 0, ∃ N, …`, where the threshold is
  chosen after the tolerance and may depend on it.
- Run against the four test theorems, the assistant's definition passes three and fails one. `holds_const` goes
  through with threshold 0, since every distance is 0. `kills_alt` goes through too: from any
  threshold `N`, at tolerance 1, the indices `2 * N` and `2 * N + 1` give two terms 2 apart that
  would both be within 1 of `L`. `kills_recip_quarter` goes through as well: an eventually constant sequence is never 1/4 from some index on. `holds_recip` cannot be proved, and `./prove check 35-ai2`
  names it as the test theorem still not proved.
- `holds_recip` is false for this definition, not only hard: `assistant_misses_recip` proves the
  negation. Whatever threshold `N` the definition offers, take the tolerance `1 / (N + 1)` and the
  index `N` itself: the term there is exactly `1 / (N + 1)`, which is not less than itself. This is
  lesson 35-01's argument against the swapped definition.
- What the definition does accept: a sequence satisfies it exactly when it is equal to `L` from
  some index on, because a distance below every positive tolerance is 0. So it accepts constant
  sequences and sequences that are eventually constant, and rejects every sequence that only
  approaches its value, which is most sequences a metrics library meets (a running mean settling to 120 ms,
  lesson 35-00 if your path took it).
- The assistant's own check, `conv_const`, tests the one kind of sequence on which the two orders
  agree. "The stronger form, so anything the library proves from it holds a fortiori" is true and
  beside the point: a stronger definition proves more about the sequences it accepts, and accepts
  almost none.

**The fix.** Put the tolerance first:

```lean
def Conv (a : ℕ → ℝ) (L : ℝ) : Prop :=
  ∀ ε > 0, ∃ N, ∀ n ≥ N, abs (a n - L) < ε
```

The test theorems then go through with lesson 35-01's proofs: `holds_recip` is `recip_tendsTo_zero`,
`kills_recip_quarter` takes the tolerance 1/8 at the index `N + 7`, and the other two change only in their first lines (`intro ε hε` before the threshold, instead of
opening the threshold first). The full file is
`math/solutions/chapters/35-limits/ai/2-exists-before-forall/SettleContract.lean`.

**What the fix still does not establish.** The test theorems try two sequences, one wrong limit and one family. They
show the definition is not the assistant's and not always true or always false; they do not prove it
equal to Mathlib's limit. Lesson 35-04's bridge, `TendsTo a L ↔ Tendsto a atTop (nhds L)`, is what
settles that, and Gate 35 asks for it.
