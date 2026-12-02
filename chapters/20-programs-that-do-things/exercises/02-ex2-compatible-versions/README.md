---
id: 20-02-ex2
tier: core
minutes: 8
lesson: 20-02
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Compatible versions

A package resolver treats two releases as compatible when their major and minor numbers agree, since a patch release (the third number, as in 1.4.**2**) changes no interface. Someone wrote that rule as the `==` of `Version`. It is a useful test, and it is not equality. Prove three facts that show the difference, in the order of the file.

1. `compat_ne`: releases 1.4.2 and 1.4.7 are different values. A `≠` goal is an arrow into `False`: assume the two are equal, and split the equation; the patch numbers 2 and 7 cannot match.
2. `version_not_lawful`: no `LawfulBEq Version` instance can exist. Assume one, `h`, and use its field `h.eq_of_beq`: it turns a proof that two releases are `==` into a proof that they are equal. Releases 1.4.2 and 1.4.7 are `==` (`by decide` computes it), and `compat_ne` refutes the equality. Lesson 20-02 does the same for clock hours.
3. `contains_not_mem`: a list can contain a release in the sense of `contains` without that release being an element. Name a one-release list and a compatible release that is not in it, prove the `contains` part by computation, and the `∉` part with `simp`.

The third fact is why `List.contains_iff_mem` asks for `LawfulBEq`: without it, the lemma would be false.

The file is `chapters/20-programs-that-do-things/exercises/02-ex2-compatible-versions/CompatibleVersions.lean`. A math variant of the same skill is `20-02-ex2m`; do either.

Done when: `./prove check 20-02-ex2` prints "goal met: pass".
