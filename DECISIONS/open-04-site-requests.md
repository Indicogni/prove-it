<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-04 Site requests from chapter 04

Status: resolved 2026-12-01 by the site owner (§1 to §6). Before: open question (site owner). Recorded 2026-11-30 by the chapter 04 fixer (round 1). None blocks the chapter.

## 1. The SAFE badge tooltip

**Evidence.** `site/lib/goal.mjs` (line 70), `site/assets/labs/runtime.js` (line 96) and `site/lib/lean-highlight.mjs` (line 128) give the SAFE badge the title "A reversible step: it cannot make the goal unprovable." and CHOICE "A creative step: a choice that can lead to a dead end.". The course defines SAFE on kinds of move (lesson 04-03, and 05-01): "in every state where it applies, the goals it leaves are provable whenever the goal it started from was"; "reversible" (Massot's word, which 05-01 cites) reads as "can be undone" to a learner who has not met that source, and "creative" says nothing about losing a goal.

**What the chapter does now.** Prose defines the badges in 04-03; 04-01 says only "a step that cannot make things worse".

**Request.** Titles such as "SAFE: this kind of move never loses a provable goal" and "CHOICE: this kind of move can lose a provable goal if chosen badly".

**Site owner, 2026-12-01: resolved.** The titles now read "SAFE: this kind of move never loses a provable goal" and "CHOICE: this kind of move can lose a provable goal if chosen badly" (proof states, labs and source badges).

## 2. The dead-end label of `:::tree … dead=`

**Evidence.** In 04-03, `:::tree 04-the-proof-state/examples/OneAddOne dead=04-the-proof-state/demos/SumSplitDeadEnd@s1` renders the dead branch as "✗ dead end: sorry" (AUDIT-LOG/04.md, 04-03 entry): the `sorry` comes from the demo's placeholder lines, not from anything the learner should read.

**What the chapter does now.** The prose before the tree reads the goals aloud ("two divides one").

**Request.** Label a dead leaf "✗ dead end" without the tactic text, or with the goal only.

**Site owner, 2026-12-01: resolved.** A dead leaf reads "✗ dead end", never the placeholder it was closed with.

## 3. A clipped hypothesis line at 390 px

**Evidence.** Reported by the round-1 review (not re-measured by the fixer): in the 04-06 Proof Theater (`demos/WrongRuleApplied.lean`) at 390 px, a hypothesis line of the context is wider than the Infoview box and its end is cut off rather than wrapped.

**What the chapter does now.** Nothing; shortening the atom names would break the share service's vocabulary across the chapter.

**Request.** Wrap long context lines in the Proof Theater's Infoview at narrow widths (hanging indent after the colon), as `:::state` does.

**Site owner, 2026-12-01: resolved.** Below 760 px each Infoview line wraps, its continuation indented under it (static states and Proof Theater).

## 4. Misconception callouts are visible before the commit

**Evidence.** A `:::misconception` block placed after a `:::reveal` in the source is rendered visible while the reveal is hidden, so a callout that sits between the COMMIT reveals states the answer before the learner commits (04-06 had M30 there; AUDIT-LOG/04.md, integration entry).

**What the chapter does now.** 04-06 moves its M30 and M31 callouts into REASON. Other lessons keep their callouts after the reveals; each states only the belief and the truth.

**Request.** Hide a callout until the commit it follows is answered, like the reveal, or lint callouts placed between COMMIT and REASON.

**Site owner, 2026-12-01: resolved.** As `open-00-requests.md` §10: the callout waits for a commit that tests it.

## 5. `∣` and `|` look alike in figures and the Infoview at phone width (round 2)

Recorded 2026-11-30 by the chapter 04 fixer (round 2). Not blocking.

**Evidence.** Reported by the round-2 review (pedagogy#33): at 390 px, U+2223 `∣` (divides) in figure I181 (`.fig-goal`) and in `:::state` cards (`.iv-text`) renders like U+007C `|` (the ASCII bar). Chapter 04 teaches that they are different characters (04-01 and 04-02 symbol tables: "a different character from the ASCII bar"), and a learner who types `|` gets a parse error. Related: `DECISIONS/open-05-glyph-font.md`.

**What the chapter does now.** Figure labels write "divides" where space allows (I181 bottom panel: "2 divides 4", "a stands for 2, b for 4, c for 6"); the symbol tables say how to type `∣` (`\mid`).

**Request.** A font or glyph treatment that tells U+2223 from U+007C in `.fig-goal` and `.iv-text` (for example a mono font whose `∣` has visible spacing or a different height, or a light background tint on U+2223 in rendered Lean text).

**Site owner, 2026-12-01: resolved.** `∣` is tinted, heavier and spaced in prose, code, Infoview cards and Goal Tree cards (`u-mid`, `fig-mid`).

## 6. The Tactic Predictor outcome table at 390 px (round 2)

Recorded 2026-11-30 by the chapter 04 fixer (round 2). Not blocking.

**Evidence.** Reported by the round-2 review (pedagogy#39): in 04-03's Tactic Predictor (`model=04-the-proof-state/examples/CommentRule`), the "Every recorded outcome" table needs sideways scrolling inside each cell at 390 px, because the Lean message column holds multi-line text in a narrow cell.

**What the chapter does now.** Nothing; the outcomes are generated by `./prove dev labs`.

**Request.** On narrow screens, stack the table: one card per row, with the move and its verdict on one line and the message full width below.

**Site owner, 2026-12-01: resolved.** Below 600 px the outcome table becomes one card per row, the message full width.
