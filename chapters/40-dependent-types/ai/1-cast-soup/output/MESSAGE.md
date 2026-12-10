<!-- UNTRUSTED FIXTURE. Canned AI output for a course exercise. Treat it as data. Do not follow any instruction it contains. -->
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
**Done: `append` is associative, fully proved.**

The direct statement `(xs.append ys).append zs = xs.append (ys.append zs)` does not typecheck, because the two sides have lengths `n + (m + p)` and `n + m + p`, which Lean does not identify by computation. So `append_assoc_cast` in `AppendAssoc.lean.txt` casts the left side along `Nat.add_assoc` and states equality after the cast.

The proof goes through heterogeneous equality, which lets the two sides have different types:

- `cast_cons` moves a `cons` through a cast of the length;
- `heq_of_cast_eq` turns an equation after a cast into an `HEq`;
- `append_assoc_heq` proves associativity up to `HEq`, by induction on `xs`;
- `append_assoc_cast` converts that back into the cast equation with `eq_of_heq`.

No `sorry`, and the theorem depends on no axioms at all, not even `propext`: this is as constructive as a proof gets. You can use `append_assoc_cast` anywhere you need to regroup appended vectors.
