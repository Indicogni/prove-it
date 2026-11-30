-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Common
import Prove.Ctx
/-!
# Prove.Output
Terminal output (AUTHORING §8.9): colour only on a TTY without `NO_COLOR`/`--no-color`, the ID on
every line, the honest verdict wording of §8.6 ("checked by the kernel against the locked
statement"; only `--sandbox` and CI say "checked in a sandbox"), the hints short URL and the raw
log path. Real lines are pinned by `generated/out/` facts.
Owner: CLI builder.
-/

namespace Prove
open Common

def ansi (c : Ctx) (code s : String) : String :=
  if c.color then s!"\x1b[{code}m{s}\x1b[0m" else s

def green (c : Ctx) (s : String) : String := ansi c "32" s
def red (c : Ctx) (s : String) : String := ansi c "31" s
def bold (c : Ctx) (s : String) : String := ansi c "1" s

/-- The default verdict wording (§8.6). -/
def kernelVerdictWording : String := "checked by the kernel against the locked statement"
def sandboxVerdictWording : String := "checked in a sandbox"

/-- The short URL of an ID (§10.1): `https://indicogni.com/learn/prove-it/x/<ID>`. -/
def shortUrl (id : String) : String := s!"{siteBase}x/{id}"

end Prove
