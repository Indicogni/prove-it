<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 12-05-st · Model answer

After `r3`, `rw [insertionSort]`, the goal is about the length of `orderedInsert x (insertionSort xs)`. At `r4`, `rw [orderedInsert_length]` rewrites that length with the helper's equation, so the goal becomes `(insertionSort xs).length + 1 = (x :: xs).length`: this is where the unproved helper enters. Lean prints no warning at `r4` or anywhere in `insertionSort_length`; its only warning is at `orderedInsert_length`, whose text holds `sorry`. The main theorem's axiom list shows `sorryAx` all the same, which is why the axiom rung sits above the warning rung.
