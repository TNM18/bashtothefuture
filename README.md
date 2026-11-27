
# Bash to the Future

## Yellow Tail Tech | Infrastructure Operations

Welcome to Bash to the Future, a project-based workshop that teaches Bash scripting through Linux user administration and employee offboarding automation. Students build practical scripts incrementally, test them in a RHEL-compatible Linux lab, and use Git, GitHub, and Copilot to support—not replace—their Bash learning.


## Workshop Mission

The primary objective is to teach you to design, write, test, and explain Bash scripts for Linux user administration, culminating in `poofuser.sh`, an employee offboarding automation tool.

You will learn through a sequence of practical scripting exercises and a final project. Git and GitHub support version control and collaboration; Copilot Free is configured during required onboarding as a learning aid. Neither substitutes for understanding, writing, testing, and explaining your Bash code.

## Learning Objectives

By the end of this workshop, you should be able to:

- Write, explain, troubleshoot, and validate Bash scripts for Linux administration.
- Use variables, quoting, conditionals, test operators, functions, loops, and command-line argument parsing.
- Reason about exit statuses, standard streams, redirection, pipes, validation, and error handling.
- Inspect Linux user and account information and safely automate account administration.
- Protect system and service accounts and apply least privilege to destructive operations.
- Develop and test `poofuser.sh` for employee offboarding, including dry-run and archive verification.
- Use Git branches, commits, and merges, and collaborate through GitHub pull requests.
- Use Copilot thoughtfully as support while retaining ownership of the code.

## Technology Stack

| Technology | Purpose |
|---|---|
| Linux | Automation and execution environment |
| Bash | Scripting language |
| Git | Version control |
| GitHub | Source code management and collaboration |
| Visual Studio Code | Code development |
| GitHub Copilot Free | Required onboarding setup; learning support |
| OpenSSH | Remote Linux access |
| ShellCheck | Bash script analysis |

## Getting Started

Students must configure a personal workstation (macOS, Windows, or a supported Linux desktop) and their assigned Linux lab environment. Complete both setups and the [final student readiness checklist](00-getting-started/software-checklist.md) before beginning Lesson 01. VS Code and Copilot are required on the workstation, not on the lab server.

### macOS Users

Follow the [macOS Setup Guide](00-getting-started/macos/README.md).

### Windows Users

Follow the [Windows Setup Guide](00-getting-started/windows/README.md).

### Linux Desktop Workstation Users

