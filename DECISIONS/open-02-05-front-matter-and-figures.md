<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-02-05 Lesson 02-05: two construct tokens, a figure inside a fold, a borrowed figure

Status: engine side triaged 2026-12-08, nothing engine-side open (verified) ("Engine owner triage (Mastery pre-flight, 2026-12-08)", below); earlier status: integrator requests resolved 2026-12-01 by the integrator ("Integrator resolution", below); open. Part 1 is blocking for 02-05's "lint: 0 errors" (§16.2); part 2 is worked around (round 1); part 3 is closed. Recorded 2026-12-01 by the 02-05 lesson builder. Site requests resolved 2026-12-01 by the site owner (2; a note under each).

## 1. Two construct tokens cannot be written in front matter (site, engine, or integrator)

Same cause as `open-02-01-front-matter-constructs.md`, `open-02-02-front-matter-constructs.md` and `open-01-03-front-matter-constructs.md`.

**Evidence.** `chapter.json` schedules 02-05's constructs as `[class, instance, deriving Repr, BEq, DecidableEq, Hashable, [C α], #synth, OfNat]` (six items). Written so, `node site/build.mjs` reports "flow list for "constructs" may hold only scalars" and "missing front-matter key "constructs"", and `./prove dev gen --check` reports "front matter does not parse", which drops the lesson's commits from `PREDICT.md`. The flow-list parsers split on every `,` (so the `deriving` item becomes four) and reject any item with `[` or `]`, quoted or not. A third trap: the engine's `Common.FrontMatter` cuts a line at the first ` #`, so an unquoted `#synth` item also breaks the list; `"#synth"` in double quotes parses in both parsers.

**What the lesson does now.** `constructs: [class, instance, "#synth", OfNat]`: it parses, and each tool reports one error, "constructs … differs from the schedule in chapter.json". Round 1 (2026-12-01) narrowed the lesson to `deriving Repr, BEq` (decide, `DecidableEq` and `Hashable` move to 03-01, which needs them), so the schedule token now names two classes the lesson no longer shows; the respelling below should use `deriving` alone. The `[ ]` binder is taught in REASON as planned.

**Request.** As in open-02-01: accept double-quoted flow-list items that contain `,`, `[` or `]` in both parsers (site `md.mjs`, engine `Common.FrontMatter`), comparing the unquoted text with `chapter.json`; or respell the two schedule tokens (for example `deriving` and `instance binder`) in `chapter.json`, the schedule data and the registry rows together.

**Restore when resolved:** `constructs: [class, instance, "deriving Repr, BEq, DecidableEq, Hashable", "[C α]", "#synth", OfNat]`, or the respelled row; then rerun `node site/build.mjs` and `./prove dev gen --check`.

## 2. Figure I18 cannot sit inside a `:::deeper` fold (site)

**Evidence.** The register places I18 in 02-05 "`:::deeper` only" (`figures/figures.json`), and the brief puts it in the universes fold. `site/lib/md.mjs` refuses any directive inside another: "directives never nest (:::figure inside :::deeper)". Lessons cannot use a Markdown image instead (the renderer has no image syntax, and an `<img>` would not be themed).

**What the lesson does now.** The universes fold at the end of REASON ("Every type has a type") quotes `demos/UniverseGlimpse.lean` and describes the floors in words; the figure directive is left out, and the front matter still lists I18. `figures/I18-universe-tower.svg` is drawn and ready (themed classes only, viewBox 300 wide).

**Request.** Allow the body-less `:::figure` inside `:::deeper` (and `:::preview`), rendered inside the fold. Then insert, as the last line of the fold, before its closing `:::`:

```text
:::figure I18 caption="What you're looking at: values have types, ordinary types have the type Type, and Type has the type Type 1, one floor up, with no top floor." misread="you need universes to write ordinary proofs"
```

Chapter applied, round 1 (chapter 02 fixer, 2026-12-01): I18 is now placed in the trunk, directly after the closing `:::` of the universes fold "Every type has a type" in 02-05 REASON, with this directive (the caption points back to the fold):

```text
:::figure I18 caption="What you're looking at: the tower of the fold above: values have types, ordinary types have the type Type, and Type has the type Type 1, one floor up, with no top floor." misread="you need universes to write ordinary proofs"
```

The SVG's bottom note changed from "ordinary code works on the bottom two floors" to "values live in types; the universes are Type, Type 1, and so on", because values are not a universe floor. When figures may sit inside `:::deeper`, move the directive into the fold, as its last line.

**Site owner, 2026-12-01: resolved.** A body-less `:::figure` (and `:::instances`) may sit inside `:::deeper` or `:::preview`, and its caption stays off the core clock with the fold. I18 can move into the universes fold.

## 3. Figure I153 is not drawn yet (chapter 01; record)

I153 (binder kinds, home 01-04) is listed in 02-05's front matter and register placement, and `chapters/01-values-types-functions/figures/` has no `I153-*.svg` on 2026-12-01. 02-05 leaves the directive out and shows the three binder kinds as a table in REASON ("How Lean finds `+`"). When the SVG exists, insert directly after that table:

```text
:::figure I153 caption="What you're looking at: three binder kinds and who fills each argument: you for ( ), Lean by unification for { }, Lean by instance search for [ ]." misread="implicit means optional"
```

(the misread is the register row of chapter 01's `figures.json`). A line in `open-02-requests.md` §3 points here.

Chapter applied, 2026-12-01 (chapter 02 integrator): the SVG exists; the directive above is in place after the binder table. §3 is closed for the chapter.

## 4. New demo (record)

`demos/TwoPrinters.lean` (with `.check.toml`, `expect = "pass"`) pins what 02-05 says about the two printer classes: `Repr` versus `ToString` output for one vector, list printers built from either, "No deriving handlers have been implemented for class `ToString`", and `#eval` using a hand-written `ToString` when a type has no `Repr`. It uses `++` and string literals (rows `append`, `str-lit` in `open-02-registry.md`); demos are not policed.

## Integrator resolution (2026-12-01)

- **§1: resolved.** The registry key `deriving Repr, BEq, DecidableEq, Hashable` is respelled `deriving` (registry, schedule, `chapter.json`, front matter), since the lesson now shows only `Repr` and `BEq`; `[C α]` keeps its spelling as a quoted front-matter item. 02-05 also lists the `#check`-card classes `Add`, `Mul`, `BEq`, `Repr`, `ToString`, `Hashable` (constants, uncounted).

## Engine owner triage (Mastery pre-flight, 2026-12-08)

- Done (verified), part 1 engine half: quoted items with brackets and commas parse (02-05 writes `"[C α]"`, `"#synth"`); `./prove dev gen --check` is clean. No engine item open.
