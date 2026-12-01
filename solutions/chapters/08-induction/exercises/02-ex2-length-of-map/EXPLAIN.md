<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 08-02-ex2 · model answer

I proved that `map f xs` has as many elements as `xs`, for every function `f` and every list `xs`. The proof inducts on `xs`, the list `map` takes apart: in the `nil` case both sides open to `0`; in the `cons` case `rw [map]` gives `f x :: map f rest`, two `rw [length]` steps expose `length (map f rest)` and `length rest`, and `ih` makes them equal. Changing `map` to drop an element, or to add one, breaks the `cons` case. The proof is about this file's `map` and `length`, not Lean's `List.map`, and it says nothing about what `f` computes or how long it takes.
