-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# PrecedenceProbe
Lesson 43-02: where `+` and `=` sit among precedence levels. Three copies of addition are declared
as operators at levels 64, 66 and 51, and each is used next to `+` or `=`. With `pp.notation`
off, each output shows which operator took its arguments first. The second part does the same for
every operator in the lesson's table, with a function `probe` that returns its second argument,
declared as an operator `◇` at the levels just below and at each row's level, and for chains of
one operator. Outputs pinned with `#guard_msgs`.
-/
namespace PrecedenceProbe

infixl:64 " +₆₄ " => Nat.add
infixl:66 " +₆₆ " => Nat.add
infixl:51 " +₅₁ " => Nat.add

/-- info: Nat.add 1 (HAdd.hAdd 2 3) : Nat -/
#guard_msgs in
set_option pp.notation false in
#check 1 +₆₄ 2 + 3

/-- info: HAdd.hAdd (Nat.add 1 2) 3 : Nat -/
#guard_msgs in
set_option pp.notation false in
#check 1 +₆₆ 2 + 3

/-- info: Eq (Nat.add 1 2) 3 : Prop -/
#guard_msgs in
set_option pp.notation false in
#check 1 +₅₁ 2 = 3

/-! ## Every row of the table

`probe a b` is `b`, for any two values, so both readings of each line below have a type. `◇ₖ` is
`probe` declared `infixl:k`. For each operator, two copies of `◇` sit at neighbouring levels;
the two printed trees differ, and the operator's level (or its right slot's) lies where they
change. -/

universe u v

/-- `probe a b` is `b`. -/
def probe {α : Sort u} {β : Sort v} (_ : α) (b : β) : β := b

infixl:24 " ◇₂₄ " => probe
infixl:25 " ◇₂₅ " => probe
infixl:29 " ◇₂₉ " => probe
infixl:30 " ◇₃₀ " => probe
infixl:34 " ◇₃₄ " => probe
infixl:35 " ◇₃₅ " => probe
infixl:39 " ◇₃₉ " => probe
infixl:40 " ◇₄₀ " => probe
infixl:50 " ◇₅₀ " => probe
infixl:51 " ◇₅₁ " => probe
infixl:64 " ◇₆₄ " => probe
infixl:65 " ◇₆₅ " => probe
infixl:69 " ◇₆₉ " => probe
infixl:70 " ◇₇₀ " => probe

-- `*`

/-- info: probe 1 (HMul.hMul 2 3) : Nat -/
#guard_msgs in
set_option pp.notation false in
set_option pp.fieldNotation false in
#check 1 ◇₆₉ 2 * 3

/-- info: HMul.hMul (probe 1 2) 3 : Nat -/
#guard_msgs in
set_option pp.notation false in
set_option pp.fieldNotation false in
#check 1 ◇₇₀ 2 * 3

-- `/`

/-- info: probe 1 (2 / 3) : Nat -/
#guard_msgs in
set_option pp.notation false in
set_option pp.fieldNotation false in
#check 1 ◇₆₉ 2 / 3

/-- info: HDiv.hDiv (probe 1 2) 3 : Nat -/
#guard_msgs in
set_option pp.notation false in
set_option pp.fieldNotation false in
#check 1 ◇₇₀ 2 / 3

-- `%`

/-- info: probe 1 (HMod.hMod 2 3) : Nat -/
#guard_msgs in
set_option pp.notation false in
set_option pp.fieldNotation false in
#check 1 ◇₆₉ 2 % 3

/-- info: HMod.hMod (probe 1 2) 3 : Nat -/
#guard_msgs in
set_option pp.notation false in
set_option pp.fieldNotation false in
#check 1 ◇₇₀ 2 % 3

-- `+`

/-- info: probe 1 (HAdd.hAdd 2 3) : Nat -/
#guard_msgs in
set_option pp.notation false in
set_option pp.fieldNotation false in
#check 1 ◇₆₄ 2 + 3

/-- info: HAdd.hAdd (probe 1 2) 3 : Nat -/
#guard_msgs in
set_option pp.notation false in
set_option pp.fieldNotation false in
#check 1 ◇₆₅ 2 + 3

-- `-`

/-- info: probe 1 (HSub.hSub 2 3) : Nat -/
#guard_msgs in
set_option pp.notation false in
set_option pp.fieldNotation false in
#check 1 ◇₆₄ 2 - 3

/-- info: HSub.hSub (probe 1 2) 3 : Nat -/
#guard_msgs in
set_option pp.notation false in
set_option pp.fieldNotation false in
#check 1 ◇₆₅ 2 - 3

-- `=`

/-- info: probe (Eq 1 2) 3 : Nat -/
#guard_msgs in
set_option pp.notation false in
set_option pp.fieldNotation false in
#check 1 = 2 ◇₅₀ 3

/-- info: Eq 1 (probe 2 3) : Prop -/
#guard_msgs in
set_option pp.notation false in
set_option pp.fieldNotation false in
#check 1 = 2 ◇₅₁ 3

-- `<`

