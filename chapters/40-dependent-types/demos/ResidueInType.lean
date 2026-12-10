-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ResidueInType
Lessons 40-00 and 40-05. The remainder of `n` on division by a positive `d` is below `d`. The
fact can live in two places: inside the result's type, or in a theorem beside a plain function.
Read the two types `#check` prints. In which one does the result's type mention the value of an
argument?
-/
namespace ResidueInType

/-- Inside the type: the remainder comes back as a value of `Fin d.val`, a number with its bound. -/
def residue (d : {d : Nat // 0 < d}) (n : Nat) : Fin d.1 :=
  ⟨n % d.1, Nat.mod_lt n d.2⟩

/-- info: residue : (d : { d // 0 < d }) → Nat → Fin d.val -/
#guard_msgs in
#check @residue

/-- info: 2 -/
#guard_msgs in
#eval residue ⟨5, by decide⟩ 17

/-- Beside the type: a plain function on numbers. Its bound is a separate theorem. -/
def plainResidue (d n : Nat) : Nat := n % d

/-- info: plainResidue : Nat → Nat → Nat -/
#guard_msgs in
#check @plainResidue

/-- info: Nat.mod_lt : ∀ (x : Nat) {y : Nat}, 0 < y → x % y < y -/
#guard_msgs in
#check @Nat.mod_lt

/-- The bound of `plainResidue`, proved once, beside it. -/
theorem plainResidue_lt (d n : Nat) (hd : 0 < d) : plainResidue d n < d :=
  Nat.mod_lt n hd

/-- info: 2 -/
#guard_msgs in
#eval plainResidue 5 17

/-- info: 17 -/
#guard_msgs in
#eval plainResidue 0 17

end ResidueInType
