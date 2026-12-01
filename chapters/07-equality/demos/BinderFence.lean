-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# BinderFence
`0 + x` appears in each goal below, and `Nat.zero_add` says `0 + n = n` for every `n`. Each time,
the `x` is a name bound inside the goal: by `fun x =>`, by `∀ x,`, or by the `fun` handed to
`List.map`. Does `rw` reach it? After the refusals, `funext` opens the first fence.
-/
namespace BinderFence

/-! ## Behind `fun x =>` -/

/--
error: Tactic `rewrite` failed: Did not find an occurrence of the pattern
  0 + ?n
in the target expression
  (fun x => 0 + x) = fun x => x

⊢ (fun x => 0 + x) = fun x => x
-/
#guard_msgs in
example : (fun x : Nat => 0 + x) = (fun x => x) := by
  rw [Nat.zero_add]

/-! ## Behind `∀ x,` -/

/--
error: Tactic `rewrite` failed: Did not find an occurrence of the pattern
  0 + ?n
in the target expression
  ∀ (x : Nat), 0 + x = x

⊢ ∀ (x : Nat), 0 + x = x
-/
#guard_msgs in
example : ∀ x : Nat, 0 + x = x := by
  rw [Nat.zero_add]

/-! ## Behind the `fun` handed to `List.map` -/

/--
error: Tactic `rewrite` failed: Did not find an occurrence of the pattern
  0 + ?n
in the target expression
  List.map (fun x => 0 + x) xs = List.map (fun x => x) xs

xs : List Nat
⊢ List.map (fun x => 0 + x) xs = List.map (fun x => x) xs
-/
#guard_msgs in
example (xs : List Nat) : xs.map (fun x => 0 + x) = xs.map (fun x => x) := by
  rw [Nat.zero_add]

/-! ## Through the fence: name the variable first -/

example : (fun x : Nat => 0 + x) = (fun x => x) := by
  funext x
  rw [Nat.zero_add]

example : ∀ x : Nat, 0 + x = x := by
  intro x
  rw [Nat.zero_add]

end BinderFence
