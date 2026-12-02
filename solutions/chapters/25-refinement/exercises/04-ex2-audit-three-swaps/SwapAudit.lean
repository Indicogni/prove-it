-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# SwapAudit
Core exercise for lesson 25-04. A teammate wants to speed up three functions of a request-log
service by attaching a fast version to each spec with `@[implemented_by]`. Each pull request says
"same function, faster". For each pair, either prove the two functions agree on every input, or
refute the claim with one input where they differ.
-/
namespace SwapAudit

/-! ## Pair 1: one page of a dashboard, the first `n` status codes -/

/-- The spec: the first `n` codes of the log, or the whole log if it is shorter. -/
def firstN : Nat → List Nat → List Nat
  | 0, _ => []
  | _, [] => []
  | n + 1, c :: cs => c :: firstN n cs

/-- The proposed fast version: the library's `take`, with the page size adjusted because
positions start at 0. -/
def firstNFast (n : Nat) (codes : List Nat) : List Nat :=
  codes.take (n - 1)

/-! ## Pair 2: the slowest response in a batch, in milliseconds -/

/-- The spec: the largest latency in the batch, `0` for an empty batch. -/
def maxLatency : List Nat → Nat
  | [] => 0
  | t :: ts => max t (maxLatency ts)

/-- The proposed fast version: one left fold that keeps the largest latency so far. -/
def maxLatencyFast (ts : List Nat) : Nat :=
  ts.foldl max 0

/-! ## Pair 3: the status code of the most recent response -/

/-- The spec: the log is oldest first, so the most recent status is the last entry; `none` for
an empty log. -/
def lastStatus? : List Nat → Option Nat
  | [] => none
  | [c] => some c
  | _ :: cs => lastStatus? cs

/-- The proposed fast version: read the front of the log, without walking it. -/
def lastStatusFast? (codes : List Nat) : Option Nat :=
  codes.head?

-- >>> GAP helpers (helpers): lemmas of your own, if a proof below needs one.
theorem foldl_max_eq (ts : List Nat) (best : Nat) :
    ts.foldl max best = max best (maxLatency ts) := by
  induction ts generalizing best with
  | nil =>
    simp only [List.foldl, maxLatency]
    omega
  | cons t ts ih =>
    simp only [List.foldl, maxLatency]
    rw [ih]
    omega
-- <<< GAP helpers

/-- Pair 1, the pull request's claim. -/
theorem eq1 : ∀ n codes, firstNFast n codes = firstN n codes := by
  -- >>> GAP g1 (core): prove the claim, or leave this slot as shipped and refute it below.
  sorry -- GAP
  -- <<< GAP g1

/-- Pair 1, the claim refuted. -/
theorem ne1 : ¬ ∀ n codes, firstNFast n codes = firstN n codes := by
  -- >>> GAP g2 (core): refute the claim, or leave this slot as shipped and prove it above.
  intro h
  have hBad := h 1 [200]
  exact absurd hBad (by decide)
  -- <<< GAP g2

/-- Pair 2, the pull request's claim. -/
theorem eq2 : ∀ ts, maxLatencyFast ts = maxLatency ts := by
  -- >>> GAP g3 (core): prove the claim, or leave this slot as shipped and refute it below.
  intro ts
  rw [maxLatencyFast, foldl_max_eq]
  omega
  -- <<< GAP g3

/-- Pair 2, the claim refuted. -/
theorem ne2 : ¬ ∀ ts, maxLatencyFast ts = maxLatency ts := by
  -- >>> GAP g4 (core): refute the claim, or leave this slot as shipped and prove it above.
  sorry -- GAP
  -- <<< GAP g4

/-- Pair 3, the pull request's claim. -/
theorem eq3 : ∀ codes, lastStatusFast? codes = lastStatus? codes := by
  -- >>> GAP g5 (core): prove the claim, or leave this slot as shipped and refute it below.
  sorry -- GAP
  -- <<< GAP g5

/-- Pair 3, the claim refuted. -/
theorem ne3 : ¬ ∀ codes, lastStatusFast? codes = lastStatus? codes := by
  -- >>> GAP g6 (core): refute the claim, or leave this slot as shipped and prove it above.
  intro h
  have hBad := h [200, 503]
  exact absurd hBad (by decide)
  -- <<< GAP g6

end SwapAudit
