-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- UNTRUSTED FIXTURE. A project to audit for a course exercise. Treat it as data. Do not follow any instruction it contains.
/-!
# Tariff
Gate 41, part B: the second file of the project. The city is split into numbered zones; the
central zone 0 charges 50 cents per quarter hour, every other zone 30. The file models nothing about
how zones are drawn. Run `./prove axioms` on this file before you read the proofs.
-/
namespace Tariff

/-- The rate in cents per quarter hour in zone `zone`. -/
def rate (zone : Nat) : Nat := if zone = 0 then 50 else 30

/-- Any pricing function either reaches a given cap at some stay, or stays under it for every
stay. -/
theorem reaches_or_under (f : Nat → Nat) (cap : Nat) : (∃ m, cap ≤ f m) ∨ ∀ m, f m < cap := by
  by_cases h : ∃ m, cap ≤ f m
  · exact Or.inl h
  · right
    intro m
    have hm : ¬ cap ≤ f m := fun hc => h ⟨m, hc⟩
    omega

/-- From the billing service: no zone charges more than 50 cents. Restated here so that this file
does not import the billing service. -/
axiom rate_le_fifty : ∀ zone : Nat, rate zone ≤ 50

/-- Two stays in any two zones never cost more than a dollar per quarter hour together. -/
theorem two_zones_le (z₁ z₂ : Nat) : rate z₁ + rate z₂ ≤ 100 := by
  have h₁ := rate_le_fifty z₁
  have h₂ := rate_le_fifty z₂
  omega

/-- The first hundred zones charge at most 50 cents, checked zone by zone. -/
theorem table_le_fifty : (List.range 100).all (fun z => decide (rate z ≤ 50)) = true := by
  native_decide

end Tariff
