# Linux Software Installation and Package Verification

## Introduction and learning objectives

Identify an RHEL 9, Rocky Linux 9, or AlmaLinux 9 host; query RPM packages; understand DNF installation syntax; and know when an administrator must act.

## Why this matters

The correct tools and package names matter for reproducible Bash exercises. Managed lab package changes belong to the administrator, not an unprivileged student.

## Prerequisites

An SSH session on the assigned Linux server. **All commands in this guide are for the remote Linux server only. Never run these DNF/RPM installation commands on the instructor's Mac.**

## Installation or configuration checklist

- [ ] Identify the OS and version.
- [ ] Check package status using RPM.
- [ ] Review required and optional components in [the checklist](software-checklist.md).
- [ ] Ask the administrator to install missing required software.
- [ ] Verify packages and commands after the administrator confirms completion.

## Step-by-step instructions

### Identify distribution

**Linux lab shell:**

```bash
cat /etc/os-release
uname -r
uname -m
```

`cat` prints the release metadata file. `uname -r` prints the kernel release (`-r` selects release); `uname -m` prints machine architecture (`-m` selects machine). Look for RHEL, Rocky Linux, or AlmaLinux and version 9.

Check account permissions:

```bash
whoami
id
sudo -l
```

`whoami` displays the account name; `id` displays user/group IDs; `sudo -l` lists commands the current account may run as administrator. `sudo -l` may prompt for the account password; never include it in a report.

### Verify packages without installing

```bash
rpm -q bash git openssh-clients ShellCheck coreutils findutils grep sed gawk sudo procps-ng util-linux tar gzip
```

`rpm` queries the local RPM package database; `-q` means query; each following argument is a package name. This command makes no changes. It reports package versions or that a package is not installed.

Check commands too:

```bash
command -v bash git ssh ssh-keygen shellcheck id find grep sed awk sudo ps findmnt tar gzip
```

`command -v` asks the shell to locate each named command; it does not install software. Package and command names are not always identical.

### Installation by authorized administrators only

If authorized, an administrator on the Linux lab may install approved packages using:

```bash
sudo dnf install bash git openssh-clients ShellCheck coreutils findutils grep sed gawk sudo procps-ng util-linux tar gzip
```

`sudo` requests execution with administrator privileges; `dnf` is the package manager; `install` requests installation; remaining arguments are package names. DNF resolves dependencies and asks for confirmation. Do not add `-y` on a managed server without explicit administrator instruction. Students without assigned sudo must send this package list to the administrator; do not run it yourself.

ShellCheck may be in an approved additional repository such as EPEL, depending on server setup. Administrators decide whether repositories are enabled. Do not add repositories, bypass policy, or modify SELinux/firewalld.

## Detailed command explanations

The required core tools support workshop scripts; optional utilities such as `vim-enhanced`, `nano`, `tree`, `curl`, `wget`, and `dos2unix` are listed separately. `openssh-clients` provides outbound `ssh`; `openssh-server` provides `sshd` and is not required merely to connect to the lab.

## Practical scenarios and expected output

`rpm -q bash` might print `bash-5.1...`; version suffix varies. A missing package is reported explicitly. After approved installation, query again. RPM confirms package database state but does not guarantee every command works.

## Verification procedures

Repeat the RPM query, run the command lookup, and execute `bash --version`, `git --version`, `ssh -V`, and `shellcheck --version`. Run [the readiness validator](validate_linux.sh).

## Common errors

- `This system is not registered` or repository errors: administrator must check subscription/repository configuration.
- `No match for argument: ShellCheck`: package unavailable in enabled repositories; administrator decides approved source.
- `sudo: ... not in sudoers`: request assigned permissions; do not bypass.
- Host is not supported version 9: report it before installing anything.

## Troubleshooting

Provide the administrator with OS release, exact package name, and error text. Do not run package commands locally on macOS, enable repositories, or make firewall/security-policy changes.

## Acceptance criteria

- [ ] Distribution/version is one of the supported targets.
- [ ] Required RPMs and commands are present.
- [ ] Optional misses are understood.
- [ ] No unauthorized package, repository, or system configuration changes were made.

## Knowledge check

1. What does `rpm -q` do?
2. Which package provides an SSH client?
3. Who should enable EPEL or other repositories?

## Suggested Copilot learning prompts

- “Explain the output from `rpm -q` and identify missing packages without suggesting that I install them myself.”
- “Explain the difference between OpenSSH client and server packages.”
