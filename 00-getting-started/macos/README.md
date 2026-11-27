# macOS Workstation Setup

## Introduction and learning objectives

Prepare a Mac for Bash to the Future: install Homebrew, Git, Visual Studio Code, modern Bash, OpenSSH, and ShellCheck; configure SSH safely; and verify the setup.

## Why this matters

Your Mac is the editing and Git workstation. The RHEL-compatible lab remains the place to run and validate Linux-specific course scripts.

## Prerequisites

An administrator-capable Mac, internet access, and a GitHub account. Know whether the Mac uses Apple silicon or Intel: **Apple menu → About This Mac**. Use only commands in a macOS Terminal window unless a guide says otherwise.

## Installation or configuration checklist

- [ ] Follow [Homebrew and Git setup](git-installation.md).
- [ ] Follow [VS Code setup](vscode-installation.md), including the `code` shell command.
- [ ] Follow [modern Bash setup](bash-installation.md).
- [ ] Follow [OpenSSH and key setup](ssh-configuration.md).
- [ ] Install and verify [ShellCheck](../common/shellcheck-setup.md).
- [ ] Complete [GitHub authentication](../common/github-authentication.md), [Copilot setup](../common/copilot-setup.md), and [environment validation](../common/environment-validation.md).

## Step-by-step instructions

Complete those guides in order. Open Terminal from Applications → Utilities or Spotlight. Commands in the macOS guides are for the built-in Terminal (zsh is normally the interactive default); scripts with `#!/usr/bin/env bash` use Bash when executed.

## Detailed command explanations

Homebrew is a package manager for macOS. Apple silicon normally uses `/opt/homebrew`; Intel normally uses `/usr/local`. The system-provided `/bin/bash` is Bash 3.2 on many supported macOS installations; Homebrew installs a separate modern Bash. Installing it does not change the default macOS login shell.

## Practical scenarios and expected output

Use VS Code to edit a `.sh` file, Git to commit it, and SSH to connect to the Linux lab. `bash --version` might still show 3.2 because `/bin/bash` is selected; use `brew --prefix bash` and the Homebrew Bash path to verify modern Bash.

## Verification procedures

Run the verification commands in each guide, then run `git --version`, `code --version`, `bash --version`, `ssh -V`, and `shellcheck --version`. Test GitHub SSH with `ssh -T git@github.com`.

## Common errors

- Homebrew command missing after setup: initialize the documented shell environment and reopen Terminal.
- `code` not found: use VS Code's **Shell Command: Install 'code' command in PATH**.
- Bash version appears as 3.2: inspect the explicit Homebrew Bash path.
- SSH key denied: verify the public key registration, agent, and selected identity.

## Troubleshooting

Follow the platform-specific guide first. Homebrew paths depend on CPU architecture. Do not remove Apple's system Bash or replace `/bin/bash`. For permission prompts, understand the installer and ask the Mac administrator if you lack privileges.

## Acceptance criteria

- [ ] Homebrew, Git, VS Code, modern Bash, OpenSSH, and ShellCheck are available.
- [ ] `code` launches VS Code from Terminal.
- [ ] GitHub SSH succeeds.
- [ ] Linux lab connectivity is verified separately.

## Knowledge check

1. What are the usual Homebrew prefixes for Apple silicon and Intel?
2. Why can `bash --version` show Bash 3.2 after modern Bash was installed?
3. Should you replace `/bin/bash`?

## Suggested Copilot learning prompts

- “Explain why macOS can have both system Bash 3.2 and Homebrew Bash.”
- “Review my Mac setup verification output and identify only checks that failed.”
