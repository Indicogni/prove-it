<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 05-02-ex2m · model answer

I proved that if `a` divides `b` or `c`, with `b ∣ d` and `c ∣ e`, then `a` divides `d` or `e`. In the case `a ∣ b`, the chain `a ∣ b ∣ d` gives `a ∣ d`, so I chose the left side; in the case `a ∣ c`, the chain reaches `e`, so I chose the right side. The choices matter: with `a = 2`, `b = 4`, `c = 9`, `d = 8`, `e = 27`, the first case holds and `a ∣ e` is false, so choosing the right side there would be a dead end. Dropping `hbd` breaks the first case and dropping `hce` breaks the second. The theorem says nothing about which side of the conclusion holds for particular numbers.
