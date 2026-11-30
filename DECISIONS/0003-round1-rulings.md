<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 0003 Arbitration log, round 1 rulings (former §18 and §18.1)

Status: binding ruling record, unless amended by `0004-round2-red-team-rulings.md` or `0000-owner-rulings.md`.

Moved unchanged from `DECISIONS/AUTHORING.full-design.md` by the Phase 0 split (2026-11-29). Section numbers in the text refer to `AUTHORING.md` and `CURRICULUM.md`, which keep the original numbering.

---

## 18. Arbitration log  [DECISIONS]

### 18.1 Round 1 rulings

The rulings below are final for the build unless §18.2 amends them. `DECISIONS/` is seeded from this table and from §18.2. "P-A", "P-B", "P-C" are the three proposals; "J-ped", "J-lean", "J-aud" the three judges.

| # | Conflict | Ruling | Why |
|---|---|---|---|
| 1 | Which skeleton: P-A engineer spine, P-B math spine, P-C unified spine | P-C (all three judges: 7.8 / 7.5 / 8.0) | Follows the concept dependency graph (proof state before connectives, inductive types before `Or`/`False` and induction, defeq before `rw`, `rw` before `simp`), serves every persona, has the only enforced load budget. |
| 2 | Course name | *Prove It: Hands-On Mastery of Theorem Proving in Lean 4*; URL unchanged | Keeps the brand and links; parallels the sibling TLA course; names the skill, not only the tool. |
| 3 | The sentence: P-A's short form or P-C's two clauses | Both: "Lean checks the proof. You own the statement." as the tagline, P-C's two clauses as its explanation | The short form works for every audience; the long form carries Curry–Howard (J-ped, J-aud). |
| 4 | Scope: 28–31 chapters judged too large; one-stop needs depth | 33 chapters (spine 13, software 7, math 7, mastery 6), 26 on any path; lesson caps; three releases; cut order | One-stop for four personas needs two real branches; staging keeps every release at or near TLA quality. |
| 5 | Gapped numbering 00–12, 20–26, 30–36, 40–45 | Kept | Encodes the branch in every ID, keeps `NN-LL`, avoids false sequencing between branches. |
| 6 | Math branch size and shape (P-C 6 chapters, P-B 8) | 7: Mathlib, numbers and casts, sets and functions, number theory, combinatorics, limits, structures and blueprints | J-lean asked for combinatorics and a blueprint chapter; J-aud accepted algebra and blueprint as one chapter plus the capstone. Balanced with software. |
| 7 | Software branch shape (P-C 6 chapters; P-A's richer content) | 7: programs, invariants in types, Hoare triples, bits, round trips, refinement plus oracle, state machines plus agent workflow | Grafts P-A's canonicity theorem, own model checker, Lean oracle and agent contract without crowding (J-ped, J-lean). |
| 8 | `use` and `by_contra` taught in core chapters (P-A 06-04, P-C 05-06/06) | Core teaches `exists`, `refine ⟨w, ?_⟩`, `⟨w, h⟩`, `by_cases`, `Classical.byContradiction`; Mathlib's `use` and `by_contra` arrive at 30-01 | Both are "unknown tactic" in core 4.36 (verified by two judges and at design time). |
| 9 | `push_neg` | Teach `push Not`; `push_neg` only as a version smell in a demo pinning its deprecation | Deprecated in Mathlib `v4.36.0` (J-ped, J-lean, P-B). |
| 10 | Arithmetic before the automation chapter (P-C budget made 08 unworkable; P-A used `simp`/`omega` before teaching them) | `omega` introduced at 07-05 as a declared black box (territory named, opened in 10-02); 08 exercises close with `rw`, the hypothesis and linear `omega`; `sumTo` closes with a verified `calc` chain; `simp only`/`grind` versions in 10-05 | Verified at design time; the judges' recommended option; no tactic is used before it is introduced. |
| 11 | 09-05 insertion sort before automation (J-aud) | 09-05 proves `insert` preserves an inductive `Sorted`; spike rule with fallback to 10-05; permutation half in 10-05 (core) and the essentials capstone | Keeps a real verified algorithm in the spine without breaking the budget. |
| 12 | Path closure of the tactic budget (found in this review) | The budget is checked per path; 10-05 and gate 03 adjusted; the essentials capstone introduces `split` and `by_cases` | A tactic must be available on every path through a lesson. |
| 13 | How the budget is enforced (P-C text lint versus P-B InfoTree kinds) | InfoTree syntax kinds of source-written tactics, including nested `by`; aliases banned via banned constructs; registry generated per package; read-only exemption for hooks, `:::preview` and `:::deeper` | Text lints miss nested and aliased tactics; macro-internal tactics must not count (J-ped, J-lean, J-aud). |
| 14 | Grader hole E1: Layer A accepts a redefined definition | Compare `ConstantInfo` (type, value, constructors) of every challenge constant reachable from locked statements, kills and witnesses, except `learner_defs`; selftest plants the case | Verified by P-B against comparator; flagged as must-fix by all judges. |
| 15 | Grading statements the learner writes | Decidable software specs: mutation over hidden inputs; everything else: learner-proved kills plus witnesses; never reveal-based equivalence | Mutation needs decidable statements over finite inputs; P-A's reveal leaks the answer (all judges). |
| 16 | Prove-or-refute items | `either` slots in `check.toml`, both locked | Choosing which side is true is part of the skill (P-C A-19). |
| 17 | Comparator and learner-written definitions | Such items are graded by Layer A only, and the README says so | Comparator requires identical constants (J-lean). |
| 18 | One Mathlib package for everyone (P-B) versus two packages | Two packages: dependency-free core plus self-contained `math/`; core definitions copied and diffed | No 7 GB install for engineers or Essentials; comparator needs a self-contained package (R5, J-lean, J-aud). |
| 19 | Mathematicians' time to ℝ (30–60 h) | Fast lane 01-00/02-00; a `:::from-math` live-link Mathlib item in every spine chapter from 03; a defined math-express path; Phase 1 pilot decides the default | All judges; the pilot targets in §2.6 make it measurable. |
| 20 | Trust and audit only in Mastery (P-C) | 12-05 trust ladder and 12-06 audit are Essentials; gate 12 part B is an audit; the essentials capstone ends with an audit; 41 keeps kernel depth | R3 calls audit the main differentiator; Essentials must end on it (J-ped, J-lean, J-aud). |
| 21 | Lean as a programming language for engineers before about 40 h | 09-06 "Run it" (IO, arrays, an executable around a verified function) in the spine; 20 deepens it | J-lean persona must-fix; payoff before the branch. |
| 22 | Experimental `vcgen` and contracts | Embedded `Cmd` language with a Lean `wp` is the graded core of 22; 22-04/22-05 are experimental, optional, firewalled, spiked first; rc-canary watches them | No working end-to-end example on 4.36 yet; churn in 4.37 (R3, J-lean). |
| 23 | Illustration density (55–65 figures for about 150 lessons) | At least one figure per lesson; a concept figure for each connective, quantifier, equality notion and induction shape; 147 registered figures plus generated states; misread lines required; Essentials budget linted | The owner's "many illustrations" direction (J-ped). |
| 24 | 45-minute lessons versus "explain amply" | The cap binds on measured time; core prose ≤ 2,400 words; folds off the clock; split over-long lessons; depth in CONCEPTS | Non-native reading speed makes long REASON sections exceed the cap (J-ped). |
| 25 | Reference chapter: 05 (P-C) or 04 (P-A) | 05, then 04, then 00; plus Phase 0 pipeline spikes for kills, Mathlib and the extractor | 05 exercises nearly every mechanism; the spikes cover what it does not (statement writing, Mathlib). |
| 26 | Hooks with wrong Lean claims (`List.Sorted`, `omega` messages, `decide` on 1681) | Every hook is a compiled demo under `#guard_msgs`; `Sorted` defined locally (`Pairwise` in 12, inductive in 09, equivalence noted); prose quotes real messages; `#eval` in 00 | Verified at design time; J-lean and J-aud must-fix. |
| 27 | Chapter 00 copying the TLA course's chapter 00 title | New title "The claim that held for forty cases"; new slug | J-aud flagged the copy. |
| 28 | Accent `#1E6B52`/`#6CD9B2` sits 10° from sibling `#0B6B5C` | Adopt as specified with an owner waiver recorded in `DECISIONS.md` and `course.json`; fallback `#2D6A2F`/`#8AD98C` pre-validated | Found in this review; contrast passes; the distinctness rule exists for a reason, so the owner decides. |
| 29 | Licence change from CC BY 4.0 to CC BY-NC-SA 4.0 for prose | Build under CC BY-NC-SA (template parity); owner sign-off required before Release 1 | Changing a licence is the owner's decision (J-aud). |
| 30 | Retire the old course at Release 1 | Yes, with 301 redirects from every old URL, subject to owner sign-off | The old content has false claims (R1 D2–D8). |
| 31 | Python in the oracle lesson | Optional, standard library only, with a Lean-only fallback | No new prerequisite. |
| 32 | Labs: which, how many | Ten (Proof Theater, Goal Tree, Tactic Predictor, Evaluation Stepper, Truth Table, Quantifier Game, Mutation Arena, Spot the Plausible Proof, Name Forge, Blueprint Viewer); no in-browser Lean; no simulated tactic palette | Every verdict comes from Lean or a CI check; grafts from P-A and P-B where they teach something figures cannot. |
| 33 | live.lean-lang.org | Links only, `mathlib-stable` project, caveat, never quoted, weekly sample check | CSP forbids frames; the project drifts (R5). |
| 34 | Math fast lane as one 90-minute lesson (P-C) | Two lessons, 01-00 and 02-00, each ≤ 45 minutes | The cap applies to every lesson. |
| 35 | Checkpoint placement | CP1 after 07, CP2 after 12, CP3-S after 23, CP3-M after 33, CP4 after 42 (timed) | Each CP3 after its branch's fourth chapter; CP2 closes the spine. |
| 36 | Capstones | `essentials`, `stack-vm`, `policy-engine` (renamed from CedarLite), `blueprint` menu (primes ≡ 3 mod 4, monotone convergence, Erdős–Szekeres, AM–GM), `reflect` or `audit-tool`, `your-theorem` | Grafts P-B's math menu and anti-shortcut rules and P-A's `#audit` capstone; no product name in a folder name. |
| 37 | Hint ladder: three tiers (TLA) or four (R4) | Four; "passed with help" from level 3 | Naming the main connective is the most useful hint (R4). |
| 38 | Paper transfer and SAFE/CHOICE labels | Both adopted (P-B): `:::paper` per proving lesson, a paper item per gate from 04 and per checkpoint; labels on worked proofs in 03–08 with Proof Theater badges | Massot's transfer finding; R4 M22. |
| 39 | Labs rejected from P-A (Overflow Lab, Round-Trip Bench, State Explorer) | Not built; figures, generated counterexamples and Proof Theater cover them | Same teaching moments, less code. |
| 40 | Pilot timing (P-A phase 7, P-C phase 4) | Phase 1, all four personas, before the spine freezes | Too late to change the spine otherwise (all judges). |
| 41 | `maxHeartbeats` | Banned in graded regions; `maxHeartbeats 0` taught as a fixture flaw | It can hide a loop. |
| 42 | `native_decide` | Never allowed in graded work; shown only in a `@readonly` demo with an `axioms` expect | Name-pattern allowances are forgeable (R5). |
| 43 | Mathlib resources | Measure PSS and sizes in CI as facts; size CI pools and the math devcontainer from them; disk and RAM on START's first screen | J-lean must-fix; numbers never hand-typed. |
| 44 | AI claims and FLT wording | `claims.md` approved wording, lint, "as of {{date build}}" dating | R3 careful-claims table; J-aud must-fix. |
| 45 | Forbidden constants | Walk learner-module declarations only; import allow-list blocks `Archive`, `Counterexamples`, `Lean` | Walking into Mathlib flags legitimate lemmas; Erdős–Szekeres lives in `Archive` (P-B). |
| 46 | Mastery convergence | `requires` lint: Mastery requires only spine lessons plus its own lens folds | Keeps the branches meeting honestly (P-C A-5). |
| 47 | Statement lock strictness | Strict `Expr` equality (binder names and info ignored), as comparator | Defeq-only matches surprise learners (`1024 = 1024`) and disagree with comparator (R5). |
| 48 | Source of the challenge | Reconstructed from the protected solution with GAP bodies re-sorried, never the learner's copy | The learner edits the starter in place. |
| 49 | The two-library gate (42) | Kept, spiked in Phase 0, fallback two scratch copies | Novel but within the engine's one-file-per-worker model (P-C A-25). |
| 50 | `autoImplicit` | Off course-wide; one `@readonly` scratch demo of the trap | A misspelled name silently becomes a variable (verified). |
| 51 | Mastery requirements | Every gate on the path (one no-L3 pass), CP1–CP4, one branch capstone plus `reflect` or `audit-tool`, two timed drills; calibration shown, never gated | Tool-graded, honest about the honour system. |
| 52 | Engine language | A Lake executable in Lean; no Python or Node for learners | Needs `Expr`, kernel replay and the InfoTree; runs everywhere Lean runs (R5). |
| 53 | Review roles | Builder-agent AUDIT-LOG entries plus three human roles per chapter (programmer, mathematician, student-level reader) | Mixed audience; J-aud persona risk. |
| 54 | Module names for chapter files | Never library modules; scratch workspace with fresh names for grading | Hyphenated, digit-led folders are not valid module paths. |
| 55 | AI items' share and placement | 25–30 % `correct`; tool-revealed only in 00–05; workflow lessons at 26-05, 36-05 and chapter 45 | False base rates are a calibration failure; learning from errors after basic competence (TLA #20, #65). |
| 56 | Kills fitting by listing objects (found in this review) | Family theorems on both sides, at least two reference objects and three mutants, sandwich theorems where they exist, vacuity guard and selftest case | Otherwise `fun a => a = refSeq` passes every kill. |
| 57 | Spec tautology in decidable statement writing (found in this review) | `vocabulary` allow-list; reference, mutants and objects always forbidden in statement bodies; vacuity guard and selftest cases | Otherwise "f equals the reference" or an inlined copy kills every mutant. |
| 58 | Old course URLs | 301 redirects to the nearest new chapter; course-map anchors until a chapter is released | Existing links keep working (P-C). |
| 59 | Generated time figures | Every published time is a sum of `minutes`; the targets in §3.4 are authoring targets | The TLA course's rule; an honest course cannot open with a false time claim. |
| 60 | Commit identity and contact | Commits by `Indicogni LLC <noreply@indicogni.com>`; `feedback@indicogni.com` the only contact | Owner direction; no personal data (§13). |
