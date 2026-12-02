---
id: 08-05
title: Strong and functional induction
minutes: 36
track: core
branch: spine
lane: none
for_paths: []
experimental: false
explain: proof
introduces: [induction (using), fun_induction, fun_cases]
constructs: [Nat.strongRecOn]
requires: []
lens: both
lab: proof-theater
lab_model: 08-induction/examples/PairsFun
figures: [I57, I151]
recall: [08-04-a, 08-01-a, 05-06-a]
skills: [reading-goals, abstraction]
milestone: 0
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

Three cards come back: one from {{lesson 08-04}} on a hypothesis that is too weak, one from {{lesson 08-01}} on the induction hypothesis as the recursive call, and one from {{lesson 05-06}} on which kinds of proof need a classical axiom. The first two are this lesson's starting point. The third comes back in the second prediction.

## COMMIT

Every induction so far stepped down by one: from `k + 1` to `k`, from `x :: rest` to `rest`. Some functions step further. `pairs xs` counts how many pairs it can take from the front of a list, two elements at a time:

```lean src=chapters/08-induction/examples/PairsFun.lean
/-- Pairs taken from the front, two elements at a time; a last odd element is left over. -/
def pairs {α : Type} : List α → Nat
  | [] => 0                          -- case1
  | [_] => 0                         -- case2
  | _ :: _ :: rest => pairs rest + 1 -- case3
```

`[_]` is a list with one element, and `_` means "some value, not named". The `::` is read "cons" ({{lesson 02-02}}, or {{lesson 02-00}} on the fast lane). The comments name the three equations; the names come back in REASON. The claim is that each pair uses two elements, so twice the number of pairs is at most the length: `2 * pairs xs ≤ length xs`, where `≤` is read "at most" and typed `\le`. Here `length` is the chapter's own, defined as in {{lesson 08-02}}. A first proof, `demos/JumpBackStuck.lean`, inducts on `xs` the way {{lesson 08-02}} did. Here is its step case after `rw [length]`:

:::state 08-induction/demos/JumpBackStuck@stuck after

```commit
id: a
kind: choice
prompt: Read the step case: the hypothesis `ih` and the goal after opening `length`. Can the step be finished from what this state holds?
choice: x | No: no fact in the state says anything about `pairs (x :: rest)`. | correct
choice: y | Yes: open `pairs` once with `rw`, and the goal will mention `pairs rest` as `ih` does. | misc=plain-induction-suffices
choice: z | Yes: `omega` reads `ih` from the context, and the rest is linear arithmetic. | misc=ih-fixes-omega
feedback: x | Right. `pairs (x :: rest)` is computed from `pairs` of the list two elements shorter, which this state does not even name, and `ih` is about `pairs rest`. The reveal shows `omega` failing, and REASON gives two ways to get the right hypothesis.
feedback: y | Which equation of `pairs` would `rw` use? `pairs (x :: rest)` is `0` when `rest` is `[]` and `pairs more + 1` when `rest` is `y :: more`. With `rest` unknown, no equation fits, and Lean refuses the rewrite; REASON shows the message.
feedback: z | `omega` does read `ih`, but `ih` is about the atom `pairs rest`, and the goal about the atom `pairs (x :: rest)`. Two different atoms with no fact linking them: the arithmetic is linear and still out of reach.
```

```commit
id: b
kind: choice
prompt: Strong induction lets the step use the claim for every smaller number, not only the one just below. Compared with ordinary induction, what does it need?
choice: x | An extra axiom, added to Lean so that the step can reach further back. | misc=strong-needs-axiom
choice: y | A different logic, with inference rules of its own for every smaller number. | misc=strong-induction-new-logic
choice: z | Nothing extra: a definition in core Lean, built by recursion, with no axioms. | correct
feedback: x | It is a definition in core Lean, built by well-founded recursion on `<`. `#print axioms` lists no axiom for it; the reveal shows the output.
feedback: y | Strong induction is an ordinary definition in core Lean, built by well-founded recursion on `<`, and Lean's logic is the same before and after it. Only the shape of the hypothesis changes.
feedback: z | Right. The reveal shows its type, its definition and its axiom list. REASON reads the type.
```

## LAB

:::lab proof-theater model=08-induction/examples/PairsFun caption="What you're looking at: pairs_le proved by fun_induction, step by step, with Lean's goals at each step and a SAFE badge on every step. Step with Next and Previous (or the arrow keys)."
Before you step past `fun_induction pairs xs`, say how many goals you expect, and which one will have a hypothesis. Then compare the third case's hypothesis `ih` with its goal: which list does each one talk about?
:::

:::reveal a
No. The step case of `demos/JumpBackStuck.lean` opens `length` and hands the rest to `omega`:

```lean src=chapters/08-induction/demos/JumpBackStuck.lean
  | cons x rest ih =>
    rw [length] -- @at stuck
    omega
