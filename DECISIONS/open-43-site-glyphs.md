<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-43 Site glyph rows for Gate 43 and its twin

Status: resolved 2026-12-09 by the site owner (see "Resolution"). Recorded 2026-12-08 by the chapter 43 gate builder.

## Evidence

`site/lib/lean-highlight.mjs` `UNICODE` has no row for `ᵢ` or `≺`. Gate 43 (`chapters/43-macros/gate/README.md`, `HINTS.md` "43-gate hint 1" to "hint 3") writes the notation `x ∈ᵢ [lo, hi)`; its twin (`gate/twin/README.md`, "43-gate-twin hint …") writes `a ≺ b`. The site renders both glyphs without a spoken reading or an input hint (checked on the built chapter page at 390 and 1280 px). The abbreviations were confirmed in the Lean 4 VS Code extension's `lean4-unicode-input/src/abbreviations.json` on its main branch: `"_i": "ᵢ"`, `"prec": "≺"`.

## What the chapter does now

The gate README reads `∈ᵢ` as "is in the range" and says it is typed `\in\_i`; the twin README reads `≺` as "comes before" and says it is typed `\prec`.

## Request

Two rows in `UNICODE`:

| Glyph | Abbreviation | Reading |
|---|---|---|
| `ᵢ` | `\_i` | "subscript i"; where it changes: "in `∈ᵢ` (Gate 43), the two glyphs together read 'is in the range'" |
| `≺` | `\prec` | "comes before" (Gate 43 twin); Mathlib uses it for other orders, where "precedes" is the reading |

## Fixer round 2 (2026-12-08): trace result marks in `lean` fences

**Evidence.** Lesson 43-01's deeper fold "The whole expansion log" quotes the pinned `trace.Elab.step` output of `demos/ExpansionTrace.lean`, which holds the check mark U+2705 U+FE0F five times. Lean 4.36.0 has no option to turn these marks off: `Lean/Util/Trace.lean` defines `checkEmoji` (U+2705 U+FE0F), `crossEmoji` (U+274C U+FE0F) and `bombEmoji` (U+1F4A5 U+FE0F, a node that threw) as constants (L275-L277). In a private build (`node site/build.mjs --out .prove-out/scratch/fix43r2/dist`), the 43-01 page shows the five marks through `emojiWords` (`site/lib/lean-highlight.mjs`, `EMOJI_WORDS`) as `[ok]` spans, but the fence's copy text (`data-src`) and the pinned file keep the emoji, and `EMOJI_WORDS` has no row for U+1F4A5. The reviewer of round 2 saw the emoji on the page; the chapter cannot rely on a substitution no DECISIONS entry records.

**What the chapter does now.** The fold says only that Lean marks each finished step with a check symbol, and does not say what the page shows. If this row cannot land before release, cut the fold's raw trace and keep the prose description of the `binop%` expansion, which `demos/BehindTheSymbols.lean` pins elsewhere.

**Request.** Record, as a site rule, that trace result marks in `lean` fences and `:::expected` output render as text marks: U+2705 as `[ok]`, U+274C as `[failed]`, U+1F4A5 as `[error]` (add the U+1F4A5 row to `EMOJI_WORDS`), in the displayed text and in the copied text alike or, if the copy must stay byte-exact, with a note beside the copy button. Add a site test on a fence holding all three marks.

## Resolution (site owner, 2026-12-09)

- `UNICODE` has three new rows: `∈ᵢ` (`\in\_i`, "is in the range", read as one sign, as Gate 43 defines it), `ᵢ` (`\_i`, "subscript i") and `≺` (`\prec`, "comes before"; Mathlib uses it for other orders, where it reads "precedes"). The code font already covers both code points (its ranges hold U+1D62 and U+227A).
- Site rule for trace marks: in `lean` and `text` fences, `{{output}}` and `:::expected`, Lean's marks show as `[ok]` (U+2705), `[failed]` (U+274C) and now `[error]` (U+1F4A5), each with or without U+FE0F. The copy stays byte-exact, so a fence or output box whose text holds one of them says so beside the copy button: "the copy keeps Lean's marks, which show here as [ok], [failed] and [error]". 43-01 may describe the page's marks accordingly.
- Tests: `site/test/mastery-review.test.mjs` ("code fences: Lean's trace marks show as words …", on a fence holding all three marks, and "reading table: the glyphs of Gate 43 …").
