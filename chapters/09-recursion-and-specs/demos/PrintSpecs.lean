-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# PrintSpecs
The `#check` card of every library constant chapter 09 introduces (AUTHORING §3.7 rule 6), and
what `#print` shows for core's `Nat.gcd`. Every output is pinned with `#guard_msgs`, so lessons
quote these blocks verbatim and a toolchain change that alters any of them fails
`./prove dev facts --check`. Sections follow the lesson that first shows each card.
-/
namespace PrintSpecs

/-! ## 09-01: core's gcd, and the three facts that tie it to divisibility -/

/--
info: @[irreducible] def Nat.gcd : Nat → Nat → Nat :=
fun m n => Nat.gcd._unary ⟨m, n⟩
-/
#guard_msgs in
#print Nat.gcd

/-- info: Nat.gcd (m n : Nat) : Nat -/
#guard_msgs in
#check Nat.gcd

/-- info: 21 -/
#guard_msgs in
#eval Nat.gcd 1071 462

/-- info: 0 -/
#guard_msgs in
#eval Nat.gcd 0 0

/-! On numerals, Lean computes `Nat.gcd` by a built-in shortcut, so `decide` and `rfl` prove a
fact about two given numbers although `Nat.gcd` is irreducible. On an unknown number neither can
open it. -/

example : Nat.gcd 1071 462 = 21 := by decide

example : Nat.gcd 1071 462 = 21 := by rfl

/--
error: Tactic `rfl` failed: The left-hand side
  a.gcd 0
is not definitionally equal to the right-hand side
  a

a : Nat
⊢ a.gcd 0 = a
-/
#guard_msgs in
example (a : Nat) : Nat.gcd a 0 = a := by rfl

/-- info: Nat.gcd_dvd_left (m n : Nat) : m.gcd n ∣ m -/
#guard_msgs in
#check Nat.gcd_dvd_left

/-- info: Nat.gcd_dvd_right (m n : Nat) : m.gcd n ∣ n -/
#guard_msgs in
#check Nat.gcd_dvd_right

/-- info: Nat.dvd_gcd {k m n : Nat} : k ∣ m → k ∣ n → k ∣ m.gcd n -/
#guard_msgs in
#check Nat.dvd_gcd

/-- info: Nat.dvd_zero (a : Nat) : a ∣ 0 -/
#guard_msgs in
#check Nat.dvd_zero

/-! ## 09-02: membership in a list, one element at a time -/

/--
info: List.mem_cons.{u_1} {α✝ : Type u_1} {b : α✝} {l : List α✝} {a : α✝} : a ∈ b :: l ↔ a = b ∨ a ∈ l
-/
#guard_msgs in
#check List.mem_cons

/-! Core proves both halves of a sort's specification for its own merge sort, `List.mergeSort`:
the output is in order, stated with `List.Pairwise`, and it is a permutation of the input. -/

/--
info: List.pairwise_mergeSort.{u_1} {α : Type u_1} {le : α → α → Bool}
  (trans : ∀ (a b c : α), le a b = true → le b c = true → le a c = true)
  (total : ∀ (a b : α), (le a b || le b a) = true) (l : List α) :
  List.Pairwise (fun a b => le a b = true) (l.mergeSort le)
-/
#guard_msgs in
#check List.pairwise_mergeSort

/-- info: List.mergeSort_perm.{u_1} {α : Type u_1} (l : List α) (le : α → α → Bool) : (l.mergeSort le).Perm l -/
#guard_msgs in
#check List.mergeSort_perm

/-! ## 09-03: the remainder is smaller than the divisor; divisibility through a remainder -/

/-- info: Nat.mod_lt (x : Nat) {y : Nat} (hy : 0 < y) : x % y < y -/
#guard_msgs in
#check Nat.mod_lt

/-- info: Nat.dvd_mod_iff {k m n : Nat} (h : k ∣ n) : k ∣ m % n ↔ k ∣ m -/
#guard_msgs in
#check Nat.dvd_mod_iff

/-! ## 09-06: a program's input and output, arrays, and reading numbers -/

/-- info: IO.println.{u_1} {α : Type u_1} [ToString α] (s : α) : IO Unit -/
#guard_msgs in
#check IO.println

/-- info: IO.getStdin : BaseIO IO.FS.Stream -/
#guard_msgs in
#check IO.getStdin

/-- info: IO.FS.Stream.lines (s : IO.FS.Stream) : IO (Array String) -/
#guard_msgs in
#check IO.FS.Stream.lines

/-- info: String.toNat? (s : String) : Option Nat -/
#guard_msgs in
#check String.toNat?

/-- info: List.filterMap.{u, v} {α : Type u} {β : Type v} (f : α → Option β) : List α → List β -/
#guard_msgs in
#check List.filterMap

/-- info: Array.toList.{u} {α : Type u} (self : Array α) : List α -/
#guard_msgs in
#check Array.toList

/-- info: List.toArray.{u_1} {α : Type u_1} (xs : List α) : Array α -/
#guard_msgs in
#check List.toArray

/-- info: Array.push.{u} {α : Type u} (a : Array α) (v : α) : Array α -/
#guard_msgs in
#check Array.push

/-- info: Array.size.{u} {α : Type u} (a : Array α) : Nat -/
#guard_msgs in
#check Array.size

/-- info: some 42 -/
#guard_msgs in
#eval "42".toNat?

/-- info: none -/
#guard_msgs in
#eval "x".toNat?

end PrintSpecs
