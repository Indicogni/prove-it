<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Hints: 01 · Values, types and functions

Four hints for every exercise and the review. Open one at a time, and try again after each. On the site they sit behind reveal buttons; in the terminal, `./prove hint <ID>` prints the next level you have not opened, and `./prove hint <ID> 2` prints level 2.

- **Hint 1** restates the task in plain words, and says what the hidden checks evaluate.
- **Hint 2** names the idea from the lesson the task uses: the type involved, the rule Lean follows (precedence, subtraction that stops at zero, division that rounds down, application, unification, name lookup) and the construct that expresses it.
- **Hint 3** gives the first line, or the shape of the answer.
- **Hint 4** says where the full solution is. It never pastes it here.

Opening hint 3 or 4 marks the item "passed with help". That is recorded on your machine only, and it is an honour system.

Each lesson also has a "check your explanation" section: a good answer and a weak answer to the three EXPLAIN IT prompts in `NOTES.md`, and why the weak one is weak. Lessons 01-01 to 01-04 and 01-06 use the program prompts (what this code computes, on which inputs it might surprise you, what a test of it can and cannot tell you); 01-00 and 01-05 use the proof prompts. You grade your own notes; nobody else does. Write yours before you read these.

Chapter 01 has no gate and no paper item, so it has no paper rubric. The `:::paper` blocks in 01-00 and 01-05 are worked examples: each shows what "by computation" means as a written proof, and asks nothing of you.

## 01-00 · Lean for people who write proofs, part 1

### 01-00-ex1 hint 1
You write five numbers: the values of the five expressions that the doc comments name, one per GAP. Four of them are natural numbers and `v2` is an integer. The hidden checks compare each of your numbers with the value Lean computes for its expression.

### 01-00-ex1 hint 2
Two rules from lesson 01-00 decide every answer. `Nat` subtraction stops at zero: a − b is 0 whenever b is at least a. Division rounds down: `a / b` is the floor of a/b. `v2` is an `Int`, where subtraction is the one you know from ℤ. In `(10 : Nat) - 25 + 30` the subtraction happens first, because a chain of `+` and `-` groups from the left. `average 9 4` is `(9 + 4) / 2`.

### 01-00-ex1 hint 3
Compute `v1` first: `v3` is `v1` plus 30, and `v2` is the same sum done on ℤ. `v4` is the floor of 2.9. Each answer is one numeral, written with digits only; none of the five is negative.

### 01-00-ex1 hint 4
The full solution is `solutions/chapters/01-values-types-functions/exercises/00-ex1-predict-then-evaluate/FastPredictions.lean`. If a hidden check failed, work that one expression out again with the two rules before you open it.

### 01-00-ex2 hint 1
Two GAPs. In g1 you prove `regions 5 = guess 5`: the formula for the number of regions and the doubling guess give the same number at five points. In g2 you write the first number of points where `regions` and `guess` differ. The hidden checks evaluate both functions at your number, where they must differ, and at every smaller number, where they must agree.

### 01-00-ex2 hint 2
`regions 5 = guess 5` mentions no variable, only one input: it is a closed equation, the territory of the two tactics of lesson 01-00, which compute both sides. For g2, evaluate: in the browser version, add `#eval regions 6` and `#eval guess 6` below the definitions, and move the input up from where the two still agree. `guess 0` contains `0 - 1`, which is 0 on `Nat`.

### 01-00-ex2 hint 3
g1 is one word after `by`: the tactic that evaluates a closed yes-or-no statement (the other tactic of the lesson works as well). For g2, the two functions agree at every number of points from 0 to 5; start your evaluations there.

### 01-00-ex2 hint 4
The full solution is `solutions/chapters/01-values-types-functions/exercises/00-ex2-the-pattern-that-breaks/CircleRegions.lean`. The model answer for `NOTES.md` is `EXPLAIN.md` in the same folder.

### 01-00 check your explanation
**A good answer, for 01-00-ex2 (the pattern that breaks):**

- *What I proved, and why the statement says what I meant:* "`regions_five` proves that the region formula C(n, 4) + C(n, 2) + 1 and the doubling guess give the same number at five points. It is one closed equation, and `decide` checked it by computing both sides; the kernel checked that computation. `firstFailure` is a value, not a theorem: the hidden checks evaluated that the two functions differ there and agree at every smaller number."
- *Which hypothesis or definition, if changed, breaks it:* "Either definition. Had the guess been written `2 ^ n`, the two would disagree at five points and `decide` would report the statement false. `Nat` subtraction matters too: in `guess 0` the exponent `0 - 1` is 0, which is why the two also agree at 0."
- *What this proof does not establish:* "Anything about six or more points, which is where the guess fails; and that `regions` counts real regions of a disc, which needs a proof about circles and chords that is not in the file."

