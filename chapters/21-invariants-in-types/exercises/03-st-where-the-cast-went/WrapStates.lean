-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# WrapStates
Read-the-state item 21-03-st. The ring-buffer cursor of the edge service once more, and the
lesson's theorem about it: if the slot after `cur` is slot 0, then `cur` was the last slot. Every
supplied step carries an anchor. Read the states, answer the questions in `ANSWERS.toml`, then
close the last case. Nothing here models what the slots hold.
-/
namespace WrapStates

/-- The slot after `cur` in a ring buffer with `cap` slots: one further on, or slot 0 after the
last slot. It models the cursor only. -/
def nextSlot (cap : Nat) (hCap : 0 < cap) (cur : Fin cap) : Fin cap :=
  if h : cur.val + 1 < cap then ⟨cur.val + 1, h⟩ else ⟨0, hCap⟩

/-- If the slot after `cur` is slot 0, then `cur` was the last slot. How does Lean print
`cur.val`, and what does each case of the split know? -/
theorem nextSlot_wraps (cap : Nat) (hCap : 0 < cap) (cur : Fin cap)
    (hWrap : (nextSlot cap hCap cur).val = 0) : cur.val + 1 = cap := by
  unfold nextSlot at hWrap -- @at r1
  split at hWrap -- @at r2
  · simp at hWrap -- @at r3
  · have := cur.isLt -- @at r4
    -- >>> GAP g1 (read-state): close the wrap case from the facts in its context.
    sorry -- GAP
    -- <<< GAP g1

/-- Witness: `nextSlot_wraps` from the last slot of a buffer of four slots. -/
theorem nextSlot_wraps_witness : (⟨3, by decide⟩ : Fin 4).val + 1 = 4 :=
  nextSlot_wraps 4 (by decide) ⟨3, by decide⟩ rfl

end WrapStates
