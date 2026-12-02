<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 05-02-ex2m · model answer

I proved that if one of two positive natural numbers divides the other, then one is at most the other, in the same direction. In the case `a ∣ b`, `Nat.le_of_dvd` with `0 < b` gives `a ≤ b`, so I chose the left side; in the case `b ∣ a`, it gives `b ≤ a` with `0 < a`, so I chose the right side. The choices matter: with `a = 2` and `b = 6`, the first case holds and `6 ≤ 2` is false, so choosing the right side there would be a dead end. Dropping `hb` breaks the first case (every number divides 0, and 2 is not at most 0) and dropping `ha` breaks the second. The theorem says nothing about two numbers neither of which divides the other, such as 2 and 3.
