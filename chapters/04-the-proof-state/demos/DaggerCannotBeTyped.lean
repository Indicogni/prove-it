-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# DaggerCannotBeTyped
Lesson 04-01. The binder `_` leaves a hypothesis without a name you chose; the state lists it with a
dagger. Can you type that name to use it?
-/
namespace DaggerCannotBeTyped

theorem keep_it (p : Prop) : p → p :=
  fun _ => by
    exact x✝

end DaggerCannotBeTyped
