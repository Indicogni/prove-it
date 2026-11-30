---
id: 04-06-ex1
tier: warm-up
minutes: 5
lesson: 04-06
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Fix the names

The share rule says that a user who may comment on a document and is signed in may share it: `shareRule : canComment → signedIn → canShare`. A teammate states the same rule with the two conditions in the other order, `signedIn → canComment → canShare`, and proves it like this (`chapters/04-the-proof-state/demos/SwappedNamesShare.lean`):

```lean
theorem may_share (signedIn canComment canShare : Prop)
    (shareRule : canComment → signedIn → canShare) :
    signedIn → canComment → canShare := by
  intro hComment hSigned -- @at n1 -- @safe
  apply shareRule -- @at n2 -- @choice
  · exact hComment -- @at n3 -- @safe
  · exact hSigned -- @at n4 -- @safe
```

Lean underlines both `exact` lines. Lesson 04-06 shows where the mistake really is.

1. Read the worked proof `may_comment` at the top of the starter: it repairs the swapped names of `demos/SwappedNames.lean`, one name per `intro` line.
2. Fill the one GAP: prove `may_share`. Give each condition a name that says what it proves, in the order the statement lists them, then use the rule. `trivial` is turned off for this item.

The file ends with a witness for each theorem: the theorem applied to concrete truth values, which `./prove check` proves once your proof is done.

Repo path: `chapters/04-the-proof-state/exercises/06-ex1-fix-the-names/FixTheNames.lean`

Done when: `./prove check 04-06-ex1` prints "goal met: pass".
