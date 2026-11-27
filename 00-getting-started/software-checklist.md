
# Student Software Installation Checklist

Yellow Tail Tech | Bash to the Future

## Introduction and learning objectives

Use this checklist to complete both halves of workshop setup: your personal computer and your Linux lab server. You will know which platform guide to follow and what must be verified before class.

## Why this matters

Course scripts are written locally but run and tested on a RHEL-compatible Linux server. Completing only one setup leaves you unable to follow the full workflow.

## Prerequisites

An internet-connected macOS or Windows computer, a GitHub account, and lab access details from the instructor. No software purchase is required.

## Installation checklist

### Personal computer — choose one

- [ ] [macOS setup guide](macos/README.md) (Homebrew, Git, VS Code, Bash, OpenSSH, ShellCheck)
- [ ] [Windows setup guide](windows/README.md) (WinGet, Git for Windows/Git Bash, VS Code, OpenSSH, ShellCheck)
- [ ] Complete [Git configuration](common/git-configuration.md).
- [ ] Complete [GitHub SSH authentication](common/github-authentication.md).
- [ ] Configure [GitHub Copilot Free](common/copilot-setup.md) if desired.
- [ ] Validate the personal environment using [shared validation](common/environment-validation.md).

### Linux lab — required for everyone

- [ ] Receive the server hostname, username, and access instructions from the instructor.
- [ ] Follow [Linux lab access](common/linux-access.md) and [SSH configuration](linux/ssh-configuration.md).
- [ ] Identify the distribution and check packages using the [Linux software checklist](linux/software-checklist.md).
- [ ] Run the read-only [Linux validator](linux/validate_linux.sh) as described in [environment validation](linux/environment-validation.md).
- [ ] Ask the lab administrator to install missing required packages or grant assigned sudo privileges.

## Step-by-step use

1. Open the linked guide for your computer's operating system.
2. Complete shared GitHub, SSH, and optional Copilot setup.
3. Connect to your assigned Linux server and check its readiness. Do not install packages unless the administrator authorizes it.
4. Keep this checklist and mark each item only after you verify it.

## Command explanations, scenarios, and expected output

The platform and Linux guides explain each command, flag, and argument in context. For example, `git --version` prints an installed Git version; the exact version varies. In the lab, `rpm -q bash` queries the installed RPM database and reports the package version or that it is absent. A missing required package is an administrator action, not an instruction to bypass access controls.

**Scenario:** You have Git on your Mac but cannot SSH to the lab. Your local setup is not complete until the SSH key and server connection are verified separately.

## Verification

- [ ] `git --version` works on your personal computer.
- [ ] `bash --version` works in your chosen Bash terminal.
- [ ] `ssh -T git@github.com` authenticates your GitHub account.
- [ ] `shellcheck --version` works where ShellCheck is installed.
- [ ] You can connect to the assigned lab host.
- [ ] The Linux validator reports required checks passing, or the administrator has received the failures.

## Common errors and troubleshooting

Use the terminal specified by your platform guide. Reopen it after changing PATH. If GitHub authentication fails, follow the linked GitHub troubleshooting section; if lab access fails, verify server-specific details with the instructor. Keep line endings as LF for shell scripts.

## Acceptance criteria

Personal-computer checklist and Linux lab checklist are both complete; every required failure is resolved by the appropriate administrator; no credentials or private keys are stored in the repository.

## Knowledge check

1. Which two environments must you prepare?
2. Is Copilot Free a paid prerequisite?
3. Who should install a missing required package on the managed lab server?

## Suggested Copilot learning prompts

- “Turn my checked onboarding items into a list of the remaining tasks, without assuming any task is complete.”
- “Explain this Linux validation report and distinguish required failures from optional skips.”
