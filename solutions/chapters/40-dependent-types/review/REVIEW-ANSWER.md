<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 40-review · Answer

**The flaw: the theorem says nothing the type had not already said.** `reverse_correct`, as submitted, states that the list of `xs.reverse` has as many entries as the list of `xs`. Both lists have length `n`: `toList_length` (lesson 40-01) says that the list of any `Vec α n` has length `n`, and the teammate's proof is exactly two uses of it. The proof never looks at `reverse`, so it goes through for every function `Vec α n → Vec α n`, including `Vec.same`, which changes nothing. The pull request's claim, "nothing is dropped on the way to the dashboard", is true, but the type had already guaranteed it; the theorem adds no information. What a caller needs to know, which reading comes first, is not stated anywhere, so the course check, which reads the list of a reversed batch, cannot use the theorem.

**The fix:** state what `reverse` does to the readings.

```lean
theorem reverse_correct {α : Type} {n : Nat} (xs : Vec α n) :
    xs.reverse.toList = xs.toList.reverse := by
  induction xs with
  | nil => rfl
  | cons a xs ih => simp [Vec.reverse, Vec.toList, toList_snoc, ih]
```

In the `cons` step, `reverse` puts `a` after the reversed tail; `toList_snoc` turns the list of that `snoc` into the list of the reversed tail followed by `[a]`, `ih` turns the first part into the reversed list of the tail, and `simp` finishes with the library's equation for reversing a `cons`. The statement relates `Vec.reverse` to `List.reverse`, which the team already trusts. `same` fails it at once: the list of `same xs` is the list of `xs`, not its reverse. The proof now depends on `reverse`, so it will break when `reverse` changes, which is the point.

**A model review comment:**

> `reverse_correct` proves that the reversed batch has as many readings as the original, but `Vec α n` already says that, and the proof is `toList_length` twice, so it holds for any function `Vec α n → Vec α n`, the identity included. A theorem that a different function also satisfies does not tell us that `reverse` is right. Please state what it does to the readings, `xs.reverse.toList = xs.toList.reverse`, and prove it from `toList_snoc`; a quick test for any "correctness" theorem is to try its proof on a wrong function of the same type.

**How to catch this next time:** ask what the type already guarantees before reading the theorem. In an indexed family, the index answers every question about length, so a length theorem about a function that preserves the index is free (lesson 40-05, "choosing a design"). Then run the proof on a wrong function with the same type, as in step 2.
