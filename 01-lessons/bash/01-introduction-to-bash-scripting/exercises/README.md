# Student Exercise: `system_report.sh`

**Type:** Required classroom exercise for Lesson 01  
**Environment:** Assigned RHEL-compatible Linux lab  
**Submission path:** `03-exercises/session-01/system_report.sh`  
**Safety:** Read-only; the script must not change system state

## Real-world scenario

You are helping investigate a support request and need to provide a short system context report. Another administrator should be able to tell which account, host, and working directory produced the report, along with the operating-system kernel name and Bash version. Create a script that reports this information without changing files, accounts, or system configuration.

## Requirements

Create `system_report.sh` at this exact path in your own authorized workshop repository or branch:

```text
03-exercises/session-01/system_report.sh
```

The script must:

1. Begin with a Bash shebang.
2. Display the current date and time.
3. Display the hostname.
4. Display the current username.
5. Display the operating-system/kernel name.
6. Display the current working directory.
7. Display the Bash version.
8. Use clear labels for all six values.
9. Be read-only. Do not create or delete files, modify accounts, or change configuration when the script runs.

Use the lesson examples to learn the required techniques, but combine them yourself to produce the report. The three examples are intentionally not complete versions of this exercise.

## Create the submission directory

Start from the root of your own authorized repository, not from a random directory. Confirm your location with:

```bash
pwd
```

`pwd` prints the current working directory and takes no option or argument here. It should identify the root of the repository where you are authorized to save your work.

Create the destination directory if it does not already exist:

```bash
mkdir -p 03-exercises/session-01
```

- `mkdir` is the command that creates directories.
- `-p` tells it to create any missing parent directories and not complain if the target directory already exists.
- `03-exercises/session-01` is the relative path, interpreted from the current directory.

This command changes only your own repository working tree by creating the exercise directory; it does not change Linux accounts or system configuration. Then create `system_report.sh` at that path using your editor. Do not put the file in the Lesson 01 examples folder.

## Work in steps

1. Write pseudocode listing the six report fields and the command or Bash variable that can provide each value.
2. Test the information-gathering commands individually in the lab terminal.
3. Start the script with a Bash shebang and comments describing its purpose.
4. Use labels and a formatting command to print one field per line.
5. Combine command substitution and quoted values where appropriate.
6. Validate syntax and run ShellCheck before executing the script.
7. Compare your results with the expected format and explain any differences.

### Hints

