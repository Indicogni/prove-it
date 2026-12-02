<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-04 Chapter 03 cards and lessons that chapter 04 relies on

Status: resolved 2026-12-01 by the chapter 04 fixer ("Resolution", below). Was: open question (integrator; chapter 03 builder). Recorded 2026-11-30 by the chapter 04 fixer (round 1). Not blocking: the build warns "recall card 03-xx-y is not in any built lesson yet" until chapter 03 lands; chapter 05 uses the same pattern (`DECISIONS/open-05-integrator-requests.md` §9).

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

## Resolution (chapter 04 fixer, 2026-12-01)

Chapter 03's cards (lessons 03-01 to 03-04, `## CARDS`) checked against the table above. Changed in chapter 04's RECALL text, not in chapter 03:

| Card | Chapter 03 card asks | Chapter 04 RECALL now says |
|---|---|---|
| `03-01-b` | how to read `h : P` aloud | unchanged (matches) |
| `03-02-a` | the type of `even_pair`: its statement; a proof is a value whose type is the statement | "what the type of a proof is" (04-01, 04-03; was "what a proof value is") |
| `03-02-b` | a proof of `p ∧ q` and a proof of `p → q` | "what a proof of `p ∧ q` is, and of `p → q`" (04-02) |
| `03-03-a` | what a green build with one `sorry` warning tells you and does not | unchanged (matches) |
| `03-04-a` | name the proof pattern of the chain, and how `∣` is read and typed | "naming a proof pattern and how the symbol `∣` is read and typed" (04-02) |
| `03-04-b` | read `Nat.dvd_trans hab hbc` aloud, what it proves, the order of its links | "reads a chain built with {{name Nat.dvd_trans}} aloud and asks in what order its links go" (04-04) |

Lesson claims, all true of the built chapter 03: 03-02 writes `exact ⟨hp, hq⟩` (`examples/ProofValues.lean`, anchor `p0`) and reads `p → q` as a function (card 03-02-b); 03-03 lists `sorry`, `_` and `#print axioms` in `constructs`; 03-04 lists `Nat.dvd_refl` and `Nat.dvd_trans` with `#check` cards; `decide` is in 03-01's `constructs`. `node site/build.mjs` gives no recall warning for chapter 04. Chapter 05 still describes 03-02-a as "what a proof value is"; that is chapter 05's to reword if it wants the same precision.

