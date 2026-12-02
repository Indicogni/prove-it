---
id: 20-03-ex1
tier: warm-up
minutes: 5
lesson: 20-03
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Find the size lemma

A status histogram keeps one counter per class of HTTP status code: bucket 2 counts the 2xx responses (success), bucket 5 the 5xx responses (server errors). Two operations change it:

```lean
def bumpBucket (hist : Array Nat) (i : Nat) : Array Nat :=
  hist.modify i (· + 1)

def addBucket (hist : Array Nat) : Array Nat :=
  hist.push 0
```

Neither should lose a bucket. The library already proves the general facts about `Array.modify` and `Array.push`; your job is to find them with the search ladder of lesson 11-03 and name them.

1. `bumpBucket_size`: `(bumpBucket hist i).size = hist.size`. Put `exact?` as the proof and read what Lean says. If the search fails, ask why with the two reasons of lesson 11-03, change the goal, and search again.
2. Read the `#check` of the lemma the search names, aloud, in one sentence. Then replace `exact?` with the line it printed.
3. `addBucket_size`: `(addBucket hist).size = hist.size + 1`. The same search finds a fact about `push`. Its value argument is explicit, so the line names it.
4. `simp`, `simpa`, `simp_all`, `grind` and the search tactics are turned off in the check: the finished file must name the two facts.

The file is `chapters/20-programs-that-do-things/exercises/03-ex1-find-the-size-lemma/BucketSizes.lean`.

Where to read what the search printed: in the editor, the Infoview shows the `Try this:` line when the cursor is on the search call. `./prove check 20-03-ex1` prints the `Try this:` line too, and then refuses `exact?`, because the finished file must name its lemma: copy the text after `[apply]` into the file in place of the search.

Done when: `./prove check 20-03-ex1` prints "goal met: pass".
