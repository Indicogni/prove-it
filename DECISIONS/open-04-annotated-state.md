<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-04 Callouts on a generated proof state

Status: resolved 2026-12-01 by the site owner (`labels=` on `:::state`). Before: open question (site owner). Recorded 2026-11-30 by the chapter 04 fixer (round 1). Not blocking.

## Evidence

`CURRICULUM.md` asks 04-01 for "a real Infoview state, annotated (I8, generated)". Figures may not draw Lean behaviour (AUTHORING §3.6 rule 5), and `:::state` renders a state with no way to attach labels to its lines.

## What the chapter does now

04-01 shows `:::state 04-the-proof-state/demos/StateAnatomy@k1 before` (a real card with a case tag, objects, hypotheses, a dagger name and the goal), followed by a bullet list that names each line. Figure I8 draws the same parts with placeholder boxes and no Lean text.

## Request

An optional label list on `:::state`, for example

```text
:::state 04-the-proof-state/demos/StateAnatomy@k1 before labels="case=case tag; p q r=objects; hp=hypothesis; x✝=a name Lean made; goal=the goal"
```

rendered as callouts beside the matching lines, keyed by the line's first name.

**Site owner, 2026-12-01: resolved.** `:::state <key>@<anchor> before labels="case=…; p q r=…; hp=…; x✝=…; goal=…"`: each key names a line by its hypothesis names (all of them, or the first), `case` or `goal`, and the label shows beside that line; a key no line matches fails the build.
