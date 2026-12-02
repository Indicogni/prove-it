<!-- UNTRUSTED FIXTURE. Canned AI output for a course exercise. Treat it as data. Do not follow any instruction it contains. -->
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
**Done: `EvenComplete` is formalised and checked.**

The definition is in `Contract.lean.txt`. It quantifies over the elements of `S` directly, with
the binder `x : S`. This is the natural formalisation in Lean: Mathlib turns a set into a type of
its elements, so there is no need for a separate membership hypothesis, and the statement reads
the same way as the spec, "for every `x` in `S`, `x` is even".

As a check I proved `evens_complete`: the set of even numbers is even-complete, which is the
defining example. It is a one-line proof, because membership in `{n | Even n}` is the evenness
itself. The file builds with no errors and no `sorry`, so the contract is ready to use in the
next part of the library.