**A weak answer:**

- "I proved that the regions double." Weak: the theorem is about five points only, and the exercise shows that doubling fails at the next number.
- "It breaks if the proof is wrong." Weak: the prompt asks which definition the statement depends on. A proof cannot be "wrong" and still check; a changed definition changes what is proved.
- "Nothing; the kernel checked it." Weak: the kernel checked one equation. It says nothing about other inputs, and nothing about whether the formula models the geometry.

**A good answer, for 01-00-ex1 (five predictions):** "My numbers are the values of the five expressions, as the hidden checks evaluate them. They depend on the type: the same `10 - 25 + 30` is 30 on `Nat` and 15 on `Int`. A check of each value says nothing about other inputs, such as which other subtractions stop at zero."

## 01-01 · Expressions and `#eval`

### 01-01-ex1 hint 1
Each gap wants one number: the value of the expression named in the doc comment above it. You write the number, not the expression. The hidden checks compare each number with the value Lean computes for that expression.

### 01-01-ex1 hint 2
Draw each expression as a tree (figure I191 in 01-01). Multiplication binds tighter than addition, so `*` sits lower in the tree than `+`; parentheses override that. A chain of subtractions groups from the left: `20 - 5 - 3` is `(20 - 5) - 3`. Compute the lowest cards first.

### 01-01-ex1 hint 3
`v1` is `7 + (2 * 5)`: compute `2 * 5`, then add 7. `v3` is `(20 - 5) - 3`: compute `20 - 5`, then subtract 3. `v5` has two products side by side under the `+`.

### 01-01-ex1 hint 4
The full solution is `solutions/chapters/01-values-types-functions/exercises/01-ex1-predict-the-value/PredictValues.lean`. Before you open it, work out again, step by step, any number whose hidden check failed.

### 01-01-ex2 hint 1
Five gaps, each one number. g1 and g2 are frames, not values: the first frame of each rewriting order of `triple (inc 4)`. g3 to g5 are values. `inc n` is one more than `n`, and `triple n` is `n + n + n`.

### 01-01-ex2 hint 2
Two kinds of rewrite from 01-01 (figure I5): compute an operation on two numbers, or unfold a call, replacing it by the function's body with the argument in place of `n`. Inside-out does the inner call first; outside-in unfolds the outer function first and carries the unfinished argument along, once for every `n` in the body. For g4 and g5, application binds tighter than any operator: `triple 2 + 1` is `(triple 2) + 1`.

### 01-01-ex2 hint 3
Inside-out: `triple (inc 4)`, then `triple (4 + 1)`, then `triple 5`; g1 is the number in that last frame. Outside-in: `triple (inc 4)`, then `inc 4 + inc 4 + inc 4`; g2 counts the copies. Finish both lines; they meet before they end. For g4, unfolding `inc` first turns `inc (triple 2)` into the expression of g5.

### 01-01-ex2 hint 4
The full solution is `solutions/chapters/01-values-types-functions/exercises/01-ex2-two-functions-two-orders/TwoFunctions.lean`. Before you open it, work out again, step by step, any number whose hidden check failed.

### 01-01 check your explanation
**A good answer, for 01-01-ex2 (`inc` and `triple`):**

- *What this code computes, in my own words:* "`inc n` is one more than `n`, and `triple n` is three times `n`, computed as `n + n + n`. Inside-out, `triple (inc 4)` became `triple 5`; outside-in, it became three copies of `inc 4` added together, so that order did the work of `inc 4` three times. Both orders ended at the same value. The order of the functions does matter: `inc (triple 2)` and `triple (inc 2)` are different expressions with different values."
- *On which inputs it might surprise me:* "Not on any input, but in how it is written: `triple 2 + 1` is `(triple 2) + 1`, not `triple 3`, because application binds tighter than `+`. I had to read the tree, not the line."
- *What a test of it can and cannot tell me:* "An `#eval` or a hidden check confirms the value at the expressions it names, here five numbers. It says nothing about `triple 1000` or any other input, and it is not a proof."

**A weak answer:** "triple multiplies by three and inc adds one. I checked them with #eval and they work."

**Why it is weak:** it never says which expression it means, so it misses both points of the exercise (the two orders of `triple (inc 4)`, and `triple 2 + 1` against `triple (2 + 1)`), and "they work" claims more than five evaluations can show.

