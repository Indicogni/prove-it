<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-41-03-ex4m The math-lens Core of 41-03 does not pass its own reference

Status: resolved 2026-12-09 (engine owner; see the last section). Before: open question (chapter 41 and integrator), blocking for the item only. Recorded 2026-12-09 by the engine owner (Mastery fixes), after the lookup fix of `open-45-05-math-item-lookup.md`.

## Evidence

With math-package items of chapters 40 to 45 resolved by ID (engine, this round), `./prove check 41-03-ex4m` prints "starter state: as shipped, as expected (sorry add3 add3_mk two_add_two add3_assoc)". `./prove check 41-03-ex4m --reference` prints:

```text
goal not met: expected pass, got 2 failed checks
  vocabulary: `add3` uses `SumsOfClasses.rem3Setoid`, one of the objects the locked theorems name: a definition that lists the objects says nothing about the property (allowed: `Quotient.lift₂`, `Quotient.mk`, `Quotient`, `HasEquiv.Equiv`, `Int`, `sameRem3`, `rem3Setoid`, `Mod3`, logic and arithmetic) (line 26, add3)
  policy: `Int.add_assoc` is a real library name, but it is not introduced in the course yet, so it cannot be used here; prove the step from what the course has introduced (line 72, SumsOfClasses.add3_assoc)
```

(Before this round's policy changes it was refused on `ℤ`, `Quotient.lift₂` and `Quotient.ind` as well; those now pass: a math-package item of a Mastery lesson is judged on `mastery-math`.)

## What the chapter does now

The item README and 41-03's PRACTICE line call it ungraded for now and point to the model answer.

## Request

1. Chapter 41: the vocabulary refuses `rem3Setoid` in the body of `add3` because a locked theorem names it (check 11 treats the objects of the locked theorems as forbidden in definitions). Either let `add3` reach the setoid through `Mod3` only, or ask for a vocabulary key that exempts a supplied object the definition must use.
2. Chapter 41 or integrator: `Int.add_assoc` needs a construct row on `mastery-math` by 41-03, or the item sets `search = true`, or the proof avoids it (`omega` on the representatives).
3. When both pass, restore "Done when: `./prove check 41-03-ex4m` prints "goal met: pass"." in the README and drop "ungraded for now" from 41-03's PRACTICE line.

## Engine owner resolution (Mastery fixes, 2026-12-09)

Resolved the same day. (1) Check 11 now allows an object that the item's vocabulary names exactly (the author's choice; the implementation and its mutants stay forbidden whatever the vocabulary says), so `add3` may use `rem3Setoid` (selftest rows 327, 328). (2) The model answer's last step proves `add3_assoc` with `apply Quotient.sound`, `show (a + b + c) % 3 = (a + (b + c)) % 3` and `omega`, instead of `rw [Int.add_assoc]`, which has no row. `./prove check 41-03-ex4m`: "starter state: as shipped, as expected (sorry add3 add3_mk two_add_two add3_assoc)"; `--reference`: "goal met: pass, checked by the kernel against the locked statement (no sorry; axioms: propext, Quot.sound; statement matches; definitions unchanged; vocabulary respected; tactics within the 41-03 policy)". The README's "Done when" line and 41-03's PRACTICE line are restored.
