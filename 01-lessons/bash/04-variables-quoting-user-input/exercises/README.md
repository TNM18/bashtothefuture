# Student Exercise: `employee_details.sh`

**Type:** Required classroom exercise for Lesson 04
**Submission path:** `03-exercises/session-01/employee_details.sh`
**Development environment:** Personal computer using VS Code and Bash or Git Bash
**Validation environment:** Assigned RHEL-compatible Linux lab
**Safety:** Use fictional data only; no system changes

## Real-world scenario

An operations team wants a simple, temporary report for a fictional onboarding request. The script will ask for a display name, team, and role, then print the values clearly for review. Some values contain spaces. This is a data-handling practice exercise only: it does not create accounts or grant access.

## Requirements

Create `employee_details.sh` at the exact submission path in your personal fork on `main`. It must:

1. Use a Bash shebang and a short purpose comment.
2. Collect fictional display name, team, and role values from the user.
3. Use `IFS= read -r -p 'prompt' variable_name` for each input so backslashes and leading/trailing whitespace are preserved.
4. Display all collected values with clear labels.
5. Preserve values containing spaces, including leading/trailing spaces, and literal backslashes.
6. Use quoted variable expansions as command arguments.
7. Contain no passwords, Social Security numbers, real employee data, or sensitive information.
8. When run, make no account, file, or system configuration changes.
9. Pass `bash -n` and ShellCheck.

Do not copy the full collection/report implementation from examples. Examples each demonstrate only part of the techniques needed.

## Create the destination directory

From your own authorized repository root, run `pwd` to print the current working directory and verify your location. If necessary:

```bash
mkdir -p 03-exercises/session-01
```

`mkdir` creates directories; `-p` creates missing parent directories and tolerates an existing path; the final argument is the repository-relative destination. Create the script using your editor.

## Step-by-step guidance

1. Write down the three fictional fields and choose variable names.
2. Add a Bash shebang and purpose comment.
3. Add one prompt and input variable at a time.
4. Use `IFS= read -r -p 'prompt' variable_name`; the destination is a variable name without `$`.
5. Print one labeled value at a time, quoting every expansion.
6. Run syntax checking and ShellCheck.
7. Test ordinary fictional values, an empty line, leading/trailing whitespace, spaces, and a harmless backslash.
8. Confirm the script only reads and prints data.

### Hints

- Use generic inputs such as `Example Analyst`, `Platform Operations`, and `Systems Analyst`.
- The prompt is not a validation rule; focus on storing and displaying exactly what was entered.
- `IFS=` before `read` preserves leading/trailing whitespace; `-r` keeps backslashes literal; `-p` prints a prompt when reading from a terminal.
- Single quotes around a prompt keep its text literal; double quotes around an expansion preserve the entered value as one argument.
- For detailed explanations, review the [variables and input lesson](../README.md).

## Expected output

The interaction should resemble this, with the three fictional values entered by you:

```text
Fictional display name: Example Analyst
Fictional team: Platform Operations
Fictional role: Systems Analyst
Employee details
Display name: Example Analyst
Team: Platform Operations
Role: Systems Analyst
```

The exact prompt wording may differ, but all values must remain intact. When checking values with spaces at their edges, look carefully for the entered whitespace in the report. Do not submit a completed sample as your own work.

## Validation instructions

From the repository root:

```bash
bash -n 03-exercises/session-01/employee_details.sh
shellcheck 03-exercises/session-01/employee_details.sh
bash 03-exercises/session-01/employee_details.sh
```

`bash -n` asks Bash to parse the file without running it. `shellcheck` analyzes the script without executing it. `bash PATH` starts Bash and passes the path as its script input. Enter fictional values when prompted.

Also test these cases interactively:

- Press Enter at a prompt to submit an empty line. The exercise displays that field as empty; it does not validate or reject it.
- Enter values with spaces, a literal backslash, and leading/trailing spaces to verify preservation.
- Press Ctrl-D on an empty prompt to observe EOF. `read` returns nonzero when no line is available; handling failures is covered in later lessons.

To supply representative values without typing, use this test from the repository root:

```bash
printf '%s\n' '  Example Analyst\Ops  ' ' Platform Operations ' '' | bash 03-exercises/session-01/employee_details.sh
```

`printf` sends three input lines to the script through `|`: a display name with edge spaces and a backslash, a team value with spaces, and an empty role. Since the script reads from a pipe rather than the terminal, `read -p` prompts are not displayed. The report should still show the entered values intact. `printf` and pipes were introduced in earlier lessons; review [Lesson 01](../../01-introduction-to-bash-scripting/README.md) if needed.

## Troubleshooting

- **Input is blank unexpectedly:** Confirm that the `read` destination is a plain variable name and that you pressed Enter.
- **Spaces disappear or values split:** Quote variable expansions when printing or passing them to a command.
- **Backslash behavior is unexpected:** Confirm that you used `read -r`.
- **Leading or trailing spaces disappear:** Confirm the input uses `IFS= read -r`.
- **A prompt is missing during the `printf` test:** Prompts from `read -p` are displayed for terminal input, not redirected input such as a pipe.
- **Empty input is mistaken for EOF:** Pressing Enter supplies an empty line; Ctrl-D at an empty prompt sends EOF.
- **Bash reports an assignment error:** Remove spaces around the assignment operator.
- **ShellCheck warns about an unquoted value:** Review whether the expansion could contain spaces or wildcard characters; quote it unless you have a clearly explained reason not to.
- **Sensitive data was entered:** Stop and do not commit it. Remove it from the working file and any staged changes; notify the instructor if it may have been shared.

