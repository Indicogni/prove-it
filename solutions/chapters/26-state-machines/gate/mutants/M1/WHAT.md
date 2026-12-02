<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
Sets `Inv` to `True`: it holds at the start and every step keeps it, which is all an invariant has to do.

Fails: `inv_agreement` does not build (`omega` cannot rule out a state with a commit and an abort, because `True` says nothing about the counts). An invariant also has to give the safety property.

lesson: 26-03
