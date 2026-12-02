-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# LedgerReplay
Stretch 20-02-ex3. A payment server writes each payment to a log before it applies it, and after a
crash it replays the log, so one payment may be applied twice. Is a second application of the same
log entry a no-op? Does an entry move money without creating or losing any? Nothing here models
the log file, the crash, concurrent writers or the order of entries.
-/
namespace LedgerReplay

/-- A transaction id. `deriving DecidableEq` gives `==` and the promise that it agrees with `=`. -/
structure TxId where
  n : Nat
  deriving DecidableEq, Repr

/-- One log entry: move `amount` from the vault to the clearing account. -/
structure Entry where
  txId : TxId
  amount : Nat
  deriving Repr

/-- The server's state: two balances and the ids of every entry already applied. -/
structure Ledger where
  vault : Nat
  clearing : Nat
  applied : List TxId
  deriving Repr

/-- Apply one entry. An id seen before changes nothing. Otherwise the id is recorded, and the
money moves only if the vault holds enough; a refused entry is still recorded, so a replay
refuses it again without looking at the balance. -/
def applyEntry (s : Ledger) (e : Entry) : Ledger :=
  if s.applied.contains e.txId then s
  else if e.amount ≤ s.vault then
    { vault := s.vault - e.amount, clearing := s.clearing + e.amount,
      applied := e.txId :: s.applied }
  else { s with applied := e.txId :: s.applied }

-- >>> GAP helpers (stretch): lemmas of your own, if you want them.
-- <<< GAP helpers

/-- After an entry is applied, its id is recorded. -/
theorem applyEntry_marks (s : Ledger) (e : Entry) :
    (applyEntry s e).applied.contains e.txId = true := by
  -- >>> GAP g1 (stretch): unfold, then take each branch of the `if`s apart.
  unfold applyEntry
  split
  · assumption
  · split <;> simp
  -- <<< GAP g1

/-- An entry whose id is recorded changes nothing. -/
theorem applyEntry_of_seen (s : Ledger) (e : Entry) (h : s.applied.contains e.txId = true) :
    applyEntry s e = s := by
  -- >>> GAP g2 (stretch): unfold, then use `h` to pick the first branch.
  unfold applyEntry
  rw [ite_eq_left h]
  -- <<< GAP g2

/-- Replaying an entry a second time is a no-op: twice is the same as once. -/
theorem applyEntry_idem (s : Ledger) (e : Entry) :
    applyEntry (applyEntry s e) e = applyEntry s e := by
  -- >>> GAP g3 (stretch): the last two theorems fit together.
  exact applyEntry_of_seen (applyEntry s e) e (applyEntry_marks s e)
  -- <<< GAP g3

/-- An entry moves money; it never creates or loses any. -/
theorem applyEntry_conserves (s : Ledger) (e : Entry) :
    (applyEntry s e).vault + (applyEntry s e).clearing = s.vault + s.clearing := by
  -- >>> GAP g4 (stretch): unfold and split; in the branch that moves money, arithmetic.
  unfold applyEntry
  split
  · rfl
  · split
    · simp only []
      omega
    · rfl
  -- <<< GAP g4

/-- Witness: `applyEntry_of_seen` on a ledger that has applied transaction 4. -/
theorem applyEntry_of_seen_witness :
    applyEntry ⟨100, 0, [⟨4⟩]⟩ ⟨⟨4⟩, 30⟩ = ⟨100, 0, [⟨4⟩]⟩ :=
  applyEntry_of_seen ⟨100, 0, [⟨4⟩]⟩ ⟨⟨4⟩, 30⟩ (by decide)

end LedgerReplay
