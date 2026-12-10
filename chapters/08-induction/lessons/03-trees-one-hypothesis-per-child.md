---
id: 08-03
title: Trees: one hypothesis per child
minutes: 36
track: core
branch: spine
lane: none
for_paths: []
experimental: false
explain: proof
introduces: []
constructs: []
requires: []
lens: both
lab: goal-tree
lab_model: 08-induction/examples/TreeMirror
figures: [I21, I56, I802, I803]
recall: [08-02-a, 02-02-b|02-00-b, 08-01-a]
skills: [reading-goals, abstraction]
milestone: 0
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

Three cards come back before you start: one from {{lesson 08-02}} on induction over a list, one from {{lesson 02-02}} (or {{lesson 02-00}} on the fast lane) on what a constructor does with its arguments, and one from {{lesson 08-01}} on the induction hypothesis. Rate each one honestly. This lesson puts all three together.

## COMMIT

So far you have used induction on numbers and on lists. A **proof by induction** handles each way a value can be built: a **base case** for a value built from nothing smaller, and a **step case** for a value built from a smaller one, where you may assume the claim for the smaller one. That assumption is the **induction hypothesis**, written `ih` in the proofs. This lesson's type has a value built from two smaller ones. It comes from `examples/TreeMirror.lean`:

```lean
/-- A binary tree: an empty `leaf`, or a `node` with a value and two subtrees. -/
inductive Tree where
  | leaf
  | node (v : Nat) (l r : Tree)
```

A `Tree` is either `Tree.leaf`, the empty tree, or `Tree.node v l r`: a number `v` and two smaller trees, the left subtree `l` and the right subtree `r`. {{lesson 08-02}} proved a claim about this shape of tree. A game tree in a scoring app has one more field: a node holds a score, two subtrees, and a bonus, in that order.

```lean
inductive Game where
  | leaf
  | node (score : Nat) (l r : Game) (bonus : Nat)
```

```commit
id: a
kind: choice
prompt: For `t : Game` you write `induction t with` and, for the node case, `| node a b c d e f =>`. Which of the six names are induction hypotheses?
choice: x | `b` and `c`, the names in the positions of the two subtrees. | misc=hypothesis-beside-field
choice: y | `f` only, the hypothesis about the tree just before. | misc=induction-one-hypothesis
choice: z | `e` and `f`, the two names after the four fields. | correct
feedback: x | The names are matched by position, but fields and hypotheses are not mixed: every field gets a name first, in order (`a` the score, `b` and `c` the subtrees, `d` the bonus), and only then come the hypotheses. `b` and `c` are the subtrees themselves.
feedback: y | A node has no single tree "before" it: it is built from two trees at once, `l` and `r`, and the case assumes the claim for each. With four fields named, two names are left, one per subtree.
feedback: z | Right. Four fields come first, `a` to `d`, in the order of the constructor; then one hypothesis per field of type `Game`: `e` for `l`, `f` for `r`. The numbers `score` and `bonus` bring none.
```

Chapter 02 counted the players and the matches of three knockout brackets with `#guard`, a test that runs the code on the inputs written in it. Each bracket had one more player than matches. A bracket is a tree: each match is a node that joins two smaller brackets, and each player is an empty leaf.

:::figure I803 caption="What you're looking at: a knockout bracket of four players drawn as a binary tree; each match is a node joining two smaller brackets, each player an empty leaf." misread="a bracket grows one player at a time"

