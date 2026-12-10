---
id: D2
tier: drill
covers: [02-01, 08-01, 09-01, 09-02, 10-02, 12-04, 12-06, 22-04, 31-03, 31-05, 35-01, 35-02, 42-02]
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

# Mastery drill D2: an order, a bound, and what follows from them

A mastery drill is two hours on a blank page, in a domain no lesson has used, graded like a gate (`drills/mastery/D1/README.md` says more). Like D1, it tests fluency on a problem you have not seen, under a two-hour clock, rather than the Mastery chapters, and you may take it any time after CP4. D2 asks for a different kind of definition than D1: an order between records (software) and an inequality that must hold for every pair of points (math), and then for the facts that other code or other proofs will lean on.

| Variant | Folder | Domain | What you write |
|---|---|---|---|
| software | `drills/mastery/D2/software/` | backup snapshots stamped with a day, an hour and a minute | the order of stamps from prose, and its laws; the statement a "latest snapshot in a window" function must meet; the proof that the supplied one meets it |
| math | `math/drills/mastery/D2/math/` | functions on the real numbers with a bounded slope (Lipschitz functions) | the definition from prose, pinned by the theorems; the functions that have such a bound and those that have none; rules that build bounds; uniform continuity, with its `ε` and `δ` |

Each variant has a twin in its `twin/` folder: departure times on a station's board (software) and integer sequences that move in bounded steps (math). Take the primary first, and the twin as your retake.

**Who finds this drill hard, and why.**

- **If you program:** in the software variant, the proof by induction that the picked snapshot is the latest. It needs the order's laws as lemmas, proved first and then used by name; unfolding the order inside the induction makes every case long. In the math variant, the choice of `δ` from `ε`: write it on paper first.
- **If you write proofs:** the software variant's `spec`. The grader runs it against nine wrong ways of picking a snapshot; each part you leave out lets some of them through. In the math variant, `not_lip_square`: on paper you would say "take `x` large"; in Lean you name a point that works for every `K`, negative ones included.
- **If you are learning on your own:** a statement about every `K` or every window is a statement about the cases nobody thinks of. Before proving, try your definition on the edge: a window whose start equals its stop, a bound of 0, a negative bound.

## Rules

The rules of D1 apply (`drills/mastery/D1/README.md`, "Rules"): two hours on a clock you start with `./prove check --drill 2 --start`, stopping after two hours wherever you are and recording how far you got; no AI; no hint files and no solutions until you have passed; commit before your first check; the tactic policy of the Mastery path for your variant; your regions are the GAPs and the `helpers` region.

## How to check

```sh
./prove check --drill 2 --start   # record your start time (optional)
./prove check --drill 2           # every variant in this drill, then the drill's verdict
./prove check --drill 2 --twin    # the same, with the twins in place of the primaries
./prove check D2-software         # one variant on its own (D2-math, D2-software-twin, D2-math-twin)
```

Before you start, each variant reports "in its starter state" and the drill "not passed yet". The drill is passed when one variant passes, primary or twin. What a pass checks, and how far to trust a local pass, are as for D1: the statement lock, the axiom list, the definition check and the kernel replay are hard to fake; the tactic policy and the banned-construct check are honour-system level; local runs are not a sandbox.

## What passing means

You have passed D2 when `./prove check --drill 2` (or `--twin`) prints "D2: passed", with no solution read before the pass; nothing in a drill is self-checked. A pass says that your definitions and proofs meet the course's statements and that your own statement rejects the wrong versions the course tried; it says nothing about wrong versions nobody tried, nor about a backup system's code outside these files. Two drills passed count toward Mastery as D1's README says; the mastery page (`/learn/prove-it/mastery/`) lists every item.

## If something goes wrong

Every failed check that has a lesson behind it prints "revisit NN-LL". Revisit those lessons, wait at least a day, and retake on the twin. If the twin does not pass either, work through the lessons both attempts named, and retake the primary after at least a week.

Web page: `/learn/prove-it/drills/`.
