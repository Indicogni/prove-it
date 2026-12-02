<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-10-05 Lesson 10-05: rows it waits on, deviations from the brief, restore table

Status: integrator requests resolved 2026-12-01 by the integrator ("Integrator resolution", below); §4 resolved 2026-12-01 by the chapter 10 fixer (round 3, below); no open request. Not blocking: the rows of §1 landed and the four Lean items of 10-05 pass `--reference`. Recorded 2026-12-01 by the 10-05 lesson builder. The lesson does not edit `chapter.json`, `figures.json`, the lead's demos, `tools/` or `site/`.

## 1. Rows the reference solutions wait on

**Evidence.** `./prove check 10-05-ex2 --reference`, `10-05-ex2m --reference` and `10-05-ex3 --reference` on the repository today fail only the policy check, one line per constant or construct below; `10-05-ex1 --reference` prints "goal met: pass". On a scratch copy with these rows added to `generated/constructs.core.json` (each at the lesson in the table), all four print "goal met: pass … tactics within the 10-05 policy", and the learner walk passes (AUDIT-LOG/10.md, 10-05 entry).

| Constant or construct | Introducing lesson (owner) | Reference lines that wait on it |
|---|---|---|
| `Nat.mul_add`, `Nat.add_mul` | 07-02 (chapter 07 proposal) | ex2 step (`Nat.mul_add`), ex2m step (both) |
| `List.length_cons` | 10-01 (chapter 10 proposal) | ex2 step |
| `List.Perm.cons`, `List.Perm.trans`, `List.Perm.swap` (and `List.Perm.refl`, carded) | 10-05 (chapter 10 proposal) | ex3 `insert_perm` else branch, ex3 `sort_perm` step |
| `Nat.zero`, `Nat.succ` (from `induction n with \| zero \| succ`) | global row, `open-10-integrator-requests.md` §2 | ex2m |
| `List.nil`, `List.cons` (from `induction ds with \| nil \| cons`) | global row, same | ex2, ex3 (both theorems) |
| `«term_≤_»` (`by_cases h : x ≤ y`) | global row, same | ex3 `insert_perm` |

**What the lesson does now.** The starters ship as designed; each GAP needs only the names above, its own definitions and registered tactics. **Request.** Land the rows; then `./prove check 10-05-ex2 --reference` (and ex2m, ex3) should print "goal met: pass" with no other change.

## 2. `10-05-st` under `--reference`

**Evidence.** `./prove check 10-05-st --reference` prints "starter state: no answer yet", because the protected `ANSWERS.toml` gives each answer as a list of accepted strings with a `lesson` field. The gate builder filed the engine side as `DECISIONS/open-10-gate-answers-reference.md`. A learner walk on a scratch copy grades correctly: `answer = "↑k * ↑k"` and `"at ih ⊢"` print "goal met: every answer matches the protected answers (2 questions)"; `"a"` and `"at ⊢"` are refused with the question's name.

**What the lesson does now.** Keeps the lists (`b`, `k * k`, `↑k * ↑k`, … and `at ih ⊢`, `ih`, …), because a single accepted string would refuse correct answers written another way. **Request.** None beyond the gate builder's file; this item is a second case for it.

## 3. Deviations from the brief

1. **Core code item (`10-05-ex2`).** The brief asks for a GAP `totalWait_double` while REASON shows the same proof as the two-handed "the doubled schedule": the lesson would print the exercise's answer. The item is now **the padded schedule**: the file shows the doubled schedule's proof working (`totalWait_doubleDelays`), and the GAP asks for `totalWait_padDelays (pad) (ds) : totalWait (padDelays pad ds) = totalWait ds + pad * ds.length`. Copying the worked proof fails with `omega` naming `↑pad * ↑ds.length` and `↑pad * ↑(d :: ds).length` as two atoms, the lesson's own error; `List.length_cons` and `Nat.mul_add` fix it. Same skill as the math variant (multiply out so both sides speak the same atoms). Folder `exercises/05-ex2-the-padded-schedule/PaddedSchedule.lean` instead of `05-ex2-the-doubled-schedule/DoubledSchedule.lean`.
2. **Own list functions instead of `List.map`.** The doubled schedule uses `doubleDelays : List Nat → List Nat` (and the exercise `padDelays`) instead of `xs.map (· * 2)`, so that the worked proof's non-terminal step is `simp only [doubleDelays, totalWait]` (AUTHORING §7.5 style: no bare non-terminal `simp` in worked examples from chapter 10) with no unregistered library constant (`List.map_cons` would need a new row).
3. **Warm-up `g2`.** `length_two_more_le (log) (e f n) (h : log.length < n) : (log ++ [e, f]).length ≤ n + 1`, not `demos/SimpResidue.lean`'s `length_snoc_le`, as the brief prefers. Its residue is a real prediction: `simp` also cancels a `1` on both sides.
4. **`simpa` example in REASON.** A new demo, `demos/SimpaBothSides.lean` (`(log ++ [e]).length = n` against `(e :: log).length = n`, the refused `exact h` pinned under `#guard_msgs`, three visible steps and the one-line `simpa using h`), instead of the warm-up's own statement.

## 4. Restore table: names written as code spans until their rows land

`{{name …}}` fails the site build for a constant with no registry or schedule row, so these stay code spans (the lint only warns). Convert when §1 lands:

| File | Text now | Restore to |
|---|---|---|
| `lessons/05-when-automation-hides-the-idea.md`, COMMIT intro and reveal a | `` `List.length_append` `` | `{{name List.length_append}}` (07-05 row) |
| same, the `#check` cards for the distributive laws and `List.Perm.*` | fences from `demos/SumAndPermCards.lean` | keep the fences; they are the §3.7.6 cards |

## 5. Files the lesson added

`examples/SumTo.lean` (LAB model, anchors `z1`, `s1`, `s2`), `examples/DoubledSchedule.lean` (anchors `d0`, `d1`, `d2`), `demos/SimpaBothSides.lean` (anchors `a1` to `a4`), `figures/I65-before-and-after-simp.svg` (I65 was already registered by the lead), five exercise folders `exercises/05-*` with their `solutions/` mirrors, the 10-05 sections of `HINTS.md` and `CONCEPTS.md`. No gate or twin statement is proved by them (`./prove dev facts --only 10 --check`: up to date, no leak).

## Integrator resolution (2026-12-01)

- **§1: resolved.** The rows landed: `Nat.mul_add` (07-02), `Nat.add_mul` (07-05), `List.length_cons` (10-01), `List.Perm.refl`, `List.Perm.cons`, `List.Perm.trans`, `List.Perm.swap` (10-05), the constructors (02-02) and `≤` (01-02). 10-05-ex2, ex2m and ex3 pass `--reference`. 10-05-ex1 now fails on `simp only [totalWait]` ("not allowed in this exercise"): the engine's new rule that `tactics_deny = ["simp"]` denies every entry of the `simp` kind (`open-03-03-decide-deny-message.md`) reaches `simp only`; that is between the engine owner and chapter 10, not a schedule row.

## Chapter fixer round 3 (2026-12-01): resolved

- **§4: resolved.** The 07-05 row landed: the COMMIT intro and reveal a write `{{name List.length_append}}`. The `#check` fences stay. The `ex1` failure in the integrator resolution is gone on the current engine: `./prove check 10-05-ex1 --reference` prints "goal met: pass … tactics within the 10-05 policy" (as do 10-01-ex1 and 10-ai1).
