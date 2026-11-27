# Bash to the Future: Student Onboarding

Welcome to Yellow Tail Tech's Bash to the Future workshop. This section prepares your personal computer and your assigned RHEL-compatible Linux lab server. You need both environments: edit and manage course files on your computer, then connect to Linux to run and test scripts.

The workshop meets December 1, 3, 8, and 10, 2026, from 7:00 PM to 9:00 PM Eastern Time. Complete onboarding before the first session and contact the instructor promptly if lab access is missing.

## Learning objectives

- Prepare a supported macOS or Windows computer.
- Use Git and GitHub, connect to GitHub over SSH, and use GitHub Copilot Free.
- Connect to and validate your Linux lab server without changing its system configuration.

## Why this matters

The personal computer is your development workstation; the Linux server is the target environment for course exercises. Separating them gives you a familiar editor while ensuring scripts are tested on Linux.

## Prerequisites

- A macOS or Windows computer, internet access, and a GitHub account.
- Linux lab hostname, username, and initial access details from your instructor.
- Do not share passwords or private SSH keys. Ask the instructor for missing lab details.

## Installation checklist

- [ ] Complete the [personal computer checklist](software-checklist.md) for your operating system.
- [ ] Complete your platform guide: [macOS](macos/README.md) or [Windows](windows/README.md).
- [ ] Complete the [common Git, GitHub, and Copilot setup](common/introduction-to-git.md).
- [ ] Complete the [Linux lab checklist](linux/software-checklist.md) and [Linux access guide](common/linux-access.md).
- [ ] Run [environment validation](common/environment-validation.md).

## Step-by-step onboarding

1. Pick your personal computer operating system. Follow its guide in order; run commands only in the terminal named by that guide.
2. Read [Git configuration](common/git-configuration.md), then set an author name and email that you are comfortable recording in commits.
3. Create or verify a [GitHub account and SSH authentication](common/github-authentication.md).
4. Set up [GitHub Copilot Free](common/copilot-setup.md), which is optional and has account-level usage limits; the workshop does not require a paid plan.
5. Get Linux lab access from the instructor. Follow [Linux SSH setup](linux/ssh-configuration.md) and [lab access](common/linux-access.md).
6. On the Linux server, inspect the system and ask the administrator to address missing packages. The validation script reports missing items but never installs or configures them.
7. Verify both environments using the platform guide and [shared environment validation](common/environment-validation.md).

## Detailed command explanations

The examples use standard Unix-style options such as `--version` to request a program's version; each platform guide explains its commands, flags, and arguments where they are introduced. A placeholder such as `student` or `lab.example.edu` must be replaced with instructor-provided values; it is not a real credential or host.

## Command and output conventions

Use the terminal specified in each guide: macOS Terminal, Windows PowerShell, Windows Git Bash, or the Linux SSH session. In examples, replace only clearly marked placeholders such as `student` or `lab.example.edu`. Do not type prompt characters (`$`, `PS>`) as part of a command. Output varies by machine; version numbers and local paths are examples, not fixed expected values.

## Practical scenarios

- **Working from home:** edit a script in VS Code, commit it with Git, then SSH to the lab and execute it there.
- **Switching computers:** configure each computer independently. Never copy a private SSH key from one computer to another; generate a separate key per device and add its public key to GitHub.
- **Missing server software:** run `bash validate_linux.sh`; send the report to the instructor or administrator rather than installing packages without authorization.

## Verification

Run the relevant `--version` commands on your computer, use `ssh -T git@github.com` to test GitHub authentication, and use the Linux validator on the lab server. See [shared verification steps](common/environment-validation.md).

## Common errors and troubleshooting

- `command not found`: verify you are in the correct terminal, finish the relevant installation, then reopen the terminal.
- `Permission denied (publickey)`: check the SSH username, key, agent, and GitHub public-key registration in [GitHub authentication](common/github-authentication.md).
- Lab connection timeout or unknown host: verify the exact hostname and network/VPN requirements with the instructor; do not change the server firewall.
- Windows scripts show unexpected `^M` or ShellCheck line-ending warnings: use LF line endings and see [ShellCheck setup](common/shellcheck-setup.md).

## Acceptance criteria

- [ ] Personal computer setup is complete for macOS or Windows.
- [ ] GitHub authentication succeeds without exposing a private key.
- [ ] Copilot Free is configured if you choose to use it.
- [ ] You can connect to the assigned Linux lab server.
- [ ] Linux environment validation reports all required checks passing or the administrator has been notified of the failures.

## Knowledge check

1. Why do workshop scripts need to be tested on the Linux lab?
2. Which SSH key can be uploaded to GitHub: public or private?
3. What should you do when the Linux validator reports a missing package?

## Suggested Copilot learning prompts

- “Explain the difference between my local terminal and my Linux lab shell using a beginner-friendly example.”
- “Review this onboarding checklist for steps I have not verified yet. Do not invent credentials or install anything.”

## Guides

- [macOS setup](macos/README.md) · [Windows setup](windows/README.md) · [Linux lab setup](linux/README.md)
- [Common Git and GitHub guides](common/introduction-to-git.md) · [Software checklist](software-checklist.md)
