<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Review 23: model answer

**The flaw.** The teammate's `spec` has a second hypothesis, `p.1.toNat + p.2.toNat < 2 ^ 64`: the two offsets add up, as natural numbers, to less than `2 ^ 64`. That is exactly the condition under which `lo + hi` does not wrap at 64 bits. So the specification says nothing about the pairs where the textbook midpoint `(lo + hi) / 2` breaks, and that version passes it. With the markers deleted, `./prove check 23-review` names it: "Uses the textbook midpoint `(lo + hi) / 2`". At `lo = hi = 0xFFFF_FFFF_FFFF_FFFF`, the sum wraps and the textbook midpoint lands about `2 ^ 63` below both offsets; the pair fails the hypothesis, so `spec` is silent about it. The proof is fine; the statement assumes the bug away. A specification that only holds where the bug cannot happen cannot tell the safe midpoint from the unsafe one, and telling them apart is the reason `midSafe` exists.

**The fix.** Drop the overflow hypothesis.

```lean
def spec (mid : UInt64 → UInt64 → UInt64) : Prop :=
  ∀ p : UInt64 × UInt64, p.1 ≤ p.2 → p.1 ≤ mid p.1 p.2 ∧ mid p.1 p.2 ≤ p.2
```

The proof loses `hfit`. The teammate's `omega` used it for one thing: a bound showing that `p.1 + (p.2 - p.1) / 2`, as a natural number, is below `2 ^ 64`, so the remainder modulo `2 ^ 64` that `UInt64.toNat_add` introduces changes nothing. Every word gives that bound by itself: `have hhi := UInt64.toNat_lt p.2`, and `omega` finishes as before. The proof stays on the `.toNat` route, so its axioms are the standard ones. The order hypothesis `p.1 ≤ p.2` stays: it is a real precondition, and without it `p.2 - p.1` wraps too (lesson 23-04).

Every wrong version is now false at some hidden pair: the textbook midpoint at the top of the range and at the pair whose sum is exactly `2 ^ 64`, the halve-first midpoint `lo / 2 + hi / 2` at `(1, 1)`, the step back from `hi` at `(0, 10)`, and the rounded-up midpoint at `(0, 0)`.

**The review comment (three sentences).**

> The precondition `lo.toNat + hi.toNat < 2 ^ 64` excludes exactly the pairs where `lo + hi` wraps, so the spec also accepts the textbook `(lo + hi) / 2`, and the course's check shows that version surviving. "Our offsets always fit" is an assumption about today's callers, not something the helper may rely on: the whole point of `midSafe` is to be right for every pair with `lo ≤ hi`, and the proof goes through without the precondition once `UInt64.toNat_lt` supplies the bound. Before merging a spec for fixed-width code, run it against the version that overflows: if the spec accepts it, a hypothesis is hiding the bug.

**Why the PR description did not help.** "It documents an assumption the code already makes" is backwards: `midSafe` makes no such assumption; `(lo + hi) / 2` does. "12 mutants killed" counts wrong versions that fail for other reasons, at small offsets, and says nothing about the one wrong version the specification was written to rule out.
