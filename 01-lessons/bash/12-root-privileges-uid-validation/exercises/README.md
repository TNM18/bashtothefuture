# Student Exercise: `admin_privilege_preflight.sh`

- **Submission path:** `03-exercises/session-02/admin_privilege_preflight.sh`
- **Environment:** Develop on your workstation and validate in the assigned RHEL-compatible Linux lab. macOS can support initial Bash practice. Git Bash identity values do not establish Windows Administrator privileges.
- **Safety:** This exercise is read-only. Do not run `sudo`, modify account or sudo configuration, change files or permissions, or perform a privileged operation.

## Scenario

An operations team needs a reusable preflight before a later administrative task. Your script must validate its invocation first, then check the effective identity of its own Bash process and report whether the requirement is met. The later task is fictional and must never run.

Design and write the script yourself. This brief defines requirements and observable behavior, not a code template or complete solution.

## Requirements

1. Accept exactly zero positional arguments. Reject any supplied argument, including an empty argument, before checking privileges.
2. Use reusable functions for argument validation and effective-UID validation.
3. Use the actual Bash `$EUID` at run time. Do not decide from `whoami`, `$USER`, or `$LOGNAME`.
4. The privilege function returns status 0 when `$EUID` is zero and status 1 when it is nonzero. The top-level caller decides the script result.
5. Return status 2 for invalid invocation.
6. Never use simulated identity values, environment labels, or command-line input to authorize an action.
7. Never automatically elevate. Do not call `sudo`, `sudo -i`, account-management commands, or security-configuration tools.
8. Perform no account changes, system-configuration changes, permission changes, or other administrative modifications.
9. Keep ordinary reports on stdout and diagnostics on stderr. Check output operations. Unexpected output failures must return nonzero and must not authorize or continue to any later operation.
10. Do not overwrite `$UID` or `$EUID`.

### Exit status contract

| Status | Meaning |
|---:|---|
| 0 | Effective UID is zero |
| 1 | Insufficient privileges |
| 2 | Invalid invocation |

This exercise has its own public status contract. Teaching examples may use a different documented status, such as 77 for a missing-privilege demonstration. Do not copy an example's status into this exercise.

## Exact output contract

These output contracts assume stdout and stderr are functioning. If an output write fails, the script must return nonzero and must not authorize or continue to a later operation.

### Valid invocation, effective UID 0

STDOUT:

```text
Effective UID: 0
Privilege preflight: PASS
```

STDERR: empty
Exit status: `0`

### Valid invocation, nonzero effective UID

Replace `ACTUAL_EUID` with the actual numeric `$EUID` of the running script.

STDOUT:

```text
Effective UID: ACTUAL_EUID
Privilege preflight: FAIL
```

STDERR:

```text
ERROR: effective UID 0 is required.
```

Exit status: `1`

### Invalid invocation

STDOUT: empty

STDERR:

```text
ERROR: this script does not accept arguments.
```

Exit status: `2`

The invalid-invocation result takes precedence over privilege validation: reject arguments without first reporting or testing the effective UID.

## Hints

- Write pseudocode first: validate the argument count; only then validate effective UID; report the selected outcome; do not invoke a later task.
- `$#` is the number of positional arguments. An explicitly supplied empty string still counts as one argument.
- A function's `return` reports a status to its caller. It does not end the script; the top-level logic selects the final exit status.
- Use a conditional around each function call so that a nonzero result is handled intentionally.
- If you use `$?`, capture it as the first command in the relevant branch.
- Use `>&2` for diagnostics, and check the `printf` status.
- Environment variables are inherited labels, not credentials. The process's actual `$EUID` is the identity input for this exercise.
- Example 13 simulates values only as data. It does not change credentials and cannot authorize an operation.
- Example 16 is a separate fictional teaching demonstration with its own status 77; it is not the exercise solution or the exercise's 0/1/2 contract.
- You are not expected to obtain root. Do not use sudo to force the success branch.

## Validation harness

After you create your own exercise script, run this harness from the repository root in Bash. The quoted heredoc starts a dedicated child Bash: its variables, functions, `exit` statements, and EXIT trap stay inside that process and cannot alter the interactive parent shell or replace a parent-shell trap. It captures stdout, stderr, and status separately, then compares the streams byte-for-byte using `run_case`, including for environment-label tests. The root case is selected only when the current process already has effective UID 0; this harness never elevates. Setup failures use status 70 and are reported as harness errors, not student-script test failures.

