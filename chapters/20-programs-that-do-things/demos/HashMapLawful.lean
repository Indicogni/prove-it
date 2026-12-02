-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Std.Data.HashMap
/-!
# HashMapLawful
The same request counter with `ClientId` deriving `DecidableEq` and `Hashable`. The hash map
lemmas ask for two promises about the key type: `==` behaves like an equivalence, and equal keys
hash alike. Where do those promises come from now?
-/
namespace HashMapLawful

structure ClientId where
  n : Nat
  deriving DecidableEq, Hashable, Repr

/-- Count one more request from client `c`. -/
def bump (m : Std.HashMap ClientId Nat) (c : ClientId) : Std.HashMap ClientId Nat :=
  m.insert c (m.getD c 0 + 1)

/-- info: instEquivBEqOfLawfulBEq -/
#guard_msgs in
#synth EquivBEq ClientId

/-- info: instLawfulHashableOfLawfulBEq -/
#guard_msgs in
#synth LawfulHashable ClientId

theorem bump_count (m : Std.HashMap ClientId Nat) (c : ClientId) :
    (bump m c).getD c 0 = m.getD c 0 + 1 := by
  simp [bump]

end HashMapLawful