```

and `./prove check` prints:

{{output 08-induction/demos/JumpBackStuck}}

REASON reads this message line by line.
:::

:::reveal b
Nothing extra. Strong induction on `Nat` is {{name Nat.strongRecOn}}, a definition in core Lean built by well-founded recursion on `<`, and its axiom list is empty. The outputs are pinned in `demos/ChapterCards.lean`:

```lean
/--
info: Nat.strongRecOn.{u} {motive : Nat → Sort u} (n : Nat)
  (ind : (n : Nat) → ((m : Nat) → m < n → motive m) → motive n) : motive n
-/
#guard_msgs (whitespace := lax) in
#check Nat.strongRecOn

/-- info: 'Nat.strongRecOn' does not depend on any axioms -/
#guard_msgs in
#print axioms Nat.strongRecOn

/--
info: protected def Nat.strongRecOn.{u} : {motive : Nat → Sort u} →
  (n : Nat) → ((n : Nat) → ((m : Nat) → m < n → motive m) → motive n) → motive n :=
fun {motive} n ind => WellFoundedRelation.wf.fix ind n
-/
#guard_msgs (whitespace := lax) in
set_option pp.proofs true in
#print Nat.strongRecOn
```

`#print` shows a `def`, not a theorem: its body applies `fix`, the well-founded recursion that {{lesson 09-03}} meets for functions, to your case `ind`. REASON reads the type.
:::

## REASON

If you picked "open `pairs` once with `rw`", ask which equation would fit `pairs (x :: rest)` while `rest` is unknown: none does, and the next section shows Lean refusing the rewrite. If you picked "`omega` reads `ih`", that part is right, but `ih`'s atom is `pairs rest` and the goal's is `pairs (x :: rest)`: two different atoms, and no fact links them. Both answers expect plain induction to follow `pairs`. It follows the type instead: induction on a list has a case for `[]` and a case for `x :: rest`, with a hypothesis about `rest`, whatever the functions in the claim do.

### The step that needs two back

In the step case the goal mentions `pairs (x :: rest)`. Which equation of `pairs` computes it? That depends on `rest`. If `rest` is `[]`, the second equation gives 0; if `rest` is `y :: more`, the third gives `pairs more + 1`. Inside the proof `rest` is unknown, so no equation applies, and a rewrite with `pairs` fails. `demos/PairsInduct.lean` pins the message:

```lean
/--
error: Failed to rewrite using equation theorems for `pairs`

Hint: Try rewriting with `PairsInduct.pairs.eq_def`
-/
#guard_msgs (whitespace := lax) in
example {α : Type} (x : α) (rest : List α) : pairs (x :: rest) ≤ length rest := by
  rw [pairs]
```

So the step in `demos/JumpBackStuck.lean` leaves `pairs (x :: rest)` closed and asks `omega`.

:::read-the-error 08-induction/demos/JumpBackStuck
- Lean underlines the `omega` line of the step case, line {{fact 08-induction/demos/JumpBackStuck first_error_line}} of the file.
- "a possible counterexample may satisfy the constraints" introduces what `omega` could not rule out; the letters are atoms, as in {{lesson 08-02}}. `a` is `length rest`, `b` is `pairs rest`, `c` is `pairs (x :: rest)`, each behind the cast `↑`. `a - 2*b ≥ 0` is the hypothesis `ih`. `a - 2*c ≤ -2` is the negation of the goal: `2 * pairs (x :: rest)` larger than `length rest + 1`.
- The real cause: `b` and `c` are different letters, and no fact links them. Nothing is wrong with the arithmetic or with the claim; the possible counterexample is a choice of numbers for the letters, not a list.
- The fix: an induction whose hypothesis is about the list `pairs` calls itself on. The next section gives two.
:::

