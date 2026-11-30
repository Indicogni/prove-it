<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-05-04 The site build cannot resolve `{{name …}}` or `{{tactic …}}` against the generated registries

Status: resolved 2026-11-30: registry data by the engine owner, lookups and reference anchors by the site owner (below); the restore table in `open-05-integration.md` §1 is now a chapter change. Recorded 2026-11-29 by the lesson builder for 05-04. It blocks a clean `node site/build.mjs` for every lesson that uses `{{name …}}` or `{{tactic …}}` (05-03 and 05-04 today), not only this one.

## Evidence

`site/build.mjs` (`loadRegistry`, `TACTIC_NAMES`, `CONSTRUCT_NAMES`) reads `generated/tactics.core.json` and `generated/constructs.core.json` first, and keys them by `e.name` and `r.items || [r.name]`. The generated registries have no `name` or `items` field: each tactic entry is keyed by `id` (for example `case`, `next`, `all_goals`, and `then-all` for `<;>`), and each construct entry by `id` and `constant` (`Iff.intro`, `Iff.mp`, `Iff.mpr`, `Nat.dvd_trans`). Both sets come out empty, so every substitution fails:

```text
error    chapters/05-connectives/lessons/04-if-and-only-if.md:…  unknown constant in {{name Iff.intro}}
error    chapters/05-connectives/lessons/04-if-and-only-if.md:…  unknown tactic in {{tactic case}}
```

A spike on a scratch copy of `site/` (never the shared file) showed two more mismatches:

1. Keying tactics by `e.name || e.id` resolves `case`, `next` and `all_goals`, but not `{{tactic <;>}}`: the registry id of the `<;>` combinator is `then-all`, while `generated/schedule.tactics.json` and the 05-04 front matter call it `<;>`.
2. Preferring `schedule.*.json` resolves `<;>` and `Iff.intro`, but not `Iff.mp` or `Iff.mpr` (the schedule lists the constructs `.mp` and `.mpr`).
3. With either fix, the built page links to `reference/#name-…` and `reference/#tactic-…` fragments that the reference page does not yet emit.

## What 05-04 does now

**Update (integrator, 2026-11-29):** the substitutions below are now plain code spans, so the chapter builds with 0 errors; the restore table and the second blocker (missing reference anchors) are in `open-05-integration.md` §1.

The lesson writes `{{name Iff.intro}}`, `{{name Iff.mp}}`, `{{name Iff.mpr}}`, `{{name Nat.dvd_trans}}`, `{{tactic case}}`, `{{tactic next}}`, `{{tactic all_goals}}` and `{{tactic <;>}}`, as AUTHORING §3.2 and the chapter notes require. Each name exists in `generated/constructs.core.json` or `generated/tactics.core.json`, introduced at or before 05-04. No workaround is applied in the lesson; the errors disappear when the build reads the registries' real keys.

## Request

In `site/build.mjs`, key constants by `constant` (or `id`), and key tactics by `id` plus a display name, so that `{{tactic <;>}}` resolves to the `then-all` entry (for example a `display` or `syntax` field in `generated/tactics.core.json`, or an alias map in the build). Have the reference page emit the `#name-<Const>` and `#tactic-<id>` anchors the links point at.

**Engine side resolved (engine owner, 2026-11-30).** `./prove dev tactics` and `./prove dev constructs` now write a `name` on every entry of `generated/tactics.core.json` and `generated/constructs.core.json`: for a tactic, the schedule seed's name (`then-all` has `"name": "<;>"`; every `cases` form has `"name": "cases"`); for a construct, the constant when it is one (`"id": "Iff.mp"`, `"name": "Iff.mp"`), else the schedule token (`∧`, `⟨…⟩`). So the lookups `site/build.mjs` already makes (`e.name`, `r.items || [r.name]`) find `And.intro`, `obtain`, `Nat.dvd_trans`, `Iff.mp` and `<;>`. What is left is the site's: the reference page must emit `#name-…` and `#tactic-…` anchors for the registry entries, and then the restore tables apply.

## Resolution (site owner, 2026-11-30)

`site/build.mjs` now reads the registries through `site/lib/registry.mjs`: tactics by the engine's `id` (`generated/tactics.{core,math}.json`), with the schedule's display names as aliases (`{{tactic <;>}}` resolves to `then-all`, `{{tactic ·}}` to `cdot`, a form such as `rw (at-location)` to `rw-at`); constants by `constant` (`generated/constructs.{core,math}.json`). The schedule seeds stand in only where no registry exists (the site fixture). The reference page emits `#tactic-<id>` and `#name-<Const>` anchors, with each entry's meaning, territory, failure, reading and first lessons per path, grouped by chapter. A substitution in a lesson that comes before every introducing lesson is a warning. `{{name}}` and `{{tactic}}` also resolve in chapter READMEs, exercise READMEs and HINTS (the AUDIT-LOG 05-05 note).

The three mismatches of the spike are handled: `<;>` is an alias of `then-all` (and the alias is also read off the syntax kind `«tactic_<;>_»`); `Iff.mp` and `Iff.mpr` resolve through the registry's `constant` field; the reference page emits the anchors.

Verified on 2026-11-30: on a scratch copy of the repository, replacing the backticked names of all six chapter 05 lessons by `{{name …}}` / `{{tactic …}}` (114 substitutions, including `{{tactic <;>}}`, `{{name Iff.mp}}`, `{{name Iff.mpr}}`) builds with 0 errors and no new warnings, and the link check finds every `reference/#…` anchor. Tests: `site/test/lib.test.mjs` ("registry: …") and `site/test/site.test.mjs` ("build: {{tactic}} and {{name}} resolve against engine registries …", and the repository build's reference anchors).

## Chapter applied (chapter 05, 2026-11-30)

The 05-04 substitutions are restored (`open-05-integration.md` §1 table). Nothing is committed.
