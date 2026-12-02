<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
This file is task text written by the course, not a fixture. `PR.md` and the teammate's proofs are the fixture.

# Review 33: the toy key's facts

A teammate opened a pull request with three facts for the toy RSA key of lesson 33-05: 59 is
prime, 509 is prime, and 5 shares no factor with 29464. Read `PR.md` for their description. Then
review the change the way you would review any proof: let a tool find the problem before you read
closely.

1. Run the check and read the whole report, not only its last line:

   ```
   ./prove check 33-review
   ```

   As shipped, the report shows the file in its starter state. Delete the three `-- GAP` markers
   at the ends of the teammate's lines and run the check again: now every check runs on their
   proofs. Which lines does it flag, and what does each message say the tactic trusts?

2. Run `./prove axioms math/chapters/33-number-theory/review/ToyKeyFacts.lean`. Compare each
   theorem's axiom list with the three standard axioms, and with what the PR description says the
   proofs check.

3. Test the PR's claim about `decide`. Put `decide` in place of one `native_decide` at a time, and
   run the check after each. Which of the three facts goes past `decide`'s limit, and which do
   not? `math/chapters/33-number-theory/demos/ReviewDecidePrime.lean` pins what you should see.

4. Fix the proofs inside the GAP regions, with no compiled evaluation. Where `decide` works, it
   may stay. For the fact where it stops, lesson 33-01 showed a tactic that settles
   `¬ Nat.Prime 30031` where `decide` reaches the same limit (`demos/DecideLimits.lean`); it
   settles primality of a concrete number too. Leave the statements as they are, and delete the
   `-- GAP` markers when you are done.

5. Write a review comment of three sentences for the teammate: what the proofs trust, why the
   course's grader refuses them, and how to prove the facts instead. `./prove notes 33` writes
   `math/chapters/33-number-theory/NOTES.md` with one section per lesson and no section for this
   item: add a heading `## 33-review` at the end of the file yourself, and put the comment under
   it.

Done when: `./prove check 33-review` prints "goal met: pass". Then compare your comment with
`math/solutions/chapters/33-number-theory/review/REVIEW-ANSWER.md`.
