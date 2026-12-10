-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Lean
/-!
# TransElab
A term elaborator for chains of divisibility: `trans% h1 h2` turns proofs of `a ∣ b` and `b ∣ c`
into a proof of `a ∣ c`. Who works out `a`, `b` and `c`, and what happens when the chain does not
link up?
-/
namespace TransElab
open Lean Meta Elab Term

/-- `trans% h1 h2`: from a proof of `a ∣ b` and a proof of `b ∣ c`, a proof of `a ∣ c`. -/
elab "trans% " h1:term:max h2:term:max : term => do
  let h1 ← elabTerm h1 none
  let h2 ← elabTerm h2 none
  mkAppM ``Nat.dvd_trans #[h1, h2]

/-- Two links. -/
theorem dvd_chain (a b c : Nat) (h1 : a ∣ b) (h2 : b ∣ c) : a ∣ c :=
  trans% h1 h2

/-- Three links: the inner use is an argument of the outer one. -/
theorem dvd_chain3 (a b c d : Nat) (h1 : a ∣ b) (h2 : b ∣ c) (h3 : c ∣ d) : a ∣ d :=
  trans% (trans% h1 h2) h3

-- What the elaborator stored for `dvd_chain`.
/--
info: theorem TransElab.dvd_chain : ∀ (a b c : Nat), a ∣ b → b ∣ c → a ∣ c :=
fun a b c h1 h2 => Nat.dvd_trans h1 h2
-/
#guard_msgs in
#print dvd_chain

-- A chain that does not link: the first proof ends at `b`, the second starts at `c`.
/--
error: Application type mismatch: The argument
  h2
has type
  c ∣ d
but is expected to have type
  b ∣ ?c
in the application
  Nat.dvd_trans h1 h2
-/
#guard_msgs in
example (a b c d : Nat) (h1 : a ∣ b) (h2 : c ∣ d) : a ∣ d :=
  trans% h1 h2

end TransElab
