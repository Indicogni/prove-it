---
id: 43-03-ex1
tier: warm-up
minutes: 5
lesson: 43-03
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Name it yourself

`intro_h` from lesson 43-03 introduces a hypothesis under a name its user cannot type: hygiene marks the macro's `h` as its own, and Lean shows it as `h✝`. Write the version that lets the user choose the name.

1. In the GAP `s1`, declare a tactic macro `intro_as`. Its syntax is the word `intro_as` followed by one name (an `ident` argument). It stands for `intro` with that name.
2. In `keep` and `swap_args`, introduce each hypothesis with your tactic under a name of your choice, then finish the proof using those names.
3. Run the check. The course's hidden checks use `intro_as` with names your file never mentions, and then refer to the hypothesis by that name.

A macro you write runs while Lean reads the file, during your check too.

File: `chapters/43-macros/exercises/03-ex1-name-it-yourself/IntroAs.lean`

Done when: `./prove check 43-03-ex1` prints "goal met: pass".
