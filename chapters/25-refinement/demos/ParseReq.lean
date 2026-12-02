-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ParseReq
Lesson 25-05: the parser of the oracle's line protocol. A line is split at spaces, empty pieces
are dropped, and the pieces must match one of four shapes. It is total: every line gets an
answer, `some` request or `none`. Which of these five lines parse, and to what?
-/
namespace ParseReq

/-- One request of the line protocol. -/
inductive Req where
  | put (k v : String)
  | del (k : String)
  | get (k : String)
  | compact

/-- Print a request the way the lessons write one, `.get "a"`, not with its full name. -/
instance : Repr Req where
  reprPrec r p := match r with
    | .put k v => Repr.addAppParen (".put " ++ repr k ++ " " ++ repr v) p
    | .del k => Repr.addAppParen (".del " ++ repr k) p
    | .get k => Repr.addAppParen (".get " ++ repr k) p
    | .compact => ".compact"

/-- Parse one line: `put k v`, `del k`, `get k` or `compact`. Anything else is `none`. -/
def parseReq (line : String) : Option Req :=
  match (line.splitOn " ").filter (fun w => w ≠ "") with
  | ["put", k, v] => some (.put k v)
  | ["del", k] => some (.del k)
  | ["get", k] => some (.get k)
  | ["compact"] => some .compact
  | _ => none

/-- info: some (.put "a" "1") -/
#guard_msgs in
#eval parseReq "put a 1"

/-- info: some (.get "a") -/
#guard_msgs in
#eval parseReq "get  a"

/-- info: none -/
#guard_msgs in
#eval parseReq "put a"

/-- info: none -/
#guard_msgs in
#eval parseReq "PUT a 1"

/-- info: none -/
#guard_msgs in
#eval parseReq "put a hello world"

#eval parseReq "put a 1" -- @at put
#eval parseReq "get  a" -- @at twoSpaces
#eval parseReq "put a" -- @at short
#eval parseReq "PUT a 1" -- @at upper
#eval parseReq "put a hello world" -- @at spaced

end ParseReq
