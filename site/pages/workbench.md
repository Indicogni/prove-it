<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# The editor workbench card

New to files, folders and the terminal? [Your computer](/learn/prove-it/computer/) explains them from the beginning, for Windows and macOS. The course uses VS Code with the official Lean 4 extension. The command palette opens with Ctrl+Shift+P, or Cmd+Shift+P on a Mac. Whatever the editor shows, verdicts come from `./prove`.

| What | How | When you need it |
|---|---|---|
| The Infoview | the panel beside every `.lean` file; **Lean 4: InfoView: Toggle InfoView** from the command palette | always: the state, messages and `#eval` results at the cursor |
| Hover | rest the mouse on a name | what a name is, and the statement Lean built |
| Go to definition | Ctrl-click (Cmd-click on a Mac) or F12 on a name | how a name is defined |
| **Lean 4: Server: Restart File** | from the command palette | a note at the top of a file says its imports are out of date |
| Pinning and filters | in the Infoview: the pin icon on a goal panel keeps that state in view; the filter menu in the goal header hides parts of long states | long proofs, long states |
| Documentation | [generated library pages](https://leanprover-community.github.io/mathlib4_docs/); [Lean reference manual](https://lean-lang.org/doc/reference/4.36.0/); **Lean 4: Docs: Show Manual** | a name you have not met, a command's options |
| Inspection commands | `#check` ({{lesson 01-02}}), `#synth` ({{lesson 02-05}}), `#print` ({{lesson 04-05}}), `#reduce` ({{lesson 07-01}}), `set_option pp.explicit true` ({{lesson 11-06}}) | what Lean sees behind the notation |

The community maintains Neovim and Emacs modes; the course does not test them.
