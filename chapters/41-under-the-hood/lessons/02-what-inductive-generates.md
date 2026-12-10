---
id: 41-02
title: What `inductive` generates
minutes: 41
track: mastery
branch: mastery
lane: none
for_paths: []
experimental: false
explain: proof
introduces: []
constructs: [Nat.rec, noncomputable]
requires: []
lens: both
lab: proof-theater
lab_model: 41-under-the-hood/examples/TreeInduction
figures: [I116, I4103, I4109]
recall: [08-01-a, 07-01-a, 05-02-a]
skills: [evidence, abstraction]
milestone: 0
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

Three cards come back: what the induction hypothesis says ({{lesson 08-01}}), why `rfl` proves `n + 0 = n` and not `0 + n = n` ({{lesson 07-01}}), and how many goals splitting `p ∨ q` leaves ({{lesson 05-02}}). All three meet in one function today. The first card said that the induction hypothesis plays the part of a recursive call. The second said that `rfl` works when both sides compute to the same term. The third counted one goal per constructor. This lesson shows the function behind all three: the recursor.

## COMMIT

{{lesson 08-01}} showed that a proof by induction is a recursive function that returns a proof. This lesson opens the box under that claim. Lean's kernel, the small checker that re-checks every proof ({{lesson 12-05}}), has exactly one built-in way to take a tree apart. Here is the tree, from `demos/TreeRecursor.lean`:

```lean
/-- Binary trees with no data: a leaf, or a node with two subtrees. -/
inductive Tree where
  | leaf : Tree
  | node : Tree → Tree → Tree
```

A `Tree` is `Tree.leaf`, or `Tree.node l r` built from two smaller trees `l` and `r`. The file counts the leaves and nodes by pattern matching:

```lean
/-- The number of leaves and nodes. -/
def size : Tree → Nat
  | .leaf => 1
  | .node l r => size l + size r + 1
```

`.leaf` is short for `Tree.leaf` when Lean knows the type. `#print size` asks Lean to show the definition it stored.

