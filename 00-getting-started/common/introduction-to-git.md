# Introduction to Git

## Introduction and learning objectives

Git is a distributed version-control system. You will learn the difference between a working directory, staging area, and commit, and use basic commands to track workshop files.

## Why this matters

Git records changes so you can review, explain, and recover work. GitHub hosts Git repositories online, but Git itself works locally and does not require an internet connection for every operation.

## Prerequisites

Install Git using [macOS instructions](../macos/git-installation.md) or [Windows instructions](../windows/git-installation.md). Set your identity using [Git configuration](git-configuration.md).

## Installation or configuration checklist

- [ ] `git --version` prints a version.
- [ ] `git config --global user.name` and `user.email` show your chosen commit identity.
- [ ] You understand that `git status` reports local repository state.

## Step-by-step instructions

In the terminal of your operating system, move into a practice directory, create a directory, and enter it:

```sh
mkdir git-practice
cd git-practice
git init
```

`mkdir` creates a directory; `cd` changes the current directory; `git init` initializes a repository in the current directory. Then create a file in VS Code, and run:

```sh
git status
git add README.md
git status
git commit -m "Add practice readme"
git log -1 --oneline
```

`git status` reports tracked and untracked changes. `git add README.md` stages that path for the next commit. `git commit -m` records staged changes, and `-m` supplies the commit message. `git log -1 --oneline` shows one latest commit in compact form; `-1` limits results and `--oneline` requests compact output.

## Detailed command explanations

Git's three basic areas are: working tree (files you edit), index/staging area (selected changes), and repository history (commits). A commit is a local snapshot with author metadata; it is not automatically sent to GitHub. `git push` sends commits to a configured remote; do not push private material.

## Practical scenarios and expected output

When you edit `README.md`, `git status` reports it as modified. After `git add`, it appears under changes to be committed. A successful commit prints a commit identifier and summary. Exact output and branch names vary.

## Verification procedures

Run `git status` and `git log -1 --oneline`. Verify that the practice file is committed and that no unexpected files are staged.

## Common errors

- `Author identity unknown`: set `user.name` and `user.email` in [Git configuration](git-configuration.md).
- `not a git repository`: use `cd` to enter the repository.
- Nothing to commit: check `git status`; save or stage the intended file.

## Troubleshooting

Use `git status` before destructive changes. Do not copy commands that reset, discard, or overwrite work unless you understand their effect. For Git-not-found errors, use your platform installation guide and reopen the terminal.

## Acceptance criteria

- [ ] Git initializes a practice repository.
- [ ] You can stage a file, commit it, and inspect its history.
- [ ] You know that a local commit and a GitHub upload are separate operations.

## Knowledge check

1. What does staging do?
2. Does `git commit` by itself upload a commit to GitHub?
3. Which command shows unstaged and staged changes?

## Suggested Copilot learning prompts

- “Explain the working tree, staging area, and commit using a notebook analogy.”
- “Explain this `git status` output without recommending destructive commands.”
