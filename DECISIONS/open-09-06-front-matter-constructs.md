<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-09-06 Three construct tokens of 09-06 cannot be written in front matter; an inline goal overflows at phone width

Status: **BLOCKING** for 09-06's "lint: 0 errors" (§16.2), part 1 (owners: site `parseFrontMatter` and the engine's front-matter reader, or the integrator's spelling of the tokens; site CSS for §2). As `open-02-01-front-matter-constructs.md` and `open-02-02-front-matter-constructs.md` are for 02. Recorded 2026-12-01 by the 09-06 lesson builder; re-checked by the chapter 09 fixer, round 2, 2026-12-01: `node site/build.mjs` still reports the one 09 error below, and `./prove dev gen --check` the one 09 problem.

## 1. `#[…]`, `a[i]?` and `a[i]!` in the `constructs` list

**Evidence.** `chapter.json` lists for 09-06 `[def main : IO Unit, IO.println, Array, #[…], a[i]?, a[i]!, lake new, lake build, lake exe, IO.getStdin, …]`. Written so in `chapters/09-recursion-and-specs/lessons/06-run-it-a-verified-function-in.md`, `node site/build.mjs` prints:

```text
error    chapters/09-recursion-and-specs/lessons/06-run-it-a-verified-function-in.md:12  flow list for "constructs" may hold only scalars
error    chapters/09-recursion-and-specs/lessons/06-run-it-a-verified-function-in.md:1  missing front-matter key "constructs"
```

The three tokens hold `[` and `]`, which the flow-list parser refuses even inside quotes (`site/lib/md.mjs`, `parseFrontMatter`).

**What the lesson does now.** The front matter leaves the three tokens out: `constructs: [def main : IO Unit, IO.println, Array, lake new, lake build, lake exe, IO.getStdin, IO.FS.Stream.lines, String.toNat?, List.filterMap, Array.toList, List.toArray, Array.push, Array.size]`. The build and `./prove dev gen --check` each report one remaining error, "`constructs` differs from chapter.json". REASON teaches all three notations as planned (readings "array literal", "a at i, or none", "a at i, or a panic").

**Restore when resolved:** put `#[…], a[i]?, a[i]!` back after `Array`, in that order, with whatever quoting the fix chooses.

**Request.** As in the 02 files: accept double-quoted flow-list items containing `,`, `[`, `]`, `{` or `}` in both parsers, or respell the three tokens (for example `array literal`, `index or none`, `index or panic`) in `chapter.json`, the schedule data and the registry rows together.

**A second finding, for the integrator.** With the full row, 09-06 has eight constructs that are not dotted library constants (`def main : IO Unit`, `Array`, `#[…]`, `a[i]?`, `a[i]!`, `lake new`, `lake build`, `lake exe`), over the budget of six (§3.7 rule 1). `lake new`, `lake build` and `lake exe` are shell commands, not Lean syntax; no Lean file can use them.

**Proposal (fixer round 2).** Make `lake new`, `lake build` and `lake exe` reading-only rows (`"counts": false`, as `{ s with x := … }` is for chapter 02), in the schedule and the registry together. 09-06 then counts five constructs (`def main : IO Unit`, `Array`, `#[…]`, `a[i]?`, `a[i]!`), back within the cap of six, and the lesson keeps teaching the three commands in LAB and "Your own project" as it does now. The alternative, dropping them from the schedule, loses the schedule's record of where the commands are first taught.

## 2. A long `{{goals …}}` widens the page at phone width

**Evidence.** In the two-handed block "sortlines", `{{goals 09-recursion-and-specs/examples/SortLines@u1}}` rendered as `<code class="goal-inline">` with the target `Sorted (insertionSort (parseNumbers lines))`. `.goal-inline` has `white-space: nowrap` (`site/assets/figures.css`), so at 390 px the document's `scrollWidth` was 440 (measured in Chromium); the inline goal was the only element past the edge outside a scrolling box.

**What the lesson does now.** The sentence names the goal in words and points to the `:::state 09-recursion-and-specs/examples/SortLines@u1 after` in IN YOUR EDITOR. No `⊢` is typed by hand.

**Request (site).** Let `.goal-inline` wrap (`white-space: normal` with `overflow-wrap: anywhere`) or cap it with `max-width: 100%` and its own horizontal scroll. The lesson can then go back to the inline goal.
