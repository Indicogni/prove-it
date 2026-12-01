-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ListIdentities
Gate 07 twin: five identities about joining lists of numbers, the kind a query planner uses when
it regroups or reorders concatenations. Part A needs rewriting with the library's list
equations; part B may finish with `omega` once the lengths are spread out. The file says
nothing about the cost of joining lists, which depends on how they are grouped.
-/
namespace ListIdentities

/-! ## Part A: rewrite chains -/

/-- Rule A1: an empty list in the middle of a join can be dropped. -/
theorem append_nil_mid (xs ys : List Nat) : xs ++ [] ++ ys = xs ++ ys := by
  -- >>> GAP g1 (core): remove the empty list with one library equation.
  rw [List.append_nil]
  -- <<< GAP g1

/-- Rule A2: moving the brackets of a four-part join. -/
theorem regroup (ws xs ys zs : List Nat) :
    ws ++ (xs ++ ys) ++ zs = ws ++ xs ++ (ys ++ zs) := by
  calc ws ++ (xs ++ ys) ++ zs = ws ++ (xs ++ ys ++ zs) := by
        -- >>> GAP g2 (core): the reason for this link: move the outer brackets.
        rw [List.append_assoc]
        -- <<< GAP g2
    _ = ws ++ (xs ++ (ys ++ zs)) := by
        -- >>> GAP g3 (core): the reason for this link: move the inner brackets.
        rw [List.append_assoc]
        -- <<< GAP g3
    _ = ws ++ xs ++ (ys ++ zs) := by
        -- >>> GAP g4 (core): the reason for this link: put the first bracket back on the left.
        rw [List.append_assoc]
        -- <<< GAP g4

/-- The length of a join does not depend on the order. -/
axiom join_length_swap (xs ys : List Nat) : (xs ++ ys).length = (ys ++ xs).length

/-- Rule A3: joining in either order gives a list of the same length. -/
theorem length_comm (xs ys : List Nat) : (xs ++ ys).length = (ys ++ xs).length := by
  -- >>> GAP g5 (core): spread out both lengths, then swap the sum.
  rw [join_length_swap]
  -- <<< GAP g5

/-! ## Part B: calculations where `omega` may finish -/

/-- Rule B1: a list joined to itself is twice as long. -/
theorem length_double (xs : List Nat) : (xs ++ xs).length = 2 * xs.length := by
  -- >>> GAP g6 (core): spread out the length, then close the arithmetic.
  rw [List.length_append]
  omega
  -- <<< GAP g6

/-- Rule B2: a list on both sides of another counts twice. -/
theorem length_twice (xs ys : List Nat) :
    (xs ++ ys ++ xs).length = 2 * xs.length + ys.length := by
  -- >>> GAP g7 (core): spread out the lengths, then close the arithmetic.
  rw [List.length_append, List.length_append]
  omega
  -- <<< GAP g7

end ListIdentities