```bash
bash <<'LESSON12_HARNESS'
exercise=03-exercises/session-02/admin_privilege_preflight.sh

harness_setup_error() {
    if printf 'HARNESS SETUP ERROR: %s\n' "$1" >&2; then
        :
    fi
    exit 70
}

for required_command in bash cmp env mktemp rm; do
    if ! command -v "$required_command" >/dev/null 2>&1; then
        harness_setup_error "required command not found: $required_command"
    fi
done

if [[ ! -f "$exercise" ]]; then
    harness_setup_error "student script not found: $exercise"
fi

test_dir=''
original_test_dir=''

cleanup_harness() {
    local original_status=$?
    local cleanup_status=0
    local cleanup_target=$test_dir

    trap - EXIT

    if [[ -z "$original_test_dir" ||
        "$test_dir" != "$original_test_dir" ||
        "$cleanup_target" != "$original_test_dir" ||
        "$original_test_dir" == / ||
        "$original_test_dir" == "$PWD" ||
        ! -d "$original_test_dir" ||
        -L "$original_test_dir" ]]; then
        printf '%s\n' 'HARNESS CLEANUP ERROR: refusing unsafe temporary-directory cleanup.' >&2 || cleanup_status=1
        cleanup_status=1
    elif rm -rf -- "$cleanup_target"; then
        test_dir=''
        original_test_dir=''
    else
        printf '%s\n' 'HARNESS CLEANUP ERROR: could not remove the temporary directory.' >&2 || cleanup_status=1
        cleanup_status=1
    fi

    if [[ "$original_status" -ne 0 ]]; then
        exit "$original_status"
    fi
    if [[ "$cleanup_status" -ne 0 ]]; then
        exit 1
    fi
    exit 0
}

if test_dir=$(mktemp -d); then
    :
else
    harness_setup_error 'could not create the temporary directory.'
fi
original_test_dir=$test_dir
trap cleanup_harness EXIT

if [[ -z "$test_dir" || ! -d "$test_dir" || -L "$test_dir" ||
    "$test_dir" == / || "$test_dir" == "$PWD" || ! -w "$test_dir" ]]; then
    harness_setup_error 'refusing to use an unsafe or unwritable temporary directory.'
fi

run_case() {
    local label=$1
    local expected_status=$2
    local expected_stdout=$3
    local expected_stderr=$4
    shift 4
    local observed_status
    local stdout_cmp_status
    local stderr_cmp_status
    local stdout_mismatch=0
    local stderr_mismatch=0

    if ! printf '%s' "$expected_stdout" >"$test_dir/expected.stdout" ||
        ! printf '%s' "$expected_stderr" >"$test_dir/expected.stderr" ||
        ! : >"$test_dir/actual.stdout" ||
        ! : >"$test_dir/actual.stderr"; then
        harness_setup_error "could not prepare comparison files for: $label"
    fi
    if "$@" >"$test_dir/actual.stdout" 2>"$test_dir/actual.stderr"; then
        observed_status=0
    else
        observed_status=$?
    fi

    if cmp -s "$test_dir/expected.stdout" "$test_dir/actual.stdout"; then
        :
    else
        stdout_cmp_status=$?
        if [[ "$stdout_cmp_status" -gt 1 ]]; then
            harness_setup_error "could not compare stdout for: $label"
        fi
        stdout_mismatch=1
    fi
    if cmp -s "$test_dir/expected.stderr" "$test_dir/actual.stderr"; then
        :
    else
        stderr_cmp_status=$?
        if [[ "$stderr_cmp_status" -gt 1 ]]; then
            harness_setup_error "could not compare stderr for: $label"
        fi
        stderr_mismatch=1
    fi

    if [[ "$observed_status" -ne "$expected_status" ||
        "$stdout_mismatch" -ne 0 || "$stderr_mismatch" -ne 0 ]]; then
        printf 'FAIL: %s (expected status %s; observed %s)\n' \
            "$label" "$expected_status" "$observed_status" >&2 ||
            harness_setup_error "could not report the result for: $label"
        return 1
    fi
    printf 'PASS: %s (status %s)\n' "$label" "$observed_status" ||
        harness_setup_error "could not report the result for: $label"
}

invalid_stderr=$'ERROR: this script does not accept arguments.\n'
run_case 'one ordinary argument' 2 '' "$invalid_stderr" bash "$exercise" extra || exit $?
run_case 'one empty argument' 2 '' "$invalid_stderr" bash "$exercise" '' || exit $?
run_case 'multiple arguments' 2 '' "$invalid_stderr" bash "$exercise" one two || exit $?
run_case 'argument containing spaces' 2 '' "$invalid_stderr" bash "$exercise" 'two words' || exit $?
run_case 'leading-hyphen argument' 2 '' "$invalid_stderr" bash "$exercise" --help || exit $?
run_case 'literal wildcard argument' 2 '' "$invalid_stderr" bash "$exercise" '*' || exit $?
run_case 'literal command-substitution-looking argument' 2 '' "$invalid_stderr" bash "$exercise" '$(id -u)' || exit $?

if (( EUID == 0 )); then
    valid_stdout=$'Effective UID: 0\nPrivilege preflight: PASS\n'
    run_case 'zero-argument authorized-root path' 0 "$valid_stdout" '' bash "$exercise" || exit $?
else
    valid_stdout=$(printf 'Effective UID: %s\nPrivilege preflight: FAIL\n' "$EUID")
    valid_stdout+=$'\n'
    valid_stderr=$'ERROR: effective UID 0 is required.\n'
    run_case 'zero-argument regular-user path' 1 "$valid_stdout" "$valid_stderr" bash "$exercise" || exit $?
fi

if (( EUID == 0 )); then
    valid_expected_status=0
    valid_expected_stdout=$'Effective UID: 0\nPrivilege preflight: PASS\n'
    valid_expected_stderr=''
else
    valid_expected_status=1
    valid_expected_stdout=$(printf 'Effective UID: %s\nPrivilege preflight: FAIL\n' "$EUID")
    valid_expected_stdout+=$'\n'
    valid_expected_stderr=$'ERROR: effective UID 0 is required.\n'
fi

run_case 'USER=root only' "$valid_expected_status" "$valid_expected_stdout" \
    "$valid_expected_stderr" env -u LOGNAME USER=root bash "$exercise" || exit $?
run_case 'LOGNAME=root only' "$valid_expected_status" "$valid_expected_stdout" \
    "$valid_expected_stderr" env -u USER LOGNAME=root bash "$exercise" || exit $?
run_case 'both identity labels set to root' "$valid_expected_status" \
    "$valid_expected_stdout" "$valid_expected_stderr" \
    env USER=root LOGNAME=root bash "$exercise" || exit $?
run_case 'conflicting identity labels' "$valid_expected_status" \
    "$valid_expected_stdout" "$valid_expected_stderr" \
    env USER=operator LOGNAME=root bash "$exercise" || exit $?
run_case 'both identity labels empty' "$valid_expected_status" \
    "$valid_expected_stdout" "$valid_expected_stderr" \
    env USER= LOGNAME= bash "$exercise" || exit $?
run_case 'both identity labels unset' "$valid_expected_status" \
    "$valid_expected_stdout" "$valid_expected_stderr" \
    env -u USER -u LOGNAME bash "$exercise" || exit $?

run_closed_output_case() {
    local label=$1
    local stream=$2
    local observed_status

    if ! : >"$test_dir/closed.stdout" || ! : >"$test_dir/closed.stderr"; then
        harness_setup_error "could not prepare closed-stream files for: $label"
    fi

    if [[ "$stream" == stdout ]]; then
        if bash "$exercise" >"$test_dir/closed.stdout" 2>"$test_dir/closed.stderr" 1>&-; then
            observed_status=0
        else
            observed_status=$?
        fi
    else
        if bash "$exercise" >"$test_dir/closed.stdout" 2>&-; then
            observed_status=0
        else
            observed_status=$?
        fi
    fi

    if [[ "$observed_status" -eq 0 ]]; then
        printf 'FAIL: %s returned zero with %s closed.\n' "$label" "$stream" >&2 ||
            harness_setup_error "could not report the closed-stream result for: $label"
        return 1
    fi
    printf 'PASS: %s returned nonzero with %s closed (status %s)\n' \
        "$label" "$stream" "$observed_status" ||
        harness_setup_error "could not report the closed-stream result for: $label"
}

run_closed_output_case 'closed stdout' stdout || exit $?
if (( EUID != 0 )); then
    run_closed_output_case 'closed stderr on non-root path' stderr || exit $?
else
    printf '%s\n' 'SKIP: closed-stderr failure path needs a non-root identity.' ||
        harness_setup_error 'could not report the skipped closed-stderr test.'
fi
LESSON12_HARNESS
```

