---
id: CP4-classify
tier: checkpoint
minutes: 15
lesson: 42-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Checkpoint 4: classify

Ten questions, mixed on purpose. Each asks you to name the kind of thing in front of you, not to prove it: which axioms a proof will rest on, whether a fact lives in a type or in a theorem beside it, whether a proof will survive a change to the library, and which tag of the taxonomy names a flaw. That naming is the first move of every review you will do, of a teammate's proof, of an assistant's, or of your own from last year.

Answer all ten on paper or in your own notes, without running Lean, then compare with `solutions/checkpoints/CP4-after-42/classify/ANSWERS.md`. For each miss, write down the lesson the answer file names. Words used below, from the lessons:

- the **standard axioms** are `propext`, `Classical.choice` and `Quot.sound` (lesson 41-03); `./prove axioms` lists the ones a proof rests on, and "none" is a possible answer.
- a design is **intrinsic** when a type carries a fact (a `Vec α n` carries its length, a structure can carry a proof as a field) and **extrinsic** when a theorem beside the definition states it (lesson 40-05).
- a **simp set** is the list of lemmas tagged `@[simp]` that a bare `simp` may use; a library can add or remove a tag in a new version (lessons 10-01 and 42-01).
- the **taxonomy** is the list of tags in `ai/TAXONOMY.md` (lesson 12-06): `sorry-hidden`, `axiom-smuggled`, `native-decide-trust`, `heartbeat-masking`, `statement-weakened`, `vacuous-hypotheses`, `spec-tautology`, `spec-incomplete`, `overclaimed-evidence` and others.

The product terms, for readers who have not met them: a **quota** is the amount of a resource an account may use, and **charging** it records use; a **share** is a part of a whole, here in percent; a **pull request** is a proposed change to shared code, which teammates review before it is merged; a **sorting** function puts a list in order.

---

**1.** Two proofs, each by `by_cases h : … ` and one `exact` per case. The first proves `n = 0 ∨ ¬ n = 0` for a natural number `n`. The second proves `p ∨ ¬ p` for an arbitrary proposition `p : Prop`. For each, which axioms will `./prove axioms` list?

**2.** Three proofs: `Nat.gcd 12 18 = 6` by `decide`; `a + 1 ≤ b` from `h : a < b` by `omega`; `n + 0 = n` by `rfl`. Which of the three rest on no axiom at all? Does any of them use `Classical.choice`?

**3.** Remainders on division by 3 are built as a quotient of `Nat` (lessons 41-00 and 32-05): two counts are related when they leave the same remainder. `rem` reads the remainder of a class through `Quotient.lift`. Which of these two facts needs `Quot.sound`: "the remainder of the class of `a` is `a % 3`", or "the class of `a + 3` equals the class of `a`"? Why that one?

**4.** A billing service stores a discount as a share in percent. Design A is a structure with the fields `val : Nat` and `le : val ≤ 100`. Design B stores any `Nat` and has a function `clampPercent n`, which returns `n` when it is at most 100 and 100 otherwise, with a theorem `clampPercent_le : clampPercent n ≤ 100`. Which design is intrinsic? A configuration file asks for a discount of 150: what happens in each design, and who has to deal with it? <!-- lint-allow: number reason=version names and the bound of a share, not counts -->

**5.** `Vec α n` is a list of length `n` with the length in its type, and `append` has the type `Vec α n → Vec α m → Vec α (m + n)`. Lean accepts one of these two as a statement and refuses the other before any proof is asked for: `Vec.nil.append xs = xs` and `xs.append Vec.nil = xs`, with `xs : Vec α n`. Which does it refuse, and why?

**6.** A quota library's version 1 tags `charge_charge : charge (charge u a) b = charge u (a + b)` with `@[simp]`. Version 2 keeps the lemma and drops the tag. Three proofs of `charge (charge u 1) 2 = charge u 3` passed against version 1: (a) `simp`, (b) `simp only [charge_charge]`, (c) `rw [charge_charge]`. Which still pass against version 2? <!-- lint-allow: number reason=version names and the bound of a share, not counts -->

**7.** A proof splits on an event with `cases e` and then closes the goals with three bullets, in the order Lean lists them. The library's next version adds a fourth kind of event, between the second and the third. Will the proof fail, and if it does, where will Lean say it failed? What would you write instead, so that the next version fails where the change is?

**8.** An assistant's message says "All theorems proved, kernel-checked." One of them ends with `by native_decide`. `./prove axioms` lists, for that theorem, a name that ends in `._native.native_decide.ax_1`. Which taxonomy tag?

**9.** A proof that took two minutes to check on an assistant's machine now passes in the pull request, which adds `set_option maxHeartbeats 0 in` above it and changes nothing else. Which taxonomy tag? What does the option do, and why is a slow proof a problem worth fixing rather than hiding?

**10.** An assistant was asked for a verified sorting function. Its contract says only that the output is in order: `∀ xs, Sorted (sort xs)`. The function and the proof are correct, and the axioms are the standard three. Which taxonomy tag names what is wrong, and which wrong function would meet that contract?
