<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 22-mx · Model answer

The loop builds its total from the front, one cell per pass, while `total` takes a list apart at its head. The invariant speaks the loop's language: `i` is at most the length of the batch, and `acc` is `sumFirst arr i`, the total of the cells already visited. It holds after the first assignment (`acc` and `i` are 0, and `sumFirst arr 0` is 0 by definition). Each pass adds cell `i` to `acc` and 1 to `i`, which is the recursive case of `sumFirst` read backwards, so `simp only [sumFirst]` and `omega` close the step. At the exit, `i` is at most the length and not below it, so it equals the length, and the bridge `sumFirst_length` turns `sumFirst arr arr.length` into `total arr`.

The bridge is an induction on the list (lesson 08-02). In the step for `x :: xs`, the induction hypothesis is about `sumFirst xs`, but the goal is about `sumFirst (x :: xs)`, a different list. The helper connects them: `sumFirst (x :: xs) (i + 1) = x + sumFirst xs i` for every `i`, by induction on `i`, because cell `j + 1` of `x :: xs` is cell `j` of `xs`. With it, the step is `rw [sumFirst_cons, ih]`. The helper must hold for every index, not only for `xs.length`: the induction on `i` passes through all the smaller indices (the habit of lesson 08-04, keeping a statement general enough for its own induction).

The triple says nothing about runs that never finish, and `Nat` has no overflow, so nothing here speaks about a 64-bit total.