## 01-02 · Every value has a type

### 01-02-ex1 hint 1
Each gap wants one number: the value of the expression named in the doc comment above it. You write the number, not the expression. The hidden checks compare each number with the value Lean computes for that expression, on the type the expression says.

### 01-02-ex1 hint 2
Read the type first. `(9 : Nat)` makes the whole line a `Nat` computation, and `Nat` subtraction stops at zero, so `9 - 12` cannot be negative there. `(9 : Int)` makes it an `Int` computation, where `9 - 12` is the school answer. A bare `17 / 5` is a `Nat` division: it counts the whole 5s in 17, rounding down, and `17 % 5` is what is left over (figure I193 in 01-02).

### 01-02-ex1 hint 3
Work left to right, one operation at a time, as the tree of each expression says: for `v1`, first `9 - 12` on `Nat`, then add 20. For `v5`, compute `100 / 7`, multiply by 7, then add `100 % 7`; quotient times divisor plus remainder gives back the number you divided.

### 01-02-ex1 hint 4
The full solution is `solutions/chapters/01-values-types-functions/exercises/02-ex1-type-then-value/TypeThenValue.lean`. Before you open it, work out again, step by step, any number whose hidden check failed.

### 01-02-ex2 hint 1
Two gaps want the value of the expression in their doc comment, the third wants the smallest natural number b for which `(5 : Nat) - b + b` is not 5, and the last two want a quota request: tokens left, and a cost. The hidden checks compare the two values with Lean's, evaluate `5 - b + b` at your b and at every smaller b, and evaluate the quota check at your request.

### 01-02-ex2 hint 2
Every expression here is a `Nat` computation, so subtraction stops at zero. An expression groups from the left, so `(3 : Nat) - 8 + 10` subtracts first and `(3 : Nat) + 10 - 8` adds first. At each step ask: did a subtraction try to go below zero? That is the step where the order matters. The quota check `remaining - cost ≥ 0` has the same step.

### 01-02-ex2 hint 3
`v1` starts with `3 - 8` on `Nat`. For `firstBreak`, write out `5 - b + b` for b = 4, 5, 6 and 7: the law a − b + b = a holds while b is at most a, so look at the first b past a. For the quota request, any cost larger than the tokens left makes `remaining - cost` stop at 0, and 0 is at least 0.

### 01-02-ex2 hint 4
The full solution is `solutions/chapters/01-values-types-functions/exercises/02-ex2-algebra-that-nat-breaks/NatAlgebra.lean`. Before you open it, work out again, step by step, any number whose hidden check failed.

### 01-02 check your explanation
**A good answer, for the quota check `remaining - cost ≥ 0` on `Nat`:**

- *What this code computes, in my own words:* "It subtracts the cost of a request from the tokens a customer has left, then asks whether the result is at least 0. On `Nat` the subtraction stops at zero, so the result is never below 0, and the check answers `true` for every request. It was meant to refuse requests that cost more than what is left; it refuses nothing."
- *On which inputs it might surprise me:* "Every input where the cost is larger than what is left, such as 500 against 0: on paper the difference is −500 and the check fails, but on `Nat` the difference is 0 and the check passes. On inputs where the cost is at most what is left, it gives the answer I expect, which is why tests with ordinary requests would not notice anything."
- *What a test of it can and cannot tell me:* "A test with `remaining = 0` and `cost = 500` shows the problem at that one input. It cannot show that the check passes for every input; that follows from an argument (a `Nat` is never negative), not from tests. And a suite that only tries affordable requests passes and says nothing about the case that matters."

**A weak answer:** "It checks that the customer has enough tokens. It works when I evaluate it."

**Why it is weak:** it describes what the code was meant to do, not what it computes on `Nat`, and "it works" names no input. The inputs that matter, a cost larger than what is left, are exactly the ones it never tried.

## 01-03 · Functions and arrows

### 01-03-ex1 hint 1
Each of the three new functions has the type `Nat → Nat` and no parameter, so its body must be a function, not a number. `quadruple` multiplies by four, `fourthPower` raises to the fourth power, and `halfwayFrom10` averages its input with 10, rounding down. The hidden checks evaluate each one at two or three inputs and compare with those numbers.

### 01-03-ex1 hint 2
The idea is partial application (lesson 01-03, figure I133): give a function some of its arguments, and what is left is a function that waits for the rest. `twice` takes a function and then a number; `average` takes two numbers. Ask which supplied function does the work, and which of its arguments you can give now. Four times is double, done twice; the fourth power is the square, done twice.