Follow [Linux software setup](00-getting-started/linux/software-installation.md), [Linux VS Code installation and configuration](00-getting-started/linux/vscode-installation.md), and the [Linux workstation SSH instructions](00-getting-started/common/github-authentication.md#linux-workstation-ssh-setup). These instructions require a supported graphical desktop for VS Code; they are not instructions to install a desktop environment on the assigned lab server.

### All Students

Review the [Getting Started Guide](00-getting-started/README.md).

**Set up your workshop repository:** follow the [Fork and Clone Setup Guide](00-getting-started/common/repository-setup.md) after configuring GitHub SSH authentication. You will work in your own fork, with the instructor repository configured as `upstream`.

Complete the [Final Student Readiness Checklist](00-getting-started/software-checklist.md) before beginning Lesson 01. Onboarding prepares your environments; it does not ask you to write a Bash script or practice Git file operations.

Complete these setup guides:

- Personal workstation: [general software checklist](00-getting-started/software-checklist.md), plus the matching [macOS](00-getting-started/macos/README.md), [Windows](00-getting-started/windows/README.md), or [Linux desktop](00-getting-started/linux/vscode-installation.md) instructions above.
- Linux lab: [Linux lab setup guide](00-getting-started/linux/README.md) and [Linux software checklist](00-getting-started/linux/software-checklist.md).

Required classroom setup:

- A GitHub account.
- Git installed on your computer.
- A personal fork and local clone of the workshop repository.
- Visual Studio Code.
- Access to a Linux training environment.
- An SSH client.

Git and GitHub are taught progressively through practical Bash scripting activities, not as separate courses. The personal workstation is the primary development environment; the Linux lab is the primary execution and testing environment. The development path is personal workstation → GitHub personal fork → Linux lab server. Students will practice this workflow during Bash lessons, not during onboarding. GitHub Copilot Free supports development, explanations, and troubleshooting; students must understand and explain their own code. No paid subscription is required.

## Course Navigation

| Section | Description |
|---|---|
| [00 - Getting Started](00-getting-started/) | Configure your development environment |
| [01 - Lessons](01-lessons/) | Learn Bash scripting and use Git and GitHub in context |
| [02 - Labs](02-labs/) | Complete guided technical activities |
| [03 - Exercises](03-exercises/) | Practice independently |
| [04 - Projects](04-projects/) | Build real-world automation scripts |
| [05 - Challenges](05-challenges/) | Solve troubleshooting scenarios |
| [06 - Resources](06-resources/) | Access cheat sheets and references |
| [07 - Final Project](07-final-project/) | Build an employee offboarding automation tool |
| [08 - AI-Assisted Scripting](08-ai-assisted-scripting/) | Learn to work with GitHub Copilot |

## Project-Based Workshop Sessions

Each session builds practical Bash skills toward the final offboarding project. The named script exercises are required classroom work. Optional independent learning may extend or personalize practice, but does not replace required exercises or the final project.

### Session 1 - Bash and Git Fundamentals

Required classroom material:

- Bash script structure, pseudocode, shebangs, and executable permissions
- Variables, secure quoting, and conditionals
- String, numeric, and file test operators
- Exit statuses and their role in script success and failure
- Standard input (stdin), standard output (stdout), and standard error (stderr)
- File descriptors 0 (stdin), 1 (stdout), and 2 (stderr)
- Pipes and redirection
- Git fundamentals: `clone`, `status`, `add`, `commit`, `push`, and `pull`
- Development environment validation
- Practical exercise: `file_processor.sh`

### Session 2 - Building Smarter Bash Scripts

Required classroom material:

- Functions, global and local variables, and usage functions
- Root privilege verification and UID validation
- Positional parameters, `case` statements, `getopts`, `OPTIND`, arithmetic expansion, and `shift`
- Loops for processing repeated input
- Git branches and merging
- Practical exercise: `process_args.sh`

### Session 3 - Linux User Administration and Automation

Required classroom material:

- Linux account data in `/etc/passwd`; account inspection with `id` and `getent`
- Data extraction with `cut` and command substitution
- Directory validation and creation with `mkdir`
- File archiving with `tar` and `gzip`
- Account aging with `chage` and account removal with `userdel`
- Error handling and script validation
- GitHub pull requests as a review and collaboration workflow
- Practical exercise: `user_info.sh`

### Session 4 - Final Automation Project

Required classroom material:

- Combine concepts from the previous sessions to design, implement, and test `poofuser.sh`.
- Review account safety, destructive actions, archive integrity, dry-run behavior, and meaningful exit statuses.
- Validate Bash syntax, run ShellCheck, and perform functional tests before accepting project work.

Required `poofuser.sh` behavior:

- Expire the account by default; delete it only when `-d` is requested.
- Remove the home directory only when `-r` is supplied together with `-d`.
- Support home-directory archiving with `-a`.
- When `-a` is requested for a user, create and verify that user's
  archive before performing any account modification or deletion for
  that user. If archive creation or verification fails, report the
  error and do not modify that user's account.
- Accept multiple usernames and validate each account.
- Verify root privileges and protect system and service accounts.
- Verify an archive before any destructive account operation.
- Provide meaningful exit statuses and correctly use standard output and standard error.
- Quote variable expansions, support dry-run operation, pass `bash -n` and ShellCheck, and pass functional tests.

Optional independent learning:

- Explore additional safe test cases, improve documentation, or investigate alternative Bash approaches.
- Use Copilot for explanations or review if desired; verify every suggestion and be prepared to explain the final script.

## How to Use This Repository

For each required classroom activity:

1. Start with the administration scenario and identify the Bash problem to solve.
2. Read the concept explanation and consider why it matters to a Linux System Administrator.
3. Predict the demonstration's behavior before running it.
4. Build and test the required exercise or project incrementally in the Linux lab.
5. Validate behavior, review errors, and explain your decisions.
6. Use Git to checkpoint work and GitHub workflows to collaborate when required.
7. Attempt optional independent learning only after required classroom work is complete.

## AI-Assisted Learning

GitHub Copilot Free setup is required during onboarding, but a paid subscription is not. Copilot can support Bash learning; it is not a substitute for instruction, hands-on scripting, or student reasoning.

Use AI to:

- Explain unfamiliar commands.
- Understand command options and arguments.
- Identify problems in your scripts.
- Generate testing scenarios.
- Review code for security issues.
- Improve documentation.

Do not submit code that you cannot explain.

Always review and test AI-generated code before executing it.

## Linux Security Standards

Throughout this workshop:

- Never hardcode passwords or credentials.
- Never commit private SSH keys.
- Do not disable SELinux or firewalld.
- Validate user input.
- Follow the principle of least privilege.
- Protect system and service accounts.
- Test destructive operations in dedicated lab environments.
- Never execute unreviewed scripts on production systems.

## Final Capstone Project

The final project is `poofuser.sh`, a Bash employee offboarding tool. It must:

- Expire accounts by default; delete accounts only with `-d`.
- Remove a home directory only when `-r` is used together with `-d`.
- Support home-directory archiving with `-a`.
- When `-a` is requested for a user, create and verify that user's
  archive before performing any account modification or deletion for
  that user. If archive creation or verification fails, report the
  error and do not modify that user's account.
- Accept multiple usernames and validate account existence.
- Verify root privileges and protect system and service accounts.
- Verify archives before destructive operations.
- Provide meaningful exit statuses and correctly use standard output and standard error.
- Quote variable expansions and support dry-run operation.
- Pass Bash syntax validation, ShellCheck, and functional testing.

## Workshop Philosophy

Understand before you automate.

Validate before you execute.

Test before you deploy.

Document what you build.

## About This Workshop

Developed for Yellow Tail Tech students preparing for careers in Linux System Administration, Infrastructure Operations, and IT Automation.

Bash to the Future | Yellow Tail Tech
