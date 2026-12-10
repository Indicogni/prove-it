<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 40-05-ex3 · Model answer

`reverse_snoc` is an induction on `xs`: the empty case computes on both sides; in the step, opening `snoc` and `reverse` turns the left side into the reverse of `ys.snoc a` with `b` at the end, and the induction hypothesis rewrites that reverse. `reverse_reverse` is an induction too, whose step opens `reverse` once, uses `reverse_snoc` to pull the first value to the front, and closes with the induction hypothesis. Both statements are well typed with no cast because `snoc` builds exactly the length `n + 1` it promises. Nothing here says how long `reverse` takes: built from `snoc`, it walks the vector once per value.
