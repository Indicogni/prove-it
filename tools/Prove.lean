-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Prove.Ctx
import Prove.Output
import Prove.Spawn
import Prove.Workspace
import Prove.Verdict
import Prove.Course
import Prove.Syntax
import Prove.Check
import Prove.Sets
import Prove.Sandbox
import Prove.Cmd.Doctor
import Prove.Cmd.Path
import Prove.Cmd.Hint
import Prove.Cmd.Goals
import Prove.Cmd.Mutate
import Prove.Cmd.AiCheck
import Prove.Cmd.Deps
import Prove.Cmd.MyProofs
import Prove.LiveLink
import Prove.Cmd.Live
import Prove.Dev.Registry
import Prove.Dev.Facts
import Prove.Dev.Gen
import Prove.Dev.Labs
import Prove.Dev.Names
import Prove.Dev.Selftest
import Prove.Cli
/-! Root of the `Prove` library: the orchestrator and CLI (tools/ARCHITECTURE.md). -/
