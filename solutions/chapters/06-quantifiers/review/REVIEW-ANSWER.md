<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Review 06: model answer

**The flaw.** `folderRule` has the type `∀ u d, member u → inFolder d → canView u d`. A `∀` is a
function (lesson 06-01), and this one takes four arguments in a fixed order: first a user `u`,
then a document `d`, then a proof that `u` is a member, then a proof that `d` is in the folder.
The teammate wrote `folderRule d alice hd hAlice`: the document first and the user second, and the
two proofs swapped as well. Lean fills the binders from left to right, and the first argument already does
not fit. The error names the argument `d`, gives its type `Doc`, and says that type
`User` was expected in the application `folderRule d`. The report shows this one error for the line;
the swapped proofs would fail next, once the data arguments are in order.

**The fix.** Pass the arguments in the order of the binders:

```lean
  intro d hd
  exact folderRule alice d hAlice hd
```

`apply folderRule` followed by `exact hAlice` and `exact hd`, one bullet each, also passes: `apply`
reads `alice` and `d` off the goal `canView alice d`, so no order can go wrong there.

**The review comment (three sentences).**

> `folderRule` is a function whose binders come in the order user, document, member proof, folder
> proof, and `folderRule d alice hd hAlice` passes the document where the user goes, so Lean stops
> at the first argument and reports that `d` has type `Doc` where a `User` is expected.
> Lean does not sort arguments by their types; it fills the binders left to right, so the order of
> the binders in the rule's statement is the order you must write.
> Read the rule's statement before you apply it (or hover it in the editor), and when the goal
> already names the user and the document, `apply folderRule` lets Lean fill them for you.

**Why the PR description did not help.** "Two lines, no axioms" describes the proof the teammate
meant to write, and "flaky since the toolchain bump" explains away a red build without reading it.
The error itself names the exact argument and the two types; one minute with it is the whole review.
