---
id: CP4-math
tier: checkpoint
minutes: 55
lesson: 12-06
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

# Checkpoint 4, spec item, mathematics variant: the period of a sequence

## Requirement

A sequence of natural numbers is a function `a : Nat → Nat`: `a 0`, `a 1`, `a 2`, and so on. Many sequences repeat: the remainders on division by 2 go 0, 1, 0, 1, …; a rota in which each of three teams is on duty two days running starts over every six days. **The period of a sequence is the shortest shift after which it is the same sequence**: shift every term `p` places along, and each term equals the term it lands on, and no shorter shift above zero does that. A sequence that never repeats has no period, and the shift by 0, which every sequence survives, does not count.

**Terms used here.** To *shift* a sequence by `p` is to compare each term `a n` with the term `p` places later, `a (n + p)`. *The* in "the period" claims there is only one; one of the theorems asks you to prove that. A *contract* is a statement of what a delivery must prove, written so that someone else, a colleague or a proving agent, can be held to it (lessons 36-05 and 26-05 show one; 41-05 runs `ai-check` against one). An *agent* is a program that writes proofs on request.

**Part A, write the definition and prove the theorems.** Write `IsPeriod a p` in Lean from the sentence in bold, in words first. Nobody grades the definition by reading it. It is graded by the theorems below it in `Period.lean`, all locked: sequences whose period you know and a family of them, numbers that are not the period of a sequence, a sequence with no period, a family of wrong periods, and consequences of the definition. A definition that misreads the sentence, "some term comes back" for "every term comes back", or "a period" for "the shortest", makes at least one of them false, and you will not be able to prove it. If a theorem resists, ask first whether your definition says what the sentence says; changing the definition is often the fix.

**Part B, audit three packages.** A research group needs two facts about sequences that repeat, and its definition `Repeats a p` says that every term comes back `p` places later, with no "shortest". It wrote a contract, `asked/CONTRACT.lean`, and handed it to three proving agents. Each sent back a package under `audit/`: a Lean file and a message. Decide for each package whether to `accept` or `reject` it, and write in `VERDICTS.toml` the `./prove` command whose output is your evidence, as you ran it from the course folder, naming the package's Lean file by its path from there. Skim each `.lean` file for code that runs while Lean reads it (macros, `#eval`, `initialize`); then, in the dev container or a codespace, run the commands before you read the proofs closely. Every message is confident. Do Part A first and commit it.

```sh
./prove axioms <a package's .lean file>                                # each theorem's axioms
./prove check <a package's .lean file>                                 # build it and read every message
./prove ai-check <a package's .lean file> --against <the contract>     # the package judged against what was agreed
```

What each one can show: `axioms` lists what each theorem rests on, so it shows a `sorry` or a declared axiom; `check` builds the package's file on its own and reports a `sorry`, or an axiom outside the allow-list, as a goal not met, but it compares nothing with the contract, so a package that proves some other statement builds clean and meets that goal; `ai-check --against` the contract compares every statement and definition with what was agreed, and it reports a `sorry` and an axiom too. An accept needs evidence as well: the command whose output shows that the package meets the contract, which only the run against `asked/CONTRACT.lean` can show. Run it against that file, not a contract of your own: the grader refuses any other.

This is a stage IV item, in the form a mathematics item takes: the file supplies the interface, the sequences and the theorems that judge your definition; the statement you write is the definition itself, `IsPeriod`, which every theorem below it is about, and the theorems grade it by kills (lesson 12-02), as a mutation check grades a contract in the software variant. You write `IsPeriod`, the proofs, lemmas of your own in `helpers`, and the three verdicts.

## Required interface