```commit
id: b
kind: choice
prompt: Read each match of a knockout bracket as a node and each player as an empty leaf. To prove "one more player than matches" for every bracket at once, what must the proof handle?
choice: x | A lone player, and a match joining two brackets that pass. | correct
choice: y | Every bracket up to some size, checked one by one. | misc=induction-checks-cases
choice: z | One player, then a bracket that gains one more player. | misc=induction-one-hypothesis
feedback: x | Right. A bracket is a lone player or a match between the winners of two smaller brackets. The proof handles each of the two ways, and in the match case it may assume the claim for both smaller brackets.
feedback: y | That is what `#guard` does, and it covers only the brackets it tried. Induction is one finite argument that covers every bracket: a case for each way a bracket is built, and no running at all.
feedback: z | A bracket is not built by adding one player. A match joins two whole brackets. To argue one player at a time, you would first have to prove that every bracket can be built that way, which is a second theorem. Induction on the tree follows how the tree is really built.
```

## LAB

:::lab goal-tree model=08-induction/examples/TreeMirror predict=on caption="What you're looking at: the proof size_mirror_case as a tree of goals. Plain induction t splits the first goal, and each card lists the hypotheses its goal gained. Step with Next and Previous."
The theorem says that mirroring a tree keeps its number of nodes. Before you press Next, say how many goals `induction t` will leave, and what the `node` card will list under its goal. Then select each card to read it as Lean prints it.
:::

:::reveal a
`e` and `f`. The lab's tree has no bonus, so its node has three fields and the same two hypotheses. Plain `induction t` leaves {{fact 08-induction/examples/TreeMirror#c1 goals_after}} goals, one per constructor of `Tree`; the state headed "After `induction t`" shows them. The `node` goal has new names: `v✝`, `l✝` and `r✝` for the fields, then `l_ih✝` and `r_ih✝` for the two hypotheses, fields first and hypotheses after. The dagger `✝` marks a name Lean made up that you cannot type; the line `case node v l r ihl ihr =>` gives them names you can type, in the same order.

If you chose `b` and `c`, you put each hypothesis beside its subtree; Lean lists all the fields first. If you chose `f` only, you carried the shape of numbers and lists over to trees: a node has two fields of its own type, so two hypotheses.
:::

:::reveal b
A lone player, and a match whose two smaller brackets already pass. If you chose "every bracket up to some size", that is testing, and it stops where the tests stop. If you chose "one more player at a time", you used the shape of numbers for a tree. REASON proves the claim for every tree in "the empty leaves".
:::

After `induction t`:

:::state 08-induction/examples/TreeMirror@c1 after

## REASON

### A tree of constructors, a proof for each constructor

{{lesson 02-02}} (or {{lesson 02-00}} on the fast lane) drew every value of an inductive type as a finite tree of its constructors.

:::figure I21 caption="What you're looking at: values of inductive types drawn as trees of constructors. Each branch is an argument, and every tree ends." misread="only data types are inductive"

A function defined by pattern matching has one row per constructor, and **structural recursion** calls the function on the smaller pieces inside a constructor ({{lesson 02-03}}, or {{lesson 02-00}} on the fast lane). Induction is the same idea, with a proof in place of a value ({{lesson 08-01}}): one case per constructor, and in each case you may use the claim for the smaller pieces of the same type. Those uses are the induction hypotheses. For `Nat`, the constructor `succ` holds one smaller number, so the step case has one hypothesis. For `List`, `cons` holds an element and one smaller list, so again one. For `Tree`, `node` holds two smaller trees.

:::figure I56 caption="What you're looking at: the node case of an induction on a tree, with a hypothesis for each subtree and none for the value; below, the same rule for succ and cons." misread="induction gives one hypothesis"

### Two subtrees, two hypotheses

One tree proof from code and one from mathematics. Both have a node case with two hypotheses, and both close it the same way: open the definitions, rewrite with both hypotheses, let `omega` finish the arithmetic.

:::two-handed code name="the mirrored layout"
A page layout for a right-to-left language is, roughly, the left-to-right layout mirrored: every container swaps its left and right parts. `mirror` does that to a tree, all the way down, and `size` counts the nodes:

```lean
/-- The number of nodes. -/
def size : Tree → Nat
  | Tree.leaf => 0
  | Tree.node _ l r => size l + size r + 1

/-- Swap the two subtrees of every node, all the way down. -/
def mirror : Tree → Tree
  | Tree.leaf => Tree.leaf
  | Tree.node v l r => Tree.node v (mirror r) (mirror l)
```

Mirroring should lose no node and add none. The proof follows `mirror` case by case:

```lean
theorem size_mirror (t : Tree) : size (mirror t) = size t := by
  induction t with -- @at s1 -- @safe
  | leaf => rfl -- @at s2 -- @safe
  | node v l r ihl ihr =>
    rw [mirror, size, size, ihl, ihr] -- @at s3 -- @safe
    omega -- @at s4 -- @safe
