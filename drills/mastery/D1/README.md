---
id: D1
tier: drill
covers: [06-04, 08-04, 08-05, 09-02, 10-02, 12-02, 12-04, 12-06, 32-01, 32-02, 34-03, 42-02]
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

# Mastery drill D1: a rule and what it catches

A mastery drill is two hours on a blank page, in a domain no lesson has used, graded like a gate. It tests fluency, not a chapter: the skills come from the spine and your branch, and from the Mastery chapters only the habit of 42-02, proving a definition's laws as lemmas and then using them by name. Take it any time after CP4, before or after the Mastery capstones. Nothing tells you which chapter a step comes from, and no worked example is a few lines up the page. What you practise is the whole loop on your own: read a requirement in prose, turn it into a definition (and, in the software variant, the statement a function must meet), and prove what the requirement claims.

D1 has two variants. Take the one for your path; you may take the other one too, on another day.

| Variant | Folder | Domain | What you write |
|---|---|---|---|
| software | `drills/mastery/D1/software/` | card numbers and their check digit (the Luhn rule) | a weighted sum from prose; the statement a check-digit function must meet; proofs that the rule catches every changed digit and almost every swap of two neighbours |
| math | `math/drills/mastery/D1/math/` | sum-free sets of natural numbers | the definition from prose, pinned by the theorems; proofs about sets that are and are not sum-free; the smallest case of Schur's theorem |

Each variant has a twin in its `twin/` folder, the same task in another domain: barcodes on shelf labels (software) and product-free sets (math). Take the primary first. If it does not pass, retake on the twin after at least a day.

**Who finds this drill hard, and why.**

- **If you program:** the software variant's swap theorem. The proof has to work wherever the pair sits in the number, so the position's parity has to appear in a statement you prove by induction. In the math variant, the definition is the hard part: one word of the prose, "equal or not", decides two of the theorems.
- **If you write proofs:** the software variant's `spec`. It is a statement about every function, and the grader runs it against wrong functions. Write what a correct check digit must satisfy, not a formula for it. In the math variant, the ten-line case analysis of `schur_five` is ordinary mathematics; the work is to make each case short in Lean.
- **If you are learning on your own:** plan before you type. Write, in comments or on paper, the lemmas you will need, then prove them one at a time with `sorry` holding the others.

## Rules

- **Time.** Two hours. Start the clock with `./prove check --drill 1 --start` and stop after two hours, wherever you are. The command records the start time in `.prove-out/progress.json` for your own timing; nothing is graded on time, and nobody else sees it. Grading may come after the two hours: run the checks, and record how far you got inside the time.
- **No AI.** No assistant, chat or agent, for the definitions, the statements, the proofs or the reading of errors. If an AI writes your statements, the only thing you have practised is reading Lean's output.
- **No hint files and no solutions.** A drill has no `HINTS.md` on purpose. `solutions/` stays closed until you have passed. Lessons, `CONCEPTS.md`, the library's documentation and `#check` are allowed: that is how you would work on a real project.
- **Commit before you check.** Before your first graded check, commit your work (`git add -A && git commit -m "D1 first attempt"`), so your first attempt is on record for you.
- **Tactic policy.** Everything the Mastery path for your variant has introduced: the software variant is judged on the Mastery software path, the math variant on the Mastery math path, and a pass says "tactics within the drills policy". Library lemmas are allowed by name; finding them is part of the drill.
- **Do not edit the checks.** `check.toml` and anything under `solutions/` belong to the course. Your regions are the GAPs and the `helpers` region.

## How to check

```sh
./prove check --drill 1 --start   # record your start time (optional)
./prove check --drill 1           # every variant in this drill, then the drill's verdict
./prove check --drill 1 --twin    # the same, with the twins in place of the primaries
./prove check D1-software         # one variant on its own (D1-math, D1-software-twin, D1-math-twin)
```

Before you start, each variant reports "in its starter state" and the drill "not passed yet". The drill is passed when one variant passes, primary or twin. For each variant, a pass means:

- your proofs were checked by the kernel against the locked statements, no `sorry` remains, and every proof stays within the standard axioms (`propext`, `Quot.sound`, `Classical.choice`);
- the supplied definitions are unchanged, and your definitions and statements use only the vocabulary the variant's README lists;
- hidden checks pass: your definition computes the values the course expects (software) and the course's witnesses show that no theorem holds only because its hypotheses can never be met;
- software: your `spec` is false for every wrong check-digit function the course wrote and every small systematic change of the supplied one that the course's own statement rejects; math: your definition makes every listed theorem provable, and you proved them.

How much to trust a local pass: the statement lock, the axiom list, the definition check and the kernel replay are hard to fake. The tactic policy and the banned-construct check are honour-system level for a learner who owns the files. Local runs are not a sandbox: elaborating a Lean file runs code.

## What passing means

You have passed D1 when `./prove check --drill 1` (or `--twin`) prints "D1: passed", with no solution read before the pass. Every part of a drill is graded by `./prove`; nothing in it is self-checked. Write down how much of it you did inside the two hours: a pass outside the clock is still a pass, and the time tells you how fluent the skills are. Two mastery drills passed under these rules are one of the four things a Mastery path asks for, beside every gate on the path, the checkpoints and two capstones; the mastery page (`/learn/prove-it/mastery/`) lists them item by item.

A pass says that your definitions and proofs meet the course's statements, and that your own statement rejects the wrong versions the course tried. It does not say your statement rejects every wrong version, nor anything about code outside these files: the software variant proves facts about a Lean model of the Luhn rule, not about a payment system's code in another language.

## If something goes wrong

Every failed check that has a lesson behind it prints "revisit NN-LL". Revisit those lessons, wait at least a day, and retake on the twin. If the twin does not pass either, work through the lessons both attempts named, and retake the primary after at least a week.

Web page: `/learn/prove-it/drills/`.