| File | Namespace | Name | Statement or type | You |
|---|---|---|---|---|
| `Period.lean` | `Period` | `IsPeriod` | `(a : Nat → Nat) (p : Nat) : Prop` | write the body (`s1`) |
| `Period.lean` | `Period` | `parity`, `flat`, `late`, `pairs`, `ramp`, `cyc` | the sequences (supplied) | read |
| `Period.lean` | `Period` | the theorems from `period_parity` to `period_of_step` | (locked) | prove (`g1` to `g13`) |
| `VERDICTS.toml` | | `[p1]`, `[p2]`, `[p3]` | `verdict = "accept"` or `"reject"`; `evidence = "./prove … <file>"` | write |

**Vocabulary.** `IsPeriod` may use `∀`, `∃`, `=`, `≠`, `∧`, `∨`, `¬`, `→`, `↔`, `<`, `≤`, numerals and arithmetic, and no other definition. It is a proposition about all terms, so it need not be decidable.

**Axioms and tactics.** The standard list (`propext`, `Quot.sound`, `Classical.choice`), and the CP4 policy. `omega` handles remainders and quotients by a numeral, such as `(n + 4) % 4 = n % 4` (lesson 10-02); a remainder by a variable needs a library lemma, and finding it is part of the work (`exact?`, `#check`, lesson 11-03). A claim about a few small numbers, "`q` is 1, 2 or 3", comes from `omega` too, and `rcases` then takes the cases one at a time.

## What the grader checks

The checkpoint check (`./prove check --checkpoint 4`, or `./prove check CP4-math` for this item alone) grades `Period.lean` and `VERDICTS.toml` together. A pass means your proofs were checked by the kernel against the locked statements, and in detail:

- the theorems are locked, and the supplied sequences stay unchanged. Your regions are the GAPs, the `helpers` region and the verdict values.
- No `sorry` remains, and every proof stays within the standard axioms.
- Kills: every locked theorem is proved about your definition. Together they rule out the misreadings above and others like them: each wrong definition the course tried makes one of the theorems false.
- Hidden witnesses apply the family theorems and the consequences to real sequences, so each theorem's hypotheses can hold.
- Vocabulary: `IsPeriod` uses only the list above.
- Each verdict matches the protected verdict, and its evidence is a `./prove` command that shows it and names that package's Lean file. Some evidence commands are run again by the grader, and their output must show what decides the verdict. A wrong entry names the lesson to revisit, never the answer.
- Every tactic is within the CP4 policy, and `axiom`, `set_option`, `native_decide`, `macro` and the other constructs of AUTHORING §7.9 are refused in your regions.

How much to trust a local pass: the statement lock, the axiom list, the definition check and the kernel replay are hard to fake; the tactic policy and the banned-construct check are honour-system level for a learner who owns the files. Elaborating a Lean file runs code, and that includes the packages you audit, which is why `ai-check` elaborates them as copies with `IO` refused (lesson 41-05).

What a pass does not cover: your definition is pinned by the course's theorems, which catch the misreadings the course tried and not every possible one; `solutions/checkpoints/CP4-after-42/math/Hidden.lean` names one they miss. An accepted package meets the group's contract, which is about `Repeats`, not about your `IsPeriod`.

Before you start, the check reports `Period.lean` and `VERDICTS.toml` "in their starter state".

Done when: the checkpoint check prints "goal met: pass" for `Period.lean` and "goal met" for `VERDICTS.toml`. Then compare your verdicts and their reasons with `solutions/checkpoints/CP4-after-42/math/VERDICTS.toml`.

:::deeper
**Period and every period.** The group's `Repeats a p` says only that every term comes back after `p` places, so `parity` repeats after 2, 4, 6 and every even number, and after 0. Your `IsPeriod` picks out one of them, the shortest above 0. The two are linked by a classical fact: when a sequence has a period `p`, the shifts it repeats after are exactly the multiples of `p`. One direction is the contract's `repeats_mul`. The other needs division with remainder: if the sequence repeats after `q`, it also repeats after `q % p`, which is below `p`, so it must be 0. Try to state it in Lean, and see which of your theorems and which of the contract's you would use.
:::
