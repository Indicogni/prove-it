-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Std.Data.HashMap
/-!
# HourBuckets
The `Hour` of lesson 20-02, with its clock `==` (counts modulo 12), as the key of a hash map. A
value is stored under 1 o'clock, then looked up under 13 o'clock, which is `==` to it. First with
a derived hash, then with a hash of the position, `count % 12`, and the two promises the hash map
lemmas ask for. Which lookup finds the value?
-/
namespace HourBuckets

namespace Derived

structure Hour where
  count : Nat
  deriving Repr, Hashable

instance : BEq Hour where
  beq a b := a.count % 12 == b.count % 12

def m : Std.HashMap Hour String := ({} : Std.HashMap Hour String).insert ⟨1⟩ "one"

/-- info: true -/
#guard_msgs in
#eval (⟨13⟩ : Hour) == ⟨1⟩

/-- info: none -/
#guard_msgs in
#eval m.get? ⟨13⟩

#eval m.get? ⟨13⟩ -- @at derived

end Derived

namespace ByPosition

structure Hour where
  count : Nat
  deriving Repr

instance : BEq Hour where
  beq a b := a.count % 12 == b.count % 12

/-- The hash of the position on the clock, so that `==` hours hash alike. -/
instance : Hashable Hour where
  hash a := hash (a.count % 12)

theorem beq_iff (a b : Hour) : (a == b) = true ↔ a.count % 12 = b.count % 12 := by
  show (a.count % 12 == b.count % 12) = true ↔ _
  simp

instance : EquivBEq Hour where
  rfl {a} := (beq_iff a a).mpr rfl
  symm {a b} h := (beq_iff b a).mpr ((beq_iff a b).mp h).symm
  trans {a b c} h₁ h₂ := (beq_iff a c).mpr (((beq_iff a b).mp h₁).trans ((beq_iff b c).mp h₂))

instance : LawfulHashable Hour where
  hash_eq {a b} h := by
    show hash (a.count % 12) = hash (b.count % 12)
    rw [(beq_iff a b).mp h]

def m : Std.HashMap Hour String := ({} : Std.HashMap Hour String).insert ⟨1⟩ "one"

/-- info: some "one" -/
#guard_msgs in
#eval m.get? ⟨13⟩

#eval m.get? ⟨13⟩ -- @at position

end ByPosition

end HourBuckets