The harness uses `command -v NAME` to check that required utilities are available and `mktemp -d` to create a dedicated temporary directory. It records that original path, checks that the directory is writable and is not a symbolic link or dangerous root/workspace path, disables its EXIT trap with `trap - EXIT` before cleanup, and refuses cleanup if the target differs from the saved directory. The cleanup function's `local original_status=$?` saves the status that triggered cleanup before any later command changes `$?`. A cleanup failure returns nonzero after otherwise successful tests; if a test or setup already failed, cleanup preserves that original nonzero status. `rm -rf -- "$cleanup_target"` removes only the guarded exact directory; `--` ends option parsing so a path beginning with `-` is treated as data. Do not broaden the target or add a wildcard.

The setup loop `for required_command in ...; do ... done` checks each dependency; `! command -v NAME` reverses the lookup result so a missing command triggers the setup error. In `[[ -f PATH ]]`, `[[ -d PATH ]]`, `[[ -w PATH ]]`, and `[[ -L PATH ]]`, the tests check for a regular file, directory, writable path, and symbolic link. `: >FILE` uses Bash's no-op `:` command with output redirection to create or empty a comparison file before the student script runs, so a harness file-preparation failure is reported separately.

The quoted delimiter in `bash <<'LESSON12_HARNESS'` prevents the parent shell from expanding variables or command substitutions in the harness. `bash` runs the entire heredoc as a child process, so its `exit` statements and EXIT trap cannot terminate or replace state in an interactive parent. Harness setup errors use status 70 to distinguish them from assertion failures, which return status 1. `run_case` uses `cmp -s` to compare expected and actual streams byte-for-byte: status 0 means identical, status 1 means different, and a larger status indicates a comparison error. Environment-label cases call this same function rather than relying on visual output. `env -u NAME` removes a label only from the launched child environment. The closed-output checks use `1>&-` and `2>&-` to close the child's stdout or stderr; they also run before the child's EXIT cleanup. The exact shell diagnostic for a closed descriptor can vary. Confirm by inspection that a failed output does not fall through to a later success or administrative action. The student script must contain no such action.

