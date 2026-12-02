-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# AllowList
Warm-up 20-02-ex1. An admin endpoint lets a request through when the caller's user id is on an
allow-list. The check computes a `Bool` with `contains`; the security review wants statements
about membership, `u ∈ allow`. `UserId` derives `DecidableEq`. Does the check say yes exactly
when the id is on the list? Nothing here models how ids are issued or how the list is stored.
-/
namespace AllowList

/-- A user id, as the service stores it. `deriving DecidableEq` gives `==` and its promise. -/
structure UserId where
  n : Nat
  deriving DecidableEq, Repr

/-- The allow-list check: does the list contain `u`? It compares with `==`. -/
def isAllowed (allow : List UserId) (u : UserId) : Bool :=
  allow.contains u

/-- If the check says yes, the id is on the list. -/
theorem allowed_mem (allow : List UserId) (u : UserId) (h : isAllowed allow u = true) :
    u ∈ allow := by
  -- >>> GAP g1 (warm-up): turn a yes from `contains` into membership, through the promise.
  exact List.mem_of_elem_eq_true h
  -- <<< GAP g1

/-- If the id is on the list, the check says yes. -/
theorem mem_allowed (allow : List UserId) (u : UserId) (h : u ∈ allow) :
    isAllowed allow u = true := by
  -- >>> GAP g2 (warm-up): turn membership into a yes from the check, through the promise.
  unfold isAllowed
  exact List.contains_iff_mem.mpr h
  -- <<< GAP g2

/-- Witness: `allowed_mem` on a real list of two ids. -/
theorem allowed_mem_witness : (⟨12⟩ : UserId) ∈ [⟨7⟩, ⟨12⟩] :=
  allowed_mem [⟨7⟩, ⟨12⟩] ⟨12⟩ (by decide)

/-- Witness: `mem_allowed` on the same list. -/
theorem mem_allowed_witness : isAllowed [⟨7⟩, ⟨12⟩] ⟨12⟩ = true :=
  mem_allowed [⟨7⟩, ⟨12⟩] ⟨12⟩ (by decide)

end AllowList
