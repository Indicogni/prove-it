---
id: 45-01-ex1
tier: warm-up
minutes: 5
lesson: 45-01
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Keep the suggestion

Put two boards end to end, and the total of the long board is the sum of the two totals. The statement is supplied and locked; the proof is blank. Prove it with the baseline of lesson 45-01: the search tools that ship with Lean and run on your machine.

1. Open `KeepSuggestion.lean` in your editor. In the GAP of `total_append`, replace `sorry -- GAP` by `try?` and read the list it prints in the Infoview.
2. Read each call with the questions of lesson 10-04 and the key "how to read this list" of lesson 45-01: has the course taught every word in it, does it name what the proof uses, and can you say why it works? Set aside each call that fails one. Shrink the one you keep until you can read it.
3. In `ANSWERS.toml`, next to this README, say which tactic in the first line of the list splits the proof into cases. Then put that line in the GAP in place of `try?`, delete `[= total]` from it, run the check, and record whether it still closes the goal.
4. Delete `try?`, keep the call you chose (keep the `>>>` and `<<<` lines), and run `./prove check 45-01-ex1`.

Why `try?` itself is refused here: a proof that says `try?` tells the next reader nothing about which tactic ran or what it needed, and its list can change with the next Lean version. The check refuses every search tactic (`try?`, `exact?`, `apply?`, `rw?`, `simp?`, `show_term`) in the answer. You use them while you work, and hand in what they found.

If the check refuses a call you pasted, read the refusal, then choose another call from the list.

Working only in the terminal? `./prove check` prints the list of `try?` as an `information:` message above its refusal of `try?`, and the raw log named on the last line of the check's output (`raw log: …`) keeps a copy: search it for `Try these`.

Repo path: `chapters/45-proofs-in-an-ai-world/exercises/01-ex1-keep-the-suggestion/KeepSuggestion.lean`

The check reports the two files one after the other; the answers file is done when it prints "goal met: every answer matches the protected answers (2 questions)".

Done when: `./prove check 45-01-ex1` prints "goal met: pass".
