<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Statements

One block per locked theorem of parts `vm` and `refine`, and one per clause of your `spec` in part `fold`. Fill in all four lines. The English comes first: write it as you would explain the claim to a colleague who does not read Lean, then check that the Lean says the same, word for word. The last line is the reason the statement says something: the wrong version it rejects, and the theorem or the grader run that shows it.

The `RUBRIC.md` skills this file shows: **intent** (the English matches the Lean) and **acceptance** (every statement rejects something plausible).

---

### `compile_correct`

- **In English:** for every request, every rule and every stack, …
- **In Lean:** `theorem compile_correct (env : Env) (e : Expr) (stk : Stack) : …`
- **Wrong version it rejects:** the wrong compiler (by name, and in one sentence what it gets wrong), and the kill in `vm/StackVM.lean` that proves the statement false for it.
- **Why that wrong version is plausible:** the slip a person, or an agent, could make that produces it.

---

### `compile_exec`

- **In English:**
- **In Lean:**
- **Wrong version it rejects:**
- **Why that wrong version is plausible:**

---

### `optimize_sound`, `pipeline_correct`, and the two kills

One block each, as above. For a kill, the "wrong version" line says which statement it shows to be strong, and against what.

---

### `step_square`

- **In English:** for every request, every instruction, every array stack and the list stack it stands for, …
- **In Lean:** `theorem step_square (env : Env) (i : Instr) (a : Array Int) (stk : Stack) (h : abs a = stk) : …`
- **Wrong version it rejects:** the pass it is false for (by name), and the kill in `refine/RefineVM.lean` that proves it; the witness that shows its hypothesis can hold.
- **Why that wrong version is plausible:**

---

### `exec_square`, `run_refines`, `run_correct`

One block each, as above. For `run_refines`, say in English what `single` adds: when does the list machine leave a value and `run` still answer `none`?

---

### `spec`, clause 1

- **In English:** for every request and every rule, the optimized rule …
- **In Lean:** the clause, as it appears in your `spec`
- **Wrong optimizer it rejects:** its one-line description from `solutions/capstones/stack-vm/fold/mutants/` (read them once you have passed), or one you thought of yourself
- **Why that wrong optimizer is plausible:**

---

### `spec`, clause 2, clause 3, …

One block per clause.

---

## One more statement of your own (optional)

Write one property of the pipeline that the capstone does not ask for, in English and in Lean, with the wrong version it rejects. Ideas: optimizing twice gives the same as optimizing once; the compiled code of a rule has `size e` instructions; the optimizer never adds a field the rule did not read. You do not have to prove it here. If you do, prove it in your own copy, never in a graded file.
