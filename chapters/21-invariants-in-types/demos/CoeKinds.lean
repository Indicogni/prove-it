-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# CoeKinds
Lesson 21-03, the note on coercions. Three small types from the edge service, each with an
instance of one coercion class: `Millis` used where a `Nat` is expected (`Coe`), a `Route`
applied to a path as if it were a function (`CoeFun`), and a `CodeSet` used as a type
(`CoeSort`). What does Lean insert in each place, and when: while the program runs, or while
the file is elaborated?
-/
namespace CoeKinds

/-- A duration in milliseconds. -/
structure Millis where
  ms : Nat

instance : Coe Millis Nat := ⟨fun m => m.ms⟩

/-- The timeout, 500 ms after the given duration; `m + 500` needs a `Nat`. -/
def timeoutAfter (m : Millis) : Nat := m + 500

/--
info: def CoeKinds.timeoutAfter : Millis → Nat :=
fun m => m.ms + 500
-/
#guard_msgs in
#print timeoutAfter

/-- A route: a path pattern that a request path matches or not. -/
structure Route where
  pattern : String

instance : CoeFun Route (fun _ => String → Bool) := ⟨fun r path => r.pattern == path⟩

/-- The health-check route. -/
def health : Route := { pattern := "/health" }

/-- info: true -/
#guard_msgs in
#eval health "/health"

/-- info: (fun path => health.pattern == path) "/admin" : Bool -/
#guard_msgs in
#check health "/admin"

/-- A closed set of codes, numbered from 0. -/
structure CodeSet where
  size : Nat

instance : CoeSort CodeSet Type := ⟨fun c => Fin c.size⟩

/-- The five classes of HTTP status codes: 1xx to 5xx, numbered 0 to 4. -/
def statusClasses : CodeSet := { size := 5 }

/-- The class of server errors, 5xx. -/
def serverError : statusClasses := ⟨4, by decide⟩

/-- info: CoeKinds.serverError : Fin statusClasses.size -/
#guard_msgs in
#check serverError

/-- info: fun i => ↑i + 1 : Fin 8 → Nat -/
#guard_msgs in
#check fun (i : Fin 8) => i.val + 1

/-- info: fun p => p.val : { n // n < 65536 } → Nat -/
#guard_msgs in
#check fun (p : {n : Nat // n < 65536}) => (p : Nat)

end CoeKinds
