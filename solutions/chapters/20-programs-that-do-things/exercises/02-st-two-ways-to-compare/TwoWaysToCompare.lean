-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# TwoWaysToCompare
Read-the-state item 20-02-st. An API gateway refuses requests whose key is on a revocation list.
A teammate's `ApiKey` derives two ways to compare. Ask Lean which instance `==` uses and whether
`LawfulBEq` holds, answer the questions in `ANSWERS.toml`, then prove the security fact about
`FixedKey`, the same key with one deriving clause. Nothing here models how keys are issued.
-/
namespace TwoWaysToCompare

/-- The teammate's key type: a numeric id, with two derived ways to compare. -/
structure ApiKey where
  id : Nat
  deriving BEq, DecidableEq, Repr

/-- The same key type with one deriving clause. -/
structure FixedKey where
  id : Nat
  deriving DecidableEq, Repr

/-- The revocation check: is the key on the list? It compares with `==`. -/
def isRevoked (revoked : List FixedKey) (k : FixedKey) : Bool :=
  revoked.contains k

/-- If the check says no, the key really is not on the revocation list. -/
theorem not_mem_of_not_revoked (revoked : List FixedKey) (k : FixedKey)
    (h : isRevoked revoked k = false) : k ∉ revoked := by
  -- >>> GAP g1 (read-state): turn the `false` from `contains` into a statement about `∈`.
  intro hk
  unfold isRevoked at h
  rw [List.contains_iff_mem.mpr hk] at h
  contradiction
  -- <<< GAP g1

/-- Witness: `not_mem_of_not_revoked` on a list that revokes key 3, for key 9. -/
theorem not_mem_of_not_revoked_witness : (⟨9⟩ : FixedKey) ∉ [⟨3⟩] :=
  not_mem_of_not_revoked [⟨3⟩] ⟨9⟩ (by decide)

end TwoWaysToCompare
