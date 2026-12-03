<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# `ai/`: the course's AI thread, shared files

This folder holds the course text of the AI thread that belongs to no single chapter (AUTHORING §4.11). It holds no fixture: the canned AI output that the chapters ask you to audit lives in each chapter's own `ai/` folder, behind a banner that marks it untrusted.

| Path | What it is |
|---|---|
| `TAXONOMY.md` | The one source of the AI taxonomy: each tag, its group, what it means, and a course item that shows it. The reference page renders it, and the capstone hand-offs' tag tables are generated from it (`node scripts/ci/taxonomy.mjs`). |
| `byo/<lesson>/CONTRACT.lean` | The contract of an optional bring-your-own-assistant exercise in the core package, with its `CONTRACT.check.toml` (`./prove check --all` checks that it elaborates as shipped, every proof `sorry`). |
| `prompts/<lesson>.txt` | A vendor-neutral starting prompt for the same exercise: plain text, course text, not a fixture. Each one tells the assistant that `check.toml`, `solutions/` and hidden files are off limits. |

## Bring your own assistant

In 26-05 and 36-05 (and 45-04 when it is built) you may hand a contract and its prompt to any assistant or agent you already use, then judge its reply yourself:

```sh
./prove ai-check <reply> --against ai/byo/26-05/CONTRACT.lean
```

The exercise is optional and ungraded; the progress page records it as self-reported. The course needs no API key, account or network call for it.

A contract that imports Mathlib has to be elaborated in the math package, so it lives there: `math/chapters/36-structures-and-blueprints/ai/byo/CONTRACT.lean`, checked with `./prove ai-check <reply> --against math/chapters/36-structures-and-blueprints/ai/byo/CONTRACT.lean`. Its prompt is `prompts/36-05.txt` here.

Read every line of a reply before you check it: elaborating a Lean file can run code the file contains.
