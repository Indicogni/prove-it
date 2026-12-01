-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- @readonly
/-!
# MutualTrees
A folder holds a list of entries, and an entry is a file or another folder. Two types that refer
to each other are declared together with `mutual`. How many files does `project` hold?
Read-only: shown in lesson 02-02's `:::deeper` fold; recursion over it is 02-03 material.
-/
namespace MutualTrees

mutual
  /-- A folder: a name and the entries inside it. -/
  inductive Folder where
    | mk (name : String) (entries : Entries)

  /-- The entries of a folder: none, or one entry followed by more. -/
  inductive Entries where
    | nil
    | file (name : String) (rest : Entries)
    | folder (sub : Folder) (rest : Entries)
end

mutual
  /-- The number of files in a folder, at any depth. -/
  def Folder.files : Folder → Nat
    | Folder.mk _ es => Entries.files es

  /-- The number of files in a list of entries, at any depth. -/
  def Entries.files : Entries → Nat
    | Entries.nil => 0
    | Entries.file _ rest => Entries.files rest + 1
    | Entries.folder sub rest => Folder.files sub + Entries.files rest
end

/-- A small project: a README, and a `src` folder holding two files. -/
def project : Folder :=
  Folder.mk "project"
    (Entries.file "README.md"
      (Entries.folder
        (Folder.mk "src" (Entries.file "Main.lean" (Entries.file "Util.lean" Entries.nil)))
        Entries.nil))

/-- info: 3 -/
#guard_msgs in
#eval project.files

end MutualTrees
