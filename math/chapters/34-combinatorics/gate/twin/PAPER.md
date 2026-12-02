<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Gate 34 twin paper item: n + 1 numbers and n remainders

This part is graded by you, against "34-gate-twin paper rubric" in
`math/chapters/34-combinatorics/HINTS.md`. Write your answers in your own `NOTES.md` or on paper,
then open the rubric.

## 1. The proof in prose

The claim: among any `n + 1` natural numbers, with `n ≥ 1`, two different ones leave the same
remainder after division by `n`.

Write the proof in four to six sentences, for a reader who knows division with remainder and
nothing about Lean. Your proof must:

- name the pigeons, the holes and the map that sends a pigeon to its hole (lesson 34-03);
- say how many holes there are, and why every pigeon lands in one of them;
- say why "more pigeons than holes" forces two different pigeons into one hole;
- end with the two numbers and the remainder they share, in words.

## 2. Sharp or not

Show, with an example for `n = 4`, that `n` numbers are not always enough. Which theorem in
`CountingGateTwin.lean` says this for every `n`?

## 3. The edge cases

In two or three sentences: what does the claim say when `n = 1`? Why does `holds_family` require
`0 < n`, and what does `x % 0` mean on `ℕ` in Lean (look at the `Nat.mod_zero` card with
`#check` in your editor)?

## 4. What the theorem does not say

In one or two sentences: does `holds_family` tell you which two numbers share a remainder, or how
many pairs do? What would you need to state to get "at least two pairs"?
