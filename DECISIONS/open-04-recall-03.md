<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-04 Chapter 03 cards and lessons that chapter 04 relies on

Status: open question (integrator; chapter 03 builder). Recorded 2026-11-30 by the chapter 04 fixer (round 1). Not blocking: the build warns "recall card 03-xx-y is not in any built lesson yet" until chapter 03 lands; chapter 05 uses the same pattern (`DECISIONS/open-05-integrator-requests.md` §9).

## Evidence

`node site/build.mjs` warns for each chapter 03 card named in a chapter 04 `recall:` list. Chapter 03 is not built on branch `v2`.

## What chapter 04 assumes

| Card | Named in | Description chapter 04 relies on (from the RECALL text) |
|---|---|---|
| `03-01-b` | 04-01 | how to read a line such as `h : P` aloud ("h is a proof of P") |
| `03-02-a` | 04-01, 04-03 | what a proof value is: a value whose type is the statement |
| `03-02-b` | 04-02 | what a proof of `p ∧ q` is (a pair) |
| `03-03-a` | 04-01, 04-05 | what a green build with a `sorry` warning does and does not tell you |
| `03-04-a` | 04-02 | proof patterns and the symbol `∣` (read "divides", typed `\mid`) |
| `03-04-b` | 04-04 | the divisibility card: reads `a ∣ b` aloud and chains two such facts with `Nat.dvd_trans` |

Lesson text in chapter 04 also assumes that lesson 03-02 writes `exact ⟨hp, hq⟩` for `p ∧ q` (04-02 "Splitting is SAFE", 04-05 commit feedback), that 03-02 reads a proof of `p → q` as a function (04-01, 04-03), that 03-03 introduces `sorry`, `_` as a hole and `#print axioms` (04-01 commit b, 04-05), that 03-04 introduces `Nat.dvd_refl` and `Nat.dvd_trans` with `#check` cards, and that `decide` is a chapter 03 move (README, assumed knowledge).

## Request

When chapter 03 lands, check each card's `q:`/`a:` against the description above, and each lesson claim. Where they differ, either change the chapter 03 card or tell chapter 04 which RECALL sentence to reword. The current wording stays until then.