```

The names after `| node` come in order: first the fields `v`, `l` and `r`, then the hypotheses `ihl` (for `l`) and `ihr` (for `r`).
:::

:::two-handed math name="the empty leaves"
A binary tree with `n` nodes has `n + 1` empty leaves. In the words of graph theory, the external nodes number one more than the internal nodes; in bracket words, one more player than matches. `leaves` counts the empty leaves:

```lean
/-- The number of empty leaves (the players of a bracket). -/
def leaves : Tree → Nat
  | Tree.leaf => 1
  | Tree.node _ l r => leaves l + leaves r

/-- Every tree has one more empty leaf than it has nodes. -/
theorem leaves_eq (t : Tree) : leaves t = size t + 1 := by
  induction t with -- @at s1 -- @safe
  | leaf => rfl -- @at s2 -- @safe
  | node v l r ihl ihr =>
    rw [leaves, size, ihl, ihr] -- @at s3 -- @safe
    omega -- @at s4 -- @safe
```

The base case is the lone player: `leaves Tree.leaf` and `size Tree.leaf + 1` compute to the same number, so `rfl` closes it. In the node case, each subtree brings its own count: `ihl` says that the left bracket has one more player than matches, and `ihr` says the same of the right one. The node adds one match and no player, so the two extra players become one.
:::

Here is the node case of the mirrored layout before and after its `rw` line:

:::state 08-induction/examples/TreeMirror@s3 both

Read the line `ihl : size (mirror l) = size l`: it is the theorem itself, stated for the left subtree. The `rw` line first **opens** each definition: `rw [mirror]` rewrites with the defining equation of `mirror` for a node, and the two `rw [size]` steps do the same for `size` on each side. Then `ihl` and `ihr` replace `size (mirror l)` and `size (mirror r)`. What is left says that `size r + size l + 1` equals `size l + size r + 1`, the same sum in another order, and `omega`, the linear arithmetic tactic of {{lesson 07-05}}, closes it. Every step is SAFE: no step can turn a goal you could prove into one you cannot.

:::fold Write something before opening: why does the rw list open mirror once but size twice?
Each name in a `rw` list is used once: Lean finds the first place where its equation fits, fixes the equation's variables there, and rewrites that exact term wherever it occurs. The goal holds one node inside a `mirror` call, on the left side. After `rw [mirror]` it holds two nodes inside a `size` call, one on each side, and they are different nodes, so `size` is needed twice. The `mirror r` and `mirror l` that remain are about variables: no defining equation fits them, and only `ihr` and `ihl` can rewrite them.
:::

`omega` also reads the hypotheses in the context, not only the goal. The file of the empty leaves proves the same claim a second time, as `leaves_eq_ctx`, without rewriting with `ihl` and `ihr`; before its `omega` the state is:

:::state 08-induction/examples/TreeLeaves@o4 before

The goal mentions `leaves l`, `size l`, `leaves r` and `size r`, and so do `ihl` and `ihr`. `omega` treats each of those terms as an unknown number, an **atom**, and combines the two equations with the goal. That matters when a hypothesis is an inequality, which `rw` cannot use; the math Core exercise needs it.

:::fold Write something before opening: chapter 02 checked the bracket claim on three trees. What does this proof add?
Three `#guard` lines cover the three trees they name. The proof covers every tree, including trees with more nodes than any computer could hold, because it never looks at a particular tree: it shows that the claim survives each way of building one. The leaf case is checked once, and the node case once for an arbitrary node.
:::

### When one child is forgotten

A teammate wrote the same proof and stopped after the `rw` line, with `ihr` left out of it and no `omega` after it, in `demos/OneChildForgotten.lean`. Lean reports:

:::read-the-error 08-induction/demos/OneChildForgotten
- Lean marks the `=>` at the end of the `| node v l r ihl ihr =>` line, line {{fact 08-induction/demos/OneChildForgotten first_error_line}} of the file. Lean puts this kind of error at the start of the block whose tactics ran out while a goal was still open.
- "case node" names the case. The lines up to `⊢` (read "the goal is") are the context, with both hypotheses. After `⊢` is what is left to prove.
- The cause is the `rw` line, the last line of the case: it used `ihl` and never `ihr`, and nothing runs after it. Every rewrite in the list succeeded, so `rw` reported nothing. But the case ends with `size (mirror r)` still in the goal, and no step connects it to `size r`; that is the job of `ihr`.
- The fix: add `ihr` to the list, `rw [mirror, size, size, ihl, ihr]`, and finish with `omega` to reorder the sum.
:::

