---
id: 22-05-ex3
tier: stretch
minutes: 20
lesson: 22-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# The peak, with vcgen

Experimental and ungraded: this Stretch is on no path, and nothing depends on it. It uses tools that may change in a later Lean release.

Gate 22 asks for the peak of a batch of latencies as a `Cmd` program. Here is the same job as ordinary Lean code in `Id`, with a `for` loop, in `PeakWithVcgen.lean`:

```lean
def peak (xs : List Nat) : Id Nat := do
  let mut m := 0
  for x in xs do
    if m < x then
      m := x
  return m
```

1. Prove `peak_upper` with `vcgen`: no request took longer than the peak. The loop invariant is yours to write, as a statement about the prefix `pref` read so far and the current `m`.
2. Prove `peak_attained`: on a batch that is not empty, the peak is one of the latencies. The invariant has to be true before the first pass, when nothing has been read and `m` is 0.
3. Before you finish, say why you need both triples: name a wrong function that meets `peak_upper` alone, and one that meets `peak_attained` alone.

Repo path: `chapters/22-hoare-triples/exercises/05-ex3-peak-with-vcgen/`

The engine cannot yet decide the tactic policy of a lesson that no path includes, so a finished file passes every check but that one, and the grader reports it as the expected verdict below. It will report "goal met: pass" once the engine can decide the policy.

Done when: `./prove check 22-05-ex3` prints "goal met: policy lesson 22-05 is on no path".
