<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 41-03-ex2m · Model answer

The two predicates are equal as functions from `Nat` to `Prop`. `funext n` reduces the claim to one number, where it is an equation between two propositions; `apply propext` turns that into "each implies the other". From remainder 0, `n / 2` is a witness, and `omega` proves `n = 2 * (n / 2)` from `n % 2 = 0`; from `n = 2 * k`, `omega` computes the remainder. So the two definitions describe one set, and `transport_even` moves any statement `P` about the first to the second by a rewrite. The footprint is `propext` and `Quot.sound`: both extensionality principles, no choice. Nothing here is about Mathlib's `Even`, or about any modulus other than 2.
