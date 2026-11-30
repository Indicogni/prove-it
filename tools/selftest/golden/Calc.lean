-- SPDX-License-Identifier: MIT
-- Golden case: a `calc` block, one `calcStep` per link, a link proved by a nested `by`.
theorem calc_demo (a b c d : Nat) (h1 : a = b) (h2 : b = c) (h3 : c = d) : a = d := by
  calc a = b := h1
    _ = c := by rw [h2]
    _ = d := h3
