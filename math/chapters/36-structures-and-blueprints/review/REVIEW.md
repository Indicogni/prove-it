<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
This file is task text written by the course, not a fixture. `PR.md` and the teammate's file are the fixture.

# Review 36: a flip detector for the triangle

A teammate opened a pull request for the team's symmetry module: `detector`, a homomorphism from
the six symmetries of an equilateral triangle to `1` and `-1`, and one theorem about it, `detector_rotation`.
Read `PR.md` for their description. The ticket asked for `1` on every move that keeps the triangle
face up and `-1` on every move that turns it over. Below the pull request, `FlipSign.lean` holds
the ticket's acceptance check, `detector_flip`; it is course text, outside your region. Review
the change the way you would review any proof: let a tool find the problem before you read
closely.

1. Run the check and read the whole report:

   ```
   ./prove check 36-review
   ```

   Which line does Lean underline, and what does it say about the proposition there? The error
   is in the acceptance check, not in the teammate's lines. Where is the cause?

2. Read the teammate's definition field by field. What does `toFun` send each of the six moves
   to? Then read `detector_rotation` again: is it true of the teammate's detector, and would it
   be true of the detector the ticket asked for? What does that say about how much the theorem
   pins down?

3. Fix it inside region `s1`: write a detector that sends every rotation `r i` to `1` and every
   flip `sr i` to `-1`, with proofs of its two fields. The fields are the work: Lean accepts the
   map only with a proof that it respects every product, on the triangle's moves this time: check
   that the reason the square's flip detector worked (lesson 36-03) still holds here. The proof
   of `detector_rotation` and the
   acceptance check stay as they are, outside the region, and must still go through. Delete the
   `-- GAP` marker when you are done.

4. Write a review comment of three sentences for the teammate: what the pull request claims, which
   output showed that the claim does not hold, and what a theorem about the detector should say
   so that the next mistake of this kind cannot pass. Put it in
   `math/chapters/36-structures-and-blueprints/NOTES.md` (written by `./prove notes 36`) under
   "36-review".

Readings: `DihedralGroup 3` is the triangle's six moves: three rotations and three flips, built
as lesson 36-00 built the square's eight. `r i` is the rotation by `i` thirds of a turn and `sr i`
a flip, with `i` in `ZMod 3`; `ℤˣ`, read
"the units of ℤ", is the group `{1, -1}` under multiplication (typed `\^x`); `G →* H` is "monoid
homomorphism from `G` to `H`" (lesson 36-03).

Done when: `./prove check 36-review` prints "goal met: pass". Then compare your comment with
`math/solutions/chapters/36-structures-and-blueprints/review/REVIEW-ANSWER.md`.
