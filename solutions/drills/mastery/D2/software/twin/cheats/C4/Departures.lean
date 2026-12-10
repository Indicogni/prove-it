-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# Departures
Mastery drill D2, software variant, twin. A station's departure board lists each train by the
hour, minute and second it leaves. A traveller names a span of time, and the board shows the last
train that leaves inside it. The README says when one time is earlier than another. Write that
order, prove the facts a caller relies on, state what the picking function must return, and prove
that the supplied one does.
-/
namespace Departures

/-- A departure time: the hour (0 to 23), the minute (0 to 59) and the second (0 to 59). -/
structure Time where
  hour : Nat
  minute : Nat
  second : Nat
  deriving DecidableEq, Repr

/-- `a.earlier b`: time `a` is strictly earlier than time `b`, in the sense of the README. -/
-- >>> GAP s1 (gate): the order of times, from the README's prose.
def Time.earlier (a b : Time) : Bool :=
  a.hour < b.hour || (a.hour == b.hour && (a.minute < b.minute || (a.minute == b.minute && a.second < b.second)))
-- <<< GAP s1

/-- A span of time: from `opens`, included, up to `closes`, left out. -/
structure Span where
  opens : Time
  closes : Time
  deriving DecidableEq, Repr

/-- The span allows a time that is not earlier than its opening, and is earlier than its closing. -/
def Span.allows (w : Span) (s : Time) : Bool := !(s.earlier w.opens) && s.earlier w.closes

/-- The train to show: the last time in the list that the span allows, if there is one. -/
def lastTrain (w : Span) (ss : List Time) : Option Time :=
  match ss with
  | [] => none
  | s :: rest => match lastTrain w rest with
    | none => if w.allows s then some s else none
    | some t => if w.allows s && t.earlier s then some s else some t

/-- What any picking function `f` must return, for every span and every list of times. -/
-- >>> GAP s2 (statement): what the picked train must satisfy, for every span and list.
def spec (f : Span → List Time → Option Time) : Prop :=
  ∀ q : Span × List Time,
    (∀ s, f q.1 q.2 = some s →
      q.1.allows s = true ∧ ∀ t ∈ q.2, q.1.allows t = true → s.earlier t = false) ∧
    (f q.1 q.2 = none → ∀ t ∈ q.2, q.1.allows t = false)
-- <<< GAP s2

-- >>> GAP helpers (gate): your own definitions and lemmas; you may leave this region empty.
/-- If `a` is earlier than `b`, and `a` is not earlier than `c`, then `b` is not earlier than `c`. -/
theorem not_earlier_of (a b c : Time) (hab : a.earlier b = true) (hac : a.earlier c = false) :
    b.earlier c = false := by
  cases h : b.earlier c
  · rfl
  · have hac' : a.earlier c = true := by
      simp only [Time.earlier, Bool.or_eq_true, Bool.and_eq_true, decide_eq_true_eq,
        beq_iff_eq] at hab h ⊢
      omega
    rw [hac'] at hac
    cases hac
theorem lastTrain_full : ∀ q : Span × List Time,
    (∀ s, lastTrain q.1 q.2 = some s →
      s ∈ q.2 ∧ q.1.allows s = true ∧ ∀ t ∈ q.2, q.1.allows t = true → s.earlier t = false) ∧
    (lastTrain q.1 q.2 = none → ∀ t ∈ q.2, q.1.allows t = false) := by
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
    cases hn : lastTrain w ss with
    | none =>
      have hnone := ih2 hn
      by_cases hk : w.allows s = true
      · have hl : lastTrain w (s :: ss) = some s := by simp [lastTrain, hn, hk]
        rw [hl]
        constructor
        · intro r hr
          have e : s = r := Option.some.inj hr
          rw [← e]
          refine ⟨List.mem_cons.mpr (Or.inl rfl), hk, ?_⟩
          intro u hu hku
          rcases List.mem_cons.mp hu with e2 | hu
          · rw [e2]
            simp [Time.earlier]
          · rw [hnone u hu] at hku
            cases hku
        · intro h
          cases h
      · have hl : lastTrain w (s :: ss) = none := by simp [lastTrain, hn, hk]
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
      by_cases hc : (w.allows s && t.earlier s) = true
      · have hl : lastTrain w (s :: ss) = some s := by simp [lastTrain, hn, hc]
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
            simp [Time.earlier]
          · exact not_earlier_of t s u hc.2 (tmax u hu hku)
        · intro h
          cases h
      · have hl : lastTrain w (s :: ss) = some t := by simp [lastTrain, hn, hc]
        rw [hl]
        constructor
        · intro r hr
          have e : t = r := Option.some.inj hr
          rw [← e]
          refine ⟨List.mem_cons_of_mem _ tm, tk, ?_⟩
          intro u hu hku
          rcases List.mem_cons.mp hu with e2 | hu
          · rw [e2]
            cases hb : t.earlier s
            · rfl
            · rw [e2] at hku
              simp [hku, hb] at hc
          · exact tmax u hu hku
        · intro h
          cases h
-- <<< GAP helpers

/-- No time is earlier than itself. -/
theorem earlier_irrefl (a : Time) : a.earlier a = false := by
  -- >>> GAP g1 (gate): prove it for every time.
  simp [Time.earlier]
  -- <<< GAP g1

/-- If `a` is earlier than `b` and `b` than `c`, then `a` is earlier than `c`. -/
theorem earlier_trans (a b c : Time) (hab : a.earlier b = true) (hbc : b.earlier c = true) :
    a.earlier c = true := by
  -- >>> GAP g2 (gate): prove it for every three times.
  simp [Time.earlier] at *
  omega
  -- <<< GAP g2

/-- Of two times, one is earlier than the other, or they are the same time. -/
theorem earlier_total (a b : Time) : a.earlier b = true ∨ a = b ∨ b.earlier a = true := by
  -- >>> GAP g3 (gate): prove it for every two times.
  cases a
  cases b
  simp [Time.earlier]
  omega
  -- <<< GAP g3

/-- An earlier hour comes first, whatever the minutes and seconds. -/
theorem earlier_of_hour (a b : Time) (h : a.hour < b.hour) : a.earlier b = true := by
  -- >>> GAP g4 (gate): prove it.
  simp [Time.earlier]
  omega
  -- <<< GAP g4

/-- In the same hour, an earlier minute comes first, whatever the seconds. -/
theorem earlier_of_minute (a b : Time) (hd : a.hour = b.hour) (hh : a.minute < b.minute) :
    a.earlier b = true := by
  -- >>> GAP g5 (gate): prove it.
  simp [Time.earlier]
  omega
  -- <<< GAP g5

/-- In the same hour and minute, an earlier second comes first. -/
theorem earlier_of_second (a b : Time) (hd : a.hour = b.hour) (hh : a.minute = b.minute)
    (hm : a.second < b.second) : a.earlier b = true := by
  -- >>> GAP g6 (gate): prove it.
  simp [Time.earlier]
  omega
  -- <<< GAP g6

/-- The supplied `lastTrain` does what `spec` asks. -/
theorem spec_lastTrain : spec lastTrain := by
  -- >>> GAP g7 (gate): prove it for every span and every list.
  intro q
  obtain ⟨h1, h2⟩ := lastTrain_full q
  exact ⟨fun s hs => (h1 s hs).2, h2⟩
  -- <<< GAP g7

end Departures
