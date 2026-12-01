<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-01-06 Lesson 01-06: construct count and anchors after `open … in`

Status: open (integrator for §1, engine owner for §2). Recorded 2026-12-01 by the 01-06 lesson builder. Not blocking: the lesson, its exercises and its demos pass; §1 is one site lint error, §2 only limits which lines can carry a fact.

## 1. The schedule gives 01-06 eight constructs; the lint allows six

**Evidence.** `node site/build.mjs` prints:

```text
error    chapters/01-values-types-functions/lessons/06-names-and-where-they-live.md:1  at most six new constructs per lesson, library constants aside (found 8, §3.7)
```

The lesson's `constructs` front matter is copied exactly from `chapters/01-values-types-functions/chapter.json` (`./prove dev gen --check` reports no difference): `[open, open … in, protected, private, section … end, variable, export, :::deeper]`. Two of the eight are not constructs the learner writes: `:::deeper` marks that `export` is shown only in a `:::deeper` fold (the curriculum line for 01-06 says "`export` in a `:::deeper` fold"), and `export` itself is never written by a learner. 02-02 has the same pattern (`mutual, :::deeper`, found 7) and the same error.

**What the chapter does now.** Nothing: the front matter must match the schedule, and the builder does not edit `chapter.json`'s `constructs` or the lint.

**Request.** Either (a) let the lint skip `:::deeper` and the constructs it marks as deeper-only when it counts (a schedule convention for "shown only in a fold"), or (b) move `export` out of the counted list in the schedule (for example as a `:::deeper`-only row), and drop the `:::deeper` marker entry. With either change 01-06 counts six.

## 2. `-- @at` anchors on an `#eval` that follows `open … in` produce no fact

**Evidence.** In a draft of `examples/ShopNames.lean`, the lines

```
open Shop in
#eval Cart.size 3 -- @at partial
```

(and the same shape with `open Library in` and `open Wallet in`) produced no `ShopNames#partial` fact after `./prove dev facts --only 01`, while plain `#eval … -- @at full` lines in the same file did. The `open … in` command wraps the `#eval`, and the extractor apparently looks only for a top-level `#eval` node.

**What the chapter does now.** `examples/ShopNames.lean` keeps its anchored `#eval` lines out of `open … in` commands. The library's line uses `open Library` inside `section Books … end Books`, which also teaches that a section ends an `open`. The `open … in` lines carry no anchor; their values are quoted from `#guard_msgs` fences in `demos/NamesResolve.lean` and `demos/ProtectedNames.lean`.

**Request.** Record `eval` (and `line`) facts for an anchored `#eval` nested in `open … in` (and, if cheap, `set_option … in`), so lessons can point the cursor at such lines.

## Fixer round 1 (2026-12-01)

Still open, and the round-1 review agrees with request (b): drop the `:::deeper` marker from the 01-06 row (it is not a construct), and mark `export`, shown only in a `:::deeper` fold, as not counted. With `open … in` and `private` registered, 01-06 then counts six. The lesson's front matter will copy the new row.