```commit
id: a
kind: choice
prompt: `size` is defined by pattern matching with two equations. What does `#print size` show?
choice: x | The two equations as written; the kernel runs them when it computes. | misc=recursion-primitive
choice: y | The machine code compiled for `size`, which `#eval` runs. | misc=recursor-compiles
choice: z | A term built from a function Lean generated for `Tree`; your equations are not in it. | correct
choice: w | The `match` as you wrote it, with the recursive calls still in it. | misc=match-is-primitive
feedback: x | The equations are what you wrote, and Lean proves them as lemmas afterwards. The kernel does not run equations. It knows constructors and one recursor per type, and it computes only by the recursor's rules, so Lean translates your equations into a term built from that recursor.
feedback: y | Compiled code exists, but it is a separate product, made by another part of Lean for `#eval`. `#print` shows the definition the kernel checks, which is a term. The two are made from the same `match` by different parts of Lean, and this lesson shows where they part ways.
feedback: w | The kernel has no `match` and no recursive calls: it knows constructors and one recursor per type. Lean translates the `match` into a term built from the recursor before the kernel sees it, and `#print` shows that term, in which no function calls itself.
```

The second question is about proofs. `examples/TreeInduction.lean` proves that every tree has an odd size, `size t % 2 = 1` for every `t`, by induction on `t`.

```commit
id: b
kind: number
prompt: The proof of `size t % 2 = 1` starts with plain `induction t`, with no `with` after it. How many goals are open after that step?
answer: {{fact 41-under-the-hood/examples/TreeInduction#i1 goals_after}}
band: exact | Right: one goal per constructor of `Tree`, one for `leaf` and one for `node`. REASON shows that this is one goal per argument the recursor asks for.
band: low | `induction` does not prove the statement; it splits it. It applies the recursor and leaves a goal for each case the recursor asks for, and closing those is your work. | misc=constructor-closes
band: high | Too many. The hypotheses a goal receives are not goals: the `node` goal carries its induction hypotheses above its line. | misc=hyp-is-goal
band: other | If you said one, you pictured induction as a single step, "assume the claim for smaller trees, prove it for `t`", as if recursion were one built-in operation. The recursor asks for one case per constructor, so `leaf` and `node` each get a goal. If you said three, you counted the induction hypotheses of the `node` case as more goals; they are facts you may use inside it. | misc=recursion-primitive
```

## LAB

:::lab proof-theater model=41-under-the-hood/examples/TreeInduction caption="What you're looking at: the proof that every tree has an odd size, one tactic at a time, first with plain induction t and named cases, then with induction t with. Each state shows its goals and case tags."
Step to the state after `induction t`. For each goal, name its case tag, and say which goal has induction hypotheses and why that one. Then step through `size_odd`, where `induction t with` does the same work in one step, and find the same two cases.
:::

:::reveal a
A term built from a function Lean generated for `Tree`, named `Tree.brecOn`. REASON prints it: `size` is stored as `fun x => Tree.brecOn x size._f`, where `size._f` holds the body of your `match`. `Tree.brecOn` is a helper Lean generated when it read `inductive Tree`, and it is built from the recursor `Tree.rec`. Your equations are not in that term. Lean proves them afterwards, as lemmas such as `size.eq_2`.

If you picked the equations or the `match` as written, you read `def` the way most languages do: the definition is what runs. If you picked machine code, you merged two products of one definition, the term the kernel checks and the program `#eval` runs; REASON separates them.
:::

:::reveal b
{{fact 41-under-the-hood/examples/TreeInduction#i1 goals_after}}, one per constructor, in the order of the declaration. The goal tagged `leaf` has no hypothesis: a leaf has no subtrees. The goal tagged `node` has four: the two subtrees, then the claim for each subtree. Lean has named all four itself, with a dagger `✝` ({{lesson 08-03}}) that marks a name you cannot type, and `case node l r ihl ihr` gives them names of your own, in that order. The state after `induction t` follows.
:::

:::state 41-under-the-hood/examples/TreeInduction@i1 after

## REASON

### A recursor is a fold

In code, {{lesson 08-04}} showed `List.foldl`; its cousin `List.foldr f init xs` walks a list: it returns `init` for the empty list, and for `x :: rest` it combines `x` with the fold of `rest` using `f`. Give it a value for the one constructor with no list inside and a function for the one with a list inside, and it handles every list. A **recursor** is that fold, generated by Lean for each inductive type: one argument per constructor, and the function for a constructor with smaller values inside receives the answers for them.

Why does Lean need it? A definition that may call itself freely can say something false. `demos/BadRecursion.lean` tries `def bad (n : Nat) : Nat := bad n + 1`. If Lean accepted it, the equation `bad 0 = bad 0 + 1` would hold, and subtracting `bad 0` from both sides gives `0 = 1`. Lean refuses it, on line {{fact 41-under-the-hood/demos/BadRecursion first_error_line}}:

{{output 41-under-the-hood/demos/BadRecursion}}

Read the message in its two parts. **Structural recursion**, the kind the recursor provides, calls itself on a smaller piece of one argument. The first part says why Lean found none: `bad n` passes `n` on unchanged. An argument every recursive call passes on unchanged is **fixed**: a setting of the definition, like the element type of a list function, not input being taken apart. The second part is about **well-founded recursion** ({{lesson 09-03}}, or {{lesson 33-02}} on the mathematics paths), the other way Lean accepts a recursive definition: it needs an argument that changes from call to call, with a measure, a number computed from the arguments, that shrinks at every call. Its last line says `bad` has no argument that is not fixed: nothing to measure either.

### What one `inductive` adds

If you picked "the two equations" or "the `match` as written", you expected the kernel to run your definition. It cannot. The kernel's language is small on purpose ({{lesson 12-05}}): function types and `∀` ({{lesson 41-01}}), functions and their applications, universes, names of definitions it may unfold, and for each inductive type its constructors and one more function, the recursor. A few extras sit beside these: `let`, projections out of structures, built-in arithmetic on numerals, and quotients ({{lesson 41-03}}). The recursor is the kernel's general way to take a value of the type apart: you say what to do for each constructor, and the recursor does it for every value. For a structure, a type with one constructor, the primitive projections are a shortcut to its fields. Everything else, `match`, recursive `def`, the `induction` tactic, is translated into it before the kernel sees it.

So `inductive Tree` declares more than `Tree`, `Tree.leaf` and `Tree.node`. It declares `Tree.rec`, whose type the demo prints:

```lean
/--
info: TreeRecursor.Tree.rec.{u} {motive : Tree → Sort u} (leaf : motive Tree.leaf)
  (node : (a a_1 : Tree) → motive a → motive a_1 → motive (a.node a_1)) (t : Tree) : motive t
-/
#guard_msgs in
#check Tree.rec
```

Read it argument by argument; type theory has a word for each:

- `motive : Tree → Sort u` is the **motive**: for each tree, the type of the answer you want. `Sort u` is any floor of the universe tower ({{lesson 41-01}}), so the answer may be data, such as a `Nat`, or a proposition, such as `size t % 2 = 1`.
- `leaf : motive Tree.leaf` is a **minor premise**, one per constructor: the answer for a leaf.
- `node` is the minor premise for `node`. It receives the two subtrees, `a` and `a_1`, *and the answers for them*, `motive a` and `motive a_1`, and it must produce the answer for `a.node a_1` (Lean prints `Tree.node a a_1` as `a.node a_1`).
- `t : Tree` is the **major premise**: the tree to take apart. The result is `motive t`, the answer for that tree.

The same declaration also generates helpers built from `Tree.rec`, among them `Tree.casesOn`, a `match` without recursion, and `Tree.brecOn`, which the next section meets (the deeper fold at the end of REASON lists the rest, from `demos/TreeHelpers.lean`).

### Reading the recursor's rules

`#print` shows the recursor itself, with the rules the kernel uses to compute:

```lean
/--
info: recursor TreeRecursor.Tree.rec.{u} {motive : Tree → Sort u} (leaf : motive Tree.leaf)
  (node : (a a_1 : Tree) → motive a → motive a_1 → motive (a.node a_1)) (t : Tree) : motive t
number of parameters: 0
number of motives: 1 (position 1)
number of minor premises: 2 (positions 2–3)
number of indices: 0
major premise position: 4
rules:
  Tree.rec leaf node Tree.leaf
    ==> leaf
  Tree.rec leaf node (a✝¹.node a✝)
    ==> node a✝¹ a✝ (Tree.rec leaf node a✝¹) (Tree.rec leaf node a✝)
-/
#guard_msgs in
#print Tree.rec
```

`==>` is read "computes to". Each rule is a **computation rule**, one per constructor. On a leaf, the recursor returns the leaf premise. On a node, it applies the node premise to the two subtrees and to the recursor on each subtree. That second rule is the whole of recursion, as far as the kernel knows. Parameters and indices are the arguments of a type such as `Vec α n` ({{lesson 40-01}}); `Tree` has neither.

:::figure I116 caption="What you're looking at: Tree's two constructors; the recursor Tree.rec fed by a motive, one case per constructor and the tree; its two rules, where the node case receives the recursor's answers for both subtrees." misread="recursion is primitive in the kernel"

:::fold Write something before opening: the node rule calls Tree.rec again, on a✝¹ and a✝. Why can this never run forever?
Each call is on a subtree, which is a smaller tree than the one taken apart. Every tree is a finite tree of constructors ({{lesson 08-03}}, figure I21), so after finitely many steps every call reaches a leaf, and the leaf rule makes no further call. The rules fire only on a constructor: on a variable `t`, neither rule applies, and the term stays as it is, the way `0 + n` stayed stuck in {{lesson 07-01}}.
:::

### Pattern matching becomes the recursor

The same idea twice, first for a program, then for a proof. The program's version keeps a table of answers, one row per tree inside the one being taken apart:

:::figure I4109 caption="What you're looking at: the table brecOn builds for the tree node (node leaf leaf) leaf, filled from the leaves up; each node's answer is read from the rows of its two subtrees." misread="brecOn calls size again for each subtree"


:::two-handed code name="the tree size"
`#print size` from `demos/TreeRecursor.lean`:

```lean
/--
info: def TreeRecursor.size : Tree → Nat :=
fun x => Tree.brecOn x size._f
-/
#guard_msgs in
#print size
```

Compare it with the definition you wrote, at the start of COMMIT: two equations, the second calling `size` on `l` and `r`. In the printed term, `size._f` is your `match`, rewritten to take one extra argument: a table, which holds the answer for every tree inside `x`. `Tree.brecOn` builds that table with `Tree.rec`, in one pass from the leaves up, and hands it to `size._f`. Where your equation says `size l`, the term reads the answer for `l` out of the table. No function calls itself anywhere in this term.

The equations you wrote are now theorems:

```lean
/-- info: TreeRecursor.size.eq_2 (l r : Tree) : size (l.node r) = size l + size r + 1 -/
#guard_msgs in
#check size.eq_2
```

And the kernel can compute `size` on a concrete tree, by the recursor's rules alone:

```lean
/-- The kernel computes `size` on a concrete tree by the recursor's rules. -/
theorem size_three : size (.node .leaf .leaf) = 3 := rfl
```

Axioms of the file: {{fact 41-under-the-hood/demos/TreeRecursor axioms}}. `rfl` asked the kernel to compute both sides: it unfolded `size`, applied `Tree.rec`'s rules to the node and to its two leaves, and got `3`.
:::

:::two-handed math name="induction as a recursor"
`Nat` has a recursor too, with the constructors `zero` and `succ` (`demos/TreeRecursor.lean`):

```lean
/--
info: Nat.rec.{u} {motive : Nat → Sort u} (zero : motive Nat.zero) (succ : (n : Nat) → motive n → motive n.succ) (t : Nat) :
  motive t
-/
#guard_msgs in
#check Nat.rec
```

Choose a motive that returns propositions, `fun k => 0 + k = k`. The zero premise is then a proof of the base case, the succ premise turns a proof for `n` into a proof for `n + 1`, and the result is a proof for every `t`. That is the principle of induction. It is not one of the axioms `#print axioms` reports: it is a rule that comes with every inductive type, the recursor at a motive in `Prop`. `demos/InductionIsRec.lean` proves one theorem both ways:

```lean
theorem zero_add_tac (n : Nat) : 0 + n = n := by
  induction n with
  | zero => rfl
  | succ k ih => rw [Nat.add_succ, ih]

theorem zero_add_rec (n : Nat) : 0 + n = n :=
  Nat.rec (motive := fun k => 0 + k = k) rfl (fun _ ih => congrArg Nat.succ ih) n
```

`(motive := fun k => 0 + k = k)` passes the motive by name, so you can read which claim each number gets; Lean could find it from the goal (`zero_add_inferred`, in the same file, omits it). The base case is `rfl`. The step receives `k` and `ih : 0 + k = k`, the recursor's answer for the smaller number, and must prove `0 + (k + 1) = k + 1`. Addition on `Nat` recurses on its second argument, so `0 + (k + 1)` computes to `(0 + k) + 1`, which `rfl` alone proves (`demos/InductionIsRec.lean`):

```lean src=chapters/41-under-the-hood/demos/InductionIsRec.lean
/-- The step of `zero_add_rec`: `0 + (k + 1)` computes to `(0 + k) + 1`, so `rfl` proves it. -/
example (k : Nat) : 0 + (k + 1) = (0 + k) + 1 := rfl
```

So the goal is `(0 + k) + 1 = k + 1`, and {{name congrArg}} finishes it: from `0 + k = k`, apply `Nat.succ` to both sides. Data takes the same road; the deeper fold shows the recursor inside `double` of {{lesson 08-01}}.
:::

Your own `induction` proofs are recursor applications too. `demos/InductionWritesRec.lean` proves `mirror (mirror t) = t` with `induction t with`, and `#print` shows a term of the shape `Tree.rec (…) (fun l r ihl ihr => …) t` (the deeper fold prints it whole, beside `mirror`'s definition). The `leaf` case became the leaf premise. The `node` case became the node premise: the names you wrote after `| node` are its four arguments, and `ihl` and `ihr` are the recursor's answers for `l` and `r`. That is why the `node` goal of the commit had induction hypotheses and the `leaf` goal had none.

The other tactics that take a value apart do the same. {{lesson 05-01}} used `obtain` on a conjunction; `demos/TacticTerm.lean` prints what it wrote:

```lean
/--
info: theorem TacticTerm.swap : ∀ (p q : Prop), p ∧ q → q ∧ p :=
fun p q h => And.casesOn h fun hp hq => ⟨hq, hp⟩
-/
#guard_msgs in
#print swap
```

`And.casesOn` is the `casesOn` helper of `And`, built from `And.rec`. {{lesson 41-05}} comes back to what this means for who decides whether a proof is right.

### The kernel computes; the compiler runs

If the recursor is the kernel's way to compute, why not write definitions with it directly? `demos/RecursorNoCode.lean` tries, with a `sizeRec` that applies `Tree.rec` to a value for leaves and a function for nodes:

:::read-the-error 41-under-the-hood/demos/RecursorNoCode
- Lean underlines the name `sizeRec` on line {{fact 41-under-the-hood/demos/RecursorNoCode first_error_line}}, the line that declares it: the whole definition is refused, not one part of its body.
- "code generator" names the part of Lean that complains. It is not the kernel and not the elaborator. It is the compiler that turns each `def` into a program for `#eval` and for executables.
- "does not support recursor `RecursorNoCode.Tree.rec` yet" is the cause: the compiler has no code for recursors. The term is fine; the kernel accepts terms like it, and nothing about the arithmetic is wrong.
- The fix Lean suggests is the one `size` used: write the definition with `match … with`, or as structural recursion (equations that call the function on subtrees). The compiler compiles those itself. If you want the recursor version anyway, for proofs only, mark it `noncomputable`.
:::

Lean makes two things from a definition. The **equation compiler** turns your `match` into a term built from the recursor, and the kernel checks and computes with that term. The **code generator** compiles the same `match` into a program, by its own route, which never goes through `Tree.rec`; it could not, since it has no code for recursors. A definition written with `Tree.rec` has a term but no program. `noncomputable def` says so: Lean accepts the definition, makes no program, and lets proofs use it. `demos/RecursorNoncomputable.lean` counts leaves that way:

```lean
/-- The number of leaves, as one application of the recursor. -/
noncomputable def leavesRec (t : Tree) : Nat :=
  Tree.rec 1 (fun _ _ a b => a + b) t

/-- The kernel computes `leavesRec` on a concrete tree by the recursor's rules. -/
theorem leavesRec_two : leavesRec (Tree.node Tree.leaf Tree.leaf) = 2 := rfl
```

`rfl` succeeds: the kernel computes with `leavesRec` as well as it does with `size`. Only `#eval` has nothing to run.

:::figure I4103 caption="What you're looking at: a definition by match goes two ways, to a recursor term the kernel computes with and to a program the machine runs; a definition written with Tree.rec reaches the kernel only." misread="the compiled program runs the recursor term the kernel checks"

This is the split {{lesson 07-01}} drew between `rfl` and `#eval`, now with its reason. `rfl` asks the kernel to compute, by the recursor's rules. `#eval` runs the compiled program. They usually agree, because both come from the same `match`. But nothing in a proof checks the program: a theorem about `size` is a theorem about the term.

:::fold Write something before opening: a proof h of p ∨ q was built with Or.inl or Or.inr. Can a function, call it whichSide, return true or false according to which one?
No. Compare the motives in `demos/ElimTargets.lean`:

```lean
/--
info: Or.rec {a b : Prop} {motive : a ∨ b → Prop} (inl : ∀ (h : a), motive ⋯) (inr : ∀ (h : b), motive ⋯) (t : a ∨ b) :
  motive t
-/
#guard_msgs in
#check Or.rec
```

The motive of `Or.rec` returns only `Prop`, while `Nat.rec`'s returns any `Sort u`. `whichSide`, a `match` on `h` that returns a `Bool`, would need a motive into `Type`, and `demos/OrNoData.lean` shows Lean refusing it. {{lesson 41-04}} reads that message and explains why Lean is built this way. Nothing here is needed before then.
:::

:::paper
The recursor for trees, read as a rule of proof: to prove P(t) for every tree t, prove P(leaf), and prove P(node l r) for arbitrary trees l and r, assuming P(l) and P(r). Claim: every tree has an odd size, where size(leaf) = 1 and size(node l r) = size(l) + size(r) + 1. Leaf: size(leaf) = 1, which is odd. Node: assume size(l) and size(r) are odd. Their sum is even, so size(l) + size(r) + 1 is odd. By induction on trees, every tree has an odd size.
:::

:::not-proved
`size_odd` and `size_three` are about the term the equation compiler made from `size`, computed by `Tree.rec`'s rules. They say nothing about the program `#eval` runs, which the code generator compiled separately, and nothing about trees that hold data. `size_three` is one computation, true for one tree. Axioms of `examples/TreeInduction.lean`: {{fact 41-under-the-hood/examples/TreeInduction axioms}} (from `omega`); of `size_three`'s file: {{fact 41-under-the-hood/demos/TreeRecursor axioms}}.
:::

:::from-code
`Tree.rec 1 (fun _ _ a b => a + b + 1)` is `foldTree` with a value for leaves and a combining function for nodes, as `List.foldr` is for lists, and every structural recursion you write is turned into one. `brecOn` is a fold that keeps every intermediate result, not only the last, so a step may read the answer for any smaller tree. The compiler does not run the fold; it compiles your `match` directly.
:::

:::from-math
The recursor is the principle of primitive recursion and the induction scheme in one: the motive is the predicate, or the family of sets, you recurse into. At a motive in `Prop` it is structural induction on trees; at `fun _ => Nat` it is definition by recursion, whose existence and uniqueness Dedekind proved for the natural numbers (the deeper fold of {{lesson 08-01}}). Lean takes the recursor as given with each inductive type; neither principle is one of the axioms `#print axioms` reports. In set-theoretic terms, `Tree` is the least set closed under its constructors (it is initial among such structures), and the recursor is the unique map out of it that its two cases determine. Lean accepts an `inductive` only when each constructor mentions the type being defined in **strictly positive** positions: never to the left of an arrow, as in `node : (Tree → Nat) → Tree`, which would make such a least set impossible and lets a proof of `False` through.
:::

:::deeper
**Iota reduction.** Applying a computation rule has a name in type theory: iota reduction (beta is applying a `fun`, delta is unfolding a definition). The kernel checks `size (.node .leaf .leaf) = 3` mostly by delta, beta and iota steps, with its built-in arithmetic on numerals for the additions, until both sides are the same number.

**The other helpers** (`demos/TreeHelpers.lean` prints their types). `Tree.recOn` is `Tree.rec` with the tree as the first explicit argument. `Tree.noConfusion` says what an equation between two trees implies: impossible if the constructors differ. `Tree.node.injEq` says that `node a b = node c d` is the same statement as `a = c ∧ b = d`.

:::

:::deeper The terms behind `double` and `mirror_mirror`
**The recursor inside `double`.** With `def double : Nat → Nat | 0 => 0 | n + 1 => double n + 2` (`demos/InductionIsRec.lean`), `#reduce` unfolds it all the way down:

```lean
/-- info: fun x => (Nat.rec ⟨0, PUnit.unit⟩ (fun n n_ih => ⟨(Nat.succ n_ih.1).succ, n_ih⟩) x).1 -/
#guard_msgs in
#reduce double
```

The pair `⟨…, …⟩` inside is the table of `brecOn`, unfolded: each step keeps the new answer together with the answers before it. On `Nat`, `induction` applies `Nat.recAux`, which is `Nat.rec` restated with `0` and `n + 1` in place of `Nat.zero` and `Nat.succ n`. Applying `Nat.rec` by hand, you see `Nat.zero` and `k.succ`, and `omega` reads `Nat.zero` as an unknown: on `hm : m < Nat.zero`, use `cases hm`, or `have h0 : m < 0 := hm` before `omega`.

**The term `induction` wrote.** `mirror` swaps the subtrees of every node (`demos/InductionWritesRec.lean`):

```lean
/-- Swap the two subtrees of every node, all the way down. -/
def mirror : Tree → Tree
  | Tree.leaf => Tree.leaf
  | Tree.node l r => Tree.node (mirror r) (mirror l)
```

The term of `mirror_mirror`, proved with `induction t with`:

```lean
/--
info: theorem InductionWritesRec.mirror_mirror : ∀ (t : Tree), mirror (mirror t) = t :=
fun t =>
  Tree.rec (Eq.refl (mirror (mirror Tree.leaf)))
    (fun l r ihl ihr =>
      id
        (Eq.mpr (id (congrArg (fun _a => _a.node (mirror (mirror r)) = l.node r) ihl))
          (Eq.mpr (id (congrArg (fun _a => l.node _a = l.node r) ihr)) (Eq.refl (l.node r)))))
    t
-/
#guard_msgs in
#print mirror_mirror
```

`Eq.mpr` is what each `rw` step leaves in the term.

**How `brecOn` is built.** `demos/TreeHelpers.lean` prints `Tree.below`:

```lean
/--
info: @[reducible] protected def TreeHelpers.Tree.below.{u} : {motive : Tree → Sort u} → Tree → Sort (max 1 u) :=
fun {motive} t => Tree.rec PUnit (fun a a_1 a_ih a_ih_1 => (motive a ×' a_ih) ×' motive a_1 ×' a_ih_1) t
-/
#guard_msgs in
#print Tree.below
```

`×'` builds a pair type whose parts may be data or proofs. For a leaf the table is `PUnit`, a type with one value: nothing to store. For a node it pairs, for each subtree, its answer with its own table. `size._f` reads from it:

```lean
/--
info: @[reducible] def TreeHelpers.size._f : (x : Tree) → Tree.below x → Nat :=
fun x f =>
  (match (motive := (x : Tree) → Tree.below x → Nat) x with
    | Tree.leaf => fun x => 1
    | l.node r => fun x => x.1.1 + x.2.1 + 1)
    f
-/
#guard_msgs in
#print size._f
```

`x.1.1` is the answer for `l`, `x.2.1` the answer for `r`. The `match` left in it is a `casesOn`, with no recursion. Theorem Proving in Lean 4 describes the construction in [Induction and Recursion](https://lean-lang.org/theorem_proving_in_lean4/Induction-and-Recursion/) and the generated helpers in [Inductive Types](https://lean-lang.org/theorem_proving_in_lean4/Inductive-Types/).
:::

## IN YOUR EDITOR

Open `chapters/41-under-the-hood/examples/TreeInduction.lean` and put the cursor at the end of line {{fact 41-under-the-hood/examples/TreeInduction#i1 line}}, the plain `induction t` line. The Infoview shows:

:::state 41-under-the-hood/examples/TreeInduction@i1 after

Two goals, tagged `leaf` and `node`: the two minor premises of `Tree.rec`. Move the cursor into the `case node` block and the names change to `l`, `r`, `ihl` and `ihr`. Then check this lesson's exercises from the repository root:

```sh
./prove check 41-02
```

To check the worked file on its own, run `./prove check chapters/41-under-the-hood/examples/TreeInduction.lean`. You should see:

:::expected 41-under-the-hood/examples/TreeInduction

## PRACTICE

**Warm-up** (`41-02-ex1`): prove `double n = 2 * n` as one application of `Nat.rec`, with no `induction` tactic.

**Core, code** (`41-02-ex2`): write a tree's size directly with `Tree.rec` in a `noncomputable def`, then prove that it agrees with `size` on every tree.

**Core, math** (`41-02-ex2m`): derive strong induction from `Nat.rec`, with no library principle. Strong induction is a theorem; here you prove it.

Do either Core variant; both count.

**Read the proof state** (`41-02-st`, off the clock): match each goal after `induction t` to a minor premise of `Tree.rec`, and each induction hypothesis to its subtree; then finish the proof.

:::exercises

## EXPLAIN IT

Open `chapters/41-under-the-hood/NOTES.md` (run `./prove notes 41` first if it does not exist yet) and answer the three prompts under 41-02, about the Core exercise you did (`41-02-ex2` or `41-02-ex2m`).

Compare your answers with "41-02 check your explanation" in `chapters/41-under-the-hood/HINTS.md`.

## CARDS

```card
id: 41-02-a
q: What does the kernel do with `Tree.rec leaf node (Tree.node l r)`?
a: It applies the node rule: the term computes to `node l r (Tree.rec leaf node l) (Tree.rec leaf node r)`, the node premise applied to the two subtrees and to the recursor's answers for them. The leaf rule turns `Tree.rec leaf node Tree.leaf` into `leaf`. These two rules are the kernel's only way to compute with a tree (`demos/TreeRecursor.lean`).
```

```card
id: 41-02-b
q: Why does Lean refuse `def sizeRec (t : Tree) : Nat := Tree.rec 1 (fun _ _ sl sr => sl + sr + 1) t`, and what makes it legal?
a: The code generator has no code for recursors ("code generator does not support recursor", `demos/RecursorNoCode.lean`); the kernel would accept the term. Marked `noncomputable def`, it is accepted with no program: proofs may use it and `rfl` computes it, `#eval` cannot run it. For a program, write the `match` version.
```
