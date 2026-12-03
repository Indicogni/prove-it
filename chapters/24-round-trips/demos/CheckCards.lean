-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# CheckCards
The `#check` cards of chapter 24: each library name a lesson uses, with the type Lean reports for
it. Read each type aloud before you use the name. Lesson 24-01 uses the first group, 24-02 the
second, 24-03 the third and 24-04 the last.
-/
namespace CheckCards

-- 24-01

/-- info: UInt8 : Type -/
#guard_msgs in
#check UInt8

/-- info: UInt8.ofNat (n : Nat) : UInt8 -/
#guard_msgs in
#check UInt8.ofNat

/-- info: UInt8.toNat (n : UInt8) : Nat -/
#guard_msgs in
#check UInt8.toNat

/-- info: UInt8.toNat_ofNat' {n : Nat} : (UInt8.ofNat n).toNat = n % 2 ^ 8 -/
#guard_msgs in
#check UInt8.toNat_ofNat'

/-- info: List.take.{u} {α : Type u} (n : Nat) (xs : List α) : List α -/
#guard_msgs in
#check List.take

/-- info: List.take_length.{u_1} {α : Type u_1} {l : List α} : List.take l.length l = l -/
#guard_msgs in
#check List.take_length

/--
info: ite_eq_left.{u} {c : Prop} {h : Decidable c} (hc : c) {α : Sort u} {t e : α} :
  (if c then t else e) = t
-/
#guard_msgs (whitespace := lax) in
#check ite_eq_left

-- 24-02

/-- info: List.cons_append.{u} {α : Type u} {a : α} {as bs : List α} : a :: as ++ bs = a :: (as ++ bs) -/
#guard_msgs (whitespace := lax) in
#check List.cons_append

-- 24-03

/--
info: List.append_inj.{u_1} {α : Type u_1} {s₁ s₂ t₁ t₂ : List α} :
  s₁ ++ t₁ = s₂ ++ t₂ → s₁.length = s₂.length → s₁ = s₂ ∧ t₁ = t₂
-/
#guard_msgs (whitespace := lax) in
#check List.append_inj

-- 24-04

/-- info: UInt8.ofNat_toNat {x : UInt8} : UInt8.ofNat x.toNat = x -/
#guard_msgs in
#check UInt8.ofNat_toNat

/-- info: UInt8.toNat_lt (n : UInt8) : n.toNat < 2 ^ 8 -/
#guard_msgs in
#check UInt8.toNat_lt

/-- info: List.drop.{u} {α : Type u} (n : Nat) (xs : List α) : List α -/
#guard_msgs in
#check List.drop

/--
info: List.take_append_drop.{u_1} {α : Type u_1} (i : Nat) (l : List α) :
  List.take i l ++ List.drop i l = l
-/
#guard_msgs (whitespace := lax) in
#check List.take_append_drop

/-- info: List.length_take.{u_1} {α : Type u_1} {i : Nat} {l : List α} : (List.take i l).length = min i l.length -/
#guard_msgs (whitespace := lax) in
#check List.length_take

end CheckCards
