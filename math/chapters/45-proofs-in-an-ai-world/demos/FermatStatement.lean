-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.NumberTheory.FLT.Four
/-!
# FermatStatement
The statement a formalization of Fermat's Last Theorem has to end in, as Mathlib defines it on the
course's pin, unfolded one definition at a time. Mathlib also proves facts about the statement
itself, and two of its cases. Read each definition: is the statement as long as its proof?
-/
namespace FermatStatement

/--
info: def FermatLastTheorem : Prop :=
∀ n ≥ 3, FermatLastTheoremFor n
-/
#guard_msgs in
#print FermatLastTheorem

/--
info: def FermatLastTheoremFor : ℕ → Prop :=
fun n => FermatLastTheoremWith ℕ n
-/
#guard_msgs in
#print FermatLastTheoremFor

/--
info: def FermatLastTheoremWith.{u_1} : (R : Type u_1) → [Semiring R] → ℕ → Prop :=
fun R [Semiring R] n => ∀ (a b c : R), a ≠ 0 → b ≠ 0 → c ≠ 0 → a ^ n + b ^ n ≠ c ^ n
-/
#guard_msgs in
#print FermatLastTheoremWith

/-- info: not_fermatLastTheoremFor_two : ¬FermatLastTheoremFor 2 -/
#guard_msgs in
#check not_fermatLastTheoremFor_two

/-- info: fermatLastTheoremFour : FermatLastTheoremFor 4 -/
#guard_msgs in
#check fermatLastTheoremFour

/-- info: 'fermatLastTheoremFour' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms fermatLastTheoremFour

end FermatStatement
