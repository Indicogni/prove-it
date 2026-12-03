<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-25-05 Borrowed figure I86 for lesson 25-05

Status: resolved 2026-12-02 (chapter applied; see the last section). Was: open (the 24-05 builder draws I86; the 25-05 builder or the integrator inserts the directive). Not blocking: 25-05 has its own concept figure, I90. Recorded 2026-12-01 by the 25-05 lesson builder.

## Evidence

`chapters/24-round-trips/figures/` holds only `figures.json` when 25-05 is built: `I86-*.svg` ("The model gap: proved model versus deployed decoder", register row in `chapters/24-round-trips/figures/figures.json`, placements 24-05 and 25-05) is not drawn yet, so a `:::figure I86` directive in 25-05 would not resolve. BUILDER-NOTES ("Borrowed figures that do not exist yet … leave the directive out and record the directive text and insertion point in DECISIONS").

## What the chapter does now

`chapters/25-refinement/lessons/05-lean-as-an-oracle.md` lists `I86` in its front matter `figures` (as `chapter.json` does) and leaves the directive out. The section "The model gap, again" names the gap in prose and refers to {{lesson 24-05}}.

## Request

When `chapters/24-round-trips/figures/I86-<slug>.svg` exists, insert this directive in 25-05, in REASON, as its own paragraph between the heading "### The model gap, again" and the paragraph that begins "{{lesson 24-05}} named the **model gap**":

```text
:::figure I86 caption="What you're looking at: the model gap, revisited. The proof covers the model; the oracle compares the implementation with the model on sampled inputs; nothing compares the model with what users need." misread="proving the model proves the binary"
```

Check that the caption still matches the drawing (≤ 40 words, prefix "What you're looking at:"), rebuild the site (`node site/build.mjs`, no lint for the lesson), and append "Chapter applied" here.

## Chapter applied (chapter integrator, 2026-12-02)

`chapters/24-round-trips/figures/I86-the-model-gap.svg` exists. The directive is in 25-05 between the heading "### The model gap, again" and the paragraph that begins "{{lesson 24-05}} named the **model gap**", with the caption rewritten to match the drawing (which shows the proved model, the deployed decoder and the evidence that crosses the gap, not users' needs): "What you're looking at: the model gap from 24-05, revisited. The proved model on top, the code that runs below; differential tests, which this lesson's oracle runs, cross the gap only for the inputs sampled." (35 words), `misread="proving the model proves the binary"` from the register. `node site/build.mjs`: no lint for 25-05; the built page renders `fig-i86` at 1280 and 390 px, light and dark, with no sideways scroll.

## Fixer round 2 note (2026-12-02)

`node scripts/ci/split-check.mjs` reports "figure placement 25-05|I86 is in figures.json but missing from the lesson's chapter.json". Lesson 25-05 places I86b (its own variant, registered in `chapters/25-refinement/figures/figures.json`), not I86, since fixer round 1. The stale row is the `25-05` placement of I86 in `chapters/24-round-trips/figures/figures.json`, which chapter 25 does not own. **Request** (chapter 24 owner or integrator): drop that placement, or note it as a borrowed placement replaced by I86b.

## Integrator, branch fixes (2026-12-02)

I86's stale placement at 25-05 is removed from chapter 24's register; `split-check` reports no figure inconsistency.
