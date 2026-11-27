# Linux OpenSSH and Student Account

## Introduction and learning objectives

Verify OpenSSH client/server roles, establish a student SSH connection, check the Linux account and sudo privileges, and understand when to contact the administrator.

## Why this matters

OpenSSH is the secure path into the lab. Students need a working client and account; they generally do not need to operate an SSH server.

## Prerequisites

Lab hostname, username, port if nonstandard, and authentication instructions from the instructor. OpenSSH must be available on the personal computer.

## Installation or configuration checklist

- [ ] Confirm OpenSSH client package and `ssh` command on Linux.
- [ ] Connect to the server from the personal computer.
- [ ] Verify remote user and host.
- [ ] Check assigned sudo privilege with `sudo -l`.
- [ ] Ask administrator about missing server service or account privileges.

## Step-by-step instructions

On the **Linux lab shell**, verify client:

```bash
rpm -q openssh-clients
ssh -V
```

`rpm -q` queries the installed package database; the package is `openssh-clients`. `ssh -V` prints OpenSSH version information.

From the **personal computer terminal**, connect:

```sh
ssh student@lab.example.edu
```

Replace the example username and hostname with values from the instructor. `ssh` opens an encrypted connection; `user@host` selects the remote account and system. If a custom port is supplied, use `ssh -p 2222 student@lab.example.edu`; `-p` sets the port. Confirm the first-use host fingerprint through the administrator before accepting it.

Once connected, in the **Linux lab shell**:

```bash
whoami
hostname
id
sudo -l
```

`whoami` displays the account name; `hostname` identifies the server; `id` shows user/group IDs; `sudo -l` lists commands the account is permitted to run with sudo and may prompt for the account password.

## Detailed command explanations

The SSH client initiates connections; `sshd` is the server daemon accepting incoming connections. Students need `openssh-clients`; `openssh-server` and its systemd service `sshd` are only needed if the host itself is configured as a server. Administrators control the service and firewall.

## Practical scenarios and expected output

Successful connection displays a remote shell. `whoami` returns the assigned username and `/etc/os-release` identifies the supported Linux distribution. `sudo -l` describes allowed commands or reports none.

## Verification procedures

Run `ssh -V` locally and remotely if available, `rpm -q openssh-clients` on Linux, and the `whoami`, `hostname`, `id`, and `sudo -l` checks. Test GitHub SSH separately.

## Common errors

- DNS/hostname resolution fails: verify exact hostname and network/VPN.
- Connection timed out/refused: check assigned host/port and ask administrator.
- Public key denied: verify account-specific public key and selected identity.
- sudo denied: account is not authorized or privileges were not assigned.

## Troubleshooting

Confirm spelling, account, port, and approved VPN. Contact administrator for server service, firewall, account, or sudo configuration. Do not start/enable `sshd`, change firewall rules, disable SELinux, or edit system SSH configuration as a student.

## Acceptance criteria

- [ ] Student can connect to the assigned host.
- [ ] Remote account and OS are verified.
- [ ] Sudo privileges are understood and reported if missing.
- [ ] No server security configuration was changed.

## Knowledge check

1. What is the difference between `ssh` and `sshd`?
2. Which OpenSSH package does a student client need?
3. Who should configure the server daemon or firewall?

## Suggested Copilot learning prompts

- “Explain the difference between SSH client and server and which one a student needs.”
- “Help diagnose this SSH message without recommending changes to server security settings.”
