-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# Split
A worked example of the your-theorem capstone, software thread: a bill of `total` cents split among
`n` people as evenly as cents allow. This is the finished file, stage 3 of its blueprint;
`stages/Plan.lean` and `stages/Leaves.lean` are stages 1 and 2. `capstones/your-theorem/worked/software.md`
tells the story milestone by milestone.
-/
namespace Split

/-! ## The function (milestone 1) -/

/-- Hand out `n` shares of `q` cents; the first `extra` of them get one cent more. -/
def deal : (n q extra : Nat) → List Nat
  | 0, _, _ => []
  | n + 1, q, extra => (if 0 < extra then q + 1 else q) :: deal n q (extra - 1)

/-- Split `total` cents among `n` people: everyone pays `total / n`, and the first
`total % n` people pay one cent more. -/
def shares (total n : Nat) : List Nat := deal n (total / n) (total % n)

theorem test_hundred_three : shares 100 3 = [34, 33, 33] := by decide
theorem test_exact : shares 12 4 = [3, 3, 3, 3] := by decide
theorem test_nobody : shares 7 0 = [] := by decide

#guard (List.range 200).all fun t => (List.range 8).all fun n => (shares t (n + 1)).sum == t

/-! ## The sum (milestones 2, 4 and 5) -/

/-- The claim, generalized for the induction: `extra` changes in the recursive call. -/
theorem deal_sum (n q extra : Nat) (h : extra ≤ n) :
    (deal n q extra).sum = n * q + extra := by
  induction n generalizing extra with
  | zero => simp [deal]; omega
  | succ k ih =>
    have hk := ih (extra - 1) (by omega)
    simp only [deal, List.sum_cons, Nat.succ_mul]
    split <;> omega

/-- The shares add up to the bill, for every bill and every positive number of people. -/
theorem shares_sum (total n : Nat) (hn : 0 < n) : (shares total n).sum = total := by
  have h := deal_sum n (total / n) (total % n) (Nat.le_of_lt (Nat.mod_lt total hn))
  rw [shares, h]
  exact Nat.div_add_mod total n

/-- Witness: the hypothesis `0 < n` can hold. -/
theorem shares_sum_witness : (shares 100 3).sum = 100 := shares_sum 100 3 (by decide)

/-- Kill: without `0 < n` the claim is false, because `shares 1 0` is `[]`. -/
theorem shares_sum_needs_people : ¬ ∀ total n, (shares total n).sum = total := by
  intro h
  have h1 := h 1 0
  simp [shares, deal] at h1

/-! ## Fairness and its quantifiers (milestone 3) -/

theorem deal_length (n q extra : Nat) : (deal n q extra).length = n := by
  induction n generalizing extra with
  | zero => rfl
  | succ k ih => simp [deal, ih]

/-- Everyone gets one of two neighbouring amounts. -/
theorem deal_fair (n q extra : Nat) : ∀ s ∈ deal n q extra, s = q ∨ s = q + 1 := by
  induction n generalizing extra with
  | zero => simp [deal]
  | succ k ih =>
    intro s hs
    simp only [deal, List.mem_cons] at hs
    rcases hs with hs | hs
    · split at hs <;> omega
    · exact ih (extra - 1) s hs

theorem shares_length (total n : Nat) : (shares total n).length = n := deal_length n _ _

/-- Fairness, in the order meant: the base amount `q` depends on the bill and on `n`. -/
theorem shares_fair (total n : Nat) : ∃ q, ∀ s ∈ shares total n, s = q ∨ s = q + 1 :=
  ⟨total / n, deal_fair n (total / n) (total % n)⟩

/-- The swapped order is false: no single base amount serves every bill. -/
theorem shares_fair_swapped_false : ¬ ∃ q, ∀ total n, ∀ s ∈ shares total n, s = q ∨ s = q + 1 := by
  intro ⟨q, h⟩
  have h0 := h 0 1 0 (by decide)
  have h2 := h 2 1 2 (by decide)
  omega

/-! ## Wrong versions the statements reject (milestone 5, the capstone's kills) -/

/-- A slip: everyone pays `total / n`, and the remainder is lost. -/
def sharesFloor (total n : Nat) : List Nat := List.replicate n (total / n)

/-- Another slip: the first person pays the whole remainder. -/
def sharesFirstPays (total n : Nat) : List Nat :=
  match n with
  | 0 => []
  | k + 1 => (total / n + total % n) :: List.replicate k (total / n)

