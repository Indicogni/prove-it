<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 42-mx: why each proof has its shape

`map_toList_length` needs the length lemma, and the two versions of `VecLib` share no name for it:
version 1 calls it `toList_length`, version 2 `length_toList`, and version 2 keeps no alias. A
proof that names either fails against the other version. What both versions share is the
definition of `toList`, so the helper `length_of_toList` proves the fact again from it, by
induction on the vector. The theorem itself then needs nothing about `map`: the type of
`xs.map f` is `Vec β n`, so the helper applies to it as it stands (lesson 40-01). The helper
duplicates a library lemma on purpose; once every client is on version 2, it can be replaced by
`Vec.length_toList`.

`toList_map_map` needs the `map` lemma twice. Version 2 keeps its name and drops its `@[simp]`
tag, so a bare `simp` that relied on the tag fails against version 2, while
`rw [Vec.toList_map, Vec.toList_map]` names the lemma and passes against both.

Declaring the missing lemma as an `axiom` makes the old name exist in both versions, and the axiom
check refuses it: an axiom is accepted without proof, and only `propext`, `Quot.sound` and
`Classical.choice` are allowed (lesson 41-03).
