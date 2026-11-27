# GitHub Account and SSH Authentication

## Introduction and learning objectives

Create a GitHub account and authenticate Git operations using an SSH key. Learn the difference between a public and private key, and distinguish Git's commit identity from GitHub authentication.

## Why this matters

Git records a name and email in commits; GitHub authentication proves to GitHub that you control an account or key. One does not configure the other. SSH avoids repeatedly entering account credentials for Git operations.

## Prerequisites

Internet access, a GitHub account, Git, and OpenSSH on your personal computer. Follow [macOS SSH setup](../macos/ssh-configuration.md) or [Windows SSH setup](../windows/ssh-configuration.md).

## Installation or configuration checklist

- [ ] Create/verify an account at GitHub's official website.
- [ ] Generate a new key pair on this device; never copy a private key from another computer.
- [ ] Add only the `.pub` public key to GitHub settings.
- [ ] Load the key into the agent and test authentication.

## Step-by-step instructions

1. Visit `https://github.com`, choose **Sign up**, provide an email address, create a unique username and password, complete email verification, and enable multifactor authentication when available. Choose the free account; a paid plan is not needed for Git or this workshop.
2. On your personal computer, use macOS Terminal or Windows Git Bash to create the SSH directory if necessary and generate a unique key (use a different descriptive filename per device):

```sh
mkdir -p ~/.ssh
ssh-keygen -t ed25519 -C "student@example.com" -f ~/.ssh/id_ed25519_github
```

`mkdir -p` creates the `.ssh` directory and does not fail if it already exists; `-p` creates missing parent directories. `ssh-keygen` creates the key pair; `-t ed25519` selects the modern Ed25519 algorithm; `-C` adds a human-readable comment, not a password; `-f` chooses the output filename. Choose a strong passphrase when prompted. The private file has no `.pub` suffix and must remain private. The `.pub` file is safe to add to your GitHub account.

3. Start the agent and load the key using your platform guide. Display and copy the public key only:

```sh
cat ~/.ssh/id_ed25519_github.pub
```

`cat` prints the named file. Copy its complete single-line contents into GitHub **Settings → SSH and GPG keys → New SSH key**. Give the key a device-specific title and save. Never paste the private file's contents into a website, chat, or repository.

## Detailed command explanations

Use the GitHub SSH URL form `git@github.com:OWNER/REPOSITORY.git` when cloning over SSH. In `ssh -T git@github.com`, `-T` requests no interactive terminal and `git@github.com` is the SSH account and host. GitHub may display an authentication greeting and state that shell access is unavailable; that is expected.

## Practical scenarios and expected output

After adding the public key, run:

```sh
ssh -T git@github.com
```

On first connection, confirm GitHub's published host-key fingerprint using the official documentation before accepting it. Successful authentication identifies your GitHub username. It does not create an interactive shell.

## Verification procedures

Run the test above, then clone a repository you are authorized to access using its SSH URL. Verify `git remote -v` shows the expected repository. Do not share full terminal output if it contains private paths.

## Common errors

- `Permission denied (publickey)`: wrong key, key not uploaded, agent not loaded, or SSH selected another identity.
- `Could not resolve hostname`: network/DNS issue or a mistyped host.
- `Host key verification failed`: verify the host and fingerprint; do not blindly remove host-key records.
- `Repository not found`: verify owner, repository name, and your access rights.

## Troubleshooting

1. Confirm the public key uploaded to GitHub matches `cat ~/.ssh/id_ed25519_github.pub`.
2. Check identities with `ssh-add -l`; if none are listed, follow your platform's agent setup.
3. If another key is selected, configure an explicit `IdentityFile` and `IdentitiesOnly yes` in `~/.ssh/config` as shown in the platform guide.
4. For hostname resolution errors, confirm `github.com` resolves and check your network.
5. Never disable host-key checking or send your private key to support.

## Acceptance criteria

- [ ] GitHub account is accessible.
- [ ] A device-specific public key is registered with GitHub.
- [ ] `ssh -T git@github.com` succeeds.
- [ ] Private key remains on the device and is passphrase-protected.

## Knowledge check

1. Which key file ends in `.pub`?
2. What information does Git commit identity store?
3. Why should each computer have a separately generated private key?

## Suggested Copilot learning prompts

- “Explain this SSH error, distinguishing DNS, agent, key-selection, and GitHub-registration causes.”
- “How can I check that a file is public key material without revealing a private key?”