The habit this teaches: in a tree proof, check that **every** hypothesis reaches the goal, either through `rw` or through a tactic that reads the context, such as `omega`. Here neither happened to `ihr`, and its subtree was forgotten.

### A node with a list of children

Real trees often have any number of children: a folder holds a list of entries, a syntax tree node holds a list of arguments, a JSON array holds a list of values. In Lean that is a node holding a `List` of trees, a **nested inductive type**: the type appears inside another type, `List Rose`, rather than directly as a field. `demos/NestedInduction.lean` asks for an induction on one, and Lean refuses:

```lean
/--
error: The `induction` tactic does not support the type `NestedInduction.Rose` because it is a nested inductive type

Hint: Consider using the `cases` tactic instead
-/
#guard_msgs in
theorem size_pos (t : Rose) : 0 < t.size := by
  induction t with
  | node v kids ih => sorry
```

A claim about such a tree can still be proved: you write the recursion yourself, and the proof follows the function. The fold shows how.

:::deeper
`examples/RoseFlatten.lean` defines the rose tree and two pairs of functions on it:

```lean src=chapters/08-induction/examples/RoseFlatten.lean
inductive Rose where
  | node (v : Nat) (kids : List Rose)
```

```lean src=chapters/08-induction/examples/RoseFlatten.lean
mutual
/-- Every value of the tree, the node's own value first. -/
def flatten : Rose → List Nat
  | Rose.node v kids => v :: flattenAll kids
/-- Every value of a list of trees, one tree after another. -/
def flattenAll : List Rose → List Nat
  | [] => []
  | k :: ks => append (flatten k) (flattenAll ks)
end
```

`mutual … end` ({{lesson 02-02}}, on the core paths) declares definitions that call each other: `flatten` calls `flattenAll` on the children, and `flattenAll` calls `flatten` on the first tree and itself on the rest. `Rose.size` and `sizeAll` count nodes the same way, and `t.size` is dot notation for `Rose.size t`. The proof that the flat list is as long as the tree has nodes is a pair of theorems that call each other in the same places:

```lean
mutual
/-- The flat list of a tree is as long as the tree has nodes. It calls `length_flattenAll` on the
list of children, as `flatten` calls `flattenAll`. -/
theorem length_flatten : (t : Rose) → length (flatten t) = t.size
  | Rose.node v kids => by
    rw [flatten, length, Rose.size, length_flattenAll kids] -- @at r1 -- @safe
/-- The flat list of a list of trees is as long as the trees have nodes together. It calls
`length_flatten` on the first tree and itself on the rest. -/
theorem length_flattenAll : (ks : List Rose) → length (flattenAll ks) = sizeAll ks
  | [] => by rfl -- @at r2 -- @safe
  | k :: ks => by
    rw [flattenAll, sizeAll, length_append] -- @at r3 -- @safe
    rw [length_flatten k, length_flattenAll ks] -- @at r4 -- @safe
end
```

There is no `ih` here: the hypotheses are the theorems' own names. `length_flatten k` is the claim for the tree `k`, used as a recursive function calls itself, and `length_flattenAll ks` the claim for the rest of the list. Before them, the goal is {{goals 08-induction/examples/RoseFlatten@r3}}. The context holds only `k` and `ks`, and no hypothesis: in a proof written as a recursive function, nothing is added for you, and the facts about the smaller pieces come from calling the theorems by name. Lean accepts the pair because every call is on a smaller piece, the same check that makes it accept `flatten`; a theorem that calls itself on its own input is refused (`demos/CircularProof.lean`, {{lesson 08-01}}).
:::

:::figure I802 caption="What you're looking at: the calls of flatten and flattenAll beside the calls of the two theorems; each theorem calls the other exactly where the function does, always on a smaller piece." misread="a type that induction refuses cannot be reasoned about"

The tactic `induction` builds this recursion for you when the type allows it. When it does not, you write the recursion yourself, and the proof follows the function.