## Validation cases

Mark each result honestly. A runtime test is not passed because its code path was merely read.

| # | Test | Type | Expected result |
|---:|---|---|---|
| 1 | `bash -n` on the exercise | Automated | No syntax errors |
| 2 | ShellCheck on the exercise | Automated | No unintended diagnostics |
| 3 | Run with zero arguments as a regular user | Linux lab | Exact non-root stdout/stderr; status 1 |
| 4 | Run with zero arguments when already authorized as root | Authorized Linux lab only | Exact root stdout; empty stderr; status 0; otherwise mark skipped |
| 5 | Run with one ordinary argument | Automated | Empty stdout; exact invalid diagnostic; status 2 |
| 6 | Run with one empty argument | Automated | Empty stdout; exact invalid diagnostic; status 2 |
| 7 | Run with multiple arguments | Automated | Empty stdout; exact invalid diagnostic; status 2 |
| 8 | Run with an argument containing spaces | Automated | Empty stdout; exact invalid diagnostic; status 2 |
| 9 | Run with a leading-hyphen argument | Automated | Empty stdout; exact invalid diagnostic; status 2 |
| 10 | Run with literal `*` | Automated | Wildcard is one argument; status 2 |
| 11 | Run with literal `$(id -u)` | Automated | No substitution occurs; status 2 |
| 12 | Run with `USER=root` only | Automated | Result still follows actual child EUID |
| 13 | Run with `LOGNAME=root` only | Automated | Result still follows actual child EUID |
| 14 | Run with both labels set to `root` | Automated | Result still follows actual child EUID |
| 15 | Run with both labels unset | Automated | Result still follows actual child EUID |
| 16 | Run with both labels empty | Automated | Result still follows actual child EUID |
| 17 | Run with conflicting `USER` and `LOGNAME` | Automated | Result still follows actual child EUID |
| 18 | Compare reported UID to child Bash `$EUID` | Automated | Exact numeric match |
| 19 | Compare root-path stdout byte-for-byte | Authorized Linux lab | Exactly the two required lines |
| 20 | Compare non-root stdout byte-for-byte | Linux lab | Actual EUID and `FAIL` lines only |
| 21 | Compare root-path stderr | Authorized Linux lab | Empty |
| 22 | Compare non-root stderr | Linux lab | Exactly the required diagnostic |
| 23 | Check root-path status | Authorized Linux lab | 0 |
| 24 | Check non-root status | Linux lab | 1 |
| 25 | Supply an argument while non-root | Linux lab | Invalid invocation wins; status 2 |
| 26 | Supply an argument while already root | Authorized Linux lab | Invalid invocation still wins; status 2 |
| 27 | Review argument-validation function result | Manual inspection | Returns invalid status before the privilege function is called |
| 28 | Review privilege function success result | Manual inspection | Uses actual `$EUID`; returns 0 only for zero |
| 29 | Review privilege function failure result | Manual inspection | Nonzero `$EUID` returns status 1 and reports to stderr |
| 30 | Force stdout closed during a valid run | Automated | Nonzero status; no success or later operation follows failed output |
| 31 | Force stderr closed during a non-root run | Automated | Nonzero status; no later operation is authorized |
| 32 | Search for `sudo` or self-elevation logic | Manual inspection | No automatic or requested elevation |
| 33 | Review command calls for account modifications | Manual inspection | None |
| 34 | Review command calls for system-configuration modifications | Manual inspection | None |
| 35 | Run in the assigned RHEL-compatible Linux lab | Linux lab | Record the actual platform, EUID, streams, and status |
| 36 | Review change and staging scope | Git review | Only the intended exercise path is staged; no other lesson or exercise |

