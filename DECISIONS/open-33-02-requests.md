<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-33-02 Requests from lesson 33-02 (gcd and Bézout)

Status: open (integrator: §2 (§1 and §4 applied 2026-12-02); site owner: §3). Recorded 2026-12-02 by the 33-02 lesson builder. §1 and §2 block the definition of done (§16.2) only through `open-33-requests.md` §1 and §2, which they extend; nothing here blocks the lesson's build.

## 1. Integrator: misconception placements M41 and M93 (extends open-33-requests §2)

**Evidence.** `node site/build.mjs`: `02-gcd-and-bezout.md:41 misc=M41 is tested here, but site/misconceptions/M41.json has no placement for 33-02` and the same for M93 at line 57.

**What the lesson does now.** Commit a tests M41 (choices y and w), commit b tests M93 (choices y and z); `:::misconception M41` follows reveal a, `:::misconception M93` sits in REASON after reveal b. The two lint errors stay until the placements land.

**Request.** As open-33-requests §2: `{ "lesson": "33-02", "note": "revisit" }` in `site/misconceptions/M41.json` and `M93.json`, and `"misconceptions": [{"id": "M41"}, {"id": "M93"}]` (with the same notes) on 33-02 in `math/chapters/33-number-theory/chapter.json`.

## 2. Integrator: construct rows for the names 33-02 uses (extends open-33-requests §1)

**Evidence.** Every 33-02 item sets `search = true`, so check 12 passes; prose writes the names as code spans with pinned `#check` cards.

**Request.** Add to the 33-02 row of open-33-requests §1:

| Name | Card |
|---|---|
| `Nat.dvd_add`, `Nat.dvd_mul_right_of_dvd` | `demos/CombinationCards.lean` (new) |
| `Nat.dvd_add_right`, `Nat.dvd_one` | `demos/PrimeCards.lean`; the 33-02 Core uses them, so their row is 33-02, not 33-03 as §1 lists |
| `Nat.coprime_self_add_right`, `Nat.xgcd` | `demos/CombinationCards.lean`; cited only in a fold and in `EXPLAIN.md`, no row strictly needed |

## 3. Site owner: number commits with a negative answer

**Evidence.** `site/assets/course.js` `bandFor(guess, answer)` tests `guess < answer / 2` for "low" and `guess > answer * 2` for "high". For a negative answer these comparisons flip meaning: with answer −5, the guesses −4 and −3 fall in "low" and print "Too low." although they are above the answer, and the `other` band is unreachable (`bandReachable` agrees, so the page hides it while the lint still requires it). The labels "Under by more than half" and "More than double" also read wrongly below zero.

**What the lesson does now.** The brief planned commit b as a number commit, `Nat.gcdB 252 198` (−5, fact `33-number-theory/demos/BezoutCards#coefB`), with a fallback if negative answers do not work. The lesson instead makes commit b a choice commit on `decide` and the accepted `euclid` (M93; open-33-requests §2 asks for an M93 distractor in 33-02, which the planned commits lacked). The −5 prediction became a "Write something before opening" fold in REASON (bezout-in-nat).

**Request.** Compare by distance for negative answers (for example, low when `guess < answer` and `|guess − answer| > |answer| / 2`), or document that number commits take non-negative answers only. No restore is needed in 33-02: its choice commit b carries M93 and stays; the fix matters for any later number commit whose answer is negative.

## 4. Integrator: generated files

`./prove dev gen --check` reports `math/chapters/33-number-theory/PREDICT.md` and `math/solutions/chapters/33-number-theory/PREDICT-ANSWERS.md` (and `drills/CARDS.md`) as STALE after 33-02's commits and cards. Not regenerated here: `./prove dev gen` rewrites other chapters' files.

## Chapter applied (chapter 33 integrator, 2026-12-02)

- **§1 applied** with open-33-requests §2 (M41 and M93 at 33-02, note "revisit", in `site/misconceptions/` and `chapter.json`); the two lint errors are gone.
- **§4 settled.** `./prove dev gen --check` reports no stale chapter 33 file (`PREDICT.md`, `PREDICT-ANSWERS.md`, `drills/CARDS.md` current).
- §2 waits with open-33-requests §1; §3 is the site owner's.

## Site owner, 2026-12-02 (branch round): resolution

§3 landed: number commits judge by distance (`bandOf` in `site/lib/md.mjs`, copied in `course.js`): low is below the answer by more than half its size, high above it by more than its size; for answers of 0 or more this is the old rule. Below zero the band labels read "Below it by more than half its size" and "Above it by more than its size". A negative number commit now works.
