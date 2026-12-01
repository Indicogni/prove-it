<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Hints: 02 · Data you define

Four hints for every exercise, the review and the AI item. Open one at a time, and try again after each. On the site they sit behind reveal buttons; in the terminal, `./prove hint <ID>` prints the next level you have not opened, and `./prove hint <ID> 2` prints level 2.

- **Hint 1** restates the task in plain words, and says what the hidden checks evaluate.
- **Hint 2** names the idea from the lesson the task uses: the shape of the type (which constructors, which fields) and the construct that builds or takes apart a value of that shape.
- **Hint 3** gives the first line, or the first case of the `match`.
- **Hint 4** says where the full solution is. It never pastes it here.

Opening hint 3 or 4 marks the item "passed with help". That is recorded on your machine only, and it is an honour system.

Each lesson also has a "check your explanation" section: a good answer and a weak answer to the three EXPLAIN IT prompts in `NOTES.md` (what this code computes, on which inputs it might surprise you, what a test of it can and cannot tell you), and why the weak one is weak. You grade your own notes; nobody else does. Write yours before you read these.

## 02-00 · Lean for people who write proofs, part 2

### 02-00-ex1 hint 1
Write the product of two Gaussian integers as one value of `GaussInt`: a real part and an imaginary part, each an `Int`. You write a function body, not a proof. The hidden checks multiply i by i, and 1 + 2i by 3 + 4i, and compare the real part and the imaginary part of each product with the value on paper. If one fails, the message quotes the check and says that it is false for your answer; it may write `GaussInt.mul i i` with a dot, as `i.mul i`, which is the same function call (dot notation, from the lesson).

### 02-00-ex1 hint 2
Expand (a + b i) ⋅ (c + d i) term by term and replace i ⋅ i by -1. Collect the terms without i (the real part) and the terms with i (the imaginary part). Then build the result with the anonymous constructor `⟨real part, imaginary part⟩`, typed `\<` and `\>`, and read the parts of the inputs with `z.re`, `z.im`, `w.re` and `w.im`. Lean knows nothing about i: the rule i ⋅ i = -1 lives only in your formula.

### 02-00-ex1 hint 3
The real part is `z.re * w.re - z.im * w.im`: the product b i ⋅ d i is b ⋅ d ⋅ (i ⋅ i), which is -(b ⋅ d). The imaginary part collects the two mixed products.

### 02-00-ex1 hint 4
The full solution is `solutions/chapters/02-data-you-define/exercises/00-ex1-multiply-gaussian-integers/GaussMul.lean`, and `EXPLAIN.md` beside it says why the answer is right.

### 02-00-ex2 hint 1
Write two functions on `MyNat`: `MyNat.pred n`, the number before `n` as an `Option MyNat` (`none` for zero), and `MyNat.mul m n`, by recursion on the second argument. `MyNat.add` is supplied. You write function bodies, not proofs. The hidden checks evaluate `pred` on 0, 1 and 4 (expecting `none`, then `some` of 0 and of 3, read with `toNat`), and `mul` on 3 ⋅ 4, 4 ⋅ 0 and 2 ⋅ 1, read with `toNat` (12, 0 and 2). If one fails, its message quotes the check and says that it is false for your answer. Write constructors in patterns as `MyNat.zero` and `MyNat.succ k`, as the course does. Inside these two definitions, named `MyNat.pred` and `MyNat.mul`, Lean would also find a bare `zero` as `MyNat.zero`; outside a definition named `MyNat.…`, a bare `zero` is a new variable that fits every number, and Lean only warns that it "resembles constructor". `none` and `some` are the exception: Lean makes them available everywhere, so they are written bare. If Lean reports "fail to show termination", look for a recursive call that receives `n` itself instead of its piece `k`; the hidden checks are judged once that error is fixed.

### 02-00-ex2 hint 2
`pred` needs no recursion: one row per constructor, and the pattern `MyNat.succ k` already names the number before. Zero has none, so its row gives `none`, not `MyNat.zero`. Each row of `mul` is one of Peano's equations, read from left to right: m ⋅ 0 = 0 and m ⋅ succ k = m ⋅ k + m. The pattern `MyNat.succ k` names the piece `k` inside `n`; the recursive call must receive `k`, so that the calls stop at `MyNat.zero`. Write the sum with the supplied `MyNat.add`.

