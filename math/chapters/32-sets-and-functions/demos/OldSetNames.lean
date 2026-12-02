-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Data.Set.Image
/-!
# OldSetNames
Lesson 32-01 and 32-02: three names you will meet in older Mathlib code, in answers on the web and
in assistant output, checked against the course's pin. What does Lean say about each, and which
name does it suggest instead?
-/
namespace OldSetNames

/--
warning: `Set.mem_setOf_eq` has been deprecated: Use `Set.mem_ofPred_eq` instead

Hint: Replace the deprecated name:
  S̵e̵t̵.̵m̵e̵m̵_̵s̵e̵t̵O̵f̵_̵e̵q̵S̲e̲t̲.̲m̲e̲m̲_̲o̲f̲P̲r̲e̲d̲_̲e̲q̲
---
info: @Set.mem_setOf_eq : ∀ {α : Type u_1} {x : α} {p : α → Prop}, (x ∈ {y | p y}) = p x
-/
#guard_msgs in
#check @Set.mem_setOf_eq

/--
warning: `Set.mem_diff` has been deprecated: Use `Set.mem_sdiff` instead

Hint: Replace the deprecated name:
  Set.mem_s̲diff
---
info: @Set.mem_diff : ∀ {α : Type u_1} {s t : Set α} (x : α), x ∈ s \ t ↔ x ∈ s ∧ ¬x ∈ t
-/
#guard_msgs in
#check @Set.mem_diff

/-- error: Unknown constant `Set.not_mem_empty` -/
#guard_msgs in
#check @Set.not_mem_empty

/-- info: @Set.notMem_empty : ∀ {α : Type u_1} (x : α), ¬x ∈ ∅ -/
#guard_msgs in
#check @Set.notMem_empty

end OldSetNames