### Same shape, two worlds

Two claims whose recursion jumps back further than one step. In the code example the jump is in a function, so the proof follows the function. In the math example there is no function, only an argument that reaches back three, so the proof takes a hypothesis about every smaller number.

:::two-handed code name="pairs from the front"
`fun_induction pairs xs` splits the proof the way `pairs` splits its input: one case per equation of `pairs`. In the case for `x :: y :: rest` the hypothesis `ih` is about `rest`, the list `pairs` calls itself on. Each case opens `length` with `rw` and leaves the arithmetic to `omega`:

```lean
theorem pairs_le {α : Type} (xs : List α) : 2 * pairs xs ≤ length xs := by
  fun_induction pairs xs -- @at s1 -- @safe
  case case1 =>
    rw [length] -- @at s2 -- @safe
    omega -- @at s3 -- @safe
  case case2 x =>
    rw [length, length] -- @at s4 -- @safe
    omega -- @at s5 -- @safe
  case case3 x y rest ih =>
    rw [length, length] -- @at s6 -- @safe
    omega -- @at s7 -- @safe
```
:::

:::two-handed math name="stamps of 3 and 5"
Every amount of postage from 8 cents on can be paid with stamps of 3 and 5 cents. On paper: 8 is 3 + 5, 9 is 3 + 3 + 3, 10 is 5 + 5, and any larger amount `n` is one 3 more than `n - 3`, which can be paid because it is smaller. The proof by strong induction says the same:

```lean
theorem postage (n : Nat) (h : 8 ≤ n) : ∃ a b, n = 3 * a + 5 * b := by
  induction n using Nat.strongRecOn with -- @at s0 -- @safe
  | ind n ih =>
    by_cases hn : n ≤ 10 -- @at s1 -- @safe
    · have h3 : n = 8 ∨ n = 9 ∨ n = 10 := by omega -- @at s2 -- @safe
      rcases h3 with h8 | h9 | h10 -- @at s3 -- @safe
      · exact ⟨1, 1, by omega⟩ -- @at s4 -- @safe
      · exact ⟨3, 0, by omega⟩ -- @at s5 -- @safe
      · exact ⟨0, 2, by omega⟩ -- @at s6 -- @safe
    · obtain ⟨p, q, hpq⟩ := ih (n - 3) (by omega) (by omega) -- @at s7 -- @safe
      exact ⟨p + 1, q, by omega⟩ -- @at s8 -- @safe
```

`∃` is read "there exists" and typed `\exists` (`\ex` also works). The hypothesis `ih` is about every amount below `n`, so the step can ask about `n - 3`.
:::

### Following the function: `fun_induction`

