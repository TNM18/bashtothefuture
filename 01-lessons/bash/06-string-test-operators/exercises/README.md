# Student Exercise: `account_input_validator.sh`

**Type:** Required classroom exercise for Lesson 06

**Submission path:** `03-exercises/session-01/account_input_validator.sh`

**Environment:** Develop on your personal workstation; retrieve and validate on the assigned RHEL-compatible Linux lab. Git Bash is suitable for initial practice.

**Safety:** Use fictional values only. Do not create, modify, or remove accounts or system configuration.

## Real-world scenario

An infrastructure team receives a fictional employee account request. Before an administrator reviews or processes it, the script must check that the request includes a username, department, and requested account status. It reports missing or unexpected values but does not process the request or make changes.

## Requirements

Create `account_input_validator.sh` at the exact submission path in your own authorized repository or branch. It must:

1. Start with a Bash shebang and include a brief purpose comment.
2. Use clearly named variables or safely collected fictional values for a username, department, and requested account status.
3. Detect unset or empty required values and print a clear, field-specific message for each missing field.
4. Accept exactly the lowercase status values `active` and `pending`. Report every other status as unexpected; comparisons are case-sensitive.
5. Use appropriate string operators, such as `-z`, `-n`, `=`, `==`, and/or `!=`, and explain why they match the checks.
6. Quote variable expansions in test expressions.
7. Print clear messages for a complete request and for missing or unexpected values.
8. Test and record all ten cases in the validation matrix, including both accepted statuses, each empty field, an unset variable, an unexpected status, incorrect capitalization, a whitespace-only username, and multiple missing fields.
9. Perform no account, file, or system configuration changes.
10. Pass `bash -n` and ShellCheck.

Use only fictional sample values. You may choose whether to assign them or collect them. The account-status policy is fixed: accept exactly `active` and `pending`; all other strings are unexpected. Do not copy a complete example or ask Copilot to write the solution. A nonempty string is not automatically a valid username or department.

## Create the destination directory

From your own authorized repository root, confirm your location with `pwd`. If needed:

```bash
mkdir -p 03-exercises/session-01
```

`mkdir` creates directories; `-p` creates missing parent directories and tolerates an already existing target; the final argument is the repository-relative path. Create and edit the script in your editor.

## Step-by-step guidance

1. Decide how the script will receive fictional values. Reusing the `read` techniques from [Lesson 04](../../04-variables-quoting-user-input/README.md) is optional; do not collect real employee data.
2. List the required fields and use the exact allowed status strings: lowercase `active` and `pending`.
3. Plan a distinct message for each missing field and a different message for an unsupported account status.
4. Write down what should happen for a populated field, an empty field, an unset field, and a whitespace-only field. Plan an explicit test for unset state.
5. Choose string operators that express each rule. Remember: `-n` checks length, not validity; `-z` does not trim whitespace.
6. Quote variable expansions and separate missing-value checks from status allow-list checks.
7. Run syntax checking and ShellCheck.
8. Change only your fictional test inputs and record all ten test results.
9. Confirm the script only reports results and contains no account-management or configuration-changing commands.

### Hints

- Translate each requirement into plain language before writing a test.
- Use `-z` to detect a zero-length value and `-n` only when you need to test that some characters exist.
- Use `=` for portable string equality in `test` or `[ ]`; Bash `[[ ]]` accepts both `=` and `==`.
- String equality is case-sensitive: accept `active` and `pending` in lowercase only. `Active` and `Pending` are unexpected.
- A value containing spaces is not empty. With basic `-z`/`-n` tests, a username made of three spaces is nonempty; document that behavior. Rejecting whitespace-only input may be an optional extension, but do not assume `-n` rejects it.
- If you use `set -u`, handle unset variables safely. `${NAME-}` is POSIX-compatible expansion; `[[ -v NAME ]]` requires Bash 4.2 or later.
- Do not use `sudo`, `useradd`, `usermod`, `userdel`, or commands that edit system configuration.
- See the [Lesson 06 explanation](../README.md) for operator syntax and troubleshooting.

## Expected behavior

The script should report that a request is ready for review only when username and department are supplied and the status is exactly `active` or `pending`. An unset or empty username, department, or status must produce a field-specific message. A nonempty status other than those two exact lowercase values—including `Active`—must be reported as unexpected. Record how your script handles a username consisting of three spaces; rejecting it is an optional extension.

Example output intent (write your own messages):

```text
Request is complete for review.
```

```text
Department is required.
Requested account status is not recognized.
```

These are illustrative messages only; they are not an implementation or a complete output specification. Your messages should make the issue clear to the reviewer.

## Validation instructions

From the repository root:

```bash
bash -n 03-exercises/session-01/account_input_validator.sh
shellcheck 03-exercises/session-01/account_input_validator.sh
bash 03-exercises/session-01/account_input_validator.sh
```

`bash -n` parses the script without running its commands. `shellcheck` analyzes the file. `bash PATH` starts Bash and reads the named script. Run and record each of these ten fictional cases:

| Test | Username | Department | Requested status | Expected behavior | Observed |
|---|---|---|---|---|---|
| 1 | `jrivera` | `Infrastructure` | `active` | complete for review | |
| 2 | `jrivera` | `Infrastructure` | `pending` | complete for review | |
| 3 | empty | `Infrastructure` | `active` | username-specific required message | |
| 4 | `jrivera` | empty | `active` | department-specific required message | |
| 5 | `jrivera` | `Infrastructure` | empty | status-specific required message | |
| 6 | unset | `Infrastructure` | `active` | username-specific required message; no unset-expansion error | |
| 7 | `jrivera` | `Infrastructure` | `disabled` | unexpected-status message | |
| 8 | `jrivera` | `Infrastructure` | `Active` | unexpected-status message (case-sensitive policy) | |
| 9 | three spaces | `Infrastructure` | `active` | document behavior; basic `-n` treats username as nonempty | |
| 10 | empty | unset | empty | field-specific messages for all missing values | |

If you choose a different required variable for Test 6, update the expected field-specific message but still test an unset required variable safely. If you use fixed sample assignments, change only those values between runs and restore your intended default afterward. Never use real employee information. The whitespace-only test must be documented; rejecting it is optional at this lesson level.

## Common mistakes

- Assuming `-n` validates a username instead of checking that it has at least one character.
- Treating a string of spaces as empty.
- Forgetting that comparisons are case-sensitive.
- Accepting status spellings other than the exact lowercase `active` and `pending`.
- Using `==` in `test` or `[ ]` and assuming it is portable; use `=` there.
- Leaving variable expansions unquoted, especially in `[ ]` tests.
- Using `!=` against one status and accidentally treating every other value as valid.
- Printing “ready” after detecting a missing required field.
- Reporting only a generic failure when the requirements call for identifying each missing field.
- Adding commands that change accounts or system files.

## Troubleshooting

- **A blank input passes a test:** Check whether the expression uses `-n` or `-z` and confirm which one expresses the intended condition.
- **An unset value triggers an error with `set -u`:** Use a safe expansion such as `"${NAME-}"` or, in Bash 4.2+, check `[[ -v NAME ]]` before expanding the variable.
- **Whitespace-only text passes `-n`:** That is expected; spaces have nonzero length. Decide explicitly whether to reject whitespace-only input.
- **A valid status is marked unexpected:** Compare exact lowercase spelling and leading/trailing spaces. Only `active` and `pending` are accepted.
- **`[: too many arguments`:** Quote expansions used with `test` or `[ ]`.
- **`[[: command not found`:** Run the script with Bash; `[[ ]]` is Bash-specific.
- **Syntax error near a bracket:** Check `[ ... ]` spacing and closing token, then run `bash -n`.
- **A test reports complete despite a bad field:** Evaluate each condition individually and verify that the accepted-status logic does not mistake “different from one value” for “one of the accepted values.”
- **The script changes the machine:** Stop execution. Remove state-changing commands; this exercise is validation and reporting only.

## Acceptance criteria

- [ ] File exists at `03-exercises/session-01/account_input_validator.sh`.
- [ ] Bash shebang and purpose comment are present.
- [ ] Username, department, and requested account status are checked.
- [ ] Unset and empty username, department, and status values receive clear, field-specific messages.
- [ ] Exactly `active` and `pending` are accepted; all other values, including incorrect capitalization, are unexpected.
- [ ] All ten validation-matrix cases were run and recorded.
- [ ] Whitespace-only username behavior is documented; rejecting it remains optional.
- [ ] Variable expansions in tests are quoted.
- [ ] `bash -n` and ShellCheck pass.
- [ ] No account, file, or system configuration is modified.
- [ ] The student can explain why a nonempty string is not necessarily valid.

## Reflection questions

1. What does `-n` establish about a value, and what does it not establish?
2. How did you tell an unset variable from a variable set to an empty string?
3. What result did your test produce for whitespace-only input? Why?
4. Why is comparing a status against one disallowed value insufficient to define an allow-list?
5. How would a case difference affect your account-status comparison?

## Git submission instructions