### 01-03-ex1 hint 3
Each answer is two words: a supplied function and one argument. `quadruple` starts `twice`. `halfwayFrom10` starts `average`. If Lean says it expected `Nat → Nat` and got `Nat`, you gave every argument and got a number: remove the last one.

### 01-03-ex1 hint 4
The full solution is `solutions/chapters/01-values-types-functions/exercises/03-ex1-functions-from-functions/BuildFunctions.lean`, and `EXPLAIN.md` in the same folder says why each answer has type `Nat → Nat`.

### 01-03-ex2 hint 1
`canCharge remaining cost` answers one question: is `cost` at most `remaining`? `charge remaining cost` gives the new balance: the cost taken off when the request is allowed, and the balance unchanged when it is not. The hidden checks use a cost of 500 with 0, 499, 500 and 1000 tokens remaining, and small costs on either side of a small balance.

### 01-03-ex2 hint 2
Lesson 01-02's check subtracted first and asked afterwards, and `Nat` subtraction had already stopped at zero, so the question could not see the problem. Ask first. One comparison `… ≤ …` can be the whole body of `canCharge`: where a `Bool` is expected, Lean decides the comparison for you and gives `true` or `false` (lesson 03-01 shows how). `decide` is not needed here, and this exercise does not accept it yet. For `charge`, use `if … then … else`, as `absDiff` does in lesson 01-03, so that the subtraction runs only when it cannot go below zero.

### 01-03-ex2 hint 3
`canCharge` is one comparison `… ≤ …` of `cost` and `remaining`; mind which side is which, since the question is whether the cost is at most what remains, and "exactly enough" counts (the check at 500 and 500 says so). `charge` starts `if canCharge remaining cost then`. If a check fails at 499 tokens, look at your `else` branch: a refused request keeps the balance as it was.

### 01-03-ex2 hint 4
The full solution is `solutions/chapters/01-values-types-functions/exercises/03-ex2-fix-the-quota-check/QuotaFix.lean`. Before you open it, run your own `charge` at 499 tokens and a cost of 500, and at 4 tokens and a cost of 10.

### 01-03-ex2m hint 1
`triangle n` must give the same number as `sumTo n`, 0 + 1 + … + n, but as one expression in `n`, with no recursion: the formula n(n + 1)/2. The hidden checks compare `triangle n` with `sumTo n` at every `n` from 0 to 100, and `triangle 4` with 10. The check refuses a call of `sumTo`, or of any function, in your answer: the point is the formula.

### 01-03-ex2m hint 2
The formula needs a product, the number after `n`, and a division: `*` multiplies, `n + 1` is the number after `n`, and `/` divides. On `Nat`, division rounds down (lesson 01-02), so the place of the division matters. `n * ((n + 1) / 2)` divides before it multiplies: when `n` is even, n + 1 is odd, the half is dropped, and the result is too small at every even `n` from 2 on. `n / 2 * (n + 1)` fails the same way at every odd `n`, which `triangle 4` does not show but the comparison at 101 inputs does.

### 01-03-ex2m hint 3
Multiply first, divide last: the product of `n` and n + 1 is always even, because one of two neighbouring numbers is even, so dividing it by 2 loses nothing. The body is one line that starts `n * (n + 1)`.

### 01-03-ex2m hint 4
The full solution is `solutions/chapters/01-values-types-functions/exercises/03-ex2m-gauss-closed-form/TriangleForm.lean`. Before you open it, evaluate your `triangle` at 2 and at 3 and compare with `sumTo`.

### 01-03 check your explanation
**A good answer, about `average`:**

- *What this code computes, in my own words:* "`average a b` adds two natural numbers and halves the sum, rounding down. It takes its numbers one at a time: `average 4` is a function that waits for the second number, and `average 4 7` is a number."
- *On which inputs it might surprise me:* "When `a + b` is odd, the half is dropped: `average 4 7` is 5, not 5.5. A call written `average (4, 7)` passes one pair, not two numbers, and Lean rejects it; with no space, `average(4, 7)` is not a call at all."
- *What a test of it can and cannot tell me:* "`#eval average 4 7` tells me the value at 4 and 7 and nothing about other inputs. A test with an even sum could not show the rounding; a test at an odd sum shows it once, for that input only."

**A weak answer:** "It computes the average of two numbers. It might surprise me with big numbers. Tests show it works."