## Acceptance criteria

- [ ] Script exists at `03-exercises/session-01/employee_details.sh`.
- [ ] It collects and displays three fictional fields with labels.
- [ ] Values containing spaces, including leading/trailing whitespace, and backslashes are preserved.
- [ ] `IFS= read -r -p` is used for input and expansions are quoted.
- [ ] Empty input and EOF behavior have been tested and distinguished.
- [ ] `bash -n` and ShellCheck pass.
- [ ] No real personal or secret information is included.
- [ ] The script does not change system state.
- [ ] The student can explain assignment, quoting, and input syntax used.

## Reflection questions

1. Which test value proved that spaces were preserved?
2. What changes when you omit `-r` from `read`?
3. Why are prompts and validation different?
4. Which values would be inappropriate to collect in this exercise?

## Git submission instructions

The development path is personal computer → personal GitHub fork → Linux lab server. Use your personal fork's `main` branch. Never push directly to the instructor's repository. Run `git remote -v` to list remote names and fetch/push URLs; `-v` means verbose. A remote is a named connection to another repository. Verify that `origin` points to your fork before uploading.

```bash
git branch --show-current
git remote -v
git status --short
git diff --cached --stat
```

`git branch --show-current` uses `--show-current` to print the currently checked-out branch name; it must show `main`. `git remote -v` lists remote names and URLs; confirm `origin` points to your personal fork. `git status --short` uses `--short` to compactly report staged, unstaged, and untracked changes. `git diff --cached --stat` compares staged content and uses `--stat` to summarize changed files and line counts; no output means nothing is staged. Stop and ask the instructor if you are not on `main`, `origin` is wrong, or unrelated changes are staged.

After confirming those checks, stage only the exercise and inspect what is staged:

```bash
git add -- 03-exercises/session-01/employee_details.sh
git diff --cached --name-only
git diff --cached --stat
git diff --cached --check
git diff --cached -- 03-exercises/session-01/employee_details.sh
git commit -m "Add employee details exercise"
git push -u origin main
```

- `git diff --cached --name-only` lists staged paths. Before committing, confirm its only entry is `03-exercises/session-01/employee_details.sh`.
- `git diff --cached --stat` summarizes staged changes; confirm the summary contains only the exercise.
- `git status --short` prints a compact worktree summary.
- `git remote -v` lists remote names and URLs; `-v` requests verbose output. Confirm `origin` points to your personal fork before pushing.
- `git diff -- PATH` reviews unstaged changes; `--` ends option parsing. New untracked files do not appear in this diff before staging, so inspect them in your editor too.
- `git add -- PATH` stages only the named exercise; `--` identifies the end of options.
- `git diff --cached --check` checks the staged patch for whitespace issues; `git diff --cached -- PATH` displays the staged file.
- `git commit -m "..."` creates a local commit; `-m` provides its message.
- `git push -u origin main` sends the `main` branch to `origin`; `-u` sets its upstream tracking branch. Never push to an unauthorized destination. If any unrelated file is staged, stop before committing and ask the instructor.

After pushing from the personal computer, connect to the Linux lab. Before retrieving anything, verify the current branch and worktree:

```bash
git branch --show-current
git status --short
git diff --cached --stat
```

Confirm the branch is `main` and the working tree is clean, with no staged or uncommitted changes. If the branch is incorrect or there are unexpected changes, stop and ask the instructor; do not pull over them. Only after these checks pass, retrieve the update:

```bash
git pull --ff-only origin main
bash -n 03-exercises/session-01/employee_details.sh
shellcheck 03-exercises/session-01/employee_details.sh
bash 03-exercises/session-01/employee_details.sh
```

`git pull --ff-only origin main` retrieves from the `main` branch on `origin` and updates the current branch only if Git can move it forward without a merge commit; `--ff-only` prevents an automatic merge if histories diverged. Resolve syntax errors before execution and review ShellCheck findings. A push only shares the file with GitHub; it does not prove the script passed Linux testing. If it fails, correct it locally, commit, push, pull, and test again. Do not force-push or discard Linux work to bypass a problem.

## Copilot learning prompts

1. “Quiz me on the difference between single and double quotes using harmless sample values.”
2. “Suggest test inputs containing spaces and backslashes; do not write the exercise.”
3. “Review my own variable assignments for spacing and naming issues.”
4. “Explain what `read -r -p` does, one option at a time.”
5. “Check whether my report could expose sensitive information and explain why.”

## Git checkpoint and `poofuser.sh` connection

Stage only your exercise and explain how quoting preserves a username or path as one argument. This is a foundational safety habit for the later `poofuser.sh` project, which will handle multiple account names and filesystem paths.
