---
id: 02-04
title: Make illegal states unrepresentable
minutes: 37
track: core
branch: spine
lane: none
for_paths: []
experimental: false
explain: program
introduces: []
constructs: [Int.ofNat, Int.negSucc]
requires: []
lens: both
lab: none
figures: [I43, I43b]
recall: [02-03-a, 02-01-b, 02-02-b]
skills: [abstraction, adversarial-inputs]
milestone: 0
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

Three cards come back, one each from {{lesson 02-03}}, {{lesson 02-01}} and {{lesson 02-02}}. This lesson uses all three ideas at once: a constructor stores the data it is given, a `match` that leaves out a constructor is refused, and "changing" a value builds a new one while the old value keeps its fields. It adds no new keyword. It uses the ones you have to choose a better type.

## COMMIT

In {{lesson 02-01}} a login session was three `Bool` flags: `loggedIn`, `expired` and `revoked`. Lean counted {{fact 02-data-you-define/demos/CountSessions#count eval}} values, and the service meant four situations: signed out, active, expired, revoked. The values left over are **zombie sessions**: values the type allows that match no situation, such as "revoked, though nobody is signed in".

A teammate proposes a fix: keep the enum `Phase` from {{lesson 02-02}} (signed out, active, expired, revoked) for the situation, and add fields for the data a session can have. A **token** is the secret string of digits a session hands to the client; every request carries it to prove who sent it.

```lean
/-- A first attempt: the phase, plus a field for every piece of data a session can have. -/
structure Session2 where
  phase : Phase
  user : String
  token : Nat
  reason : RevokeReason
```

`RevokeReason` is an enum with three constructors, the reasons a session can be revoked: `userLogout`, `adminAction` and `keyCompromise`.

```commit
id: a
kind: choice
prompt: Does `Session2` still allow zombie sessions, values that match no situation?
choice: x | No, because the field `phase` says which situation the session is in, and the other fields follow it. | misc=extra-flag-fixes
choice: y | Yes, because every value has all four fields, so a signed-out session can still hold a token and a reason. | correct
choice: z | No, as long as every function checks `phase` before it reads the token. | misc=check-not-type
choice: w | No, because `Phase` has exactly four values, so `Session2` has exactly four values too. | misc=count-one-field
feedback: x | The name `phase` is a promise the type does not keep. A structure value is one choice for every field, and the choices are independent: `Phase.signedOut` sits next to any token at all.
feedback: y | Right. The fields are independent of the phase, as the flags were independent of each other, so `Phase.signedOut` with a token and a reason is a value of the type.
feedback: z | The bad values still exist; a check in every function is a rule to remember, in every function, forever. One forgotten check hands out a signed-out session's token.
feedback: w | Counts of fields multiply. `Phase` has four values, but `user`, `token` and `reason` have values of their own, and every combination is a value of `Session2`.
```

Now the redesign this lesson builds. It uses one constructor per situation, as `Phase` did in {{lesson 02-02}}, and gives each constructor the data its situation has:

```lean
inductive SessionState where
  | signedOut
  | active (user : String) (token : Nat) (expiresAt : Nat)
  | revoked (user : String) (reason : RevokeReason)
```

A **bearer token** is a token that grants access to whoever presents it, so handing it out is the moment that matters. A function `bearerToken s now` returns the token a request may carry at time `now`: `some token`, or `none`.

```commit
id: b
kind: choice
prompt: The constructor `revoked` carries a user and a reason, and no token. Can `bearerToken` hand out the session's own token when the session is revoked?
choice: x | No: a revoked value holds no token, so there is none to hand out. | correct
choice: y | Yes, if the function forgets to check for revocation first. | misc=check-not-type
choice: z | Only while `expiresAt` is still in the future. | misc=token-valid-until-expiry
feedback: x | Right. A `match` on a revoked value receives a user and a reason, and nothing else. The type made the mistake impossible to write, rather than something to remember to avoid.
feedback: y | With flags, that was the danger: a token could sit in the value next to `revoked = true`, and one forgotten check handed it out. Here the token is not in the value at all. There is nothing to forget to check.
feedback: z | A revoked value has no `expiresAt` either. The expiry time belongs to `active`, and `revoked` does not carry it.
```

## LAB

Open the lesson's file in the Lean playground, with nothing installed:

{{live 02-data-you-define/examples/SessionStates}}

The file defines `RevokeReason` and `SessionState`, three values (`nobody`, `current` and `leaked`), and two functions that take a session apart with `match`. `userOf` returns the session's user, if it has one. `label` returns a short text for a log line. Predict each line before you run it:

| Line | Your prediction |
|---|---|
| `#eval userOf nobody` | |
| `#eval userOf leaked` | |
| `#eval label current` | |
| `#eval label leaked` | |

:::fold Write something before opening: your predictions, then compare with what Lean printed
| Line | Lean prints |
|---|---|
| `#eval userOf nobody` | {{fact 02-data-you-define/examples/SessionStates#userNobody eval}} |
| `#eval userOf leaked` | {{fact 02-data-you-define/examples/SessionStates#userLeaked eval}} |
| `#eval label current` | {{fact 02-data-you-define/examples/SessionStates#labelCurrent eval}} |
| `#eval label leaked` | {{fact 02-data-you-define/examples/SessionStates#labelLeaked eval}} |
:::

Now try to build a zombie. In the playground, add a line that gives a revoked session a token, `#check SessionState.revoked "svc-api" RevokeReason.keyCompromise 4711`, and one that asks for an expired session, `#check SessionState.expired`. Predict what Lean says before you look. The course pins both answers in `demos/UnrepresentableStates.lean`, and REASON reads them.

Here is what each situation can and cannot hold in the new type:

| Situation | Written as | Holds | Cannot hold |
|---|---|---|---|
| signed out | `SessionState.signedOut` | nothing | a user, a token, a reason |
| active | `SessionState.active user token expiresAt` | a user, a token, an expiry time | a reason |
| expired | no constructor | (computed from the clock) | (not a stored value) |
| revoked | `SessionState.revoked user reason` | a user, a reason | a token, an expiry time |

One more thing to try: `#eval current`. The same demo pins what Lean answers for such a value:

```lean
/--
error: could not synthesize a `Repr` or `ToString` instance for type
  SessionState
-/
#guard_msgs in
#eval SessionState.active "svc-api" 4711 200
```

A printer is what `#eval` uses to turn a value into text. For a type you defined, `#eval` tries to build one on the spot, and a printer for `SessionState` needs a printer for each type its constructors hold. `String` and `Nat` have one; `RevokeReason` has none, so the whole attempt fails. The same demo checks that this is the cause: the same shapes, with a reason type that asks for a printer (`deriving Repr`, from {{lesson 02-05}}), print at once:

```lean
/-- info: UnrepresentableStates.PrintableSession.active "svc-api" 4711 200 -/
#guard_msgs in
#eval PrintableSession.active "svc-api" 4711 200
```

{{lesson 02-05}} explains this search for printers, the instance search of its figure I34. Until then, the file prints a session's parts through `userOf` and `label`, whose results are an `Option String` and a `String`, which Lean can print.

:::reveal a
"Yes, because every value has all four fields" is right. The demo `UnrepresentableStates.lean` builds such a value, and Lean accepts it:

```lean
/-- Signed out, yet holding a token and a reason: the type allows it. -/
def zombie2 : Session2 := ⟨Phase.signedOut, "svc-api", 4711, RevokeReason.keyCompromise⟩
```

The fields are independent of the phase, the same way the flags were independent of each other. Putting the data inside the constructors, as `SessionState` does, ties each piece to the one situation it belongs to.
:::

:::reveal b
"No: a revoked value holds no token" is right. A `match` on a revoked session binds a user and a reason; there is no third piece to bind. If you picked "Yes, if the function forgets to check", you carried over the flag design, where the token sat in the value and only a check kept it in. `bearerToken` could still return a number it made up, such as `some 0`, and the type cannot stop a function from inventing data. What the type stops is reading data the value does not hold. You write `bearerToken` in the warm-up.
:::

## REASON

### From flags to constructors

If you picked "No, because the field `phase` says which situation", you read the field's name as a rule. Lean reads it as one more independent field: a structure value is one choice for every field, and nothing ties the token to the phase. Adding a check that reads the phase does not help either: the values exist, so some function must decide what to do with each of them. Adding a fourth flag to the three-flag session fails the same way, as the AI item `02-ai1` shows.

The redesign removes the bad values at the source. In `SessionState`, each line that starts with `|` (read "the case") is one constructor, and the names in parentheses after it are the data that constructor carries:

- `signedOut` carries nothing: nobody is signed in, so there is no user, no token and no reason to store.
- `active` carries a user, a token and the time the session expires.
- `revoked` carries a user and the reason it was revoked.

Lean prints each constructor as a function that takes exactly that data:

```lean
/--
info: UnrepresentableStates.SessionState.revoked (user : String) (reason : RevokeReason) : SessionState
-/
#guard_msgs in
#check SessionState.revoked
```

Read it as "give `revoked` a `String` and a `RevokeReason`, and you get a `SessionState`". After two arguments the result is a finished session. So when you try to hand it a token as a third argument, Lean refuses:

```lean
/--
error: Function expected at
  SessionState.revoked "svc-api" RevokeReason.keyCompromise
but this term has type
  SessionState

Note: Expected a function because this term is being applied to the argument
  4711
-/
#guard_msgs in
#check SessionState.revoked "svc-api" RevokeReason.keyCompromise 4711
```

"Function expected" means: you wrote something that looks like a function call, but the thing on the left is already a session, not a function, so the extra argument `4711` has nowhere to go. A revoked session with a token is not a value Lean refuses to run. It is a value you cannot write down.

:::figure I43b caption="What you're looking at: one record with every field, where a signed-out zombie still holds a token, beside one constructor per situation with typed slots; a revoked session with a token cannot be written." misread="a type rules out bad values by checking them at run time"

Figure I43b puts the two designs side by side. In the record, every slot is always there. In `SessionState`, each constructor card has only the slots of its situation, and the crossed-out card at the bottom, a revoked session with a token, has no constructor to be built from.

Functions read the data back out with `match`. Here is `userOf` from the LAB file:

```lean
/-- The user a session belongs to, if it belongs to anyone. -/
def userOf (s : SessionState) : Option String :=
  match s with
  | SessionState.signedOut => none
  | SessionState.active user _ _ => some user
  | SessionState.revoked user _ => some user
```

Read the second row aloud: "if `s` was built by `active`, call its first piece `user`, ignore the token and the expiry time, and give `some user`." A pattern names the pieces a constructor holds, in order, and `_` skips a piece. The `revoked` row has two places, because `revoked` holds two pieces; there is no third place in which a token could appear.

A row's right-hand side can use the pieces its pattern named, in any expression, including an `if … then … else` from chapter 01. `isLive` in the course's demo `UnrepresentableStates.lean` names the expiry time `e` and compares it with the clock:

```lean
/-- Is the session live at time `now`? Only an active one can be, and only before its expiry time. -/
def isLive (now : Nat) (s : SessionState) : Bool :=
  match s with
  | SessionState.signedOut => false
  | SessionState.active _ _ e => if now < e then true else false
  | SessionState.revoked _ _ => false

#guard isLive 100 (SessionState.active "svc-api" 4711 200) == true
#guard isLive 300 (SessionState.active "svc-api" 4711 200) == false
```

:::figure I43 caption="What you're looking at: the session as independent flags, where some combinations match no situation, beside a type with one constructor per situation, where every value means one." misread="more fields means more safety"

Look again at the top panel of figure I43, from {{lesson 02-01}}: its dashed, hatched cards are values of the flag type that match no situation. `SessionState` has no such cards. You can no longer count its values, since there are infinitely many users and tokens. Count its **shapes** instead: three constructors, and every value is built by exactly one of them, holding exactly the data of its situation. A value with a user but no situation, or a token but no session, has no shape to be built from.


### Expired is computed, not stored

There is no `expired` constructor, and that is deliberate. Ask Lean for one and it answers, from the same demo:

```lean
/-- error: Unknown constant `UnrepresentableStates.SessionState.expired` -/
#guard_msgs in
#check SessionState.expired
```

Whether a session has expired is not a fact about the session alone. It depends on the clock. If the type stored it as well, a value could say "not expired" with an `expiresAt` that is long past, and the two copies of one fact would disagree. Any function would then have to choose which copy to believe. So `SessionState` stores the one fact that does not change, the expiry time, and the code compares it with the clock at the moment of use: the session is valid while `now < expiresAt`.

That comparison hides a choice. At the exact moment `now = expiresAt`, is the session still valid? This course picks no: `expiresAt` is the first moment the session is no longer valid, so at that moment `bearerToken` returns `none`. The other convention would also be fine, if it were written down. What matters is that the choice is made once, in one function, and tested at the boundary, because a boundary is where an off-by-one mistake hides. The warm-up checks exactly that input.

:::fold Write something before opening: a teammate writes `now ≤ expiresAt` instead. Which inputs give a different answer?
Only one input per session: `now = expiresAt`. (`≤` is read "is at most", typed `\le`.) At every earlier time both versions say the session is valid, and at every later time both say it has expired. A test that tries times 100 and 300 for a session that expires at 200 passes for both versions. A test at 200 tells them apart. Looking for such inputs on purpose, as an adversary would, is a skill this course trains: the input that breaks code is rarely the typical case you had in mind while writing it.
:::

### The first reason is kept

With flags, a revoked session had no room for a reason: `revoked : Bool` says that it happened, not why. In `SessionState` the reason is part of the revoked value. That raises a new question, which the flags never let you ask: what should a second revoke do?

Suppose the service revokes `svc-api` because its key leaked, and later the user also logs out. If the second revoke overwrote the reason, the session would read "revoked: user logged out", and the record that the key leaked would be gone. That record is exactly what an investigation needs. So `revoke` keeps the first reason: a revoked session stays as it is. A signed-out session has nothing to revoke and stays signed out. The core exercise asks you to write this function.

Notice the division of work. The type makes the reason exist and keeps it in the right place. Which reason survives a second revoke is a decision the type cannot make. A function makes it, and tests check it on the inputs they try.

### A wildcard that refuses, and one that grants

{{lesson 02-03}} showed that a `match` listing every constructor stops the build when a type grows, while a wildcard row `_` swallows the new constructor silently. With constructors that carry data the question becomes which way a wildcard errs. In `bearerToken`, a last row `| _ => none` refuses: a new constructor, say `locked`, would get no token, a safe mistake but a silent one. In a function that grants, such as a last row that gives `true` for "may act", the new constructor is let through, and nobody is told. Either way Lean no longer stops at that function, so list the constructors one by one wherever the answer grants something.

### Two zeros, and a session redesigned

:::two-handed math name="the two-zeros example"
Store an integer as a sign and a size: a flag "is it negative?" and a natural number. Zero then has two values, `⟨false, 0⟩` and `⟨true, 0⟩` (`⟨ ⟩` is read "angle brackets" and builds a structure value from its fields in order; typed `\<` and `\>`). Every function must treat "minus zero" as zero, or give two answers for one number:

```lean
/-- An integer as a sign flag and a size: `neg` says whether it is below zero. -/
structure SignMag where
  neg : Bool
  mag : Nat

/-- Zero with the sign flag off. -/
def plusZero : SignMag := ⟨false, 0⟩

/-- Zero with the sign flag on: the same number, a different value. -/
def minusZero : SignMag := ⟨true, 0⟩
```

Lean's own `Int` has no such junk. It is an inductive type with two constructors, and each takes a natural number:

```lean
/-- info: Int.ofNat : Nat → Int -/
#guard_msgs in
#check Int.ofNat

/-- info: Int.negSucc : Nat → Int -/
#guard_msgs in
#check Int.negSucc

/-- info: -1 -/
#guard_msgs in
#eval Int.negSucc 0

/-- info: -5 -/
#guard_msgs in
#eval Int.negSucc 4
```

(`→` is read "to": `Nat → Int` takes a `Nat` and gives an `Int`.) The two constructors are {{name Int.ofNat}} and {{name Int.negSucc}}: `Int.ofNat n` is the integer n, and `Int.negSucc n` is −(n + 1): {{fact 02-data-you-define/demos/TwoZeros#negSuccFour eval}} for n = 4. On a number line:

| Integer | −3 | −2 | −1 | 0 | 1 | 2 | 3 |
|---|---|---|---|---|---|---|---|
| Value | `Int.negSucc 2` | `Int.negSucc 1` | `Int.negSucc 0` | `Int.ofNat 0` | `Int.ofNat 1` | `Int.ofNat 2` | `Int.ofNat 3` |

Zero is `Int.ofNat 0` and nothing else, because `Int.negSucc 0` is already −1. So every integer is one value, and the `+ 1` is what keeps zero from being written twice.
:::

:::two-handed code name="the session redesign"
Three flags allowed {{fact 02-data-you-define/demos/CountSessions#count eval}} values for four situations, and a fourth flag made it {{fact 02-data-you-define/demos/FourFlags#count eval}}. `SessionState` has three constructors, one per stored situation, each holding only its own data: no token on a revoked session, no reason on an active one, nothing on a signed-out one. Expiry is computed from `expiresAt` and the clock, so it can never disagree with the time. The zombie sessions are not rejected at run time; they cannot be written.
:::

Both examples make the same move. Instead of checking every value for junk, choose a representation in which junk cannot be built.

### What a type still cannot say

The redesign removes the zombies, not every bad value. Lean accepts a user with an empty name, and a session that expired at time zero, before anyone signed in:

```lean
/-- info: SessionState.active "" 0 0 : SessionState -/
#guard_msgs in
#check SessionState.active "" 0 0
```

A plain inductive type cannot say "the user is not empty" or "the expiry time lies in the future when the session is created". Rules like those need a type that carries a proof, which chapter 21 builds on the software path. And the hidden checks of today's exercises, like every `#guard`, cover the inputs they try and no others.

:::not-proved
Nothing new beyond {{lesson 02-03}}.
:::

:::from-code
"Make illegal states unrepresentable" is a section heading in Yaron Minsky's post ["Effective ML Revisited"](https://blog.janestreet.com/effective-ml-revisited/) (Jane Street blog, 2011), where the phrase comes from. His example is a connection record whose optional fields could disagree with its state, redesigned so that each state carries only its own data. Alexis King's post ["Parse, don't validate"](https://lexi-lambda.github.io/blog/2019/11/05/parse-don-t-validate/), from 2019, gives the second phrase and applies the idea where input enters a program: turn raw input into a precise type once, then let the type carry what the check learned. In languages with sum types this is the same move as `SessionState`; with classes, it is one class per state rather than one class with flags.
:::

:::from-math
Choosing a representation with no junk is old practice. Lean's `Int` uses two constructors so that each integer has one value. Fractions are harder: in the fraction type of {{lesson 02-01}}, `⟨1, 2⟩` and `⟨2, 4⟩` name the same rational number, so a type of fractions needs a normal form (lowest terms, positive denominator) or a quotient that treats equal fractions as one value. Chapter 31 works with the library's rational numbers, and chapter 41 builds numbers as quotients.
:::

## IN YOUR EDITOR

Open `chapters/02-data-you-define/examples/SessionStates.lean` and put the cursor at the end of the line `#eval userOf leaked` (line {{fact 02-data-you-define/examples/SessionStates#userLeaked line}}). The Infoview shows {{fact 02-data-you-define/examples/SessionStates#userLeaked eval}}. Change `leaked` to `nobody` and watch the answer change; then undo the change.

From the repository root, check this lesson's exercises:

```sh
./prove check 02-04
```

Both exercises start in starter state: each `sorry` is a placeholder for the body you write. To check the lesson's example file on its own, run `./prove check chapters/02-data-you-define/examples/SessionStates.lean`. You should see:

:::expected 02-data-you-define/examples/SessionStates

## PRACTICE

**Warm-up** (`02-04-ex1`, about 5 minutes): write `bearerToken`, which hands out an active session's token while `now < expiresAt`, and `none` in every other case. The hidden checks include the boundary `now = expiresAt`.

**Core** (`02-04-ex2`, about 8 minutes): write `revoke`, which ends a session and records why, and keeps the first reason when a session is revoked twice.

Both files supply the two types; you write the body of one function, a `match` with one row per constructor. Write each constructor with its type's name, `SessionState.active`, as this lesson does.

Off the clock: the AI item `02-ai1` shows an assistant's fix for the session type: a fourth flag. Judge it before you change anything.

:::exercises

## EXPLAIN IT

Open `chapters/02-data-you-define/NOTES.md` (run `./prove notes 02` first if it does not exist yet) and answer the three prompts under 02-04, about `revoke` from the core exercise, in the order of the prompts:

1. What this code computes, in my own words.
2. On which inputs it might surprise me. (Think of a second revoke, and of a signed-out session.)
3. What a test of it can and cannot tell me.

Then open "02-04 check your explanation" in `chapters/02-data-you-define/HINTS.md`.

## CARDS

```card
id: 02-04-a
q: Why can a revoked SessionState never produce the session's token?
a: Its constructor holds no token: `revoked` carries a user and a reason, nothing else.
```

```card
id: 02-04-b
q: Why compute expiry from the clock instead of storing an `expired` flag?
a: A stored flag can disagree with the time; a computed one cannot.
```
