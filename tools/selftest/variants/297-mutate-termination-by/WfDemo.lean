-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace WfDemo

/-- Pages of `k` items, by well-founded recursion, the clauses at column 0 as in lesson 09-03. -/
def pages (k : Nat) (xs : List Nat) : List (List Nat) :=
  if h : 0 < k ∧ 0 < xs.length then xs.take k :: pages k (xs.drop k) else []
termination_by xs.length
decreasing_by
  simp only [List.length_drop]; omega

def inputs : List (Nat × List Nat) := [(2, [1, 2, 3]), (1, [5]), (3, [])]

def pagesSpec (f : Nat → List Nat → List (List Nat)) : Prop :=
  ∀ p : Nat × List Nat, 0 < p.1 → (f p.1 p.2).flatten = p.2

end WfDemo
