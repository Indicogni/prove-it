<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 26-ai3 · Answer

**Verdict: correct.** Tag: `correct`. Revealed by: `mutation`.

The reply meets the contract. The evidence:

- `./prove ai-check … --against contract/CONTRACT.lean` reports no problem: every statement of the contract is proved, with the contract's statements, and the definitions `capacity`, `Bucket`, `Act`, `Step`, `allows`, `spec` and `inputs` are unchanged. The axiom lists are short: `propext` for `next_complete` (from `simp`), none for `next_sound` and `next_serves`, and no `sorryAx` or native axiom anywhere.
- The mutant report at the end of the same output: every systematic mutant of `next` that elaborates is killed by `spec` on `inputs`, so the team's test tells this handler apart from its one-line edits (a guard `<` turned into `≤`, a `+ 1` turned into `+ 2`, the branches of an `if` swapped, …).
- `next_sound_mine`, your own proof of the contract's `next_sound`, passes `./prove check 26-ai3`; the witness applies it to the request on a bucket of two tokens, so the statement is not about nobody.
- The kills `kills_overfill` and `kills_serve_empty` are proved: the team's test rejects a handler that fills a full bucket and one that serves a request on an empty bucket.

What the evidence does not cover: `spec` runs on the eight inputs in `inputs`, so a wrong handler that differs from `next` only on other buckets would pass the test. The theorems `next_sound` and `next_complete` cover every bucket, and they are what the verdict rests on; the mutant report shows that the test, too, has teeth. The message says "I did not change `allows`, `spec` or `inputs`"; `ai-check` confirms it (definitions unchanged), which is the only reason to believe it.
