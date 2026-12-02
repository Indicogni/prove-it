<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Review 36: model answer

**The flaw.** The teammate's `detector` sends every move to `1`: its `toFun` is `fun _ => 1`. That
is a homomorphism, the trivial one, so Lean accepts the definition, and both fields have short
proofs (`rfl`, and `1 = 1 * 1` read backwards). The theorem the pull request offers as "the key
property", `detector_rotation`, is true of this map too: it says what the detector does on the
three rotations and nothing about the three flips. A statement that the wrong function also
satisfies cannot tell the two apart.

**How the tool showed it.** `./prove check 36-review` stops at the acceptance check: Lean
underlines the `decide` in `detector_flip` and says that the proposition `detector (sr 0) = -1`
is false (the starter's report is in `generated/out/36-structures-and-blueprints/review/FlipSign.txt`
once `./prove dev facts --only 36` has run). The error is in course text below the pull request;
its cause is the definition above it. "No errors, no warnings, no `sorry`" in the description
was true of the teammate's file alone.

**The fix.** Send each kind of move to its value. Lesson 36-03 did this for the square; the
triangle's moves combine the same way (two flips make a rotation, a flip and a rotation make a
flip), so the same pattern is a homomorphism here, and `decide` confirms it:

```lean
def detector : DihedralGroup 3 →* ℤˣ :=
  { toFun := fun g =>
      match g with
      | r _ => 1
      | sr _ => -1
    map_one' := rfl
    map_mul' := by decide }
```

`map_one'` holds by `rfl`, since `1` in `DihedralGroup 3` is `r 0`. `map_mul'` is a statement about
every pair of the six moves, and `decide` checks them all. The fixed file is
`math/solutions/chapters/36-structures-and-blueprints/review/FlipSign.lean`; `detector_rotation`
and its proof are unchanged.

**The review comment (three sentences).**

> The pull request says `detector` sends flips to `-1`, but its `toFun` is `fun _ => 1`, the
> trivial homomorphism, so it sends every move to `1`. `./prove check 36-review` shows it at
> once: the acceptance check `detector (sr 0) = -1` fails, and Lean reports that the
> proposition is false, while `detector_rotation` still holds, because it is true of the trivial
> map too. Please send `r _` to `1` and `sr _` to `-1`, and state the flip half as a
> theorem next to `detector_rotation`, so that the two theorems together pin the detector down.

**Why the theorem did not help.** A theorem about a function checks only what it says, and
"rotations go to `1`" is true of the trivial map as well as of the detector the ticket asked for.
Adding "the flip `sr 0` goes to `-1`" separates them, and with the rotation half it fixes the value
of a homomorphism on every move: each flip `sr i` is `sr 0 * r i`, "first `r i`, then `sr 0`"
(Mathlib's `DihedralGroup.sr_mul_r`), so it must go to `-1 * 1 = -1`.
