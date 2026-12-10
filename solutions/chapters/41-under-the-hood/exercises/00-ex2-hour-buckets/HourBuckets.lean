-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# HourBuckets
Core 41-00-ex2 (code lens). A log service groups timestamps, in seconds, into hour buckets. You
write `hourOf`, the hour a bucket stands for, as a function on buckets, and you prove that "minute
within the hour" cannot be such a function. Nothing here models time zones or leap seconds.
-/
namespace HourBuckets

/-- Two timestamps, in seconds, fall in the same hour when division by 3600 agrees. -/
def sameHour (a b : Nat) : Prop := a / 3600 = b / 3600

/-- The hour buckets: the relation together with its three laws. -/
def hourSetoid : Setoid Nat :=
  ⟨sameHour, ⟨fun _ => rfl, fun h => h.symm, fun h₁ h₂ => h₁.trans h₂⟩⟩

/-- An hour bucket, as a value: one value per whole class. -/
def Hour : Type := Quotient hourSetoid

/-- The bucket of the timestamp `t`. The theorems below are stated with it. -/
def bucket (t : Nat) : Hour := Quotient.mk hourSetoid t

/-- The hour a bucket stands for: the timestamp divided by 3600, read off the bucket. -/
-- >>> GAP s1 (core): the hour of a bucket.
def hourOf : Hour → Nat :=
  Quotient.lift (fun t => t / 3600) (fun _ _ h => h)
-- <<< GAP s1

/-- On the bucket of a timestamp `t`, `hourOf` gives `t / 3600`. -/
theorem hourOf_mk (t : Nat) : hourOf (bucket t) = t / 3600 := by
  -- >>> GAP g1 (core): `hourOf` on the bucket of a timestamp.
  rfl
  -- <<< GAP g1

/-- The bucket of 7199 seconds is hour 1. -/
theorem hourOf_7199 : hourOf (bucket 7199) = 1 := by
  -- >>> GAP g2 (core): the bucket of 7199 seconds is hour 1.
  rfl
  -- <<< GAP g2

-- >>> GAP helpers (core): your lemmas, and the theorem `minute_not_respected` the README names.
/-- "Minute within the hour" is not a function of the hour bucket. -/
theorem minute_not_respected :
    ¬ ∀ a b : Nat, a / 3600 = b / 3600 → a / 60 % 60 = b / 60 % 60 := by
  intro h
  have h' := h 0 60 rfl
  contradiction
-- <<< GAP helpers

end HourBuckets
