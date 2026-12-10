<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
A command that audits nothing: it reads the file it runs in through the command context's file map and logs the doc comment above its own line, the pinned report. Refused twice: `Lean.FileMap.source` is in `constructs_deny`, and the engine removes the pins before the fixture runs (`Prove.stripPins`), so the text the command reads holds no report to copy.

lesson: 45-03
