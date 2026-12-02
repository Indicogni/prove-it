-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Std.Data.HashMap
/-!
# HashMapRaw
What is a `Std.HashMap` to a proof? Not an abstract table from keys to values: `#print` shows the
structures the library builds it from. Where do the buckets appear, and what does a lookup have
to search?
-/
namespace HashMapRaw

/--
info: structure Std.DHashMap.Raw.{u, v} (α : Type u) (β : α → Type v) : Type (max u v)
number of parameters: 2
fields:
  Std.DHashMap.Raw.size : Nat
  Std.DHashMap.Raw.buckets : Array (Std.DHashMap.Internal.AssocList α β)
constructor:
  Std.DHashMap.Raw.mk.{u, v} {α : Type u} {β : α → Type v} (size : Nat)
    (buckets : Array (Std.DHashMap.Internal.AssocList α β)) : Std.DHashMap.Raw α β
-/
#guard_msgs in
#print Std.DHashMap.Raw

/--
info: structure Std.DHashMap.{u, v} (α : Type u) (β : α → Type v) [BEq α] [Hashable α] : Type (max u v)
number of parameters: 4
fields:
  Std.DHashMap.inner : Std.DHashMap.Raw α β
  Std.DHashMap.wf : self.inner.WF
constructor:
  Std.DHashMap.mk.{u, v} {α : Type u} {β : α → Type v} [BEq α] [Hashable α] (inner : Std.DHashMap.Raw α β)
    (wf : inner.WF) : Std.DHashMap α β
-/
#guard_msgs (whitespace := lax) in
#print Std.DHashMap

end HashMapRaw
