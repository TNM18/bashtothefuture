# Environment Validation

## Introduction and learning objectives

Verify the tools and access needed for the workshop on both your personal computer and Linux lab. Distinguish a missing optional tool from a required failure.

## Why this matters

Early validation leaves time to solve account and administrator issues before class. The checks below report information; they do not install packages or alter system settings.

## Prerequisites

Complete your [macOS](../macos/README.md) or [Windows](../windows/README.md) setup and obtain lab connection details. Follow [Linux validation](../linux/environment-validation.md) for the read-only lab script.

## Installation or configuration checklist

- [ ] Personal terminal can run Git, Bash, OpenSSH, and ShellCheck.
- [ ] VS Code opens and can use the `code` command (where configured).
- [ ] GitHub SSH succeeds.
- [ ] Linux lab SSH succeeds and remote identity/distribution are known.
- [ ] Linux validator completes and required failures are addressed.

## Step-by-step instructions

On the personal computer, in the platform's Bash-capable terminal:

```sh
git --version
bash --version
ssh -V
shellcheck --version
git config --get user.name
git config --get user.email
ssh -T git@github.com
```

Each `--version` asks for the installed program version. `git config --get key` prints the effective Git value. `ssh -V` prints OpenSSH version information (often to standard error). `ssh -T` tests GitHub authentication without requesting an interactive shell.

On the lab host, after connecting, inspect:

```sh
cat /etc/os-release
id
sudo -l
```

`id` reports user and group IDs; `sudo -l` lists authorized sudo commands and may prompt for the account password. Do not send that output publicly if it contains sensitive environment details.

## Detailed command explanations

These are verification commands, not installers. A version output confirms the command is discoverable, not that every feature or account permission is correct. `sudo -l` checks assigned permission; it should not be used to bypass controls.

## Practical scenarios and expected output

If Git returns a version but `ssh -T` says public key denied, Git is installed while GitHub SSH is not yet configured. If the Linux validator marks optional ShellCheck as SKIP, ask whether it is available for the course; required validation results determine readiness.

## Verification procedures

Record pass/fail results without passwords or private key content. Run the Linux script from the checked-out workshop directory on the lab server:

```sh
bash 00-getting-started/linux/validate_linux.sh
```

`bash` explicitly runs the named script; the path is relative to the repository root. Read its final readiness report and exit code (0 means required checks pass; nonzero means a required check failed).

## Common errors

- Version command not found: use the correct platform guide and reopen terminal.
- `code` or `code.exe` not found: run the VS Code **install command in PATH** action on macOS, or repair VS Code with **Add to PATH** on Windows; open a new terminal and verify with `command -v code` (macOS/Git Bash) or `where.exe code` (PowerShell).
- `git` not found: install Git using the platform guide, then reopen the terminal; use `command -v git` in Bash or `where.exe git` in PowerShell to inspect PATH resolution.
- Windows shell script reports `^M`, `bad interpreter`, or broad line-ending diffs: save `.sh` files with LF in VS Code, check repository `.gitattributes`, and review the reported file changes.
- `Permission denied (publickey)`: troubleshoot GitHub or lab SSH separately.
- Validator says unsupported OS: confirm you are on the assigned RHEL 9-compatible lab.
- No sudo privileges: report to lab administrator; do not attempt privilege escalation.

## Troubleshooting

Follow [GitHub SSH troubleshooting](github-authentication.md), [platform installation guides](../README.md), and [Linux validation guidance](../linux/environment-validation.md). Keep reports free of credentials. Never disable SELinux/firewalld or automatically install packages to make checks pass.

## Acceptance criteria

- [ ] Personal tools are available and versions are recorded.
- [ ] GitHub SSH and lab SSH are each tested successfully.
- [ ] Linux readiness is confirmed, or actionable failures are sent to the instructor.

## Knowledge check

1. What does exit code 0 mean for the Linux validator?
2. Is an optional SKIP necessarily a blocker?
3. Why should validation not automatically install packages?

## Suggested Copilot learning prompts

- “Explain this environment report and rank the missing required items without suggesting privileged changes.”
- “Help me distinguish a GitHub SSH failure from an SSH-to-Linux-lab failure.”
