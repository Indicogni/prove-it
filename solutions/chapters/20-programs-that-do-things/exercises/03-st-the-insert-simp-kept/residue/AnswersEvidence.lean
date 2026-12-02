-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Std.Data.HashMap
/-!
# AnswersEvidence
Maintainer evidence for the protected answers of 20-03-st (`../ANSWERS.toml`). Not a
learner file. `Derived` copies `demos/HashMapDerivedBEq.lean` (question 1, the derived `BEq`
instance). `Lawful` is the learner's copy of that file with the deriving clause the README names
(question 2, the derived `LawfulBEq` instance). `Twice` copies `TwoBumps.lean` and pins the goal
after `simp only [bump]` (question 3, the number of `insert`s on its left side).
-/
namespace AnswersEvidence

namespace Derived

structure ClientId where
  n : Nat
  deriving BEq, Hashable, Repr

/-- info: instBEqClientId -/
#guard_msgs in
#synth BEq ClientId

end Derived

namespace Lawful

structure ClientId where
  n : Nat
  deriving BEq, ReflBEq, LawfulBEq, Hashable, Repr

def bump (m : Std.HashMap ClientId Nat) (c : ClientId) : Std.HashMap ClientId Nat :=
  m.insert c (m.getD c 0 + 1)

/-- info: instLawfulBEqClientId -/
#guard_msgs in
#synth LawfulBEq ClientId

theorem bump_count (m : Std.HashMap ClientId Nat) (c : ClientId) :
    (bump m c).getD c 0 = m.getD c 0 + 1 := by
  simp [bump]

end Lawful

namespace Twice

structure ClientId where
  n : Nat
  deriving DecidableEq, Hashable, Repr

def bump (m : Std.HashMap ClientId Nat) (c : ClientId) : Std.HashMap ClientId Nat :=
  m.insert c (m.getD c 0 + 1)

/--
trace: m : Std.HashMap ClientId Nat
c : ClientId
⊢ ((m.insert c (m.getD c 0 + 1)).insert c ((m.insert c (m.getD c 0 + 1)).getD c 0 + 1)).getD c 0 = m.getD c 0 + 2
-/
#guard_msgs in
theorem bump_twice (m : Std.HashMap ClientId Nat) (c : ClientId) :
    (bump (bump m c) c).getD c 0 = m.getD c 0 + 2 := by
  simp only [bump]
  trace_state
  simp [Std.HashMap.getD_insert_self]

end Twice

end AnswersEvidence