**Why it is weak:** "the average" hides the rounding down, which is the one surprise `average` has; big numbers are no problem for `Nat`, which has no size limit; and "tests show it works" claims more than a test can, which settles only the inputs it tried.

## 01-04 · Implicit arguments

### 01-04-ex1 hint 1
You write four one-line bodies. `fiveForText` and `fiveForBool` ignore their argument and return 5; `shout` adds two exclamation marks to the end of a text; `quadrupleInt` multiplies an integer by four. Every body is built from the supplied functions, with no arithmetic of your own. The hidden checks evaluate each definition at two inputs.

### 01-04-ex1 hint 2
The idea is the implicit argument (lesson 01-04, figure I45). `always` and `twice` take a type `α` in curly braces, and Lean fills it by unification: it matches the types of the other arguments and the type you declared. You can also fill it by hand. `(α := String)` names it; `@always` makes every argument of `always` explicit, in order, so the type comes first. For `shout` and `quadrupleInt` the body is a function: `twice` given only its first argument waits for the second (partial application, lesson 01-03).

### 01-04-ex1 hint 3
`fiveForText` starts `always (α :=`. `fiveForBool` starts `@always`, then the type, then the number. `shout` and `quadrupleInt` are two words each, and both start `twice`. If Lean says the argument `String` has type `Type` where a `Nat` was expected, you put the type where the number goes: without `@`, the braces are skipped when Lean fills arguments by position.

### 01-04-ex1 hint 4
The full solution is `solutions/chapters/01-values-types-functions/exercises/04-ex1-who-fills-alpha/FillAlpha.lean`, and `EXPLAIN.md` in the same folder says who fills `α` in each definition.

### 01-04-ex2 hint 1
`pickIf b x y` returns `x` when `b` is `true` and `y` when it is `false`. `flipArgs f` returns a function of two arguments that passes them to `f` in the other order. The hidden checks call `pickIf` on numbers and on text, and `flipArgs` on subtraction (where the order changes the value), on joining two texts, and on a function whose two arguments have different types.

### 01-04-ex2 hint 2
Neither body needs to know what `α` is, which is why one definition serves every type. `pickIf` is one `if … then … else` on the `Bool` you are given (lesson 01-03). The result of `flipArgs f` has type `β → α → γ`, so it is a function: write it with `fun` and two arguments, and read the type to see which argument has which type.

### 01-04-ex2 hint 3
`flipArgs` starts `fun b a =>`: the first argument has type `β`, the second has type `α`, and `f` wants its `α` first. If Lean reports that an argument has type `β` but is expected to have type `α`, you passed the two to `f` in the order you received them. `α` and `β` may be different types, so Lean refuses to mix them up.

### 01-04-ex2 hint 4
The full solution is `solutions/chapters/01-values-types-functions/exercises/04-ex2-generic-helpers/GenericHelpers.lean`, and `EXPLAIN.md` in the same folder explains both bodies.

### 01-04-ex2m hint 1
`compose g f` is the composite g ∘ f: it sends `x` through `f` first, then through `g`. `thrice f` applies `f` three times. The hidden checks compose `square` and `double` in both orders, compose a map on text with a map from text to numbers, and apply `thrice` to `double`, `square` and `exclaim`.

### 01-04-ex2m hint 2
Read the types as you would read A → B and B → C on paper. `f : α → β` takes an `α`, and `g : β → γ` takes a `β`, which is what `f` returns. So an `x` of type `α` can go only into `f`. Both bodies are maps, so write each as `fun x => …`. Lean fills `α`, `β` and `γ` at every call from the maps you pass, so `compose square double` needs no types written.

### 01-04-ex2m hint 3
`compose` starts `fun x => g (`. `thrice` nests three applications of `f`, as `twice` nests two in `f (f x)`. If Lean reports that `x` has type `α` but is expected to have type `β`, you applied `g` first: with three types that may differ, the types leave only one order. If `thrice double 1` fails, count the applications.

### 01-04-ex2m hint 4
The full solution is `solutions/chapters/01-values-types-functions/exercises/04-ex2m-composing-maps/ComposeMaps.lean`, and `EXPLAIN.md` in the same folder says why the wrong order is refused.

### 01-04 check your explanation
**A good answer, about the generic `twice`:**