/-- info: probe (LT.lt 1 2) 3 : Nat -/
#guard_msgs in
set_option pp.notation false in
set_option pp.fieldNotation false in
#check 1 < 2 ◇₅₀ 3

/-- info: LT.lt 1 (probe 2 3) : Prop -/
#guard_msgs in
set_option pp.notation false in
set_option pp.fieldNotation false in
#check 1 < 2 ◇₅₁ 3

-- `≤`

/-- info: probe (LE.le 1 2) 3 : Nat -/
#guard_msgs in
set_option pp.notation false in
set_option pp.fieldNotation false in
#check 1 ≤ 2 ◇₅₀ 3

/-- info: LE.le 1 (probe 2 3) : Prop -/
#guard_msgs in
set_option pp.notation false in
set_option pp.fieldNotation false in
#check 1 ≤ 2 ◇₅₁ 3

-- `∣`

/-- info: probe (Dvd.dvd 1 2) 3 : Nat -/
#guard_msgs in
set_option pp.notation false in
set_option pp.fieldNotation false in
#check 1 ∣ 2 ◇₅₀ 3

/-- info: Dvd.dvd 1 (probe 2 3) : Prop -/
#guard_msgs in
set_option pp.notation false in
set_option pp.fieldNotation false in
#check 1 ∣ 2 ◇₅₁ 3

-- `∧`

/-- info: probe (And True True) True : Prop -/
#guard_msgs in
set_option pp.notation false in
set_option pp.fieldNotation false in
#check True ∧ True ◇₃₄ True

/-- info: And True (probe True True) : Prop -/
#guard_msgs in
set_option pp.notation false in
set_option pp.fieldNotation false in
#check True ∧ True ◇₃₅ True

-- `&&`

/-- info: probe true (and true true) : Bool -/
#guard_msgs in
set_option pp.notation false in
set_option pp.fieldNotation false in
#check true ◇₃₄ true && true

/-- info: and (probe true true) true : Bool -/
#guard_msgs in
set_option pp.notation false in
set_option pp.fieldNotation false in
#check true ◇₃₅ true && true

-- `∨`

/-- info: probe (Or True True) True : Prop -/
#guard_msgs in
set_option pp.notation false in
set_option pp.fieldNotation false in
#check True ∨ True ◇₂₉ True

/-- info: Or True (probe True True) : Prop -/
#guard_msgs in
set_option pp.notation false in
set_option pp.fieldNotation false in
#check True ∨ True ◇₃₀ True

-- `||`

/-- info: probe true (or true true) : Bool -/
#guard_msgs in
set_option pp.notation false in
set_option pp.fieldNotation false in
#check true ◇₂₉ true || true

/-- info: or (probe true true) true : Bool -/
#guard_msgs in
set_option pp.notation false in
set_option pp.fieldNotation false in
#check true ◇₃₀ true || true

-- `→`

/-- info: probe (True → True) True : Prop -/
#guard_msgs in
set_option pp.notation false in
set_option pp.fieldNotation false in
#check True → True ◇₂₄ True

/-- info: True → probe True True : Prop -/
#guard_msgs in
set_option pp.notation false in
set_option pp.fieldNotation false in
#check True → True ◇₂₅ True

-- `¬`: its argument slot

/-- info: probe (Not True) True : Prop -/
#guard_msgs in
set_option pp.notation false in
#check ¬ True ◇₃₉ True

/-- info: Not (probe True True) : Prop -/
#guard_msgs in
set_option pp.notation false in
#check ¬ True ◇₄₀ True

-- chains of one operator

/-- info: HMul.hMul (HMul.hMul 1 2) 3 : Nat -/
#guard_msgs in
set_option pp.notation false in
set_option pp.fieldNotation false in
#check 1 * 2 * 3

/-- info: HAdd.hAdd (HAdd.hAdd 1 2) 3 : Nat -/
#guard_msgs in
set_option pp.notation false in
set_option pp.fieldNotation false in
#check 1 + 2 + 3

/-- info: HSub.hSub (HSub.hSub 1 2) 3 : Nat -/
#guard_msgs in
set_option pp.notation false in
set_option pp.fieldNotation false in
#check 1 - 2 - 3

/-- info: And True (And True True) : Prop -/
#guard_msgs in
set_option pp.notation false in
set_option pp.fieldNotation false in
#check True ∧ True ∧ True

/-- info: and (and true true) true : Bool -/
#guard_msgs in
set_option pp.notation false in
set_option pp.fieldNotation false in
#check true && true && true

/-- info: Or True (Or True True) : Prop -/
#guard_msgs in
set_option pp.notation false in
set_option pp.fieldNotation false in
#check True ∨ True ∨ True

/-- info: or (or true true) true : Bool -/
#guard_msgs in
set_option pp.notation false in
set_option pp.fieldNotation false in
#check true || true || true

/-- info: True → True → True : Prop -/
#guard_msgs in
set_option pp.notation false in
set_option pp.fieldNotation false in
#check True → True → True

end PrecedenceProbe
