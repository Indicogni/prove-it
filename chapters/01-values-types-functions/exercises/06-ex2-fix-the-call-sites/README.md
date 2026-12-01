---
id: 01-06-ex2
tier: core
minutes: 8
lesson: 01-06
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Fix the call sites

The file defines a shop (`Shop.withTax` adds the shop's tax), a library (`Library.withTax` adds no tax, only a handling charge of 2), a wallet (`Wallet.add`, which is `protected`) and a section `Pricing` whose `variable (rate : Nat)` is used by `withDiscount`, which takes `rate` percent off a price. Below them, one line opens all three namespaces: `open Shop Library Wallet`. A teammate wrote four definitions under that line. Each is meant to be one of the functions above, and none of them compiled.

| GAP | Definition | The function it should be | The teammate wrote |
|---|---|---|---|
| g1 | `bookPrice : Nat → Nat` | the library's price rule | `withTax` |
| g2 | `shopPrice : Nat → Nat` | the shop's tax rule | `withTax` |
| g3 | `walletAdd : Nat → Nat → Nat` | the wallet's `add` | `add` |
| g4 | `salePrice : Nat → Nat` | `withDiscount` with a 10 percent rate, waiting for the price | `withDiscount` |

1. For each GAP, first type the teammate's name in place of `sorry` and run the check. Read Lean's error, and say in one sentence why the name fails. The lesson's REASON names the rule behind each one.
2. Then write a name that Lean accepts and that means the function the table asks for; for g4, the name followed by the one argument that fills the rate. Delete the `-- GAP` marker at the end of the line. Leave the lines that start with `-- >>>` and `-- <<<` as they are.
3. Each answer is a function, so it takes no price, balance or amount of its own. The check refuses `fun` and arithmetic, so that only names can pass.
4. Do not move or delete the `open` line: it is outside the GAPs, and only the GAP regions are yours.
5. Run the check below. To experiment without the check, use the browser version (the live link in the lesson's PRACTICE section).

What the hidden checks evaluate: each of your four functions is compared with the intended one, written by its full name, at two inputs: the library's rule and the shop's rule at two prices, the wallet's `add` at two balances and amounts, and `withDiscount` with a rate of 10 at two prices. A discount never raises a price, so no rate given to `withDiscount` can pass for the shop's rule or the library's.

Repo path: `chapters/01-values-types-functions/exercises/06-ex2-fix-the-call-sites/CallSites.lean`

Done when: `./prove check 01-06-ex2` prints "goal met: pass".
