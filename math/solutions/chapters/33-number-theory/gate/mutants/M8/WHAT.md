<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
Defines "no common factor" as "the gcd is 1, and the first number is not the larger one, unless the second is 0 or 1": `Nat.gcd a b = 1 ∧ (a ≤ b ∨ b ≤ 1)`. Every pair the file proved coprime before fixer round 2 had its smaller number first or a second number at most 1, so this definition, which cares about order, passed (a reviewer reproduced it). `holds_ref` now puts the larger number first, `NoCommonFactor 15 8`, and is false for this definition, so it is left with `sorry`; every other theorem is proved.

lesson: 33-02
