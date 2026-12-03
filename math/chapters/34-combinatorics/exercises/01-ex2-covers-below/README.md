---
id: 34-01-ex2
tier: core
minutes: 10
lesson: 34-01
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Covers below

You write a statement, then prove locked theorems that test it on finite sets whose answer you already know.

**How this kind of item works.** You write a definition, and the file holds theorems about it that you prove. A theorem named `holds_…` says your definition accepts an object it should accept; one named `kills_…` says it rejects an object it should reject (`¬`, read "not"). A `…_family` theorem does the same for a whole family of objects at once, one for each `n`, so a definition that only lists the objects named in the file cannot pass. A definition that is always true cannot prove the `kills` theorems, and one that is always false cannot prove the `holds` theorems. If your definition says something other than what you meant, one of these theorems becomes false, and no proof of it exists.

1. Write `CoversBelow s n` (GAP `s1`): "the finite set `s` contains every natural number below `n`". There are two natural ways to say it: as a subset statement about `Finset.range n`, or with "for every `k` below `n`". Either passes. Your definition may use `Finset.range`, `⊆` (read "is a subset of", typed `\sub`), `∈` (read "is in", typed `\in`), `<` and logic; it may not name `s.card` or a list of numbers. To say "not in", write `x ∉ s` (typed `\notin`), the same statement as `¬ (x ∈ s)`.
2. Prove `holds_ref` and the two kills on concrete sets: `withFive` is `{0, 1, 2, 5}`, `fromOne` is `{1, 2, 3}` and `stopsEarly` is `{0, 1}`, each with `n = 3`. Unfold your definition (and the set's name, if you need to), then let `decide` check the finite case.
3. Prove `holds_family`, `holds_super` and `kills_family`: every `Finset.range n` covers below `n`, so does every longer `Finset.range (n + k)` (it also holds `n` itself and more, which `CoversBelow` does not mind), and no `Finset.range n` covers below `n + 1`. These are about every `n`, so `decide` cannot help. For the kill, assume the statement and compare two sizes.
4. Prove `necessary`: a set that covers below `n` has at least `n` elements. This is the size skill of the lesson: find a set of size `n` inside `s`.

The last theorem in the file, `necessary_witness`, is supplied: it applies `necessary` to `holds_ref`, which shows that the hypothesis of `necessary` can hold.

The file is `math/chapters/34-combinatorics/exercises/01-ex2-covers-below/BelowCover.lean`.

Done when: `./prove check 34-01-ex2` prints "goal met: pass".
