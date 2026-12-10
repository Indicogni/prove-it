-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# Snapshots
Mastery drill D2, software variant. A backup service takes snapshots of a disk and stamps each one
with a day, an hour and a minute. To restore, an operator names a window of time, and the service
picks the latest snapshot inside it. The README says when one stamp is before another. Write that
order, prove the facts a caller relies on, state what the picking function must return, and prove
that the supplied one does.
-/
namespace Snapshots

/-- A time stamp: the day, the hour (0 to 23) and the minute (0 to 59). -/
structure Stamp where
  day : Nat
  hour : Nat
  minute : Nat
  deriving DecidableEq, Repr

/-- `a.before b`: stamp `a` is strictly earlier than stamp `b`, in the sense of the README. -/
-- >>> GAP s1 (gate): the order of stamps, from the README's prose.
def Stamp.before (a b : Stamp) : Bool :=
  a.day < b.day || (a.day == b.day && (a.hour < b.hour || (a.hour == b.hour && a.minute < b.minute)))
-- <<< GAP s1

/-- A window of time: from `start`, included, up to `stop`, left out. -/
structure Window where
  start : Stamp
  stop : Stamp
  deriving DecidableEq, Repr

/-- The window keeps a stamp that is not before its start, and is before its stop. -/
def Window.keeps (w : Window) (s : Stamp) : Bool := !(s.before w.start) && s.before w.stop

/-- The snapshot to restore: the latest stamp in the list that the window keeps, if there is one. -/
def latest (w : Window) (ss : List Stamp) : Option Stamp :=
  match ss with
  | [] => none
  | s :: rest => match latest w rest with
    | none => if w.keeps s then some s else none
    | some t => if w.keeps s && t.before s then some s else some t

/-- What any picking function `f` must return, for every window and every list of stamps. -/
-- >>> GAP s2 (statement): what the picked snapshot must satisfy, for every window and list.
def spec (f : Window → List Stamp → Option Stamp) : Prop :=
  ∀ q : Window × List Stamp,
    (∀ s, f q.1 q.2 = some s →
      q.1.keeps s = true ∧ ∀ t ∈ q.2, q.1.keeps t = true → s.before t = false) ∧
    (f q.1 q.2 = none → ∀ t ∈ q.2, q.1.keeps t = false)
-- <<< GAP s2

