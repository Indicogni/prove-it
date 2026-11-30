---
id: 05-05-ex2
tier: core
minutes: 8
lesson: 05-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Catch the clash

A teammate wrote four facts about a locked account in the share policy: this user is an owner, owners are signed in, locked accounts are not signed in, and this account is locked. Every theorem they proved about the account built green. That is the warning sign.

1. Prove `lock_rules_clash`: the four facts give `False`. Find the two facts that end up contradicting each other through the rules.
2. The fact "this user is an owner" was a stray, copied from another account. The corrected theorem, `locked_not_owner`, drops it and is proved for you: with the same three rules, a locked account's user is not its owner. Finish its witness, `locked_not_owner_witness`. Its statement is the conclusion `¬owner` with the values put in, `¬False`. The line `apply locked_not_owner False False True` is supplied, so the check applies the theorem at `owner := False`, `signedIn := False` and `locked := True`; you prove each hypothesis that remains, one GAP per hypothesis. Put the cursor in each GAP to see that hypothesis after the substitution, and close it with `decide`, as in lesson 05-05.

File: `chapters/05-connectives/exercises/05-ex2-catch-the-clash/PolicyClash.lean`

Done when: `./prove check 05-05-ex2` prints "goal met: pass".
