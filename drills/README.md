<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Drills

Two kinds of practice sit outside the chapters.

**Reps** (`drills/reps/`, and `math/drills/reps/` for the three that need Mathlib) are short exercises, ten minutes for most and fifteen for two (reps 9 and 15), one skill each: a tactic, a pattern, a habit. Each names the lesson that teaches its skill, and is checked with one command, `./prove check rep-NN`, at that lesson's tactic policy. Do one when a skill feels rusty, or before a gate that leans on it. Each rep has four hints, in `drills/reps/HINTS.md` (`math/drills/reps/HINTS.md` for reps 13 to 15), which `./prove hint rep-NN` prints one at a time; open them in order, and only when you are stuck.

**Mastery drills** (`drills/mastery/D1/` and `D2/`) are two hours on a blank page, in a domain no lesson has used, graded like a gate, with no AI and no hint files. Each has a software variant and a math variant (the math variants live under `math/drills/mastery/`, in the package that has Mathlib), and each variant has a twin for a retake. A drill tests fluency, not a chapter: it asks for skills from the spine and your branch, used on a problem you have not seen under a two-hour clock. From the Mastery chapters it asks only for the habit of 42-02, proving a definition's laws as lemmas and then using them by name; the rest of the Mastery chapters is not examined. Take the drills any time after CP4; they sit last on the Mastery paths, but they do not wait for the capstones. Two drills passed are one of the four things the mastery page (`/learn/prove-it/mastery/`) asks for on a Mastery path, beside every gate on the path, the checkpoints and two capstones.

| Rep | Skill | Lesson |
|---|---|---|
| `rep-01` | `intro`, `exact`, `apply` | 04-03 |
| `rep-02` | `rcases` patterns | 06-03 |
| `rep-03` | `obtain`, `exists`, `refine` | 06-04 |
| `rep-04` | `calc` chains | 07-05 |
| `rep-05` | `rw` with `←` and `at` | 07-03 |
| `rep-06` | `induction … generalizing` | 08-04 |
| `rep-07` | `simp only [...]` from `simp?` | 10-01 |
| `rep-08` | `omega` or `decide` | 10-02 |
| `rep-09` | `termination_by` | 09-03 |
| `rep-10` | `cases` and `induction` on a hypothesis built by rules | 08-06 |
| `rep-11` | find the library lemma | 11-03 |
| `rep-12` | shrink a failing proof to a minimal working example | 11-03 |
| `rep-13` | `Finset.sum` (math) | 34-02 |
| `rep-14` | casts (math) | 31-02 |
| `rep-15` | the ε–N template (math) | 35-01 |
| `rep-16` | `bv_decide` finds the bug (software) | 23-02 |
| `rep-17` | `cases h : e` on dependent data | 40-02 |
| `rep-18` | write a macro | 43-03 |

`drills/CARDS.md` holds every lesson's review cards, for reading in a terminal; the course site's review page schedules them.
