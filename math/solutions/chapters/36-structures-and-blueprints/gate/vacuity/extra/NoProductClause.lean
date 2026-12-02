-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- A definition with the clause about 1 only: the map that moves 2 to 3 sends 1 to 1, so
-- `kills_two` is false for it.
f 1 = 1

theorem refute_kills_two : ¬ ¬ StructuresGate.IsMonoidHom (fun n : ℕ => if n = 2 then 3 else n) := by
  intro h
  apply h
  unfold StructuresGate.IsMonoidHom
  decide
