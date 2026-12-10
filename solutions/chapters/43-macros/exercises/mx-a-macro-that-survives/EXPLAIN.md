<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 43-mx: why the tactic has its shape

`len_close` has two steps. `simp only [List.length_append, List.length_cons, List.length_nil]`
rewrites the length of every list built with `++`, `::` and `[]` into the lengths of the lists it
was built from, plus numerals. Then `omega` treats each remaining `xs.length` as an unknown natural number and closes the linear
arithmetic, using hypotheses such as `h : xs.length = 3`. `simp?` on the three theorems
(lesson 42-01) prints the lemmas `simp` used, among them these three; the others it prints are
not about lengths and are not needed once `omega` does the arithmetic. `List.length_append` is
from lesson 07-05, the other two from 10-01.

The body names its lemmas, so it depends on their statements, not on which lemmas are tagged
`@[simp]`. A bare `simp` in the body would work today and is refused here: the next version of a
library may untag a lemma, and then every proof that calls the tactic breaks at once, far from
the tactic. A macro spreads its body's dependencies to every caller, which is why its body
deserves the care of a library lemma.

The two steps are joined by `<;>`, not `;`. On a goal like `(a :: b :: xs).length = xs.length + 2`
the rewriting step closes the goal itself, and `;` would then run `omega` with no goal, which is
an error. `<;>` runs `omega` on every goal the first step leaves, and on
none when it leaves none (lesson 10-04).
