<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-02 A generated, abridged instance-search tree for 02-05 (engine and site)

Status: engine requests resolved 2026-12-01 by the engine owner ("Engine owner resolution", below; deferred items carry a line estimate); resolved 2026-12-01 by the site owner (`:::instances`, read from the pinned trace); the engine half is no longer needed. Before: open, not blocking. Owner: engine (trace extraction) and site (a `:::tree`-like renderer). Recorded 2026-12-01 by the chapter 02 fixer, round 1.

## Evidence

AUTHORING §3.6 rule 5: instance-search trees are pictures of Lean behaviour and must be generated, never drawn. CURRICULUM's 02-05 line asks for "the instance-search tree in a core skin (I34, generated from `trace.Meta.synthInstance`, abridged)". No generator exists, so I34 was hand-drawn. Round 1 found that the drawn I34 misrepresented the real trace: `demos/InstanceSearchTrace.lean` pins two candidate list instances (`instReprList` and `instReprListOfReprAtom`), each opening the subgoal `Repr Session`, and the drawing showed one.

## What the chapter does now

I34 is redrawn as a concept figure with no Lean names: a goal ("a printer for a list"), two candidates, each opening the same smaller goal ("a printer for one element"), both failing; then the version where the element type has a printer. The real, unabridged trace is quoted only inside the `:::deeper` fold of 02-05 from the pinned demo.

## Request

A generated, abridged tree from a pinned `set_option trace.Meta.synthInstance true in #synth …` block: one node per goal, one edge per `apply` with the instance name, the leaf marked "no instances" or "found", in the I34 visual grammar. Then 02-05 can place it next to the concept figure, as `:::tree` does for goal trees.

**Site owner, 2026-12-01: resolved.** Site renderer, without waiting for an extractor: `:::instances <key>[#n] caption="…" [misread="…"]` reads the n-th `#guard_msgs`-pinned `set_option trace.Meta.synthInstance true in #synth …` block of `chapters/<key>.lean` (Lean's own text, checked on every build), and draws one card per goal, one "apply <instance>" edge per candidate with the goals it opened, and the leaves "no instances" or "found", with a text view (`site/lib/instances.mjs`). On `demos/InstanceSearchTrace` it shows both candidates opening `Repr Session`. The directive may sit in a `:::deeper` fold. The engine half (an extracted data file) is no longer needed for this figure.

## Engine owner resolution (2026-12-01, round 2)

Each engine request of this file, as answered by the engine owner. Deferred items carry the line estimate that owner ruling 0006 #24 requires; the engine measures 13,611 lines after this round (`AUDIT-LOG/engine.md`).

- **Request (engine):** **No engine change needed.** The site owner resolved it from the pinned trace (`:::instances`, status line above).