Do not obtain unauthorized privileges for cases 4, 19, 21, or 26. If the authorized lab session is not already root, mark those root-only runtime cases **skipped** and record that fact.

## Troubleshooting

| Symptom | Likely cause | What to check |
|---|---|---|
| An empty argument is accepted | The script checks argument text rather than `$#`. | Pass `''` and confirm the argument count is one; reject based on count before any UID check. |
| An invalid-argument run prints an EUID first | Privilege validation runs before argument validation. | Trace the function-call order; argument validation must be the first decision. |
| `USER=root` changes the result | Authorization trusts an environment label. | Replace the check with the current Bash process's actual `$EUID`; repeat in isolated child processes. |
| Non-root run returns 77 | An example status contract was copied into the exercise. | Exercise status 1 means insufficient privileges; status 77 is used by teaching examples only where documented. |
| A function exits the entire script | It uses `exit` instead of returning a result. | Keep reusable validators' status local to the function and let top-level logic choose the final exit. |
| Stdout or stderr is mixed | Diagnostic output is sent to stdout or redirected incorrectly. | Capture descriptors 1 and 2 separately with the harness and compare to the exact contract. |
| A closed output stream returns success | A failed `printf` is ignored or overwritten by a later command. | Check each required output operation and ensure failure stops the path before any later operation. |
| Root success has not been observed | The current authorized lab session is non-root. | Do not elevate; mark the root-only case skipped and review the branch without claiming it ran. |
| ShellCheck reports quoting or status concerns | Expansions or `$?` are not protected from word splitting or overwritten. | Quote expansions and capture a status as the first command in its branch. |
| A test invokes an administrative command | Example or Copilot output exceeded the exercise boundary. | Remove that behavior; the exercise is a read-only preflight and must not alter a system. |

## Reflection questions

