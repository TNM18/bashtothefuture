# GitHub Copilot Free Setup

## Introduction and learning objectives

Enable the free GitHub Copilot plan in VS Code, sign in with GitHub, and use AI suggestions as a learning aid while checking the output yourself.

## Why this matters

Copilot can explain unfamiliar commands and suggest examples, but it can be wrong or omit safety context. The workshop uses GitHub Copilot Free, not a required paid subscription.

## Prerequisites

A GitHub account, internet access, and [Visual Studio Code](../macos/vscode-installation.md) (Windows users: see [Windows VS Code setup](../windows/vscode-installation.md)).

## Installation or configuration checklist

- [ ] Check current Copilot Free availability and terms on GitHub's official Copilot page.
- [ ] Install the official GitHub Copilot extension in VS Code.
- [ ] Sign in to the intended GitHub account and authorize VS Code.
- [ ] Test a basic explanation prompt.

## Step-by-step instructions

1. In VS Code, open Extensions using the Extensions icon or `Ctrl+Shift+X` (Windows/Linux) / `Cmd+Shift+X` (macOS).
2. Search for **GitHub Copilot**, verify the publisher is GitHub, and select **Install**.
3. Use the VS Code account/sign-in prompt to authenticate with GitHub and approve the requested authorization.
4. Open Copilot Chat from the activity bar or command palette. Ask: “Explain what `git status` reports; do not run commands.”
5. Review the answer against course documentation. Do not paste credentials, private keys, student data, or sensitive code into a prompt.

## Detailed command explanations

This guide does not require command-line installation options. Keyboard shortcuts use `Ctrl` on Windows/Linux and `Cmd` on macOS; `Shift` means hold the Shift key while pressing the named key. Menu names and extension commands may vary slightly by VS Code version.

## Detailed option explanations

This setup is primarily graphical; no terminal installation command is required. Extension search is not proof of publisher identity—check that the verified publisher is GitHub. VS Code keyboard shortcut notation uses `Ctrl` on Windows/Linux and `Cmd` on macOS; keymaps may be customized.

## Practical scenarios and expected output

Ask Copilot to explain a ShellCheck warning or a harmless command. A working setup shows a response in Copilot Chat, subject to account availability, usage limits, and service status. Do not expect every feature to be available under the free plan at all times.

## Verification procedures

Confirm the VS Code account is the expected GitHub user, the GitHub Copilot extension is enabled, and a simple question returns a response. Check GitHub's current plan details if plan availability or usage differs.

## Common errors

- Sign-in loop: check browser authorization and verify the account.
- Extension unavailable or quota reached: check service status, extension updates, and current free-plan limits.
- No Copilot icon: open the command palette and search for Copilot Chat commands; reload VS Code if prompted.

## Troubleshooting

Sign out/in only after confirming the correct account. Do not purchase a plan to complete this workshop. Copilot is optional; use the written guides and instructor support if it is unavailable.

## Acceptance criteria

- [ ] GitHub sign-in is complete in VS Code.
- [ ] Official Copilot extension is enabled.
- [ ] One learning prompt returns a response, or you know how to continue with the non-AI course materials.

## Knowledge check

1. Is Copilot Free equivalent to unlimited usage?
2. Why should suggestions be checked before running them?
3. What kinds of information should never be pasted into a prompt?

## Suggested Copilot learning prompts

- “Explain this Bash command, including every flag, without asking me to run it.”
- “Review this script for portability and safety; list concerns without modifying files.”