### 02-00-ex2 hint 3
Both bodies start with `match n with`. For `pred`, the first row is `| MyNat.zero => none` (`none` is written bare, as lesson 02-00's `first` writes it); for `mul`, it is `| MyNat.zero => MyNat.zero`. The second row of `mul` applies `MyNat.add` to one recursive call and `m`.

### 02-00-ex2 hint 4
The full solution is `solutions/chapters/02-data-you-define/exercises/00-ex2-peano-arithmetic/PeanoArith.lean`, and `EXPLAIN.md` beside it says why the answer is right.

### 02-00 check your explanation
**A good answer, about `MyNat.add`:**

- *What this code computes, in my own words:* "`MyNat.add m n` is m + n on Peano's numbers. It takes `n` apart: if `n` is `zero` the answer is `m`, and if `n` is `succ k` the answer is the successor of `m + k`. So it puts one `succ` on top of `m` for every `succ` in `n`."
- *On which inputs it might surprise me:* "None of the closed inputs gives a wrong value, but the work is lopsided. `add two zero` is `two` after one step, while `add zero two` has to unfold `two` twice before it reaches `zero`, so `add n zero = n` is the first row itself, while `add zero n = n` needs an argument about every `n` (chapter 07 returns to this). With a large second argument the chain of calls is long."
- *What a test of it can and cannot tell me:* "A `#guard` or an `rfl` example settles the inputs it names, exactly. It cannot tell me that `add` is commutative or associative for every input: that is a statement about all trees, and it needs a proof by induction, which chapter 08 gives."

**A weak answer:** "It adds two numbers recursively. Nothing surprising. The tests pass, so it is correct."

**Why it is weak:** it does not say which argument the recursion runs on, which is exactly what makes `add n zero` and `add zero n` behave differently, and "the tests pass, so it is correct" claims every input from the few that were tried.

## 02-01 · Structures, and counting inhabitants

### 02-01-ex1 hint 1
`expire s` must return a session whose `expired` flag is `true` and whose `loggedIn` and `revoked` flags are the ones `s` has. The hidden checks evaluate `expire` on four sessions (`current`, a revoked one, a signed-out one and one that has already expired) and read flags of the result, then read `current.expired` once more. If a check fails, its message quotes the check and says that it is false for your answer.

### 02-01-ex1 hint 2
Only one field changes, so the structure update from lesson 02-01 fits: `{ s with … }` copies every field of `s` and replaces the ones you name. A fixed value such as `⟨true, true, false⟩` ignores `s`, and the signed-out and revoked inputs catch it.

### 02-01-ex1 hint 3
The answer starts `{ s with` and names one field.

### 02-01-ex1 hint 4
The full solution is `solutions/chapters/02-data-you-define/exercises/01-ex1-expire-a-session/ExpireSession.lean`. The model answer for `NOTES.md` is `EXPLAIN.md` in the same folder.

### 02-01-ex2 hint 1
`isSituation s` must be `true` for signed out `⟨false, false, false⟩`, active `⟨true, false, false⟩`, expired `⟨true, true, false⟩` and revoked `⟨true, false, true⟩`, and `false` for the other four values. The hidden checks evaluate it on all eight values of `Session`. If a check fails, its message quotes the check and says that it is false for your answer.

### 02-01-ex2 hint 2
Split the situations into two groups. Signed out has every flag `false`. The other three are signed in, with at most one of `expired` and `revoked` set. Write one `Bool` expression for each group with `&&` (and) and `!` (not), and join the two with `||` (or). A test of the two bad flags alone, without `loggedIn`, lets through the zombies where nobody is signed in.

### 02-01-ex2 hint 3
The first group is `!s.loggedIn && !s.expired && !s.revoked`. The second group starts `s.loggedIn && !(`.

### 02-01-ex2 hint 4
The full solution is `solutions/chapters/02-data-you-define/exercises/01-ex2-which-values-are-situations/WhichAreSituations.lean`. The model answer for `NOTES.md` is `EXPLAIN.md` in the same folder.

### 02-01-ex2m hint 1
`Frac.mul f g` must be the product of the two fractions, without reducing it: one half times one third has numerator 1 and denominator 6. `Frac.le f g` must answer whether `f` is at most `g` as numbers, and two fractions that name the same number must each be at most the other. The hidden checks evaluate both on fractions with positive denominators. If a check fails, its message quotes the check and says that it is false for your answer.

### 02-01-ex2m hint 2
A fraction is a structure with two fields, so `Frac.mul` builds one value from two numbers, with the angle brackets. For `Frac.le`, cross-multiply: a/b ≤ c/d exactly when a ⋅ d ≤ c ⋅ b, for positive b and d. Use `≤`, not `<`: one half and two quarters are equal, and `<` says "no" both ways round.

### 02-01-ex2m hint 3
`Frac.mul` is `⟨f.num * g.num, ` followed by the denominator. `Frac.le` starts `f.num * g.den ≤`.

### 02-01-ex2m hint 4
The full solution is `solutions/chapters/02-data-you-define/exercises/01-ex2m-multiply-and-compare-fractions/FracOps.lean`. The model answer for `NOTES.md` is `EXPLAIN.md` in the same folder.

### 02-01 check your explanation
**A good answer, about `Session.mayAct`:**

- *What this code computes, in my own words:* "`mayAct s` is `true` when `s` is logged in, not expired and not revoked, and `false` otherwise. It reads the three flags of one value and builds nothing."
- *On which inputs it might surprise me:* "On the zombie sessions, the values that match no situation. `mayAct` says `false` for every one of them, which is safe, but it says so by accident: it was written for four situations, and other functions, such as `label` and `needsSignIn`, give the same zombie different meanings. A new flag would double the inputs again."
- *What a test of it can and cannot tell me:* "Each `#eval` settles one session. `Session` has only eight values, so eight tests would settle every input of `mayAct`; they would still not tell me that `mayAct` agrees with the rest of the code about what a zombie means, or that the type should allow zombies at all."

**A weak answer:** "It checks whether the user can act. It might surprise me on bad sessions. Tests show it is correct."

**Why it is weak:** it does not say which flags are read or how they combine, "bad sessions" does not name the zombie values or what `mayAct` returns for them, and "tests show it is correct" claims more than tests settle: each test settles the input it tried, and no test checks that two functions agree on what a zombie means.

## 02-02 · Inductive types are trees

### 02-02-ex1 hint 1
`answer` must be the tree of 2 ⋅ (3 + 4), built from `Expr.num`, `Expr.add` and `Expr.mul`. The hidden checks evaluate the number your tree stands for, which must be 14, and then compare your tree with the tree of 2 ⋅ (3 + 4), part by part. If a check fails, its message quotes the check and says that it is false for your answer: `value answer == 14` is the number check, and `answer == expected` is the shape check.

### 02-02-ex1 hint 2
Find the operation that is done last: it is the constructor at the top of the tree. In 2 + 3 ⋅ 4 that is the sum, so `twoPlusProduct` starts with `Expr.add`. In 2 ⋅ (3 + 4) the brackets make the sum happen first, so the sum is the subtree. If the number check passes and the shape check fails, your tree has the right value but its parts in another order.

### 02-02-ex1 hint 3
The tree starts `Expr.mul (Expr.num 2) (`.

### 02-02-ex1 hint 4
The full solution is `solutions/chapters/02-data-you-define/exercises/02-ex1-build-the-expression-tree/BuildTheTree.lean`. The model answer for `NOTES.md` is `EXPLAIN.md` in the same folder.

### 02-02-ex2 hint 1
`decode` must return `some Phase.signedOut` for 0, `some Phase.active` for 1, `some Phase.expired` for 2, `some Phase.revoked` for 3, and `none` for every other number. The hidden checks evaluate `decode` on 0, 1, 2, 3, 4 and 100 and ask whether each result equals the expected one. If a check fails, its message quotes the equation, such as `decode 4 = none`, and says "failed: Lean computed a different value": your `decode` gave something else for that number.

### 02-02-ex2 hint 2
A status code is a number, so compare it with `==` in a chain of `if … then … else`, one test per code. The result type is `Option Phase`: wrap each phase with `some`, and give the numbers that are not status codes `none`. If 4 or 100 fails, look at the last `else`; if 0 fails, check which number each phase belongs to.

### 02-02-ex2 hint 3
The body starts `if code == 0 then some Phase.signedOut` and the next line starts `else if code == 1 then`.

### 02-02-ex2 hint 4
The full solution is `solutions/chapters/02-data-you-define/exercises/02-ex2-decode-a-status-code/DecodePhase.lean`. The model answer for `NOTES.md` is `EXPLAIN.md` in the same folder.

### 02-02-ex2m hint 1
`fourLeafTrees` must list every binary tree with exactly four leaves, each once. The hidden checks evaluate three things on your list: every tree has four leaves, no tree appears twice, and the list is as long as the number of such trees. If a check fails, its message quotes the check and says that it is false for your answer: the one with `leaves t == 4` is the leaf check, the one with `eraseDups` is the duplicate check, and the one with `length` is the count.

### 02-02-ex2m hint 2
Every tree with more than one leaf is a `BinTree.node l r`, and its leaves are the leaves of `l` plus the leaves of `r`. So split the four leaves between the two sides of the final: 1 and 3, 2 and 2, or 3 and 1. A side with one leaf is `BinTree.leaf`; a side with two leaves has one tree; a side with three leaves has the two trees of `threeLeafTrees`. List every combination.

### 02-02-ex2m hint 3
The split 1 and 3 gives two trees. The first is `BinTree.node BinTree.leaf (BinTree.node BinTree.leaf (BinTree.node BinTree.leaf BinTree.leaf))`.

### 02-02-ex2m hint 4
The full solution is `solutions/chapters/02-data-you-define/exercises/02-ex2m-five-brackets/FiveBrackets.lean`. The model answer for `NOTES.md` is `EXPLAIN.md` in the same folder.

### 02-02 check your explanation
**A good answer, about `decode`:**

- *What this code computes, in my own words:* "`decode code` tests `code` against 0, 1, 2 and 3 in turn and returns `some` of the phase that number stands for. Every other number gives `none`, which means 'not a status code'. It builds an `Option Phase` value and computes nothing else."
- *On which inputs it might surprise me:* "On every number above 3: a corrupt record or a code from a newer service version decodes to `none`, and the caller must decide what that means. If I had ended the chain with `else some Phase.revoked`, 7 would decode as a revoked session without any warning. And on a renumbering: if the old service changes its codes, `decode` still compiles and is silently wrong."
- *What a test of it can and cannot tell me:* "Each `example … := rfl` settles one input: the hidden checks cover 0 to 4 and 100. They cannot tell me what happens at 5 or 1000; that every number above 3 gives `none` I know from reading the chain, and only a theorem about every `code` would check it."

**A weak answer:** "It converts numbers to phases. It might surprise me on wrong numbers. The tests show it works."

**Why it is weak:** it does not say what happens to a number that is not a status code (`none`, not an error and not a default phase), "wrong numbers" names no input, and "the tests show it works" claims more than six evaluated inputs settle.

**If you did the math variant, a good answer about your `fourLeafTrees`:**

- *What this code computes, in my own words:* "A list of binary trees, each with four leaves. Every such tree is a `node l r` whose two sides share the four leaves as 1 and 3, 2 and 2, or 3 and 1, so I listed every tree for each split, and each split gives trees that no other split gives."
- *On which inputs it might surprise me:* "On shapes: the two sides of a node are ordered, so a tree and its mirror image are two different values even though they have the same leaves. Missing a mirror image, or writing one tree twice, is the easy mistake."
- *What a test of it can and cannot tell me:* "The hidden checks evaluate my list: every tree has four leaves, no tree appears twice, and the length is right. Together they pin down the list for this one leaf count. They say nothing about trees with five leaves, and the reason my split covers every tree is an argument about all trees, which needs induction."

**A weak answer:** "It lists the trees with four leaves. The checks pass, so the list is complete."

**Why it is weak:** it does not say how the list was built, so nothing explains why no tree is missing, and it treats passing checks as the reason, when the reason is the split by the leaves of the two sides.

## 02-03 · Pattern matching and structural recursion

### 02-03-ex1 hint 1
`Phase.mayAct p` must be `true` when `p` is `Phase.active` and `false` for the other three phases. The hidden checks evaluate it on each of the four phases and compare the result with that answer. If a check fails, its message quotes the check and says that it is false for your answer, such as `Phase.expired.mayAct == false`.

### 02-03-ex1 hint 2
`Phase` has four constructors, so the `match` has four rows, one per constructor, each giving `true` or `false`. Lesson 02-03 argues for listing every constructor instead of ending with `_`: when someone adds a fifth phase, a listed `match` stops the build and asks what the new phase may do, and a wildcard answers for it without asking. This item refuses a `_` row: `./prove check` reports it as "not allowed in this exercise". If Lean says a case is missing, the line after the message names the phase that has no row, by its short name such as `revoked`, because inside a `Phase.…` definition the namespace `Phase` is open.

### 02-03-ex1 hint 3
The body starts `match p with` and its first row is `| Phase.signedOut => false`.

### 02-03-ex1 hint 4
The full solution is `solutions/chapters/02-data-you-define/exercises/03-ex1-every-phase-listed/PhaseMayAct.lean`. The model answer for `NOTES.md` is `EXPLAIN.md` in the same folder.

### 02-03-ex2 hint 1
`countActive ps` must be the number of entries of `ps` that are `Phase.active`. The hidden checks evaluate it on four lists and compare each result with the right count: the empty list, a list of four phases with two active ones, a list with no active phase, and a list of three active phases. If a check fails, its message quotes the check and says that it is false for your answer, which shows the list it was tried on.

### 02-03-ex2 hint 2
Write it the way lesson 02-03 writes `length`: a row for `[]`, and rows for a list with a first element, each calling `countActive` on the tail `rest`. Here a list that starts with `Phase.active` and a list that starts with any other phase give different answers, so they need different rows. Rows are tried from the top, and `_ :: rest` fits every non-empty list, so it must come after the `Phase.active` row; in the other order, Lean refuses the `Phase.active` row as one that can never be reached. If Lean reports "fail to show termination" and "failed to eliminate recursive application", look at the call it names: each recursive call must get `rest`, never the whole list again. The hidden checks are judged once that error is fixed.

### 02-03-ex2 hint 3
The body starts `match ps with` and its first row is `| [] => 0`. The second row starts `| Phase.active :: rest =>`.

### 02-03-ex2 hint 4
The full solution is `solutions/chapters/02-data-you-define/exercises/03-ex2-count-active-sessions/CountActive.lean`. The model answer for `NOTES.md` is `EXPLAIN.md` in the same folder.

### 02-03-ex2m hint 1
`t.leaves` must be the number of leaves of `t` (the players) and `t.nodes` the number of nodes (the matches). The hidden checks evaluate both on three brackets you have not seen (a single leaf, six players, eight players), compare each result with the right count, and check that each of those brackets has one more leaf than it has nodes. If a check fails, its message quotes the check and says that it is false for your answer, such as `six.nodes == 5`.

### 02-03-ex2m hint 2
`BinTree` has two constructors, so each function has two rows: one for `BinTree.leaf` and one for `BinTree.node l r`. A node row calls the function on both subtrees, `l` and `r`, and combines the two answers, like the lower panel of figure I44. Decide what a single leaf counts as: it is one player, and it plays no match. Then decide what a node adds to the counts of its two sides: no player of its own, and one match. If only the leaf checks fail, look at the `BinTree.leaf` rows; if only the node checks fail, look at what the `BinTree.node` row adds. This item refuses `-`: count the matches by recursion, not as the players minus one.

### 02-03-ex2m hint 3
GAP g1 starts `match t with` and its first row is `| BinTree.leaf => 1`. GAP g2 has the same two patterns, in the same order; its first row is `| BinTree.leaf => 0`.

### 02-03-ex2m hint 4
The full solution is `solutions/chapters/02-data-you-define/exercises/03-ex2m-count-the-matches/TournamentCount.lean`. The model answer for `NOTES.md` is `EXPLAIN.md` in the same folder.

### 02-03-ex3 hint 1
Write two function bodies, not proofs. `Expr.eval e` is the number the tree `e` stands for, and `Expr.size e` is how many constructors the tree has. The hidden checks evaluate `eval` on the three sample trees, a lone number, a deeper tree that only the checks build and a product with zero inside it, and `size` on the lone number, the first and third samples and the deeper tree. They compare each result with ordinary arithmetic or with the nodes counted on paper. If a check fails, its message quotes the check and says that it is false for your answer; it may print `(Expr.num 0).mul deep` for `Expr.mul (Expr.num 0) deep`, which is the same tree written with a dot.

### 02-03-ex3 hint 2
`Expr` has three constructors, so each function is `match e with` and three rows, one per constructor, as in lesson 02-03. The rows for `Expr.add a b` and `Expr.mul a b` name the two parts, and each part is a smaller `Expr`. Call the function you are writing on each part (`a.eval` and `b.eval`). That is structural recursion: every call gets a piece of what it was given, so the calls end. Then combine the two results. For `size`, a node counts itself once, plus what its parts count.

### 02-03-ex3 hint 3
The first rows are `| Expr.num n => n` for `eval` and `| Expr.num _ => 1` for `size`: a number stands for itself, and it is one node. If `2 + 3 * 4` comes out right and `(2 + 3) * 4` does not, compare the operation in each row with the name of its constructor. A swapped row can give the right answer on one tree and the wrong one on the next.

### 02-03-ex3 hint 4
The full solution is `solutions/chapters/02-data-you-define/exercises/03-ex3-evaluate-an-expression/EvalExpr.lean`. The model answer for `NOTES.md` is `EXPLAIN.md` in the same folder.

### 02-03 check your explanation
**A good answer, about `countActive`:**

- *What this code computes, in my own words:* "`countActive ps` is the number of entries of `ps` that are `Phase.active`. It walks the list one cons at a time: the empty list counts 0; a list that starts with `Phase.active` counts one more than its tail; a list that starts with any other phase counts the same as its tail. Each call gets the tail, so the calls end at `[]`."
- *On which inputs it might surprise me:* "The empty list gives 0 from the first row alone, with no call. A list with no active phase also gives 0, but only after walking the whole list. A long list makes one call per entry. And if `Phase` gains a constructor, `countActive` compiles unchanged: the `_ :: rest` row counts the new phase as not active, which is right here only because 'active' is the one phase that counts."
- *What a test of it can and cannot tell me:* "The hidden checks settle the four lists they try. They cannot tell me the count is right for any other list. Two things do hold for every list: Lean accepted the `match` as exhaustive, and every call is on a smaller list, so `countActive` answers for every input. That the answer is the right count for every list is a statement about all lists, which needs a proof by induction (chapter 08)."

**A weak answer:** "It counts the active sessions. Empty lists might be a problem. The tests pass, so it is correct."

**Why it is weak:** it repeats the function's name instead of saying how the rows count, "might be a problem" does not say what the empty list gives or why, and "the tests pass, so it is correct" claims more than four evaluated lists settle; it also misses what Lean did check for every input (every case has a row, every call stops).

**For the math core exercise, `BinTree.nodes`,** a good answer says that a leaf counts 0 and a node counts one match plus the matches of both subtrees, so `nodes` counts the matches of a knockout bracket; that a lone leaf, a walkover, gives 0 matches, and that a lopsided bracket and a balanced one with the same number of players play the same number of matches; and that the hidden checks settle three brackets, while "players = matches + 1" for every bracket is a theorem about all trees, proved by induction in chapter 08. A weak answer says "it counts the nodes recursively, and the tests pass", which names no row, no input and nothing the tests leave open.

## 02-04 · Make illegal states unrepresentable

### 02-04-ex1 hint 1
You write the body of one function, not a proof. The hidden checks evaluate `bearerToken` on six inputs and compare each result with the right `Option Nat`, for example that an active session with `expiresAt` 200 gives `none` at time 200. If a check fails, its message quotes the check and says that it is false for your answer.

### 02-04-ex1 hint 2
Write `match s with` and one row per constructor, each written with its type's name. Ask of each row: does this constructor carry a token at all? Only one does. In that row, the answer depends on the clock: compare `now` with `expiresAt` using `if … then … else`.

### 02-04-ex1 hint 3
The body starts `match s with`, and its first row is `| SessionState.signedOut => none`. In the `SessionState.active` row, name the token and the expiry time so that the answer can use them. The doc comment of `SessionState` says that `expiresAt` is the first moment the session is no longer valid. So at `now = expiresAt` the answer is `none`. Which comparison, `now < expiresAt` or `now ≤ expiresAt`, gives `none` there?

### 02-04-ex1 hint 4
The full solution is `solutions/chapters/02-data-you-define/exercises/04-ex1-hand-out-a-token/BearerToken.lean`, and `EXPLAIN.md` beside it says why the boundary matters.

### 02-04-ex2 hint 1
You write the body of one function, not a proof. The hidden checks evaluate `revoke` on five inputs and compare each result with the right session: a signed-out session, two active sessions, and two sessions that are revoked a second time for a different reason. If a check fails, its message quotes the check and says that it is false for your answer.

### 02-04-ex2 hint 2
Write `match s with` and one row per constructor. For each row, ask what the session should become: does a signed-out session have a user to revoke? Which pieces of an active session does a revoked session keep? And what should happen to a reason that is already on record?

### 02-04-ex2 hint 3
In the `SessionState.active user _ _` row, build `SessionState.revoked user reason`. In the `SessionState.revoked` row, give the reason a name of its own, such as `firstReason`, and build the same revoked session again from `user` and `firstReason`, so the `reason` argument is ignored there.

### 02-04-ex2 hint 4
The full solution is `solutions/chapters/02-data-you-define/exercises/04-ex2-keep-the-first-reason/RevokeKeepsReason.lean`, and `EXPLAIN.md` beside it says why each row is right.

### 02-04 check your explanation
**A good answer, about `revoke` from the core exercise:**

- *What this code computes, in my own words:* "`revoke s reason` ends a session. A signed-out session stays signed out, because there is no user to revoke. An active session becomes revoked for the same user and the given reason; its token and expiry time are dropped, since a revoked value cannot hold them. A session that is already revoked comes back unchanged."
- *On which inputs it might surprise me:* "A second revoke: revoking `svc-api` for a logout after its key leaked still says the key leaked, because the first reason wins. Someone expecting the latest reason would be surprised. A signed-out session: revoking it does nothing, so a caller cannot tell from the result that it asked for something pointless."
- *What a test of it can and cannot tell me:* "Each hidden check shows the result on one input, exactly. Five checks cover five inputs; they say nothing about other users or other reasons, although the function never looks at the user's name, so I expect the same behaviour. Showing it for every input needs a proof, which later chapters teach."

**A weak answer:** "It revokes the session. Nothing surprising. The tests pass, so it is correct."

**Why it is weak:** it does not say what happens to each of the three shapes, it misses the two inputs the lesson is about (a second revoke keeps the first reason; a signed-out session stays signed out), and "the tests pass, so it is correct" claims more than five evaluated inputs can show.

## 02-05 · How Lean finds `+`, `==` and a printer: classes and instances

### 02-05-ex1 hint 1
Write the body of `instance : Add Vec2`: a value that tells Lean how to add two vectors. You write no proof. The hidden checks evaluate `v + w`, `v` plus the zero vector, and `w + v`, and compare each with the expected vector using `==`. If a check fails, its message quotes the check and says that it is false for your answer.

### 02-05-ex1 hint 2
A class is a structure, and an instance is a value of that structure. `Add Vec2` has one field, `add`, a function that takes two vectors and returns one. The file writes `instance : Add Vec2 where` and `add a b :=`, so your GAP is the function's result: one `Vec2`, built from its two coordinates with angle brackets `⟨ ⟩`.

### 02-05-ex1 hint 3
The body is `⟨a.x + b.x, ` followed by the `y` coordinate, written the same way, and a closing angle bracket. Check that the `y` coordinate reads `a.y`, not `a.x`.

### 02-05-ex1 hint 4
The full solution is `solutions/chapters/02-data-you-define/exercises/05-ex1-add-two-vectors/VecAdd.lean`, and `EXPLAIN.md` beside it says why it works.

### 02-05-ex2 hint 1
Write the body of `instance : ToString Phase`: a value that turns each of the four phases into text. You write no proof. The hidden checks evaluate `toString` on each phase and on the list `[Phase.active, Phase.revoked]`, and compare each result with the expected text using `==`. If a check fails, its message quotes the check and says that it is false for your answer.

### 02-05-ex2 hint 2
`ToString Phase` is a structure with one field, `toString`, a function from `Phase` to `String`. The file writes `instance : ToString Phase where` and `toString p :=`, so your GAP takes `p` apart with `match`, one row per constructor (lesson 02-03). List all four constructors: a wildcard row `_` would also catch every phase added later, and print it with the same text.

### 02-05-ex2 hint 3
The first lines are:

```text
    match p with
    | Phase.signedOut => "signed out"
```

Add one row for each of the other three phases, in any order.

### 02-05-ex2 hint 4
The full solution is `solutions/chapters/02-data-you-define/exercises/05-ex2-print-a-phase/PhasePrinter.lean`, and `EXPLAIN.md` beside it says why the list check passes too.

### 02-05-ex2m hint 1
Write two instance bodies: the negative of a remainder, `-a`, and subtraction, `a - b`, at type `Mod5`. The numerals and `+` are supplied. You write no proof. The hidden checks evaluate `-2` and `-0`, `4 + -4`, and `1 - 3`, `4 - 4` and `0 - 1`, all at type `Mod5`, and compare each with the expected remainder using `==`. If a check fails, its message quotes the check and says that it is false for your answer.

### 02-05-ex2m hint 2
The negative of `a` is the remainder that adds to `a` to give 0 modulo 5: for 2 it is 3, for 1 it is 4. In terms of `a.val`, that is 5 minus it, except at 0, where 5 minus 0 is 5, which is not a remainder; one more `% 5` fixes that case. Subtraction is adding the negative, so write it with the file's `+` and your `-`. Subtracting the `val` fields directly fails: natural-number subtraction stops at 0.

### 02-05-ex2m hint 3
GAP g1 is one `Mod5` built with angle brackets from `5 - a.val`, reduced with `% 5`. GAP g2 is `a` plus the negative of `b`, written with `+` and `-`.

### 02-05-ex2m hint 4
The full solution is `solutions/chapters/02-data-you-define/exercises/05-ex2m-negatives-modulo-five/Mod5Neg.lean`, and `EXPLAIN.md` beside it says why the negative of 0 needs the extra `% 5`.

### 02-05 check your explanation
**A good answer, about the `Mod5` negative and subtraction from the math core exercise:**

- *What this code computes, in my own words:* "`-a` is the remainder that adds to `a` to give 0 modulo 5: 5 minus the stored value, reduced once more, so `-2` is 3 and `-0` is 0. `a - b` is `a + -b`, so it goes through the supplied `+`, which reduces again. Lean finds both instances by search when it reads `-` at type `Mod5`."
- *On which inputs it might surprise me:* "The negative of 0: without the last `% 5` it would be stored as 5, a value no other instance produces, and `==` would say it differs from 0. Subtraction past 0: `1 - 3` must be 3, while natural-number subtraction of the stored values would give 0. And a value built with angle brackets, `⟨7⟩`, gets a wrong negative, because `5 - 7` is 0 in `Nat`."
- *What a test of it can and cannot tell me:* "Each hidden check settles one expression. Six checks cannot show that `a + -a` is 0 for every remainder, and they never try a value like `⟨7⟩` that skipped the instances. They do catch the likely slips, a missing `% 5` and subtracting the fields, because those slips change the answers they try."

**A weak answer:** "It does subtraction modulo 5. Negative numbers wrap around. The tests pass, so it works."

**Why it is weak:** it does not say how the negative is computed or why `-0` needs care, "negative numbers wrap around" hides that `Nat` has no negative numbers at all, and "the tests pass, so it works" claims more than six evaluations can show.

**For the code core exercise, the `Phase` printer,** a good answer says that `toString` maps each phase to its text and that the list printer is built from it; that a phase added later stops the build at this `match`, because no wildcard row hides it; and that four checks try all four phases, so for this function the tests do cover every input, while they say nothing about the texts other code expects.

## 02-06 · Effects as values: `Option`, `Except`, `State` and `do`

### 02-06-ex1 hint 1
Write `ratioOfRatios a b c d`: divide `a` by `b`, divide `c` by `d`, then divide the first result by the second. If any of the three divisions has a zero divisor, the answer is `none`. You write no proof. The hidden checks evaluate `ratioOfRatios` on five inputs and compare each answer with `==`. If one fails, its message quotes the check and says that it is false for your answer.

### 02-06-ex1 hint 2
Each division can fail, so chain them in a `do` block over `Option`, as `twoSteps` does in the lesson. `let x ← safeDiv a b` names the quotient `x` when there is one, and ends the whole block with `none` when there is not. The third division is already an `Option Nat`, so it can be the last line as it is, with no `return`. This item refuses `/` written directly: every division goes through `safeDiv`, so that no zero divisor is skipped.

### 02-06-ex1 hint 3
The block starts with `do` on its own line, then `let x ← safeDiv a b`, indented under it. Name the second quotient the same way, then write the division of `x` by it as the last line.

### 02-06-ex1 hint 4
The full solution is `solutions/chapters/02-data-you-define/exercises/06-ex1-chain-two-divisions/RatioChain.lean`, and `EXPLAIN.md` beside it says why the answer is right.

### 02-06-ex2 hint 1
Write `parseLine line`: split the line into a key and a value with `splitKV`, refuse an empty key with the message `"empty key"`, read the value as a port with `parsePort`, and return the key with the port. Every failure is an `Except.error` with the message of the step that failed. You write no proof. The hidden checks run `parseLine` on six lines and turn each result into a line of text, `ok <key> <port>` or `error <message>`, to compare: a good line, a line with no `=`, a value that is not a number, a number that is too large, a line with an empty key, and `=80x`, an empty key with a bad port, which must be refused for the key (so the key check comes before the port is read). If one fails, its message quotes the check and says that it is false for your answer.

### 02-06-ex2 hint 2
This is the lesson's `parseLine` with one more step. In a `do` block over `Except String`, `let (k, v) ← splitKV line` names both sides of the line, or ends the block with `splitKV`'s error. `throw "empty key"` is a step that ends the block with `Except.error "empty key"`. Put the check after the split, where `k` exists, and read the port from `v`, not from `k`.

### 02-06-ex2 hint 3
The block starts with `do` on its own line, then `let (k, v) ← splitKV line`, then `if k == "" then throw "empty key"`, each indented under `do`. Two lines are left: read the port from `v` with `←`, then `return` the pair.

### 02-06-ex2 hint 4
The full solution is `solutions/chapters/02-data-you-define/exercises/06-ex2-parse-a-config-line/ParseConfigLine.lean`, and `EXPLAIN.md` beside it says why the answer is right.

### 02-06-ex2m hint 1
Write `gcdSteps fuel a b`: Euclid's algorithm, with a log of every pair `(a, b)` it visits, in the order it visits them. The log is the state of a `StateM`. With no fuel left, return `a`. Otherwise, log `(a, b)`; then return `a` if `b` is `0`, or go on with `(b, a % b)` and one step less of fuel. You write no proof. The hidden checks run `gcdSteps` with `.run` from a starting log and compare the pair (gcd, final log) with `==`, on four inputs, one of them with too little fuel. If one fails, its message quotes the check and says that it is false for your answer.

### 02-06-ex2m hint 2
Two ideas meet here. The recursion is on `fuel`, a natural number, so take it apart with `match` as in lesson 02-03: one row for `0`, one for `k + 1`. In the step row, the work is a `do` block over `StateM`, as `tick` and `gcdCount` are in the lesson: `modify` makes the new log from the old one. Log first, then decide, so the pairs come out in the order Euclid visits them.

### 02-06-ex2m hint 3
The body starts `match fuel with`, and its first row is `| 0 => pure a`. The second row is `| k + 1 => do`, and the first line of that block is `modify (fun log => log ++ [(a, b)])`. One line is left: an `if` on `b == 0` that returns `a`, or calls `gcdSteps` again with `k`, `b` and `a % b`.

### 02-06-ex2m hint 4
The full solution is `solutions/chapters/02-data-you-define/exercises/06-ex2m-log-euclids-steps/GcdLog.lean`, and `EXPLAIN.md` beside it says why the answer is right.

### 02-06 check your explanation
**A good answer, about `parseLine` in `examples/ConfigParser.lean`:**

- *What this code computes, in my own words:* "`parseLine` turns a line `key=value` into `Except.ok (key, port)` when the line has exactly one `=` and the value is a number below 65536. Otherwise it returns `Except.error` with the message of the first step that failed: no single `=`, not a number, or out of range. After a failed step the later steps do not run, so there is only ever one message."
- *On which inputs it might surprise me:* "`=80` is accepted, with an empty key. `port==80` is refused, because two `=` cut the line into three pieces, although a reader might expect the value `=80`. `port = 80` is refused, because the space stays part of the value, so `" 80"` is not a number. None of these is wrong code; each is a decision nobody wrote down."
- *What a test of it can and cannot tell me:* "Each `#eval` line shows the answer for the one line it tries, and nothing about other lines; the surprises above came from asking which lines nobody tried. What the type tells me holds for every line: a caller cannot use the port without handling the error case."

**A weak answer:** "It parses config lines and returns an error if the line is bad. It could fail on weird input. The tests show it works."

**Why it is weak:** it does not say which lines count as bad or what comes back for each, "weird input" names no input, and "the tests show it works" claims more than tests can: they show the answers for the lines they tried, and `=80` passes every one of them while being accepted with an empty key.

## 02-review · An access table with a wildcard

### 02-review hint 1
Fix the body of `canDo` so that it gives the ticket's answer for every role and every action, then write a three-sentence review comment. You change a function, not a proof, and the three acceptance examples below it stay as they are. The hidden checks evaluate `canDo` on all sixteen role-action pairs and compare each answer with the ticket: anyone may read metrics, a deployer may deploy, an auditor may read the audit log, an admin may do anything, and everything else is denied. If a hidden check fails, its message quotes the pair, as in `canDo Role.viewer Action.readAuditLog == false`, and says that it is false for your answer.

### 02-review hint 2
Lean tries the rows of a `match` from the top and uses the first one whose patterns fit (lesson 02-03), and `_` fits anything. Take the pair the failing example names, an auditor who asks to deploy, and walk it down the rows one by one: which row is the first to fit, and what does that row answer? Then ask which other pairs that row answers for, including pairs nobody listed.

### 02-review hint 3
The ticket names what each role may do and denies the rest. Write it in that shape: one row for each "may" sentence, and the final `| _, _ => false` for "everything else is denied". The auditor's row then names the one action the ticket grants, `| Role.auditor, Action.readAuditLog => true`, and the row `| Role.auditor, Action.deleteCluster => false` has nothing left to do. Then compare every remaining row with a sentence of the ticket: one more row grants something no sentence grants.

### 02-review hint 4
The fixed file is `solutions/chapters/02-data-you-define/review/AccessTable.lean`, and the model answer with its review comment is `solutions/chapters/02-data-you-define/review/REVIEW-ANSWER.md`. Write your own comment in `NOTES.md` before you open the answer.

## 02-ai1 · An assistant fixes the session type

### 02-ai1 hint 1
The assistant claims that a fourth flag, `active`, makes zombie sessions impossible. Your job is to decide whether that is true and to show your evidence as values: one session that is revoked and still allowed to act, and a count of how many such sessions the type allows. The hidden checks evaluate `stillZombie.revoked` and `mayAct stillZombie`, which must both be `true`, and compare your count with the number of values in `allSessions4` that are revoked and marked active. If a check fails, its message quotes the check and says that it is false for your answer.

### 02-ai1 hint 2
Read `mayAct` in `output/Session4.lean.txt`: which fields does it look at? Then look for the line that keeps `active` in step with the other three flags. Lesson 02-01 counted the values of a structure of `Bool` fields as one free choice per field. A value of `Session4` chooses its four flags independently, so a value with `revoked := true` can choose `active` freely too.

### 02-ai1 hint 3
`stillZombie` starts `{ loggedIn := true, expired := false, revoked := true,` and you choose the last field. For the count, fix the two fields the question names, then count the ways to choose the two fields left over, the way 02-01 counted `Session`; the `#eval` line in step 4 of the README confirms it.

### 02-ai1 hint 4
The solved file is `solutions/chapters/02-data-you-define/ai/1-boolean-soup/BooleanSoup.lean`, and the verdict with its evidence is `solutions/chapters/02-data-you-define/ai/1-boolean-soup/ANSWER.md`. Write your own verdict in `NOTES.md` before you open the answer.
