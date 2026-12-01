---
id: 01-06-ex1
tier: warm-up
minutes: 5
lesson: 01-06
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Names in place

Two functions in the file are called `fee`. The clinic's lives in the namespace `Billing` inside the namespace `Clinic`: `Clinic.Billing.fee`, 40 per visit. The vet's lives in a namespace `Vet` that has its own `Clinic.Billing`: `Vet.Clinic.Billing.fee`, 25 per visit. And the whole file sits inside its own namespace, `NamesInPlace`. Three definitions below them each stand for the clinic's fee function, written from a different place in the file. Each place allows a different name, and your answer in each is the name alone.

1. **g1**, `billInside`: the clinic's fee, named inside `namespace Clinic … end Clinic`.
2. **g2**, `billOpened`: the clinic's fee, named right after the line `open Clinic.Billing in`.
3. **g3**, `billFromVet`: the clinic's fee, not the vet's, named inside `namespace Vet … end Vet`. Before you write it, predict what `Clinic.Billing.fee` finds there, using the order in which lesson 01-06 says Lean searches.
4. In each GAP, replace `sorry` with a name for the function, and delete the `-- GAP` marker at the end of that line. Leave the lines that start with `-- >>>` and `-- <<<` as they are. Only the GAP regions are yours; `./prove check` refuses an edit anywhere else.
5. Each definition's type, `Nat → Nat`, says that it is a function, so a name of the function is the whole answer: no argument after it. The check refuses `fun`, arithmetic and arguments, so that only a name can pass.
6. Use the shortest name that Lean resolves to the clinic's `fee` in each place. A longer name that reaches the same function also passes, but the point of the exercise is to know which prefix each place lets you drop, and where a familiar name finds the wrong function.
7. Run the check below. To experiment without the check, use the browser version (the live link in the lesson's PRACTICE section).

What the hidden checks evaluate: each of your three functions is compared with the clinic's fee, written by its full name, at two numbers of visits. The vet's fee gives other values there, so a name that finds the vet's fails.

Repo path: `chapters/01-values-types-functions/exercises/06-ex1-names-in-place/NamesInPlace.lean`

Done when: `./prove check 01-06-ex1` prints "goal met: pass".
