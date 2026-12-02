<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 21-04-st · Model answer

`omega` reads the goal and the hypotheses in the context, and adds the bounds that `Subtype` and `Fin` values carry; it never reads the proof field of a structure you define yourself, such as `Split`. Without `have`, the only number it sees is `s.canary`, printed `↑s.canary` because `omega` works over the integers and casts each natural number there. Knowing only that this number is at least zero, it reports a counterexample of 10001 or more. `have := s.total` adds `this : s.stable + s.canary = 10000`, the proof stored in the field `total`, and the bound becomes linear arithmetic. `canary_eq` needs the same step: with the sum in the context, `s.canary = 10000 - s.stable` is linear too.