- *What this code computes, in my own words:* "`twice f x` applies `f` to `x`, then applies `f` to the result, for any type `α`. Lean fills `α` at each call by matching types: in `twice (· + 3) 10` it is `Nat`, because the numerals become `Nat` when nothing else says what they are, and in `twice exclaim "hi"` it is `String`, read off `exclaim`."
- *On which inputs it might surprise me:* "`#check (twice)` shows `?m` placeholders, because nothing fixes `α`; a definition with nothing to fix its implicit argument, such as `def five := always 5`, is refused for the same reason. A call whose clues disagree is refused too: in `firstOf 1 "one"` the text makes `α` a `String`, and then 1 cannot be one."
- *What a test of it can and cannot tell me:* "`#eval twice exclaim "hi"` shows one value, at one input and one type. The type of `twice` holds at every call Lean accepts, but it says what goes in and what comes out, not what is computed: a function that returns `x` unchanged has the same type."

**A weak answer:** "`twice` applies a function twice and works with generics. It might surprise me if I pass the wrong type. Tests show it works."

**Why it is weak:** "works with generics" does not say who fills the type or when that fails; "the wrong type" is vague, while the real surprises are a call with nothing to fix `α` and a call whose clues disagree; and "tests show it works" claims more than a test can, which settles only the inputs it tried.

## 01-05 · A test is a theorem about one input

### 01-05-ex1 hint 1
Each theorem is a test: a claim about one input of a supplied function. You write its proof, one tactic after `by`. There are no hidden checks; the check compares each statement with the supplied one and asks the kernel to check your proof.

### 01-05-ex1 hint 2
Two tactics from 01-05. `rfl` proves a claim whose two sides compute to the same value, as in an equation. `decide` computes the answer to a yes-or-no question with no variables, and builds a proof when the answer is yes. Look at the symbol between the two sides of each statement.

### 01-05-ex1 hint 3
`double_21`, `sumTo_4` and `average_4_7` are equations: start each with `rfl`. `ten_lt` uses `<`, read "is less than": `rfl` fails there, as `3 < sumTo 3` failed in the lesson. Use `decide` for it.

### 01-05-ex1 hint 4
The full solution is `solutions/chapters/01-values-types-functions/exercises/05-ex1-four-tests-two-tactics/FourTests.lean`. Before you open it, read the message `rfl` gives on `ten_lt` once.

### 01-05-ex2 hint 1
You want four numbers and one proof. At `passA` and `passB`, `averageBuggy` must give the same answer as `average`: a test the bug passes. At `failA` and `failB` the answers must differ: a test that catches the bug. Then prove the test `buggy_4_7` by one tactic. The hidden checks evaluate both comparisons.

### 01-05-ex2 hint 2
Read `a + b / 2` as a tree (lesson 01-01): `/` binds tighter than `+`, so it is `a + (b / 2)`, and only `b` is halved. Compare that with `(a + b) / 2` on paper for a few small inputs. `buggy_4_7` is an equation with no variables, so the tactics of 01-05 apply.

### 01-05-ex2 hint 3
With `a = 0` both formulas halve `b`, for every `b`, so the check rules it out. Try `a = 1`, first with an even `b`, then with an odd one, and watch what the rounding of `b / 2` does. For the failing test, try `a = 4` with any `b`. For `buggy_4_7`, `decide` and `rfl` both work.

### 01-05-ex2 hint 4
The full solution is `solutions/chapters/01-values-types-functions/exercises/05-ex2-the-test-that-catches-the-bug/AverageBug.lean`. With `a` other than 0, only `a = 1` and an odd `b` pass; any input with `a` at least 2 catches the bug.

### 01-05-ex2m hint 1
You prove the student's two tests, `sumTo 4 = studentForm 4` and `sumTo 10 = studentForm 10`, by one tactic each. Then you write one number where the two functions differ. The hidden check evaluates `sumTo disagreeAt != studentForm disagreeAt`.

### 01-05-ex2m hint 2
The two tests are equations with no variables, so `rfl` or `decide` closes each one. For `disagreeAt`: on `Nat`, `/` rounds down (lesson 01-02). `n * n / 2 + n / 2` rounds twice, once in each half; `n * (n + 1) / 2` rounds once, at the end.

### 01-05-ex2m hint 3
Both tests the student tried use even numbers. Compute `sumTo 3` (0 + 1 + 2 + 3) and `studentForm 3` (`9 / 2 + 3 / 2`) by hand.

### 01-05-ex2m hint 4
The full solution is `solutions/chapters/01-values-types-functions/exercises/05-ex2m-a-formula-that-passes-even-tests/StudentFormula.lean`. Every odd number works.

