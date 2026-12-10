---
id: 24-03-ex2
tier: core
minutes: 8
lesson: 24-03
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# State what a take function returns

A stream decoder reads each payload with a **take function**: given a count `n` and some bytes, it answers `some (chunk, rest)` or `none`. Every decoder proof in this chapter leans on what such an answer promises. Write that promise as a statement, `Sound take`, then prove it for `takePayload`, the service's reader: it refuses a count of 256 or more before reading anything, and otherwise reads with `takeExact`. The lab's `takeExact_sound` is supplied and proved.

1. In GAP `s1`, write `Sound take`. The check tries your statement on sample inputs, one pair at a time, so it must speak about one pair `c` of a count and a byte string: start it with `∀ c : Nat × List UInt8,` and use `c.1` for the count and `c.2` for the bytes (a `UInt8` is one byte, a number from 0 to 255, as in lesson 23-01). To speak about every answer, use `∈` on an `Option` (24-03 REASON). Then say what `r.1`, the chunk, and `r.2`, the rest, must be. The statement must hold for every count and every byte string: the check refuses one that covers only the samples. That check compares the shape `A ∧ B`, a fact about the chunk's length and a fact about the chunk followed by the rest, in either order, each equation either way round; extra conjuncts are fine.
2. If you want a lemma of your own, put it in the `helpers` region; it may speak about `List UInt8`, or about lists of any type `α`, as `takeExact_sound` does. In GAP `g1`, prove `sound_takePayload : Sound takePayload`. Open `takePayload` in the answer hypothesis and split on its guard; one case is the supplied lemma, the other cannot happen.
3. Run `./prove check 24-03-ex2`. A wrong take function your statement still accepts is named in a teammate's words; say more about the answer and run the check again.

Your statement may use `List.length`, `++`, pairs with `.1` and `.2`, `∈`, and logic and arithmetic. It may not use `takeExact` or `takePayload`: a statement that names the function it judges says nothing about it. The check refuses `fun_induction`, `grind` and `simp_all` in this item.

File: `chapters/24-round-trips/exercises/03-ex2-state-what-take-exact-returns/TakeSound.lean`

Done when: `./prove check 24-03-ex2` prints "goal met: pass".