- `date` provides the current date and time.
- `hostname` provides the host name.
- `whoami` displays the effective username.
- `uname -s` reports the kernel name, usually `Linux` in the lab. It does not report whether the distribution is RHEL, Rocky Linux, or AlmaLinux.
- `pwd` prints the current working directory.
- `BASH_VERSION` is set when Bash is executing the script.
- `$(command)` runs a command and substitutes its output. Put the expression inside double quotes when passing its result as one argument.
- Use a format string with a string placeholder for each value you print. Review the [lesson syntax explanations](../README.md#bash-syntax-used-in-this-lesson) rather than copying a complete script.
- The value of `SHELL` usually reflects the configured login shell; it is not a substitute for `BASH_VERSION` in this script.

Do not copy a finished solution from another student, Copilot, or another source. You must be able to explain each line you write.

## Expected output

The values are examples and will differ on your system:

```text
System report
-------------
Date and time: <current date and time>
Hostname: linux-lab-01
Username: student
Operating system: Linux
Working directory: /home/student/bashtothefuture
Bash version: 5.1.8(1)-release
```

Replace the date placeholder with the actual output. Hostname, username, path, timezone, date format, and Bash version are environment-dependent. All six labeled values must appear.

## Validation instructions

Run these commands from the repository root or the exercise directory as indicated. In the first command, the argument is the path relative to the repository root:

```bash
bash -n 03-exercises/session-01/system_report.sh
```

`bash` starts the Bash interpreter; `-n` asks it to read and check syntax without executing commands; the remaining argument names the script file. If you are already in the exercise directory, use `bash -n system_report.sh` instead.

Run ShellCheck from the repository root:

```bash
shellcheck 03-exercises/session-01/system_report.sh
```

`shellcheck` is the analyzer command; the path is its input file. It reports likely shell mistakes and does not execute the script. Review each diagnostic rather than suppressing it without understanding why.

Run the script from the repository root:

```bash
bash 03-exercises/session-01/system_report.sh
```

The first word starts Bash; the path is the script argument. This method does not require the executable permission to be set. Direct execution and executable permissions are covered in Lesson 02.

## Troubleshooting

- **`bash -n` reports a syntax error:** Read the line number in the diagnostic and check quotes, parentheses, and line endings. Syntax checking does not prove that the output is correct.
- **Bash is not found:** In the assigned lab, check `command -v bash`. On Windows, use Git Bash rather than PowerShell. On macOS, compare `/bin/bash --version` with `bash --version` and check `command -v bash`; macOS may include Apple's Bash 3.2 and a newer Homebrew Bash.
- **Unexpected command path after changing PATH:** Zsh may cache command locations; run `rehash` in Zsh. Bash can clear its remembered paths with `hash -r`. Then check `command -v bash` again.
- **The script reports a blank Bash version:** Make sure the file has a Bash shebang and run it using `bash path/to/system_report.sh`.
- **`^M`, bad interpreter, or a CRLF diagnostic appears:** In VS Code, change the file's line-ending control to `LF` and save. Rerun syntax checking.
- **An output is missing or confusing:** Compare each label with the required fields. Test the relevant command alone, then check how its output is passed to the formatting command.
- **ShellCheck reports an issue:** Read the code and diagnostic, apply a correction you understand, and rerun ShellCheck. Do not use blanket suppression.
- **The script changes something:** Stop running it. Review and remove any state-changing command; this exercise must remain read-only.

## Acceptance criteria

- [ ] `03-exercises/session-01/system_report.sh` exists in your own authorized working repository or branch.
- [ ] The file begins with a Bash shebang and uses readable labels.
- [ ] Date/time, hostname, username, operating-system/kernel name, working directory, and Bash version are displayed.
- [ ] `bash -n` succeeds.
- [ ] ShellCheck has been run; diagnostics are resolved or discussed with the instructor.
- [ ] The script runs successfully in the assigned Linux lab.
- [ ] The script makes no system or account changes.
- [ ] You can explain the purpose of each command, argument, and expansion you used.

## Reflection questions

1. Which report values came from commands, and which came from a Bash variable?
2. Why should a script be tested in the Linux lab even if it runs on your personal computer?
3. What is the difference between the configured `SHELL` value and the Bash version executing the script?
4. How could a read-only report help an administrator investigate a problem?

## Git checkpoint and submission workflow

Use this workflow only in a repository or branch where you are authorized to contribute. Push to **your own authorized repository or assigned branch**, never directly to the instructor's repository. If you do not have an authorized remote or branch, stop and ask the instructor how to access your personal fork or submission repository.

From the repository root, first inspect the configured remotes and branch:

```bash
git remote -v
git branch --show-current
git status --short
```

- `git remote -v` lists remote names and their fetch/push URLs. `-v` means verbose. Confirm that the push URL points to your authorized repository; do not push if it points only to the instructor's repository.
- `git branch --show-current` prints the name of the current branch. `--show-current` requests only that name; it does not change branches.
- `git status --short` summarizes modified, staged, and untracked paths. `--short` requests a compact display.

If your instructor requires a dedicated branch and you are not already on it, create one:

```bash
git switch -c lesson-01-system-report
```

`git switch` changes the current branch. `-c` creates the branch before switching to it. `lesson-01-system-report` is the new branch name. If that branch already exists, do not repeat this command; ask how to select the authorized existing branch.

Review only your exercise:

```bash
git diff -- 03-exercises/session-01/system_report.sh
```

`git diff` displays changes to tracked files; `--` separates options from the path argument so Git treats the following text as a file path. A newly created untracked file will not appear in this diff, so inspect it in your editor before staging. After staging, use the staged diff below to review the actual content Git will commit.

Stage only the exercise file and inspect the staged version:

```bash
git add -- 03-exercises/session-01/system_report.sh
git diff --cached --check
git diff --cached -- 03-exercises/session-01/system_report.sh
git status --short
```

- `git add` stages the selected file for a future commit; `--` separates options from the file path.
- `git diff --cached` displays staged changes; `--check` checks staged changes for whitespace errors. The next command uses `--` to separate options from the path.
- `git status --short` confirms which paths are staged or still untracked/modified. Make sure no unrelated files are staged.

Commit after reviewing:

```bash
git commit -m "Add system report exercise"
```

`git commit` records the staged snapshot in local history. `-m` supplies the commit message; the quoted words describe the change. A commit does not upload anything.

Only after confirming the push URL belongs to your authorized repository, push your branch:

```bash
git push -u origin lesson-01-system-report
```

`git push` sends the named local branch to a remote; `origin` is a conventional remote name and must match one shown by `git remote -v`; `lesson-01-system-report` is the branch name. `-u` sets the remote branch as the upstream for this local branch, so later pushes can use the configured destination. If your authorized remote or branch has another name, use the names supplied by your instructor. Never push to the instructor's repository unless explicitly authorized.
