-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- @readonly
import Mathlib
/-!
# Constructs (math package)
Registry demos for generated/constructs.math.json (AUTHORING 3.7 rule 4). Each `-- @entry <id>`
region shows one construct of the math package's schedule rows on the pinned toolchain and
Mathlib tag; `./prove dev constructs` elaborates this file in the math package and confirms the
entry's syntax kind inside its region, and that each library constant exists.
-/
namespace ConstructsMath

-- @entry nat-notation
example : ℕ := 3

-- @entry int-notation
example : ℤ := -3

-- @entry rat-notation
example : ℚ := 1 / 2

-- @entry real-notation
example : ℝ := 2

-- @entry Nat-math
example : Nat := 3

-- @entry check-math
#check (3 : ℕ)

-- @entry type-star
example (α : Type*) (a : α) : α := a

-- @entry sort-star
example (α : Sort*) (a : α) : α := a

-- @entry variable-math
section
variable {G : Type*} [Group G]
example (a : G) : a * 1 = a := mul_one a
end

-- @entry Group
example (G : Type*) [Group G] (a : G) : a * a⁻¹ = 1 := mul_inv_cancel a

-- @entry eval-math
#eval (2 : ℕ) + 2

-- @entry Set
example : Set ℕ := {n | n < 3}

-- @entry set-builder
example : (2 : ℕ) ∈ {n : ℕ | n < 3} := by decide

-- @entry mem-math
example (s : Set ℕ) (h : 2 ∈ s) : 2 ∈ s := h

-- @entry subset
example (s : Set ℕ) : s ⊆ s := fun _ h => h

-- @entry noncomputable
noncomputable def pick (h : ∃ n : ℕ, 3 < n) : ℕ := Classical.choose h

-- @entry Classical.choose
example (h : ∃ n : ℕ, 3 < n) : 3 < Classical.choose h := Classical.choose_spec h

-- @entry Setoid
example : Setoid ℕ := ⟨fun a b => a % 2 = b % 2, ⟨fun _ => rfl, fun h => h.symm, fun h k => h.trans k⟩⟩

-- @entry Quotient
example (s : Setoid ℕ) : Quotient s := Quotient.mk s 0

-- @entry ZMod
example : (3 : ZMod 4) + 1 = 0 := by decide

-- @entry Finset
example : Finset ℕ := {1, 2, 3}

-- @entry Finset.card
example : ({1, 2, 3} : Finset ℕ).card = 3 := by decide

-- @entry big-sum
example : ∑ i ∈ Finset.range 4, i = 6 := by decide

-- @entry big-prod
example : ∏ i ∈ Finset.range 3, (i + 1) = 6 := by decide

-- @entry Filter.Tendsto
example : Filter.Tendsto (fun n : ℕ => n) Filter.atTop Filter.atTop := Filter.tendsto_id

-- @entry Filter.atTop
example : Filter ℕ := Filter.atTop

-- @entry nhds
example : Filter ℝ := nhds 0

-- @entry eventually
example : ∀ᶠ n in Filter.atTop, (3 : ℕ) ≤ n := Filter.eventually_ge_atTop 3

end ConstructsMath
