---
id: 32-03-ex1
tier: warm-up
minutes: 6
lesson: 32-03
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Image of an intersection

The file has two worked proofs and two GAPs. The first GAP asks for the moves of the worked proof above it, on a changed statement; the second combines what both worked proofs show.

1. `image_inter_sub`: the image of `s ∩ t` lies in the image of `s` and in the image of `t`. The worked `image_sub_image_union` takes a point of an image apart with `rintro y ⟨x, hx, rfl⟩`. Here `hx` would say `x ∈ s ∩ t`, an "and", so split it inside the same pattern. The goal is then an intersection: build one membership for each side.
2. `sub_preimage_image`: every point of `s` lies in the preimage of the image of `s`. The worked `preimage_union_eq` shows that a membership in a preimage is the same statement as a membership of the value: `x ∈ f ⁻¹' u` is `f x ∈ u`. So here the goal for a point `x` of `s` is `f x ∈ f '' s`, which you build as the worked `image_sub_image_union` builds its image membership.

`aesop`, `tauto`, `simp` and the search tactics are turned off: the point is the chase. The library's own names for these facts are not introduced in the course, so the policy check refuses them.

Repo path: `math/chapters/32-sets-and-functions/exercises/03-ex1-image-of-an-intersection/ImageInter.lean`

Done when: `./prove check 32-03-ex1` prints "goal met: pass".