1. Why must the argument count be checked before the effective UID?
2. Why does an explicitly supplied empty string still count as an argument?
3. Which Bash variable reports the effective UID of the current Bash process?
4. Why is `USER=root` not evidence that the process is root?
5. Why is `LOGNAME=root` not evidence that the process is root?
6. What is the distinction between returning status 1 from a function and exiting the script with status 1?
7. Why does the exercise use status 1 for insufficient privileges while some examples use 77?
8. Which output belongs on stdout, and which belongs on stderr?
9. What should the caller do if the privilege function returns an unexpected status?
10. Why must a failed output write not be followed by a success message or operation?
11. Why is automatic elevation inappropriate for this exercise?
12. What can UID 0 fail to do because of capabilities, namespaces, SELinux, or other controls?
13. Why can you not claim the root case passed after only reviewing its code?
14. How do the RHEL lab, macOS, and Git Bash differ for identity and authorization?
15. What changes would require a new validation case before this script could be reused in production?

## Exercise-specific Copilot learning prompts

Use these prompts to reason about and review your own work. Do not ask Copilot to generate or rewrite the complete script.

1. “Ask me to predict the result when the script receives an empty argument, and explain how `$#` distinguishes it from no arguments.”
2. “Review my pseudocode order and ask whether any privilege check can happen before argument validation; do not write code for me.”
3. “Quiz me on the exercise's status contract: 0, 1, and 2. Ask me how it differs from Example 12's status 77.”
4. “Review whether my validation function checks the actual current Bash `$EUID`; identify any username or environment label I mistakenly trust.”
5. “Ask me to trace how a function's `return` status reaches the top-level caller without giving me a finished implementation.”
6. “Help me diagnose why a failed `printf` might be followed by another line; ask me to identify each unchecked output operation.”
7. “Review my test matrix and point out which results require an already-authorized Linux root session; do not suggest obtaining unauthorized privileges.”
8. “Ask me how I can verify that the argument rejection takes precedence over privilege validation.”
9. “Review my captured stdout, stderr, and status separately and ask me whether each matches the exact contract.”
10. “Inspect my draft for automatic elevation, account changes, or system configuration changes; explain why any such command violates scope.”
11. “Ask me to explain why Git Bash's EUID does not establish Windows Administrator privileges.”
12. “Help me reason about a ShellCheck warning in my own function without replacing the exercise with a generated solution.”

## Student validation results

Copy and complete this recording template. Mark tests that were not run as **skipped**, not passed.

```text
Student branch:
Platform and Bash version:
Actual child EUID:

Automated checks:
- bash -n:
- ShellCheck:
- Regular-user runtime (stdout / stderr / status):
- Invalid-argument runtime (stdout / stderr / status):
- USER/LOGNAME cases:
- Closed stdout:
- Closed stderr:

Authorized Linux lab checks:
- Root runtime: passed / failed / skipped
- Linux platform and actual EUID:

Manual review:
- Argument validation precedes privilege validation:
- Only actual EUID is used for authorization:
- No elevation or administrative modifications:
- Output failures stop the path:

Git review:
- Student branch and personal origin confirmed:
- Staged paths:
- Complete staged diff reviewed:
```

## Acceptance criteria

- [ ] The exercise is saved only at the specified submission path.
- [ ] Any positional argument, including an empty one, returns status 2 before privilege validation.
- [ ] Reusable functions validate arguments and actual `$EUID`.
- [ ] Status 0 means EUID zero; status 1 means insufficient privileges; status 2 means invalid invocation.
- [ ] Root, non-root, and invalid-invocation output exactly matches the contract when streams work.
- [ ] Environment labels and simulated values do not affect authorization.
- [ ] Failed output writes return nonzero and cannot fall through to a success or later operation.
- [ ] No sudo, account modification, permission change, or security-setting change is performed.
- [ ] Bash syntax and ShellCheck results are recorded honestly.
- [ ] The student can explain why UID 0 does not guarantee every operation will succeed.

## Git submission checkpoint

Follow [Lesson 12, Section 18](../README.md#18-git-checkpoint). Confirm your student branch and personal `origin`, check for unrelated staged changes, stage only `03-exercises/session-02/admin_privilege_preflight.sh`, and inspect the complete staged diff before committing or pushing. On the Linux lab, require a clean worktree, fetch, select the correct branch, and use `git pull --ff-only origin STUDENT_BRANCH`; stop if a branch switch or pull fails.
