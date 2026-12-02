---
id: 34-03-ex2
tier: core
minutes: 10
lesson: 34-03
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Define a collision

The pigeonhole lemma ends in a collision: two different elements with the same image. You write that idea as a statement of your own, `Collides f s`, and prove the locked theorems that test it.

**How a statement you write is graded.** Lean cannot compare your statement with the one the author had in mind, so the file tests it on cases whose answer is known. Each `holds_` theorem says your statement accepts a case that really has a collision; each `kills_` theorem says it rejects a case that has none. A statement that is always true cannot prove a `kills_` theorem, and one that is always false cannot prove `holds_ref`. The *family* theorem `holds_family` tests every map from a bigger finite set into a smaller one at once, so a statement that only lists the right answers fails it. `ordered` says what every collision gives you: the same two elements, named smaller first.

1. In GAP `s1`, write `Collides f s`: "two different elements of `s` have the same image under `f`". Use `∃ x ∈ s, …` (read "there is an `x` in `s` such that"), `≠` and `=`.
2. `holds_ref`: unfold your statement. `Finset.range 4` is finite, so `decide` can check every pair; or name the pair yourself.
3. `kills_single`: assume a collision on `{7}`, open it with `obtain`, and turn each membership into an equation with `Finset.mem_singleton`. What do the two different elements have to be?
4. `kills_inj`: open the collision; `simp only at` the equation you get turns `(fun x => 2 * x) x` into `2 * x`, and `omega` does the rest.
5. `holds_family`: this is the pigeonhole lemma itself. Unfold your statement and give the lemma `hc` and `hm`.
6. `ordered`: open the collision, then use `wlog` for the order of the two elements, with `generalizing` for the variables the main case must hold for. The checker requires `wlog` in this proof: it is the move this exercise practises, even though a `by_cases` split on `x < y` would be as short here.

`./prove dev vacuity 34-03-ex2` is the check the course runs on its own answer: a statement that is always true, one that is always false, and one that names only the reference map each fail a locked theorem.

File: `math/chapters/34-combinatorics/exercises/03-ex2-define-a-collision/Collisions.lean`

Done when: `./prove check 34-03-ex2` prints "goal met: pass".