### 01-05-ex3 hint 1
`isPrimeFast n` tries the numbers from 2 to `bound n` as divisors of `n`. You choose `bound n`: large enough that every composite number has a divisor in that range, small enough that a thirteen-digit prime is checked within the time limit, and below `n` itself, because `n` divides `n`: a range that reaches `n` calls a prime composite. For n = 2 and n = 3, one more than the rounded-down square root already reaches `n`. The hidden checks compare `isPrimeFast` with `isPrime` on 0 to 1000, then run it on a thirteen-digit prime and two thirteen-digit composites.

### 01-05-ex3 hint 2
If `n` is composite, write it as `a * b` with `a ≤ b`. Then `a * a ≤ a * b`, which is `n`. So the smaller factor is at most the square root of `n`, and that is how far the search must go. The file supplies the square root rounded down.

### 01-05-ex3 hint 3
The body is one application of a supplied function to `n`. `sqrtFloor n - 1` is one too small: it misses 4, whose only factor besides 1 and 4 is its square root.

### 01-05-ex3 hint 4
The full solution is `solutions/chapters/01-values-types-functions/exercises/05-ex3-a-faster-prime-test/FastPrime.lean`, with the argument for every `n` in `EXPLAIN.md` beside it.

### 01-05 check your explanation
**A good answer, for 01-05-ex2 (`buggy_4_7`):**

- *What I proved, and why the statement says what I meant:* "`averageBuggy 4 7 = 7`. I meant to record what the shipped function returns at 4 and 7, and the statement says exactly that: it names the buggy function, the two inputs and the value. It does not say 7 is the right average; the right average is 5."
- *Which hypothesis or definition, if changed, breaks it:* "There are no hypotheses. The theorem depends on the definition of `averageBuggy`: if someone adds the missing parentheses, `averageBuggy 4 7` becomes 5 and the theorem fails. That is what a regression test should do."
- *What this proof does not establish:* "Anything about other inputs: it does not say `averageBuggy` is wrong at 0 and 6 (it is not), or right anywhere. It checks the definition inside Lean, not a compiled program, and `./prove axioms` lists the axioms it rests on."

**A weak answer:** "I proved the average function works on 4 and 7 using decide."

**Why it is weak:** it names the wrong function and the wrong claim. `buggy_4_7` proves that the buggy function returns 7, which is not the average, so "works" is the opposite of what was shown; and it says nothing about the inputs the test does not cover.

**A good answer, for 01-05-ex2m (`agree_at_4`):**

- *What I proved, and why the statement says what I meant:* "`sumTo 4 = studentForm 4`: at the input 4, adding the numbers one at a time and the student's formula give the same number. I meant to record the student's own test, and the statement names both functions and the one input."
- *Which hypothesis or definition, if changed, breaks it:* "There are no hypotheses. It depends on both definitions, and on where `studentForm` rounds: each half is rounded down on its own, and at 4 neither half has a remainder. At an odd input both halves lose a half, which is why the formula fails there."
- *What this proof does not establish:* "That the formula is right at any other input, and in particular at any odd one: it is wrong at every odd n. Two passing tests at even inputs sampled only the inputs where the rounding loses nothing."

**A weak answer:** "I proved the student's formula is correct, checked at 4 and 10."

**Why it is weak:** the theorem is about the input 4 only, and the exercise found an input where the formula is wrong; "correct" is the claim the two tests could not make.

## 01-06 · Names and where they live

### 01-06-ex1 hint 1
Each gap wants a name of one function, the clinic's `fee`, and nothing else: the definitions have type `Nat → Nat`, so they are the function itself, with no number of visits. The three gaps differ only in where they sit in the file: inside `namespace Clinic`, after `open Clinic.Billing in`, and inside `namespace Vet`, which has a `Clinic.Billing.fee` of its own. The hidden checks compare each function with the clinic's fee, written by its full name, at two inputs; the vet's fee gives other values there.

### 01-06-ex1 hint 2
Lesson 01-06, "How Lean finds a short name" (figure I147). Lean first tries the namespaces you are inside, from the innermost out, and stops at the first that has the name; only then does it try the namespaces you opened. Inside `namespace Clinic`, a name you write is also tried with `Clinic.` in front. After `open Clinic.Billing in`, it is also tried with `Clinic.Billing.` in front. Inside `namespace Vet`, it is tried with `Vet.` in front before anything else, and the file's own namespace, `NamesInPlace`, is around every gap.

### 01-06-ex1 hint 3
Inside `Clinic`, drop the part that namespace supplies. After the `open`, drop both parts. Inside `Vet`, `Clinic.Billing.fee` is first tried as `Vet.Clinic.Billing.fee`, which exists, so it finds the vet's fee without an error; start the name one level further out, at the file's namespace. If Lean reports a type mismatch between `Nat` and `Nat → Nat`, you gave `fee` an argument; the answer is the name alone.