/-- The sum statement rejects `sharesFloor`: 100 cents among 3 people loses a cent. -/
theorem floor_killed : ¬ ∀ total n, 0 < n → (sharesFloor total n).sum = total := by
  intro h
  have h1 := h 100 3 (by decide)
  simp [sharesFloor] at h1

/-- `sharesFirstPays` adds up, so the sum statement alone would accept it. -/
theorem firstPays_sum_ok : (sharesFirstPays 100 3).sum = 100 := by decide

/-- The fairness statement rejects `sharesFirstPays`: 5 cents among 3 people gives 3, 1, 1. -/
theorem firstPays_killed : ¬ ∀ total n, ∃ q, ∀ s ∈ sharesFirstPays total n, s = q ∨ s = q + 1 := by
  intro h
  obtain ⟨q, hq⟩ := h 5 3
  have h3 := hq 3 (by decide)
  have h1 := hq 1 (by decide)
  omega

/-! ## The invariant inside and beside a type (milestone 6) -/

/-- Inside: a bill's shares, with the proof that they add up to its total. -/
structure Bill (total : Nat) where
  shares : List Nat
  adds_up : shares.sum = total

/-- The smart constructor: it checks the invariant and returns `none` when it fails. -/
def Bill.ofList? (total : Nat) (xs : List Nat) : Option (Bill total) :=
  if h : xs.sum = total then some ⟨xs, h⟩ else none

/-- An even split is a bill; `0 < n` is the price of the proof. -/
def Bill.even (total n : Nat) (hn : 0 < n) : Bill total :=
  ⟨Split.shares total n, shares_sum total n hn⟩

/-- Add a tip to the first share (a bill with no shares gets one share, the tip). -/
def addFirst : List Nat → Nat → List Nat
  | [], t => [t]
  | x :: xs, t => (x + t) :: xs

theorem addFirst_sum (xs : List Nat) (t : Nat) : (addFirst xs t).sum = xs.sum + t := by
  cases xs with
  | nil => simp [addFirst]
  | cons x xs => simp [addFirst]; omega

/-- Inside the type, the operation must build the proof. -/
def Bill.tip {total : Nat} (b : Bill total) (t : Nat) : Bill (total + t) :=
  ⟨addFirst b.shares t, by rw [addFirst_sum, b.adds_up]⟩

/-- Beside the type: plain lists, and the invariant as a hypothesis. -/
theorem tip_keeps (xs : List Nat) (total t : Nat) (h : xs.sum = total) :
    (addFirst xs t).sum = total + t := by
  rw [addFirst_sum, h]

theorem tip_keeps_witness : (addFirst (shares 100 3) 5).sum = 105 :=
  tip_keeps (shares 100 3) 100 5 shares_sum_witness

/-! ## A decidable statement for `./prove mutate` (the capstone's acceptance check) -/

/-- Inputs `(n, q, extra)` to decide the statement on. -/
def inputs : List (Nat × Nat × Nat) :=
  [(0, 5, 0), (1, 5, 0), (1, 5, 1), (3, 33, 1), (3, 33, 2), (4, 0, 3), (5, 7, 5), (6, 2, 0)]

/-- `deal n q extra`, said without its code: `n` shares, adding up to `n * q + extra` when
`extra ≤ n`, any two within one cent of each other. -/
def dealSpec (f : Nat → Nat → Nat → List Nat) : Prop :=
  ∀ p : Nat × Nat × Nat,
    (f p.1 p.2.1 p.2.2).length = p.1 ∧
    (p.2.2 ≤ p.1 → (f p.1 p.2.1 p.2.2).sum = p.1 * p.2.1 + p.2.2) ∧
    ∀ a ∈ f p.1 p.2.1 p.2.2, ∀ b ∈ f p.1 p.2.1 p.2.2, a ≤ b + 1

/-- The reference meets the statement on every input, not only on `inputs`. -/
theorem deal_meets_spec : dealSpec deal := by
  intro ⟨n, q, extra⟩
  refine ⟨deal_length n q extra, fun h => deal_sum n q extra h, ?_⟩
  intro a ha b hb
  rcases deal_fair n q extra a ha with h1 | h1 <;> rcases deal_fair n q extra b hb with h2 | h2 <;> omega

end Split
