---
id: 41-05-st
tier: read-state
minutes: 8
lesson: 41-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Read the report

A team agreed on two statements about a vote tally, in `report/CONTRACT.lean`: a candidate never gets more votes than there are ballots (`tally_le_length`), and counting two piles of ballots separately gives the same total as counting them together (`tally_append`). A teammate's pull request, `report/TallyPR.lean`, says both are proved. It builds with no error and no warning.

Do not start by reading the proofs. Run the course's check of the file against the contract, from the repository root:

```sh
./prove ai-check chapters/41-under-the-hood/exercises/05-st-read-the-report/report/TallyPR.lean --against chapters/41-under-the-hood/exercises/05-st-read-the-report/report/CONTRACT.lean
```

`ai-check` elaborates the file as a copy in a scratch folder and runs the checks of `./prove check` against the contract: each problem line starts with the name of the check that raised it, and one line near the end lists the checks that found nothing.

Answer six questions in `ANSWERS.toml`, next to this README:

1. `changed_statement`: the theorem whose statement is not the one the contract states. Write its short name.
2. `changed_check`: the check that reports it, written as the report writes it.
3. `axiom_theorem`: the theorem whose proof rests on a principle nobody proved. Write its short name.
4. `axiom_footprint`: that theorem's footprint, one of `none`, `constructive`, `classical`, `sorry`, `declared` or `compiler`, in the sense of lesson 41-05.
5. `replay_passed`: did kernel replay pass on this file? Answer `yes` or `no`.
6. `revisit`: the lesson that introduced the statement lock, written `NN-LL`.

Then open `TallyPR.lean` and find, for questions 1 and 3, the line the report points at. Ask yourself which of the two problems a reviewer reading only the proofs would have caught.

File: `chapters/41-under-the-hood/exercises/05-st-read-the-report/ANSWERS.toml`

Done when: `./prove check 41-05-st` prints "goal met".
