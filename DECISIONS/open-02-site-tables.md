<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-02 Prediction tables in LAB beats: wrapping at phone width and a monospace output column (site)

Status: resolved 2026-12-01 by the site owner. Before: open, not blocking. Owner: site. Recorded 2026-12-01 by the chapter 02 fixer, round 1.

## Evidence

Every chapter 02 LAB with `lab: none` printed its prediction table and Lean's answers in one table, directly under the words "predict … before you look" (02-00, 02-01, 02-02, 02-04, 02-05, 02-06), which defeats the predict-run beat. Round 1 split each into a "line / your prediction" table with an empty column, and put Lean's answers in a second table inside a `:::fold Write something before opening: …` (02-05 puts the `Mod5` answers in reveal b, which is the commit about the same table). Two site problems remain with tables of this kind:

1. At 390 px the first column, which holds code such as `#eval List.cons 1 (List.cons 2 (List.cons 3 List.nil))` (02-02), wraps inside the code span and pushes the empty prediction column to a sliver, so there is no room to read where a prediction would go.
2. The answers column renders `{{fact …}}` values in the body font. Lean's output, such as `Trees.Expr.add (Trees.Expr.num 2) (Trees.Expr.num 3)` or `Except.error "not a number: 80x"`, reads better in the code font, as it is shown everywhere else.

## What the chapter does now

Nothing beyond the split. The tables are plain pipe tables; no raw HTML.

## Request

(1) Let a pipe table whose cells are code spans scroll inside its own box at phone width, as code fences do, instead of wrapping the code; or wrap only between tokens. (2) Render a cell that holds only a `{{fact … eval}}` substitution in the code font, or offer a `{{fact … eval code}}` form.

**Site owner, 2026-12-01: resolved.** Both. A cell that is only code spans keeps its code on one line, and the table scrolls in its own box at phone width; a cell that holds only one `{{fact … eval}}` renders in the code font.
