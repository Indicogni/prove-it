-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ExplicitView
Lesson 11-06 (hidden arguments): a fact about the list `[1, 2]` of natural numbers, offered
for the list `[1, 2]` of integers. The two statements print almost the same. Why does Lean
refuse, and what does `pp.explicit` show?
-/
namespace ExplicitView

/--
error: Type mismatch
  h
has type
  1 ∈ [(1 : Nat), 2]
but is expected to have type
  1 ∈ [(1 : Int), 2]
-/
#guard_msgs in
example (h : (1 : Nat) ∈ [1, 2]) : (1 : Int) ∈ [1, 2] := by
  exact h

/--
error: Type mismatch
  h
has type
  @Membership.mem Nat (List Nat) (@List.instMembership Nat)
    (@List.cons Nat (@OfNat.ofNat Nat (nat_lit 1) (instOfNatNat (nat_lit 1)))
      (@List.cons Nat (@OfNat.ofNat Nat (nat_lit 2) (instOfNatNat (nat_lit 2))) (@List.nil Nat)))
    (@OfNat.ofNat Nat (nat_lit 1) (instOfNatNat (nat_lit 1)))
but is expected to have type
  @Membership.mem Int (List Int) (@List.instMembership Int)
    (@List.cons Int (@OfNat.ofNat Int (nat_lit 1) (@instOfNat (nat_lit 1)))
      (@List.cons Int (@OfNat.ofNat Int (nat_lit 2) (@instOfNat (nat_lit 2))) (@List.nil Int)))
    (@OfNat.ofNat Int (nat_lit 1) (@instOfNat (nat_lit 1)))
-/
#guard_msgs in
set_option pp.explicit true in
example (h : (1 : Nat) ∈ [1, 2]) : (1 : Int) ∈ [1, 2] := by
  exact h

end ExplicitView
