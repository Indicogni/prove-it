---
id: 20-03-st
tier: read-state
minutes: 8
lesson: 20-03
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# The insert simp kept

A teammate's request counter derives `BEq` and `Hashable` for its key type, `ClientId`. The counter runs, but `simp [bump]` does not prove that a bump adds one: it stops and leaves a goal. Read that goal, find out what was missing, and then prove a fact about two bumps in a file where the key type derives `DecidableEq` and `Hashable`.

1. Open `chapters/20-programs-that-do-things/demos/HashMapDerivedBEq.lean` and put the cursor at the end of the line `simp [bump]` in `bump_count`. The Infoview shows the unsolved goal. Or, from the repository root:

   ```sh
   ./prove goals chapters/20-programs-that-do-things/demos/HashMapDerivedBEq.lean
   ```

2. Which `==` does the counter use? Add the line `#synth BEq ClientId` just above `end HashMapDerivedBEq`, read the instance Lean names, and answer question 1 in `ANSWERS.toml` in this folder. Then delete the line, so that the file matches the course again.
3. Copy the demo into a scratch file of your own (keep `import Std.Data.HashMap` at the top) and change its deriving clause to `deriving BEq, ReflBEq, LawfulBEq, Hashable`, the form from lesson 20-02's fold "proving the promise yourself". Add `#synth LawfulBEq ClientId` and answer question 2: the instance Lean names. Look at `simp [bump]` in the copy too: what changed?
4. In `TwoBumps.lean`, start the proof of `bump_twice` with `simp only [bump]` and read the goal. Answer question 3: how many times does `insert` appear on the left side of the `=`?
5. Prove `bump_twice`: two bumps for the same client add two to its count.

The file is `chapters/20-programs-that-do-things/exercises/03-st-the-insert-simp-kept/TwoBumps.lean`.

Done when: `./prove check 20-03-st` prints "goal met: pass".
