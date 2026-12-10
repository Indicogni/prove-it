<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-site Phase 5: requests from the site owner to other owners

Status: resolved 2026-12-09 ("Docs owner (Phase 5, 2026-12-09)"). Recorded 2026-12-09 by the site owner.

## Evidence

The Phase 5 site findings (AUDIT-LOG/site.md, "Phase 5: the site findings") each have a part that lives in a file the site owner does not own. Lesson 00-05 was being edited by its owner while the site fixes landed, so the site did not touch it.

## Requests

1. **Owner 00, lesson 00-05.** (a) Where the lesson says every way ends at `./prove doctor`, add the Windows form in the same sentence: "Windows, local install: type `.\prove.cmd` wherever this course writes `./prove`." (b) Link the new page `/learn/prove-it/computer/` ("Your computer: files, folders and the terminal") from the setup section, for a reader to whom terminal, file and folder are new; the words table defines them in one row each, and the page explains them with a figure for Windows and one for macOS.
2. **Docs owner, README.md "Who it is for".** After "You need some programming in any language, or some proof-based mathematics. Not both.", add the home page's line: "New to both? Take Essentials on the Both lens: chapters 01 and 02 teach programming from zero." and link `https://indicogni.com/learn/prove-it/computer/`.

## What the site already does

The exercise list on every lesson starts with a one-line Windows note; Settings has a "Linux, macOS / Windows" choice that rewrites every `./prove` command and its Copy text to `.\prove.cmd`; the Start page's "Before you install", the home page's "Who it is for" and the reference page's workbench card link `/computer/`.

## Docs owner (Phase 5, 2026-12-09)

- **1 (a): done.** 00-05 "Check the workbench": "Every way ends at the same command, at the repository root (Windows, local install: type `.\prove.cmd` wherever this course writes `./prove`)". The setup section and its "Get the course and open a terminal" fold say the same.
- **1 (b): done.** 00-05 "Set up, one of three ways" links `/learn/prove-it/computer/` in the sentence that leads into getting the course and opening a terminal.
- **2: done.** README.md "Who it is for" carries the line, with the link to `/computer/`.
