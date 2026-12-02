---
id: 32-03-ex3
tier: stretch
minutes: 10
lesson: 32-03
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Image of a preimage

Go back along `f` with the preimage, then forward with the image. Where do you land?

```lean
theorem image_preimage_of_surjective {α β : Type*} (f : α → β) (hf : Function.Surjective f)
    (t : Set β) : f '' (f ⁻¹' t) = t := by
```

1. Compare the two sets at one point `y`, and prove both directions.
2. One direction holds for every map `f`. Find out which one, and read what the image's membership hands you.
3. The other direction needs `hf`: a point `y` of `t` must be `f x` for some `x` before it can be in an image.

The theorem `image_preimage_witness` below the GAP applies yours to the identity map on `ℕ`, which is surjective. It shows that the hypothesis can hold; it is supplied, and you do not change it.

`aesop`, `tauto`, `simp` and the search tactics are turned off, and the library's own name for this fact is not introduced in the course.

Repo path: `math/chapters/32-sets-and-functions/exercises/03-ex3-image-of-a-preimage/ImagePreimage.lean`

Done when: `./prove check 32-03-ex3` prints "goal met: pass".
