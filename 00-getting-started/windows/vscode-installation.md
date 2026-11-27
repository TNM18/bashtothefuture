# Visual Studio Code on Windows

## Introduction and learning objectives

Install Visual Studio Code, configure the `code` command, and select Git Bash for shell scripting from the editor.

## Why this matters

VS Code is the workshop editor. Its terminal can launch PowerShell or Git Bash; choosing correctly prevents mixing incompatible command syntax.

## Prerequisites

Windows 10/11, internet access, and [Git for Windows](git-installation.md) if you want Git Bash as an integrated profile.

## Installation or configuration checklist

- [ ] Install VS Code using WinGet or the official download.
- [ ] Add/enable the `code` command on PATH.
- [ ] Open the workshop directory.
- [ ] Select Git Bash as the integrated terminal when running Bash.

## Step-by-step instructions

**PowerShell** — install from the official Microsoft source using WinGet:

```powershell
winget install --id Microsoft.VisualStudioCode --exact --source winget
```

`install` requests installation; `--id` selects the VS Code package; `--exact` avoids partial name matches; `--source winget` chooses the source. Review the publisher and prompts.

Reopen PowerShell and verify:

```powershell
code --version
code .
```

`--version` prints the CLI version; `.` means the current directory and opens it in VS Code. If `code` is not recognized, reinstall/repair VS Code with **Add to PATH** enabled, then reopen PowerShell.

In VS Code, choose **Terminal → New Terminal**. Use the terminal profile dropdown to select **Git Bash** for Bash commands, or **PowerShell** for Windows administration and WinGet commands.

## Detailed command explanations

The `code` CLI is installed with VS Code and made discoverable through Windows PATH. A terminal opened before an installation or PATH change may retain the old environment. `code .` opens the directory at the current working path; it does not connect to a remote host.

## Practical scenarios and expected output

Open the repository folder in VS Code. Its Explorer lists files. The integrated terminal prompt identifies the selected shell; in Git Bash, `bash --version` works, while PowerShell commands use `$`-style variables.

## Verification procedures

**PowerShell:** `code --version`, `code .`, `where.exe code`. `where.exe` searches PATH for the named executable. **VS Code:** create a Git Bash terminal and run `bash --version`.

## Common errors

- `code` not found: PATH was not updated or terminal not reopened.
- App opens but CLI absent: repair installation and enable PATH integration.
- Wrong shell selected: use terminal profile dropdown.

## Troubleshooting

Run `where.exe code` in PowerShell; if no path is listed, reopen terminal and inspect VS Code installation options. Do not manually add unverified directories to PATH. On managed machines, request IT help.

## Acceptance criteria

- [ ] VS Code launches.
- [ ] `code --version` works in PowerShell.
- [ ] `code .` opens the current directory.
- [ ] A Git Bash integrated terminal runs Bash.

## Knowledge check

1. What does `code .` open?
2. Which integrated terminal should run `winget`?
3. Why might an old PowerShell window not find `code`?

## Suggested Copilot learning prompts

- “Explain how to choose Git Bash versus PowerShell in VS Code.”
- “Help diagnose `code` not found using `where.exe code` and PATH refresh.”
