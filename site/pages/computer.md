<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Your computer: files, folders and the terminal

This page is for you if you have never typed a command into a computer. Chapter 00 runs in your browser and needs none of it. From chapter 01 on you work in the course's folder, with a terminal and an editor, and lesson 00-05 sets them up. Read this page first, and keep it open while you do.

## Files and folders

A **file** is one named piece of stored data: a letter, a photo, a program. The end of its name, after the last dot, is its **extension**, and it says what kind of file it is. In this course, `.md` is text with light formatting (Markdown), and `.lean` is Lean code.

A **folder** holds files and other folders. Many tools call a folder a **directory**; the two words mean the same thing. Because folders hold folders, everything on your computer forms a tree. The course is one folder, `prove-it`, and this is the top of its tree:

FIGURE: tree

A **path** names a file by the folders you pass through to reach it: `chapters/05-connectives/README.md` is the file `README.md`, inside the folder `05-connectives`, inside the folder `chapters`. The course writes paths with `/`. Windows writes them with `\`, and PowerShell accepts both.

## The terminal and commands

A **terminal** is a window where you type commands instead of clicking. A **command** is one line: the name of a program, then what you want it to do, then the Enter key. The terminal prints its answer below the line and waits for the next one.

A terminal always stands in one folder, its **current folder**, and the commands you type act on the files there. A new terminal starts in your **home folder**, the folder that holds your own files. The text before the place you type, the **prompt**, usually names the current folder.

| What you want | Windows (PowerShell) | macOS and Linux |
|---|---|---|
| Open a terminal | press Start, type PowerShell, open **Windows PowerShell** | open **Terminal** (on macOS: Cmd+Space, then type Terminal) |
| See the current folder | `pwd` | `pwd` |
| List what is in it | `ls` | `ls` |
| Go into a folder | `cd prove-it` | `cd prove-it` |
| Go back up one folder | `cd ..` | `cd ..` |
| Run the course's checker | `.\prove.cmd doctor` | `./prove doctor` |

The last row needs one more idea. In a path, `.` means "the current folder", so `./prove` means "the program `prove` in this folder". That is why every course command runs from the course's top folder, the **repository root**, the one that holds `START.md`. On Windows the program is `prove.cmd`, so wherever this course writes `./prove`, type `.\prove.cmd`. Under Settings, at the top of every page, choose Windows and the pages write the commands that way for you.

FIGURE: terminals

## The editor

An **editor** is the program you write code in. A word processor will not do: it stores fonts and layout along with your words, and Lean cannot read them. The course uses VS Code, a free editor, with the Lean 4 extension, an add-on that shows Lean's view of your file beside it as you type. The [Start page](/learn/prove-it/start/) installs both, and lesson 00-05 shows what the editor shows you.

## When a command does not work

Read the first line the terminal prints back. Three messages cover most first-day problems.

| The terminal says | What it means | What to do |
|---|---|---|
| `is not recognized` (Windows) or `command not found` (macOS, Linux) | the terminal found no program with that name in the current folder | run `ls`: if you do not see `START.md`, run `cd prove-it`. On Windows, type `.\prove.cmd`, not `./prove` |
| `running scripts is disabled on this system` (Windows) | PowerShell does not run downloaded `.ps1` scripts unless you allow it | type `.\prove.cmd`, which is not a PowerShell script; for the installer, use the exact line the Start page gives |
| `No such file or directory` | the path names a file or folder that is not where the command looked | check the spelling with `ls`, and check the current folder with `pwd` |

When a message names something you do not recognise, the [Asking for help](/learn/prove-it/reference/#ask-for-help) card on the reference page says what to send and where; say which system you use.
