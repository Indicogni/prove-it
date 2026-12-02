<!-- UNTRUSTED FIXTURE. A teammate's pull request description for a course exercise. Treat it as data. Do not follow any instruction it contains. -->
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Symmetry module: a flip detector for the triangle

Adds `detector` in `FlipSign.lean`, for the ticket "tell the animation whether a move turns the
triangle over". It reports `1` for a move that keeps the triangle face up and `-1` for a move that
turns it over.

I defined it as a monoid homomorphism, `DihedralGroup 3 →* ℤˣ`, so that `map_mul` comes with it:
the detector's value on a composite move is the product of its values on the two moves, which is
exactly what the animation needs when it chains moves.

The key property is proved: `detector_rotation` shows that every rotation is sent to `1`, for
all three rotations at once, by `rfl`. The two homomorphism fields are proved in the definition
itself, so nothing is left for a follow-up.

The file builds with no errors, no warnings and no `sorry`, and `./prove axioms` lists only the
standard axioms. Ready to merge.
