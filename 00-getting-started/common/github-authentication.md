# GitHub Account Setup

## Introduction and learning objectives

Create or verify the GitHub account used for the workshop. Understand that a GitHub account, Git commit identity, and SSH key are related but separate setup items.

## Why this matters

The GitHub account owns your workshop fork and authorizes access to GitHub. Git commit identity records the name and email attached to commits; SSH authentication proves that a particular computer can access your GitHub account.

## Prerequisites

- Internet access and an email address you can verify.
- Git installed on your personal computer.
- Use the SSH setup guide for your computer after creating or verifying the account.

## Installation or configuration checklist

- [ ] I can sign in to my GitHub account.
- [ ] I completed email verification and enabled multifactor authentication if available.
- [ ] I understand Git's configured author name/email do not authenticate me to GitHub.
- [ ] I know SSH keys must be generated separately on my personal computer and Linux lab.

## Step-by-step instructions

1. Visit [github.com](https://github.com/) and select **Sign up**.
2. Follow GitHub's account creation steps using an email address you can verify.
3. Choose a username suitable for your workshop account and create a strong, unique password.
4. Complete any email or account verification prompts.
5. Enable multifactor authentication if available to you.
6. Confirm you can sign in to the account.

A standard GitHub account is sufficient for the workshop. Do not provide your password, recovery codes, or multifactor authentication codes to the instructor, Copilot, or a repository.

## Configure SSH authentication

SSH setup is separate for each computer. Follow exactly one personal-computer guide:

- [macOS SSH setup](../macos/ssh-configuration.md)
- [Windows SSH setup](../windows/ssh-configuration.md)

Those guides explain generating a device-specific key, registering only its public `.pub` key with GitHub, loading the key, and testing `ssh -T git@github.com`. Later, the [Linux lab SSH guide](../linux/ssh-configuration.md) explains how to generate and register a different key from the lab account. Never copy a private SSH key between computers.

SSH is the preferred GitHub transport. If SSH is unavailable, the [repository setup guide](repository-setup.md) documents HTTPS cloning and the HTTPS `upstream` URL. Use Git Credential Manager's secure browser flow or another instructor-approved credential helper; never place a password or personal access token in a URL, command, config file, or repository.

## Detailed command explanations

This account guide does not require terminal commands. The SSH platform guides explain their commands and options. Git's `user.name` and `user.email` settings are commit metadata, not GitHub account credentials; configure them using [Git configuration](git-configuration.md).

## Practical scenarios and expected output

After account creation, you can sign in to GitHub in a browser. After completing the appropriate SSH guide, `ssh -T git@github.com` should display an authentication greeting identifying your account. GitHub does not provide an interactive shell; this is expected.

## Verification procedures

- Sign in to your account at GitHub's website.
- Complete SSH verification separately on each computer using that computer's key and agent.
- Continue to [repository setup](repository-setup.md) only after personal-computer GitHub SSH authentication is verified.

## Common errors

- **Unable to sign in:** use GitHub's account recovery process; never send a password or recovery code to another person.
- **SSH authentication denied:** follow the SSH troubleshooting section for the current computer; the personal computer and Linux lab use different keys.
- **Repository access denied:** confirm you are signed into the expected account and use the repository setup guide. If the Fork option is unavailable, contact the instructor.

## Troubleshooting

Keep GitHub account recovery, SSH key setup, and Git commit identity as separate checks. Do not share private key material. For account recovery or verification issues, use GitHub's official help pages.

## Acceptance criteria

- [ ] GitHub account is accessible.
- [ ] Personal-computer SSH authentication succeeds with a key generated on that computer.
- [ ] I understand that Linux requires its own separate key and authentication check.
- [ ] I can explain the difference between Git identity and GitHub authentication.

## Knowledge check

1. Does setting `git config user.email` prove that GitHub SSH works?
2. Which part of an SSH key pair is registered with GitHub?
3. Should you copy your personal-computer private key to the Linux lab?

## Suggested Copilot learning prompts

- “Explain the difference between Git commit identity, a GitHub account, and SSH authentication. Do not generate any code.”
- “Help me categorize an authentication error without asking me to share a password or private key.”