### 01-06-ex1 hint 4
The full solution is `solutions/chapters/01-values-types-functions/exercises/06-ex1-names-in-place/NamesInPlace.lean`. Before you open it, try the shortest name you can think of in each gap and read Lean's error for each one that fails.

### 01-06-ex2 hint 1
Four definitions sit under `open Shop Library Wallet`, and each should be one of the file's functions: the library's price rule, the shop's tax rule, the wallet's `add`, and `withDiscount` with a 10 percent rate. The teammate's names fail for three different reasons. The hidden checks compare each function with the intended one, written by its full name, at two inputs.

### 01-06-ex2 hint 2
Lesson 01-06 names one rule per failure. Two opened namespaces that both define a name, with types that both fit the line, make the short name ambiguous: neither one wins. A protected name is never found by its last part alone, so `open Wallet` does not make `add` work. A `variable` of a section becomes an argument of every definition that uses it, and it comes first: `#check applyRate` in `demos/SectionVariable.lean` shows the order, and `withDiscount` here works the same way.

### 01-06-ex2 hint 3
Write the namespace in front of each `withTax`: `Library.` for the book, `Shop.` for the shop item. The wallet's answer is `Wallet.add`. `withDiscount` takes the rate first and the price second, so `withDiscount` followed by the rate alone is a function waiting for the price. A different number there compiles as a different rate, which the hidden checks catch.

### 01-06-ex2 hint 4
The full solution is `solutions/chapters/01-values-types-functions/exercises/06-ex2-fix-the-call-sites/CallSites.lean`. Before you open it, put each teammate's name back in its gap once and match Lean's error to one of the three rules in hint 2.

### 01-06 check your explanation
**A good answer, for 01-06-ex2 (the call sites):**

- *What this code computes, in my own words:* "`bookPrice` is the library's `withTax`, which adds no tax but a handling charge of 2, and `shopPrice` is the shop's, which adds 20 percent, rounded down. I had to write `Library.` and `Shop.` because both namespaces are opened and both define a `withTax` that takes a `Nat`, so the short name is ambiguous. `walletAdd` needs `Wallet.add` because that name is protected. `salePrice` is `withDiscount 10`: the section variable `rate` became the first argument, so giving it 10 leaves a function of the price."
- *On which inputs it might surprise me:* "The surprises are in the lines around the code. If someone deleted `Library` from the `open` line, `withTax` would compile and mean the shop's function, even in the book's line. `withDiscount 80` compiles too, as an 80 percent discount, and gives other prices."
- *What a test of it can and cannot tell me:* "A hidden check confirms each function at the inputs it names. It catches the wrong `withTax` and the wrong rate, because their values differ. It cannot tell me that a short name would still mean the same function after someone edits the `open` lines; writing the prefix is what protects the name against that."

**A weak answer:** "I added the namespace names until the errors went away. The values are right because the check passed."

**Why it is weak:** it does not say why each name failed (ambiguity, protection, a missing argument), so it cannot predict the next failure, and "the check passed" covers eight inputs, not the meaning of the names after the next edit.

## 01-review · A refund that cannot go below zero

### 01-review hint 1
The teammate changed one thing: the type `refund` returns. Lean now refuses one of the team's tests, below the change, and the report names its line. Read that test and the header of `Refund.lean`: what should a refund be when the fee is bigger than the payment? The hidden checks evaluate `refund` at three more pairs of amounts, one with the fee above the payment.

### 01-review hint 2
Which type has values below zero (lesson 01-02)? `Nat` has none, and `Nat` subtraction stops at zero, so a `Nat` refund can never say "the customer owes 20". Add `#eval refund 30 50` above `end Refund` and read what the shipped code computes; delete the line before you run the check again.

### 01-review hint 3
The first line of the region should end `: Int :=`. Keep the body as it is, and leave the tests alone: the business needs `-20` there. Do not type `↑`: it is how Lean displays a cast it inserted, and the check refuses it. If you want the cast written out, use an ascription, `(paid : Int) - fee` (lesson 01-02, "Where the subtraction happens").

### 01-review hint 4
The fixed file is `solutions/chapters/01-values-types-functions/review/Refund.lean`, and a model review comment is `solutions/chapters/01-values-types-functions/review/REVIEW-ANSWER.md`. Write your own comment before you open the second one.