`fun_induction pairs xs` reads the definition of `pairs` and opens one goal per equation, {{fact 08-induction/examples/PairsFun#s1 goals_after}} here. **Functional induction** is induction along a function's own recursion. Right after the tactic, the names it made up carry daggers, as in {{lesson 04-01}}: names you cannot type.

:::state 08-induction/examples/PairsFun@s1 after

`case case3 x y rest ih =>` picks the third goal and names its variables in order, as `induction … with` does. The cases are named `case1`, `case2`, `case3`, after the order of the equations; the comments on `pairs` mark which is which. Read the case names in the state after `fun_induction` before you write the `with` form: the names come from the function, not from you. The form `fun_induction pairs xs with | case1 => … | case2 x => … | case3 x y rest ih => …` does the same in one block; the exercises use it.

:::figure I57 caption="What you're looking at: each equation of pairs above the proof case it produces; in the third, the recursive call pairs rest and the hypothesis ih sit in the same place." misread="functional induction is a different logic"

Look at the third case before its first step:

:::state 08-induction/examples/PairsFun@s6 before

Where the claim said `pairs xs`, the goal now says `pairs rest + 1`: `fun_induction` also put in the right side of the equation, so there is no `pairs` left to open. The hypothesis `ih` is the claim for `rest`. After `rw [length, length]` the goal is linear in the atoms `pairs rest` and `length rest`, and `ih` mentions the same atoms, so `omega` closes it. The first two cases have no hypothesis, because those equations make no call.

:::fold Write something before opening: plain induction on xs gave a hypothesis too. Why does this one work?
It is about the right list. Plain induction gave a fact about `pairs rest` and a goal about `pairs (x :: rest)`, two unrelated atoms. Here the goal, once the equation is put in, is about `pairs rest`, and so is `ih`.
:::

Is this a new kind of reasoning? No. When you define `pairs`, Lean derives an **induction principle** for it, a theorem that says which cases prove a claim about every list, the way it derives the equations `rw` uses. `fun_induction` applies such a principle. It is an ordinary theorem, proved from the same recursion `pairs` uses.

:::deeper
`demos/PairsInduct.lean` pins the principle and its axiom list:

```lean
/--
info: @pairs.induct : ∀ {α : Type} (motive : List α → Prop),
  motive [] →
    (∀ (head : α), motive [head]) →
      (∀ (head head_1 : α) (rest : List α), motive rest → motive (head :: head_1 :: rest)) →
        ∀ (a : List α), motive a
-/
#guard_msgs (whitespace := lax) in
#check @pairs.induct

/-- info: 'PairsInduct.pairs.induct' does not depend on any axioms -/
#guard_msgs in
#print axioms pairs.induct
```

`motive` is the claim, as a property of a list. The three premises are the three cases: the claim for `[]`, for every one-element list, and for `head :: head_1 :: rest` given the claim for `rest`. From them it concludes the claim for every list. The goals you saw put the right side of each equation in place of the call; `pairs.induct` is the plainer form, and it is the one to read.
:::

### Branches without recursion: `fun_cases`

Some functions do not recurse but branch. `fee` charges by tier:

```lean src=chapters/08-induction/examples/FeeCases.lean
def fee (amount : Nat) : Nat :=
  if amount < 100 then 5 else if amount < 1000 then 10 else 20
```

`fun_cases fee amount` opens one goal per branch, {{fact 08-induction/examples/FeeCases#t1 goals_after}} here, and gives each the conditions that lead to its branch. This chapter has no other tactic for `if`; `split` arrives in chapter 09. Here is the middle tier, in a proof that a payment of 1000 or more costs 20:

:::state 08-induction/examples/FeeCases@t3 before

The goal is a false equation between two different fees. The case is still closed, because it cannot happen: its conditions say the amount is below the top tier, and `h` says it is in the top tier. `omega` finds the contradiction. Unlike `fun_induction`, `fun_cases` gives no induction hypothesis, because `fee` never calls itself.

:::familiar code
If you program, `fun_cases` is a `match` on the branches of `fee` in which each arm also knows the test that selected it, the way flow typing narrows a value inside an `if`. Here the narrowing is a hypothesis you can use.
:::

### Every smaller number: strong induction

In {{lesson 08-01}} the step from `k` to `k + 1` had one domino to lean on, the one just before. **Strong induction** lets the step for `n` use the claim for every `m` below `n`. In Lean it is `induction n using Nat.strongRecOn`: the word `using` names the principle to apply. Its type, from the commit reveal, part by part:

| Part of the type | Read it as |
|---|---|
| `{motive : Nat → Sort u}` | the claim, a statement about each number (`Sort u` and `.{u}` say it may be a statement or a type; ignore them here) |
| `(n : Nat)` | the number you want the claim for |
| `ind : (n : Nat) → … → motive n` | the one case you prove: the claim at any `n` |
| `((m : Nat) → m < n → motive m)` | what that case may assume: give it any `m` and a proof of `m < n`, and it returns the claim at `m` |
| `: motive n` | the result: the claim at `n` |

There is only one case, `ind`, and the base cases are inside it. Here is the stamps step before any split:

:::state 08-induction/examples/Postage@s1 before

`ih` takes a number `m`, a proof that `m < n`, and a proof that `8 ≤ m`, and gives a payment for `m`. It asks for `8 ≤ m` because `h` mentions `n`: as {{lesson 08-04}} showed, `induction` takes along every hypothesis that mentions the number it inducts on, so the claim for `m` comes with its own copy of `h`.

:::familiar math
If you write proofs, this is complete induction: prove P(n) assuming P(m) for every m < n. The principle has no separate base case, because for 0 the assumption is vacuously true: there is no m < 0 to assume anything about. In practice the small values are those where the assumption cannot help, and you treat them first, as `postage` does.
:::

:::figure I151 caption="What you're looking at: the same fallen dominoes twice; ordinary induction lets domino n use only n − 1, strong induction any earlier one, and the stamps proof reaches back to n − 3." misread="strong induction needs a stronger axiom"

Why are 8, 9 and 10 done by hand? `ih` covers amounts from 8 on only. Asking it about `n - 3` therefore needs `8 ≤ n - 3`, which holds from 11 on. Smaller amounts go, through `by_cases`, to the hand-made branch, where `rcases` splits them. In the other branch the state is:

:::state 08-induction/examples/Postage@s7 before

`ih (n - 3) (by omega) (by omega)` gives `ih` its three arguments: the amount `m`, here `n - 3`; a proof of `n - 3 < n`; and a proof of `8 ≤ n - 3`. Each `by omega` proves its fact from `hn : ¬n ≤ 10` in the context. On `Nat`, subtraction stops at 0 ({{lesson 01-02}}, or {{lesson 01-00}} on the fast lane), so `n - 3 < n` is not automatic; it holds here because `n` is at least 11.

| Amount | paid as |
|---|---|
| 8, 9, 10 | by hand: 3 + 5, 3 + 3 + 3, 5 + 5 |
| 11, 12, 13 | one 3 more than 8, 9, 10 |
| 14 | one 3 more than 11, and so on |

:::fold Write something before opening: what goes wrong if the hand-made branch covers only 8 and 9?
Then 10 is not handled by hand, and asking `ih` about `10 - 3` needs `8 ≤ 7`: false, so no proof of it exists. The amounts done by hand are those whose amount three below is outside the claim, so the reach of the stamps argument, three, decides how many there are.
:::

Each witness is checked on its own line by `by omega`, so a wrong one fails there: every step of `postage` is SAFE. The thinking went into two choices that no badge shows: how far back the step reaches, and how many amounts that leaves to do by hand.

:::deeper
Ordinary induction can prove `postage` too. The step from `k` to `k + 1` cannot ask about `k - 2`, so it trades stamps: if the payment for `k` has a 5, swap it for two 3s; if it has none, it has at least three 3s (`k` is at least 8), so swap three 3s for two 5s. `demos/PostageByExchange.lean`:

```lean src=chapters/08-induction/demos/PostageByExchange.lean
  induction n with
  | zero => omega
  | succ k ih =>
    by_cases hk : k < 8
    · exact ⟨1, 1, by omega⟩
    · obtain ⟨p, q, hpq⟩ := ih (by omega)
      by_cases hq : 1 ≤ q
      · exact ⟨p + 2, q - 1, by omega⟩
      · exact ⟨p - 3, q + 2, by omega⟩
```

It works, but the step needs an idea about stamps. Strong induction lets the step say what you would say on paper.
:::

### Which one to use

| The recursion | The induction |
|---|---|
| calls itself on the input one step smaller (`k`, `rest`) | `induction … with` ({{lesson 08-01}}) |
| calls itself further back, and the claim is about that function | `fun_induction f x` |
| branches with `if` or `match`, without calling itself | `fun_cases f x` |
| no function to follow, but the step needs a smaller value | `induction n using Nat.strongRecOn` |

:::paper
Claim: every amount n ≥ 8 is 3a + 5b for some a, b. By strong induction on n: assume the claim for every amount m with 8 ≤ m < n. If n is 8, 9 or 10, take 3 + 5, 3 + 3 + 3 and 5 + 5. Otherwise n ≥ 11, so m = n − 3 satisfies 8 ≤ m < n, and by assumption m = 3a + 5b. Then n = 3(a + 1) + 5b.
:::

:::not-proved
`postage` says that some payment exists for each amount from 8 on. It says nothing about the fewest stamps, nothing about 7 or less (7 cannot be paid, and the theorem is silent there), and nothing about which payment a vending machine would choose. `pairs_le` bounds the count of pairs, and says nothing about which elements end up paired. `pairs_le` rests on the chapter's own `length` and `pairs`. The axioms, from `omega` and the rewrites, are {{fact 08-induction/examples/Postage axioms}} for `postage` and {{fact 08-induction/examples/PairsFun axioms}} for `pairs_le`.
:::

:::from-code
Read `fun_induction f x` as "prove it the way `f` computes it": one case per branch of `f`, and in each case, one hypothesis per recursive call, standing where the call's result would. Lean derives the principle when it accepts the recursive definition, next to the equations that `rw [f]` uses. `fun_cases` is the same without the recursion: a `match` on the branches of `f`, at the level of proofs.
:::

:::from-math
Strong induction is also called complete or course-of-values induction. It is the instance of well-founded induction for `<` on the natural numbers: any well-founded relation supports the same argument. Classically, well-founded means there is no infinite descending chain; Lean states it with accessibility instead, which {{lesson 09-03}} meets when Lean checks that a recursive function stops. Functional induction is the same principle for the relation "is a recursive call of", read off the definition.
:::

## IN YOUR EDITOR

Open `chapters/08-induction/examples/PairsFun.lean` and put the cursor at the end of the `fun_induction pairs xs` line, line {{fact 08-induction/examples/PairsFun#s1 line}}. The Infoview shows the cases, with dagger names:

:::state 08-induction/examples/PairsFun@s1 after

Move the cursor to the end of the `case case3 x y rest ih =>` line and watch the daggers become your names. Then open `chapters/08-induction/demos/JumpBackStuck.lean`, the same claim by plain `induction xs`, and put the cursor on its last `omega` line: the Infoview shows the message REASON reads, with the atoms `pairs rest` and `pairs (x :: rest)`.

Check this lesson's exercises from the repository root:

```sh
./prove check 08-05
```

Each exercise reports "starter state" until you fill its GAPs. The worked file itself checks clean:

:::expected 08-induction/examples/PairsFun

## PRACTICE

**Warm-up** (`08-05-ex1`): `fun_cases` on `fee`, with the split supplied; two of the cases ask for a false equation, and you close them from what else they know.

**Core, code** (`08-05-ex2`): `pairs_le` is worked for you; prove that at most one element is left over, `length xs ≤ 2 * pairs xs + 1`.

**Core, math** (`08-05-ex2m`): `postage` is worked for you; prove the same claim for stamps of 4 and 5, from 12 on. You decide how far back the step reaches and which amounts it leaves to do by hand.

**Read the proof state** (`08-05-st`): a new function, `thirds`, calls itself three back; name the atoms in `omega`'s message for a stuck plain induction on it, then prove the claim with an induction that follows `thirds`.

:::exercises

## EXPLAIN IT

Open `chapters/08-induction/NOTES.md` (run `./prove notes 08` first if it does not exist yet) and answer the three prompts under 08-05, about the Core exercise you did (`08-05-ex2` or `08-05-ex2m`).

Compare your answers with "08-05 check your explanation" in `chapters/08-induction/HINTS.md`.

## CARDS

```card
id: 08-05-a
q: When does plain induction give the wrong hypothesis, and what are the two ways out?
a: When the recursion calls itself further back than one step (`pairs rest` from `x :: y :: rest`, `n - 3` from `n`): the hypothesis is about the input one step smaller. Follow the function with `fun_induction f x`, or take a hypothesis about every smaller number with `induction n using Nat.strongRecOn`.
```

```card
id: 08-05-b
q: What are the cases of `fun_induction f x`, and what does each hypothesis say?
a: One case per equation (or branch) of `f`, named `case1`, `case2`, … in order. A case gets one hypothesis per recursive call in its equation: the claim for the argument of that call. Equations without a call give no hypothesis.
```