:::paper
We prove that every binary tree has one more empty leaf than nodes, by induction on the tree. The empty tree has one empty leaf and no node, so the claim holds. Now take a node with subtrees `l` and `r`, and assume the claim for `l` and for `r`. The empty leaves of the node are those of `l` together with those of `r`, so they number `(size l + 1) + (size r + 1)`. That is `(size l + size r + 1) + 1`, and `size l + size r + 1` is the number of nodes of the whole tree. So the claim holds for the node. By induction, it holds for every tree.
:::

:::not-proved
`size_mirror` is about this file's `Tree`, `size` and `mirror`, and nothing else. It does not say that a layout engine mirrors pages correctly, or that a mirrored page has the same widths; a real layout tree would be a different type with its own `mirror`, and the theorem would have to be stated and proved again for it. It counts nodes, not what they hold: a `mirror` that also changed every value would pass it. Its axiom list is {{fact 08-induction/examples/TreeMirror axioms}}, from the rewriting and `omega` machinery. The kernel is the trusted base.
:::

:::from-code
Nested types are everywhere in code: abstract syntax trees, JSON, the DOM, folder trees. A function over them recurses through each list of children, often with a helper for the list. A proof about such a function does the same: one statement for a node and one for a list of nodes, each calling the other. Lean's `induction` handles the unnested types; for the nested ones you write the mutual recursion yourself.
:::

:::from-math
This is structural induction on a free algebra: one hypothesis per argument of the constructor's own sort, and none for non-recursive fields such as `v`. For the rose tree, the mutual pair is structural induction on two sorts at once, trees and lists of trees; a single statement about trees can also be proved by well-founded induction on `size`, the subject of {{lesson 09-03}} (`termination_by`).
:::

## IN YOUR EDITOR

Open `chapters/08-induction/examples/TreeMirror.lean` and put the cursor at the end of the `rw [mirror, size, size, ihl, ihr]` line of `size_mirror` (line {{fact 08-induction/examples/TreeMirror#s3 line}}). The Infoview shows:

:::state 08-induction/examples/TreeMirror@s3 after

Now delete `, ihr` from that line and watch the goal: `size (mirror r)` comes back. Predict whether the `omega` line still closes it, then look; the state of `leaves_eq_ctx` in REASON explains what you see. Then delete the `omega` line as well, and you have the teammate's error. Undo both changes afterwards.

Run this lesson's checks from the repository root:

```sh
./prove check 08-03
```

Each exercise reports "starter state" until you fill its GAPs. The worked example checks clean:

:::expected 08-induction/examples/TreeMirror

## PRACTICE

The Warm-up gives you the induction and the leaf case of "mirroring twice changes nothing"; you write the node case. The Core supplies the worked proof of this lesson as a model and asks you to change it for a new statement: in the code variant, that mirroring keeps the depth of a tree; in the math variant, that a tree is never deeper than it has nodes, an inequality where `omega` reads the hypotheses from the context. The read-the-state item asks what the teammate's proof in `demos/OneChildForgotten.lean` left behind, then has you repair it. The Stretch, off the clock, takes gate 07's rule A2 from one node to a whole optimiser pass: `simplify` applies a rule at every node of an expression tree, children first, and you prove that the pass keeps the value whenever its rule does.

:::exercises

## EXPLAIN IT

Open `chapters/08-induction/NOTES.md` (run `./prove notes 08` first if it does not exist yet) and answer the three prompts under 08-03, about the Core exercise you did (`08-03-ex2` or `08-03-ex2m`).

Compare your answers with "08-03 check your explanation" in `chapters/08-induction/HINTS.md`.

## CARDS

```card
id: 08-03-a
q: How many induction hypotheses does the node case of an induction on a binary tree give, and about what?
a: Two, `ihl` and `ihr`: the claim for the left subtree and the claim for the right subtree. The node's value `v` gets none, because it is a number, not a tree.
```

```card
id: 08-03-b
q: Why does `induction` refuse a tree whose node holds a `List` of children, and what proves facts about it instead?
a: It is a nested inductive type: the tree appears inside `List`, not directly as a field. A pair of mutually recursive theorems proves facts about it, one for a tree and one for a list of trees, calling each other where the functions do.
```
