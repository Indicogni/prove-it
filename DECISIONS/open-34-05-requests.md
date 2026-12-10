<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-34-05 Requests from lesson 34-05 (binomial coefficients)

Status: resolved 2026-12-02 ("3. The Core 34-05-ex2 supplies the hockey-stick statement (deviation from §3.3 Stage IV; fixer round 1, 2026-12-02)"). Recorded 2026-12-02 by the 34-05 lesson builder.

## 1. Figure I3405b, the masks grouped by bits on

**Evidence.** `chapter.json` gives 34-05 the I3405 placement with the note "revisit: the masks grouped by how many bits are set". The I3405 drawn for 34-01 (`figures/I3405-subsets-as-four-bit-masks.svg`) shows three example masks (empty, bits 2 and 0, full), not the grouping. 34-05 therefore shows I3405 with a caption for what it draws, and lists the 2-subsets of `Finset.range 4` with `{{fact 34-combinatorics/demos/SubsetsBySize#twoOfFour eval}}`.

**What the chapter does now.** The variant is drawn and waits, unreferenced, at `math/chapters/34-combinatorics/figures/I3405b-masks-grouped-by-bits-on.svg` (all sixteen masks in five columns by bits on; no numbers printed; title states the claim; `role="img"`, full `desc`, figure classes only).

**Request.**

1. Add the register row to `figures/figures.json` (after I3405) and `I3405b` to `figures_home` in `chapter.json`:

   ```json
   { "id": "I3405b", "title": "The four-bit masks grouped by bits on", "form": ["S"],
     "placements": [ { "lesson": "34-05" } ],
     "misread": "a subset is an ordered list of its elements" }
   ```

2. Add `{ "id": "I3405b" }` to the 34-05 `figures` list in `chapter.json`, and change the I3405 note there to "revisit: the 34-01 masks, beside the I3405b grouping".
3. Then the 34-05 builder (or the integrator) adds `I3405b` to the lesson's front matter `figures` and inserts, in `lessons/05-binomial-coefficients.md`, directly after the `:::figure I3405 …` line:

   ```
   :::figure I3405b caption="What you're looking at: all sixteen masks, sorted into columns by how many bits are on; the column for k bits on holds the k-subsets, so its size is (4 : ℕ).choose k." misread="a subset is an ordered list of its elements"
   ```

## 2. Construct rows

No new rows beyond `open-34-construct-rows.md`. The lesson and its items use `Nat.choose`, `Nat.choose_succ_succ'`, `Nat.choose_zero_right`, `Nat.choose_self`, `Nat.choose_one_right`, `Nat.choose_symm`, `Finset.powersetCard`, `Finset.card_powersetCard` (34-05 row there), and also `Nat.choose_zero_succ`, `Nat.choose_succ_succ`, `Nat.choose_eq_zero_of_lt`, `Nat.choose_two_right`, `add_pow`, `Finset.sum_range_one` and `Nat.factorial` (cards in `demos/BinomialCards.lean`, `demos/SumLemmas.lean`). Please add these to the 34-05 row of that request. All three 34-05 items set `search = true`; the prose names constants in code spans.

## Chapter applied (integrator, 2026-12-02)

§1 applied as requested: register row I3405b after I3405 in `figures/figures.json`; `I3405b` in `figures_home` and in the 34-05 `figures` of `chapter.json`; the I3405 34-05 note now reads "revisit: the 34-01 masks, beside the I3405b grouping" in both files; `I3405b` in the lesson's front matter and the `:::figure I3405b` directive right after the I3405 one. Viewed in the built page at 1280 and 390 px, light and dark: no overflow. §2 (construct rows) stays open with `open-34-construct-rows.md`.

## 3. The Core 34-05-ex2 supplies the hockey-stick statement (deviation from §3.3 Stage IV; fixer round 1, 2026-12-02)

**Evidence.** A round-1 reviewer noted that §3.3 Stage IV cores are a blank page including statements, while `exercises/05-ex2-hockey-stick/HockeyStick.lean` locks `hockey_stick (n k : ℕ) : ∑ i ∈ Finset.range (n + 1), i.choose k = (n + 1).choose (k + 1)`. Having the learner state it from an English description, graded by kills as in 34-01-ex2, needs a learner-written statement with a sum in it: the `∑` notation is refused in learner regions (`open-34-02-requests.md` §1, blocking for chapter release), and a statement graded by kills needs a learner definition (`ColumnSum n k`, say) with vocabulary lists, kills at known values and a family theorem, which is a new item rather than a fix.

**What the chapter does now.** The statement stays supplied; the GAP comment is a one-line goal and the recipe moved to hint 2, as for the other items. The lesson's other Stage IV moves (34-01-ex2, 34-02-ex2, 34-03-ex2) have the learner write the statement.

**Request.** Once `open-34-02-requests.md` §1 lands, rebuild 34-05-ex2 as a kills item: the learner writes `ColumnSum n k` ("the entries of column `k`, from row 0 to row `n`, added up") and the file locks `holds_…` at known values (`ColumnSum 3 1 = 6`, `ColumnSum 4 2 = 10`), a kill for the off-by-one range, and the hockey stick about the learner's definition. Chapter 34 lead or integrator.
