<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 21-04-ex2 · Model answer

`NonEmptyList.append xs ys` keeps `xs.head` as its head and puts `xs.tail ++ ys.toList` behind it, so the result has a head without any check: the shape is preserved by construction. `toList_append` holds by `rfl`, because both sides compute to `xs.head :: (xs.tail ++ ys.head :: ys.tail)`. `length_append` follows by rewriting with `toList_append` and letting `simp` count. `length_lt_append` is where the shape pays: it is false for plain lists (append `[]`), and it holds here because every `NonEmptyList` has at least one item, a lemma stated in the `helpers` region and proved by unfolding `toList`. Nothing here says the addresses are distinct or reachable.