-- >>> GAP helpers (gate): your own definitions and lemmas; you may leave this region empty.
/-- If `a` is before `b`, and `a` is not before `c`, then `b` is not before `c`. -/
theorem not_before_of (a b c : Stamp) (hab : a.before b = true) (hac : a.before c = false) :
    b.before c = false := by
  cases h : b.before c
  · rfl
  · have hac' : a.before c = true := by
      simp only [Stamp.before, Bool.or_eq_true, Bool.and_eq_true, decide_eq_true_eq,
        beq_iff_eq] at hab h ⊢
      omega
    rw [hac'] at hac
    cases hac
theorem latest_full : ∀ q : Window × List Stamp,
    (∀ s, latest q.1 q.2 = some s →
      s ∈ q.2 ∧ q.1.keeps s = true ∧ ∀ t ∈ q.2, q.1.keeps t = true → s.before t = false) ∧
    (latest q.1 q.2 = none → ∀ t ∈ q.2, q.1.keeps t = false) := by
  rintro ⟨w, ss⟩
  induction ss with
  | nil =>
    constructor
    · intro r hr
      cases hr
    · intro _ t ht
      cases ht
  | cons s ss ih =>
    obtain ⟨ih1, ih2⟩ := ih
    cases hn : latest w ss with
    | none =>
      have hnone := ih2 hn
      by_cases hk : w.keeps s = true
      · have hl : latest w (s :: ss) = some s := by simp [latest, hn, hk]
        rw [hl]
        constructor
        · intro r hr
          have e : s = r := Option.some.inj hr
          rw [← e]
          refine ⟨List.mem_cons.mpr (Or.inl rfl), hk, ?_⟩
          intro u hu hku
          rcases List.mem_cons.mp hu with e2 | hu
          · rw [e2]
            simp [Stamp.before]
          · rw [hnone u hu] at hku
            cases hku
        · intro h
          cases h
      · have hl : latest w (s :: ss) = none := by simp [latest, hn, hk]
        rw [hl]
        constructor
        · intro r hr
          cases hr
        · intro _ u hu
          rcases List.mem_cons.mp hu with e2 | hu
          · rw [e2]
            simp at hk
            exact hk
          · exact hnone u hu
    | some t =>
      obtain ⟨tm, tk, tmax⟩ := ih1 t hn
      by_cases hc : (w.keeps s && t.before s) = true
      · have hl : latest w (s :: ss) = some s := by simp [latest, hn, hc]
        rw [hl]
        simp only [Bool.and_eq_true] at hc
        constructor
        · intro r hr
          have e : s = r := Option.some.inj hr
          rw [← e]
          refine ⟨List.mem_cons.mpr (Or.inl rfl), hc.1, ?_⟩
          intro u hu hku
          rcases List.mem_cons.mp hu with e2 | hu
          · rw [e2]
            simp [Stamp.before]
          · exact not_before_of t s u hc.2 (tmax u hu hku)
        · intro h
          cases h
      · have hl : latest w (s :: ss) = some t := by simp [latest, hn, hc]
        rw [hl]
        constructor
        · intro r hr
          have e : t = r := Option.some.inj hr
          rw [← e]
          refine ⟨List.mem_cons_of_mem _ tm, tk, ?_⟩
          intro u hu hku
          rcases List.mem_cons.mp hu with e2 | hu
          · rw [e2]
            cases hb : t.before s
            · rfl
            · rw [e2] at hku
              simp [hku, hb] at hc
          · exact tmax u hu hku
        · intro h
          cases h
-- <<< GAP helpers

/-- No stamp is before itself. -/
theorem before_irrefl (a : Stamp) : a.before a = false := by
  -- >>> GAP g1 (gate): prove it for every stamp.
  simp [Stamp.before]
  -- <<< GAP g1

/-- If `a` is before `b` and `b` is before `c`, then `a` is before `c`. -/
theorem before_trans (a b c : Stamp) (hab : a.before b = true) (hbc : b.before c = true) :
    a.before c = true := by
  -- >>> GAP g2 (gate): prove it for every three stamps.
  simp [Stamp.before] at *
  omega
  -- <<< GAP g2

/-- Of two stamps, one is before the other, or they are the same stamp. -/
theorem before_total (a b : Stamp) : a.before b = true ∨ a = b ∨ b.before a = true := by
  -- >>> GAP g3 (gate): prove it for every two stamps.
  cases a
  cases b
  simp [Stamp.before]
  omega
  -- <<< GAP g3

/-- An earlier day comes first, whatever the hours and minutes. -/
theorem before_of_day (a b : Stamp) (h : a.day < b.day) : a.before b = true := by
  -- >>> GAP g4 (gate): prove it.
  simp [Stamp.before]
  omega
  -- <<< GAP g4

/-- On the same day, an earlier hour comes first, whatever the minutes. -/
theorem before_of_hour (a b : Stamp) (hd : a.day = b.day) (hh : a.hour < b.hour) :
    a.before b = true := by
  -- >>> GAP g5 (gate): prove it.
  simp [Stamp.before]
  omega
  -- <<< GAP g5

/-- On the same day and hour, an earlier minute comes first. -/
theorem before_of_minute (a b : Stamp) (hd : a.day = b.day) (hh : a.hour = b.hour)
    (hm : a.minute < b.minute) : a.before b = true := by
  -- >>> GAP g6 (gate): prove it.
  simp [Stamp.before]
  omega
  -- <<< GAP g6

/-- The supplied `latest` does what `spec` asks. -/
theorem spec_latest : spec latest := by
  -- >>> GAP g7 (gate): prove it for every window and every list.
  intro q
  obtain ⟨h1, h2⟩ := latest_full q
  exact ⟨fun s hs => (h1 s hs).2, h2⟩
  -- <<< GAP g7

end Snapshots
