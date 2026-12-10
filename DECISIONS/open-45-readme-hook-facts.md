<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-45-readme-hook-facts: the chapter 45 README hook without its three counts

Status: resolved 2026-12-09 (see the last section). Before: workaround shipped; waits on `DECISIONS/open-45-02-ai-item-output-facts.md` (engine). Recorded 2026-12-08 by the chapter 45 docs writer.

## Evidence

`node site/build.mjs` reported `unknown fact key "45-proofs-in-an-ai-world/ai/1-green-report/output/Scoreboard" (not in generated/facts/)` three times at `chapters/45-proofs-in-an-ai-world/README.md:17`. The cause is in `open-45-02-ai-item-output-facts.md`: once `ai/1-green-report/` became an item with its own `check.toml`, `./prove dev facts` no longer visits `output/Scoreboard.lean`.

## What the chapter does now

The README hook says that Lean agrees the agent's file builds and points to lesson 45-02, whose reveal quotes the generated `ai-check` report of that build (`{{output 45-proofs-in-an-ai-world/ai/1-green-report/output/Scoreboard.aicheck}}`, whose `elaborated:` line shows it). This is the wording lesson 45-02 already uses for the same claim.

Restore table (apply when the engine request lands):

| File | Now | Restore |
|---|---|---|
| `chapters/45-proofs-in-an-ai-world/README.md`, the paragraph after the quoted agent line | "Lean agrees that the agent's file builds: lesson 45-02 shows the report of a check that starts from that build." | "Lean agrees. Checked on its own, the agent's file has {{fact 45-proofs-in-an-ai-world/ai/1-green-report/output/Scoreboard errors}} errors, {{fact 45-proofs-in-an-ai-world/ai/1-green-report/output/Scoreboard warnings}} warnings and {{fact 45-proofs-in-an-ai-world/ai/1-green-report/output/Scoreboard sorries}} uses of `sorry`." |

## Request

None beyond `open-45-02-ai-item-output-facts.md`.

## Engine owner resolution (Mastery fixes, 2026-12-09)

Restored: the hook reads "Lean agrees: checked on its own, the agent's file has {{fact … errors}} errors, {{fact … warnings}} warnings and {{fact … sorries}} uses of `sorry`." (the README's wording had moved to "Lean agrees that the file builds", so the restore keeps its next sentence).