Use the development path **personal workstation → personal GitHub fork → Linux lab**, consistent with [repository setup](../../../../00-getting-started/common/repository-setup.md), [Linux environment validation](../../../../00-getting-started/linux/environment-validation.md), and the [Lesson 05 Git workflow](../../05-conditional-statements/exercises/README.md). Work only in your personal fork. Never push to the instructor's repository.

On your personal workstation, verify your current branch, fork remote, and worktree:

```bash
git branch --show-current
git remote -v
git status --short
git diff -- 03-exercises/session-01/account_input_validator.sh
```

Confirm the branch is your authorized student branch and `origin` has your GitHub username and personal-fork repository in the fetch and push URLs. `git branch --show-current` prints the checked-out branch. `git remote -v` uses `-v` (“verbose”) to show remote URLs; verify `origin` is your personal fork. `git status --short` provides a compact list of staged, modified, and untracked paths. Stop if the branch or remote is unexpected or unrelated files are staged. An untracked file is not shown in `git diff`; inspect it in your editor before staging.

Stage only the exercise and inspect the staged snapshot:

```bash
git add -- 03-exercises/session-01/account_input_validator.sh
git diff --cached --name-only
git diff --cached --stat
git diff --cached --check
git diff --cached -- 03-exercises/session-01/account_input_validator.sh
git commit -m "Add account input validator exercise"
git push -u origin STUDENT_BRANCH
```

Replace `STUDENT_BRANCH` with the exact branch name printed by `git branch --show-current`; do not type the placeholder literally.

- `git add -- PATH` stages only the named exercise; `--` ends option parsing so the rest is treated as a path.
- `git diff --cached --name-only` lists staged paths. Confirm only the exercise is present.
- `git diff --cached --stat` summarizes staged files and line counts; `--cached` selects the index and `--stat` requests a summary.
- `git diff --cached --check` checks the staged patch for whitespace errors. `git diff --cached -- PATH` shows the staged file.
- `git commit -m "..."` creates a local commit; `-m` supplies its message.
- `git push -u origin STUDENT_BRANCH` uploads the named branch to your personal-fork remote; `-u` sets its upstream tracking branch. Push only after verifying `origin` and the branch.

On GitHub, open your personal fork and use the branch selector or branch list to locate `STUDENT_BRANCH`. Confirm that the latest commit is the exercise commit you just pushed.

After pushing, connect to the Linux lab and move into your existing repository clone. Verify `origin` and inspect the worktree before fetching:

```bash
git remote -v
git status --short
git diff --cached --stat
git fetch origin
```

`git fetch origin` downloads updates and updates remote-tracking references; it does not update the checked-out local branch. Confirm the worktree is clean and `origin` still points to your personal fork. Choose **one** branch-switching case; do not run both:

**If the student branch does not exist locally:**

```bash
git switch --track origin/STUDENT_BRANCH
```

`git switch` changes the checked-out branch. `--track` creates a local branch based on `origin/STUDENT_BRANCH` and configures it to track that remote branch.

**If the student branch already exists locally:**

```bash
git switch STUDENT_BRANCH
```

This checks out the existing local branch.

In either case, verify the current branch and clean worktree before updating:

```bash
git branch --show-current
git status --short
git pull --ff-only origin STUDENT_BRANCH
git log -1 --oneline
bash -n 03-exercises/session-01/account_input_validator.sh
shellcheck 03-exercises/session-01/account_input_validator.sh
bash 03-exercises/session-01/account_input_validator.sh
```

The current branch must match `STUDENT_BRANCH`, and `git status --short` must show no local changes before pulling; stop if either check fails. `git pull --ff-only origin STUDENT_BRANCH` retrieves that branch and updates the checked-out branch only when Git can fast-forward it. `--ff-only` prevents an automatic merge commit if local and remote histories have diverged. `git log -1 --oneline` shows the latest commit in compact form; confirm it is the exercise commit. The final commands parse, lint, and run the exercise on Linux. Repeat the functional tests with your fictional inputs. Do not force-push or discard unexpected Linux work to bypass a problem.

## Copilot learning prompts

1. “Quiz me on the difference between an unset, empty, whitespace-only, and nonempty value.”
2. “Review my test matrix for missing username, department, and account status cases without writing my script.”
3. “Explain whether my chosen operator checks string length, equality, or inequality.”
4. “Check if my allowed status logic accidentally treats any value other than one status as valid.”
5. “Review my script for accidental account or configuration changes and explain each concern.”

## Connection to `poofuser.sh`

String operators help detect missing usernames and compare explicit options or states, but they do not prove an account exists or may safely be changed. The final `poofuser.sh` project will require account lookups, protection for system/service accounts, privilege checks, safe defaults, dry-run behavior, archive verification before account changes, and functional testing. This exercise builds input-validation habits without performing offboarding.
