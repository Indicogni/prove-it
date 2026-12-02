<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-09 Backticks in lesson titles show literally in the H1 and the page title

Status: resolved 2026-12-01 by the site owner. Before: open (site owner: `site/lib`). Not blocking. Recorded 2026-12-01 by the chapter 09 fixer, round 1.

## Evidence

Lessons 09-04 (`title: "`partial`, fuel and `partial_fixpoint`"`) and 09-05 (`title: Verifying `insert``) show the backticks as characters in the page's `<h1>` and `<title>` (built pages under `dist/learn/prove-it/09-recursion-and-specs/04-…/` and `05-…/`). Other chapters with code in titles have the same problem.

## What the chapter does now

Nothing; the titles follow CURRICULUM and `chapter.json`.

## Request

Render inline code spans in lesson titles: `<code>` in the H1, the lesson lists and the navigation, and the plain text without backticks in `<title>` and other attribute contexts.

**Site owner, 2026-12-01: resolved.** Code spans in a `title:` render as `<code>` in the H1, lesson lists, navigation, cards and course figures, and as plain text in `<title>`, descriptions and the JSON data (`titleHtml`, `titleText` in `site/lib/md.mjs`). Chapters may restore their backticked titles.
