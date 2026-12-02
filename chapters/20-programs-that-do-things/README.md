---
chapter: 20
title: Programs that do things
part: ""
branch: software
package: core
skills: [abstraction, evidence, search]
gate: true
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 20 · Programs that do things

A loop that adds up the sizes, in bytes, of the responses in a server's log:

```lean
def sumArr (a : Array Nat) : Nat := Id.run do
  let mut s := 0
  for x in a do s := s + x
  return s
```

It reads and runs like a loop in Python, Java or C. Lean's logic, though, has no variables that change: a name stands for one value, as `x` does in algebra. So what does a proof see when it looks at `sumArr`?

This chapter takes everyday program shapes (loops, equality tests, arrays, hash maps, programs that read and print), shows what each is in Lean's logic, and ends by proving a loop meets its specification.

## Before you start

**Assumed knowledge:** the spine, chapters 00 to 12, especially `do` and `Except` (02-06), `deriving` (02-05), `Decidable` (10-02), arrays and `IO` (09-06), `fun_induction` (08-05) and `exact?` (11-03). Status codes, ports, logs and hash maps are explained where they first appear.

**Time:** about {{time 20 code}} on the Code lens, {{time 20 math}} on the Math lens and {{time 20 both}} on Both, generated from the lessons' estimates.

## Who finds this chapter hard, and why

- **Software engineers:** to a proof, the loop you wrote is a function called once per element, and `==` is not `=`.
- **Mathematicians:** `==` is a function someone wrote, and a lemma about lists needs a promise that it agrees with equality.
- **Students:** a loop proof is three small steps, and induction does the middle one.
- **Curious self-learners:** where the proof stops in a program that reads and prints.
- **Main misconception (M58):** `mut` in a `do` block is real mutation.

## Lessons

No lesson here is on the Essentials path. Each has a Warm-up, a Core and a reading item.

| ID | Lesson | What it covers |
|---|---|---|
| 20-01 | `mut` and `for` are notation | `let mut` as rebinding; `for` as a call of `forIn`; early `return` and `throw` |
| 20-02 | `==` versus `=` in proofs: `BEq`, `LawfulBEq`, `DecidableEq` | where `==` comes from; the promise lemmas need; tests meant to differ from `=` |
| 20-03 | Arrays, hash maps and the cost model | an array in logic and in memory; when an update copies; hash map keys |
| 20-04 | IO and executables | `IO α` as a description; a proved core in an unproved shell |
| 20-05 | Proving loops by equivalence | loop equals fold; fold meets specification; chain the two |

Also here: a Stretch in 20-02, a Mixed item (`20-mx`), the review (`20-review`), an AI item (`20-ai1`), and Gate 20, a config validator's pure core, with its twin.

## Run it

```sh
./prove check 20-01
./prove check --gate 20
```

## Skills

`abstraction`, `evidence` and `search`.

## Elsewhere

- Web version: https://indicogni.com/learn/prove-it/20-programs-that-do-things/
- `CONCEPTS.md` (recap), `HINTS.md` (hints and rubrics), `PREDICT.md` (predictions without answers); `./prove notes 20` writes your `NOTES.md`. Solutions: `solutions/chapters/20-programs-that-do-things/`.
- Further reading: Ullrich and de Moura, "'do' Unchained" (ICFP 2022) and "Counting Immutable Beans" (IFL 2019).
