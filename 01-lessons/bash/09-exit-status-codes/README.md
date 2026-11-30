# Lesson 09: Exit Status Codes

**Session:** 1 — Bash and Git Fundamentals

**Required independent practice:** Complete [`service_preflight_status.sh`](exercises/README.md) at `03-exercises/session-01/service_preflight_status.sh`.

**Required live classroom demonstrations:** 15 minutes total.

**Environment:** Bash on an assigned RHEL-compatible Linux lab or a local Bash workstation. Examples report fictional outcomes only; they do not change production files, services, accounts, or system configuration.

## 1. Introduction

An exit status is a small integer a command returns to the shell when it finishes. Bash uses that status to decide whether a command succeeded, whether an `if` branch should run, and what status a script should return to whatever launched it. Linux administrators use these signals to make automation stop, continue, or report a clear result instead of guessing from printed text.

This lesson covers simple command statuses, status capture, conditionals, and command-specific results. Pipeline status details belong to [Lesson 10](../10-standard-streams-pipes-redirection/README.md); advanced error handling and `set -e` are reserved for later lessons.

## 2. Learning objectives

By the end of this lesson, you can:

- Explain what an exit status communicates and how it differs from command output.
- Predict the meaning of status 0 and a nonzero status in a simple Bash condition.
- Capture `$?` immediately and explain how a later command overwrites it.
- Explain `exit`, explicit and implicit script statuses, and the 0–255 observable range.
- Use `if COMMAND`, `if ! COMMAND`, `&&`, and `||` to respond to command results.
- Explain the common status meanings of `grep -q` and why command statuses are command-specific.
- Test fictional command availability with `command -v`.
- Check positive, negative, and error outcomes without performing system administration changes.

## 3. Why this matters to a Linux System Administrator

Automation depends on programs communicating reliably. A maintenance script must know whether a required utility was found, whether a search found a setting, and whether an operation actually completed. If the script ignores a failure status, it may report success when a prerequisite failed or continue after an archive was not verified.

Exit statuses also support troubleshooting: a user can distinguish a normal “no match” result from a missing file or invalid command. The status supplements output; it does not replace useful messages or documentation.

## 4. Real-world scenario

An infrastructure operations team has a fictional service maintenance check. Before any authorized operator performs maintenance, a script should determine whether prerequisite commands and configuration are ready, report each result, and stop the workflow if a required step fails. This lesson simulates the command outcomes and prints reports only. It never restarts a service or changes system state.

## 5. Detailed technical explanation

### A command's status is separate from its output

A command can print text to standard output or standard error and also return an exit status. These are separate channels:

```bash
printf '%s\n' 'The fictional check ran.'
true
```

`printf` prints the sentence. `true` prints nothing and returns status 0. A command can also print an error and return nonzero, or print nothing and return nonzero. Read the status according to the command's documented behavior; do not infer it from whether text appeared.

### Status 0 and nonzero statuses

By convention, status `0` means the command reports success, or a condition is true. Any nonzero status means the command reports a different outcome: often a failure, but sometimes an ordinary condition such as “no matching records.”

| Status | Common meaning | Important qualification |
|---:|---|---|
| `0` | Successful execution or true condition | The command reports that its requested test or operation succeeded. |
| `1` | General failure or false condition | Meaning is command-specific; `grep` uses 1 for no match, which is not necessarily an operational error. |
| `2` | Command-specific error, often incorrect usage | Do not assume every command uses 2 the same way. GNU and macOS `grep` commonly use 2 for an error. |
| `126` | Command was found but could not be executed | Permissions, file format, or another execution restriction may be involved. |
| `127` | Command was not found | The name may be misspelled or absent from the current command search path. |
| `128 + N` | Bash convention for termination by signal number `N` | Signal numbers and some shell details are platform-dependent. This lesson discusses them conceptually only. |
| `130` | Common status for termination by `SIGINT` (`128 + 2`) | Often associated with a user interrupt such as Ctrl-C. |
| `137` | Common status for termination by `SIGKILL` (`128 + 9`) | It does not prove why the process was killed. |
| `143` | Common status for termination by `SIGTERM` (`128 + 15`) | It is a common shell convention, not a universal application-level meaning. |

The observable status range is `0` through `255`. Bash exposes an eight-bit status; values supplied to `exit` outside this range are reduced to that range, so do not design interfaces around out-of-range values. Choose small, documented values so people and calling scripts can interpret results consistently.

An exit status is not a universal error code. Always consult the command's manual page or other authoritative documentation before assigning meaning to a particular nonzero value.

### `grep` has three useful outcomes

For `grep`, a match is status 0, no match is status 1, and an error is a status greater than 1. GNU and macOS `grep` commonly return 2 for errors such as a missing input file.

| `grep` result | Usual status | Interpretation |
|---|---:|---|
| At least one match | `0` | The requested text was found. |
| No match | `1` | A normal search result that may be expected. |
| Search error | Usually `2` | The search could not be completed, for example because the file was missing or unreadable. |

Therefore, a nonzero `grep` result does not by itself mean the system is broken. A script that needs to distinguish “not found” from “could not search” must preserve and interpret the exact status.

### The special variable `$?`

`$?` expands to the exit status of the most recently completed command. For example:

```bash
false
echo $?
```

The `echo` command prints `1`, the status returned by `false`. The next command's `$?` is now the status of `echo`, not `false`.

Capture a status immediately:

```bash
false
command_status=$?
printf 'Captured status: %s\n' "$command_status"
```

`status=$?` saves the previous command's status in a variable. Do not insert `printf`, `echo`, an assignment that runs a command, or another command between the command of interest and the assignment. Once captured, use the named variable; `$?` will change as more commands run.

### Conditional statements inspect command status

Bash `if` accepts a command directly; brackets are not required:

```bash
if command_name; then
    printf '%s\n' 'The command returned status 0.'
else
    printf '%s\n' 'The command returned a nonzero status.'
fi
```

Bash runs the `then` branch when the tested command returns 0. A nonzero status selects `else`, if present. This is the same status rule used by the conditionals introduced in [Lesson 05](../05-conditional-statements/README.md).

`if ! COMMAND` reverses the condition: the `then` branch runs when `COMMAND` returned nonzero. Be careful when capturing `$?` inside that `then` block: it is the status of the **negated condition**, typically 0, not the original command's status. To retain an original failure code, test the command without `!` and assign `$?` as the first command in the `else` block.

### Short-circuit command lists: `&&` and `||`

- `COMMAND_A && COMMAND_B` runs `COMMAND_B` only if `COMMAND_A` returned 0.
- `COMMAND_A || COMMAND_B` runs `COMMAND_B` only if `COMMAND_A` returned nonzero.

These are command-list operators. They short-circuit: the second command is skipped when its condition is not met. The overall list has the status of the last command that did run. Use them only when that behavior is clear; separate `if` blocks can be easier to read when reporting several outcomes.

### Explicit and implicit script statuses

`exit NUMBER` stops the current Bash script and returns the specified status to its caller. Use `exit 0` for a completed success, `exit 1` for a general failure, or another documented value when the script defines a distinct outcome. These values are conventions chosen by the script author; they do not make all programs use the same meanings.

Without an explicit `exit`, a script that reaches its end returns the status of its last command. Thus, a final successful `printf` can hide the failure of an earlier command if the script did not capture and act on that earlier status. Conversely, a final `false` makes the script return 1 implicitly.

## 6. Syntax breakdown

```bash
COMMAND
status=$?

if COMMAND; then
    commands_for_status_0
else
    commands_for_nonzero
fi

if ! COMMAND; then
    commands_for_original_nonzero
fi

COMMAND_A && COMMAND_B
COMMAND_A || COMMAND_B

exit 0
```

- `COMMAND` is the command whose status matters.
- `$?` is Bash's special parameter for the immediately preceding command's status.
- `status=$?` assigns that numeric value to a descriptively named variable. The assignment must be the next command if it is to preserve the value.
- `if` begins a conditional; `then` starts the status-0 branch; `else` starts the nonzero branch; `fi` ends the conditional.
- `!` reverses a command's success/failure status for the condition.
- `&&` means “run the next command only if the previous command succeeded.”
- `||` means “run the next command only if the previous command returned nonzero.”
- `exit 0` stops the script and returns status 0 to the process that launched it.

## 7. Command, operator, and special syntax explanations

| Syntax | Meaning and practical effect |
|---|---|
| `true` | Bash command that returns status 0 and prints no output. Useful for safely demonstrating success. |
| `false` | Bash command that returns status 1 and prints no output. Useful for safely demonstrating a false condition or failure status. |
| `echo $?` | Expands the previous command's status and prints it. Prefer `printf 'Status: %s\n' "$?"` in maintained scripts; the expansion still must happen before another command changes `$?`. |
| `status=$?` | Captures the immediately previous command's status in `status`. A descriptive name such as `search_status` makes later decisions easier to understand. |
| `exit 0`, `exit 1`, `exit 2` | Stop the current script and return the chosen status. The script must document its own meanings; these numbers are not a universal error dictionary. |
| `if COMMAND` | Runs `COMMAND` as the condition. Status 0 selects `then`; any nonzero status selects `else`. |
| `if ! COMMAND` | Negates the status for the branch decision. Inside `then`, `$?` describes the negation, not necessarily the command's original status. |
| `&&` | Runs the command on the right only if the command on the left returned 0. |
| `||` | Runs the command on the right only if the command on the left returned nonzero. |
| `grep -q -e PATTERN -- FILE` | Searches one `FILE` for `PATTERN`; `-q` means quiet and suppresses matching lines on standard output. `-e` marks the following argument as the pattern, even if it begins with `-`; `--` ends option parsing so the following path is treated as a path. A file operand of exactly `-` is still grep's special spelling for standard input. It still returns a status; errors may still be written to standard error. |
| `^` and `$` in a grep pattern | In grep's basic regular expressions, `^` matches the start of a line and `$` matches the end. Example 10 searches for a substring; the exercise uses both anchors to require the setting as a complete line. |
| `command -v NAME` | Asks the current shell how it would resolve `NAME`. It returns 0 when a resolution is found and nonzero when not found. Depending on the name, resolution can describe an executable, built-in, function, or alias; for `grep`, it normally prints an executable path. |
| `bash -c 'COMMAND_STRING'` | Starts a child Bash process. `-c` tells Bash to run the next argument as command text; the single quotes keep that text intact for the child shell. The child's status is available immediately after this command. |
| `$(COMMAND)` | Command substitution runs a command and places its standard output into the surrounding assignment. Example 11 uses it to save `command -v` output. |
| `"$practice_dir/intentionally-missing.log"` | Names a path that Example 10 deliberately does not create, inside the private temporary directory. It does not assume a neighboring filename is absent. |
| `[[ "$status" -eq 0 ]]` | Uses Bash's conditional syntax to compare integers; `-eq` means numerically equal, as covered in [Lesson 07](../07-numeric-test-operators/README.md). |
| `-ef` between two paths | A Bash file test that returns true when both path operands refer to the same filesystem object (device and inode). It is useful for comparing two different pathnames to one object; repeating the same recorded path on both sides does not independently verify its identity. |
| `mktemp -d` | Creates a uniquely named temporary directory; `-d` requests a directory instead of a regular temporary file. Example 10 puts both its fictional log and intentionally missing path inside this private directory. |
| `trap cleanup EXIT` | Registers the existing `cleanup` function to run when the script exits. `EXIT` names the shell-exit condition; it does not mean a process signal. This reuses the tested cleanup pattern from [Lesson 08](../08-file-test-operators/README.md). |
| `local original_status=$?` | Inside a function, creates a function-local variable and immediately saves the incoming status before cleanup commands overwrite `$?`. |
| `trap - EXIT` | Removes the EXIT trap while cleanup runs, preventing the cleanup function from recursively invoking itself. |
| `rm -rf -- "$practice_dir"` | Removes the named temporary practice directory and its contents. `-r` removes recursively, `-f` avoids prompting for absent entries, `--` ends option parsing, and quotes preserve a path as one argument. Example 10 uses it only on the directory created by its own `mktemp -d` call. |
| `>&2` | Sends a message to file descriptor 2, standard error. The cleanup function uses it for an error message. |
| `2>/dev/null` | Redirects file descriptor 2 (standard error) to `/dev/null`, discarding the diagnostic text. Example 10 uses this only to keep the simulated missing-file output stable while still reporting `grep`'s error status. In real troubleshooting, preserve useful diagnostics. |
| `>` | Redirects standard output to a file, replacing its previous contents. Example 10 uses it only to write a temporary fictional log. |

The use of `trap`, the cleanup function, `local`, `mktemp`, and `rm` in Example 10 reuses the safe temporary-fixture pattern explained in Lesson 08; it is not a new error-handling framework. Pipeline status, `PIPESTATUS`, `pipefail`, and `set -e` are not covered here.

## 8. Practical examples

All examples are safe to run with `bash PATH` from the repository root. They do not use elevated privileges or modify production files. Example 10 first verifies that `grep` is available, creates a private temporary directory, places its fictional log and intentionally missing path inside it, and removes only that directory during EXIT cleanup. The directory path is recorded directly from `mktemp -d`; cleanup checks that it is nonempty and still names a directory before removing that exact path. Its cleanup preserves an earlier failure and reports a cleanup failure.

| Script | Administrative concept |
|---|---|
| [`01-successful-command.sh`](examples/01-successful-command.sh) | A successful command and status 0. |
| [`02-failed-command.sh`](examples/02-failed-command.sh) | A deliberate nonzero result from `false`. |
| [`03-capture-exit-status.sh`](examples/03-capture-exit-status.sh) | Save a fictional check result immediately. |
| [`04-overwritten-exit-status.sh`](examples/04-overwritten-exit-status.sh) | Show why the status must be captured before a reporting command. |
| [`05-explicit-exit-status.sh`](examples/05-explicit-exit-status.sh) | Return a documented status for invalid fictional input. |
| [`06-implicit-exit-status.sh`](examples/06-implicit-exit-status.sh) | Inherit the final child command's status. |
| [`07-command-based-condition.sh`](examples/07-command-based-condition.sh) | Use a command directly as an `if` condition. |
| [`08-negated-command-condition.sh`](examples/08-negated-command-condition.sh) | Negate a condition and observe its status. |
| [`09-and-or-execution.sh`](examples/09-and-or-execution.sh) | Demonstrate short-circuit `&&` and `||`. |
| [`10-grep-exit-status.sh`](examples/10-grep-exit-status.sh) | Verify a match, no match, and search error against expected statuses. |
| [`11-command-availability.sh`](examples/11-command-availability.sh) | Check whether a required command resolves. |
| [`12-administrative-status-report.sh`](examples/12-administrative-status-report.sh) | Report editable simulated prerequisites and propagate failure without attempting maintenance. |

## 9. Expected output

Run each command from the repository root. The status shown is the **example script's** final status, which may differ from a command status printed inside the example.

### Example 01 — successful command

```bash
bash 01-lessons/bash/09-exit-status-codes/examples/01-successful-command.sh
```

```text
Running the Bash true command.
The successful command returned; this example exits with status 0.
```

**Expected script exit status:** `0`. The `true` command reports success; the script then explicitly exits 0.

### Example 02 — failed command

```bash
bash 01-lessons/bash/09-exit-status-codes/examples/02-failed-command.sh
```

```text
Running false to represent an unsuccessful fictional check.
```

**Expected script exit status:** `1`, intentionally. `false` reports a false condition and is the last command.

### Example 03 — capture status

```bash
bash 01-lessons/bash/09-exit-status-codes/examples/03-capture-exit-status.sh
```

```text
The fictional check returned status 1.
```

**Expected script exit status:** `0`. The saved command status is 1, but the report itself succeeds and the script exits 0.

### Example 04 — overwritten status

```bash
bash 01-lessons/bash/09-exit-status-codes/examples/04-overwritten-exit-status.sh
```

```text
This reporting command succeeds after false.
Status captured after printf: 0
```

**Expected script exit status:** `0`. The successful `printf` replaced the status from `false` before `$?` was saved.

### Example 05 — explicit exit

```bash
bash 01-lessons/bash/09-exit-status-codes/examples/05-explicit-exit-status.sh
```

```text
The fictional request is invalid; exiting explicitly with status 2.
```

**Expected script exit status:** `2`, intentionally. This example uses status 2 as its documented invalid-input demonstration.

### Example 06 — implicit exit

```bash
bash 01-lessons/bash/09-exit-status-codes/examples/06-implicit-exit-status.sh
```

```text
A child Bash process will finish with status 7.
```

**Expected script exit status:** `7`, intentionally. There is no explicit `exit`; the last command, `bash -c 'exit 7'`, supplies the script's status. Seven is an arbitrary demonstration value here, not a universal error meaning.

### Example 07 — command as condition

```bash
bash 01-lessons/bash/09-exit-status-codes/examples/07-command-based-condition.sh
```

```text
Condition succeeded: true returned status 0.
```

**Expected script exit status:** `0`. Bash selects the `then` branch because `true` returned 0.

### Example 08 — negated condition

```bash
bash 01-lessons/bash/09-exit-status-codes/examples/08-negated-command-condition.sh
```

```text
The negated condition entered the then branch.
Status captured after ! false: 0 (the negated result).
```

**Expected script exit status:** `0`. The negated condition is successful even though the original `false` command returned 1.

### Example 09 — AND and OR

```bash
bash 01-lessons/bash/09-exit-status-codes/examples/09-and-or-execution.sh
```

```text
AND: the right side ran after status 0.
OR: the fallback ran after a nonzero status.
```

**Expected script exit status:** `0`. The other two `printf` commands are skipped by short-circuit evaluation.

### Example 10 — `grep` statuses

```bash
bash 01-lessons/bash/09-exit-status-codes/examples/10-grep-exit-status.sh
```

```text
Expected match: observed grep status 0 (match found).
Expected no-match: observed grep status 1.
Expected search error: observed grep status 2 (> 1).
All three grep demonstrations matched their expected outcomes.
```

**Expected script exit status:** `0`. The script interprets each actual status before reporting it and exits 1 if any result differs from the intended demonstration. It makes three separate one-file searches. The expected `grep` error status is 2 on GNU and macOS grep; other implementations may use another value greater than 1. Its private temporary directory is removed by cleanup.

The missing-file test uses a path inside the newly created private directory, not a guessed neighboring filename. `grep -q` can return 0 after finding a match even if an error also occurs when it is given multiple input files. This example passes exactly one input path per invocation so the match/no-match/error statuses remain unambiguous.

### Example 11 — command availability

```bash
bash 01-lessons/bash/09-exit-status-codes/examples/11-command-availability.sh
```

```text
Available command: grep resolves to PATH_RESOLVED_GREP_LOCATION.
Optional demonstration command was not found: workshop_command_not_installed.
```

**Expected script exit status:** `0`. Replace `PATH_RESOLVED_GREP_LOCATION` with the path printed by `command -v` on the current system. If the fictional command name happens to be installed in a customized environment, the second line will instead report its resolution; the script still reports the observed result.

### Example 12 — administrative status report

```bash
bash 01-lessons/bash/09-exit-status-codes/examples/12-administrative-status-report.sh
```

```text
Configuration prerequisite passed (simulated status 0).
Maintenance prerequisite passed (simulated status 0).
Maintenance readiness: READY.
```

**Expected script exit status:** `0` with the default variables. This script performs no maintenance; both editable variables simulate prerequisite outcomes. To test a failed configuration prerequisite, set `configuration_prerequisite_status=1` and leave `maintenance_prerequisite_status=0`. To test a failed maintenance prerequisite, set the configuration status to 0 and the maintenance status to 1. Either failure must report `Maintenance readiness: NOT READY.` and return script status 1.

Example 03 is a reporting-only demonstration: it successfully reports a simulated failure and returns 0 because the reporting itself succeeded. Example 12 models an automation contract: it propagates any failed prerequisite as status 1 so a calling process can stop subsequent work.

## 10. Required live classroom demonstrations

Complete these five demonstrations in **15 minutes total**:

| Time | Demonstration |
|---:|---|
| 3 minutes | Run `true` and `false`; inspect `$?` immediately and predict the result before displaying it. |
| 3 minutes | Capture a failed command with `status=$?`, then run a successful `printf` before capturing to show how the value is overwritten. |
| 3 minutes | Compare an explicit `exit 2` with a script whose last command returns a status implicitly. |
| 3 minutes | Predict which branch runs for `if COMMAND`, `if ! COMMAND`, `COMMAND_A && COMMAND_B`, and `COMMAND_A || COMMAND_B`. |
| 3 minutes | Use a temporary fictional log to show `grep -q` statuses for a match, no match, and a missing-file error. |

**Required independent practice:** Run Examples 11 and 12, review the remaining example output, and complete the full `service_preflight_status.sh` exercise and matrix. No example performs service maintenance.

### Optional independent status demonstrations

These demonstrations are independent practice and do not extend the 15-minute live schedule. Use a Bash terminal and do not run `exit` by itself in the interactive shell.

**Status 126 — found but not executable:** Create a private practice directory and a harmless regular script without execute permission. Check each setup command; stop and clean up the exact temporary path if a command fails.

```bash
practice_dir=''
original_practice_dir=''
if ! practice_dir=$(mktemp -d) || [[ -z "$practice_dir" ]]; then
    printf '%s\n' 'ERROR: temporary directory creation failed.' >&2
else
    original_practice_dir="$practice_dir"
    non_executable_script="$practice_dir/fictional-check.sh"
    if printf '%s\n' '#!/usr/bin/env bash' "printf '%s\\n' 'This harmless script should not run.'" > "$non_executable_script" &&
        chmod 600 "$non_executable_script"; then
        "$non_executable_script" 2>/dev/null
        observed_status=$?
        printf 'Attempting the known non-executable regular script returned status %s (expected 126).\n' "$observed_status"
    else
        printf '%s\n' 'ERROR: fixture creation or permission setup failed; stop this demonstration.' >&2
    fi
fi
```

`mktemp -d` creates a uniquely named temporary directory; `$(...)` captures its path. `if ! COMMAND` detects a failed command, and `[[ -z ... ]]` also rejects an empty path. `printf` writes only a harmless fictional script, `>` redirects that text to the fixture, and `chmod 600` gives the owner read/write permission but no execute permission. `&&` runs `chmod` only if the file write succeeded. Attempting to execute this known regular file demonstrates 126; `2>/dev/null` hides the shell's expected diagnostic while `$?` captures its status immediately. Before cleanup, use this guard and check its result:

```bash
if [[ -z "$original_practice_dir" ||
    "$practice_dir" != "$original_practice_dir" ||
    ! -d "$original_practice_dir" ]]; then
    printf '%s\n' 'ERROR: temporary path verification failed; cleanup was not run.' >&2
elif rm -rf -- "$original_practice_dir"; then
    printf '%s\n' 'Temporary demonstration directory removed.'
else
    printf '%s\n' 'ERROR: temporary demonstration cleanup failed.' >&2
fi
```

The nonempty check confirms the recorded path has a value; the string comparison confirms the working variable still matches the path saved from `mktemp -d`; `-d` confirms that a directory currently exists at that path. The path's intended origin comes from recording the successful `mktemp -d` result, not from `-d` alone. `-ef` compares two path operands to determine whether they refer to the same filesystem object; using the same recorded path twice adds no independent identity check, so this simple demonstration does not use it. The demonstration changes only the temporary script's execute permission, not the directory's traversal permissions, so no directory permission restoration is needed before removal. `rm -rf --` removes only the verified temporary directory; `-r` is recursive, `-f` avoids prompting for absent entries, and `--` ends option parsing. Check whether removal succeeded. Do not use a wildcard or a substituted/guessed path. If path verification or cleanup fails, stop and ask the instructor.

**Status 127 — command not found:** Run a child shell with a fictional name that is not installed, then capture its status immediately:

```bash
bash -c 'workshop_command_that_does_not_exist'
command_status=$?
printf 'Child Bash returned status %s (expected 127).\n' "$command_status"
```

**Capture the original failure in an `else` branch:** Make `child_status=$?` the first command in `else`; the child command returns 2, so the `else` branch runs and the capture precedes `printf`:

```bash
if bash -c 'exit 2'; then
    printf '%s\n' 'Child succeeded.'
else
    child_status=$?
    printf 'Child failed with status %s.\n' "$child_status"
fi
```

If the `if` condition used `!`, `$?` in the `then` branch would instead describe the negated result.

**Child Bash statuses and status range:** Run each command and capture the result immediately:

```bash
bash -c 'exit 0'; child_status=$?; printf 'Child returned %s.\n' "$child_status"
bash -c 'exit 1'; child_status=$?; printf 'Child returned %s.\n' "$child_status"
bash -c 'exit 2'; child_status=$?; printf 'Child returned %s.\n' "$child_status"
bash -c 'exit 256'; child_status=$?; printf 'Child returned %s (expected 0).\n' "$child_status"
bash -c 'exit 257'; child_status=$?; printf 'Child returned %s (expected 1).\n' "$child_status"
```

The observable statuses for 256 and 257 are 0 and 1 because only the low eight bits are available to the parent. The semicolon separates commands and lets each following assignment capture the previous child status before `printf` runs. Do not use these examples to terminate or signal real processes.

Running `exit` directly at an interactive prompt exits that shell; if it is the terminal's main shell, the terminal session may close. Keep demonstrations in a child process with `bash -c 'exit N'` or run a script as a child instead.

## 11. Common mistakes

| Mistake | Why it is wrong | Better practice |
|---|---|---|
| Running `printf` and then checking `$?` to learn whether an earlier command succeeded | `$?` now describes `printf`. | Put `status=$?` immediately after the command of interest. |
| Assuming every nonzero status means an operational error | Some commands use nonzero for ordinary outcomes, such as `grep` finding no match. | Read the command's documented status meanings. |
| Treating status 1 as a universal “failure” and status 2 as a universal “usage” code | Status meanings are command-specific. | Document the meanings your own script promises and check each utility's documentation. |
| Capturing `$?` after `if ! COMMAND` and assuming it is the original status | It is generally the negated condition's status. | Test without `!` when the original status value must be preserved. |
| Assuming `if` only accepts `[ ]` or `[[ ]]` | Any command can be the condition. | Use `if COMMAND; then` when the command's own status expresses the test. |
| Ending a script with a successful message after an unhandled failed command | The final `printf` can make the script return 0 implicitly. | Capture and handle the earlier status, then choose a deliberate final status. |
| Assuming `grep -q` prints the matching line | `-q` suppresses matching output. | Use its status to determine match, no match, or error. |
| Trying to use a pipeline's status without understanding Bash's rules | Pipeline status has additional rules and is covered in Lesson 10. | Keep this lesson's examples to individual commands; study pipeline status in the next lesson. |

## 12. Troubleshooting

| Symptom | Likely cause | Actionable diagnostic steps |
|---|---|---|
| A captured status is `0` after a command that failed | Another command ran first, or the failed command was negated. | Move the assignment directly after the command; if `!` is present, test the command without negation when its original status matters. |
| The script returns 0 after a simulated failure | A later reporting command succeeded and became the implicit final status. | Inspect the command order; explicitly handle the failure and select the documented script status. |
| `grep` returns 1 | No match was found. | Check whether “no match” is expected; do not misreport it as a search error. |
| `grep` returns 2 or another status greater than 1 | Search could not complete, commonly due to a missing/unreadable file or invalid invocation. | Check the exact file path and diagnostic; preserve the status before running another command. |
| `command -v NAME` returns nonzero | The current shell cannot resolve that name. | Check spelling and `PATH`; use a known available command for a positive test. |
| A command returns 126 | It was located but could not be executed. | Inspect the resolved path, execute permissions, file format, and applicable access controls without changing production permissions. |
| A command returns 127 | The command was not found. | Check `command -v NAME` and the command spelling. |
| A status appears as 130, 137, or 143 | The shell may be reporting termination by a signal using `128 + signal number`. | Treat it as a diagnostic clue, not a full explanation. Do not terminate processes for this lesson. |
| A script behaves differently under `sh` | The script uses Bash syntax or a Bash interpreter was not selected. | Run it with `bash PATH` and retain `#!/usr/bin/env bash`. |

## 13. Student exercise

### Required independent practice: `service_preflight_status.sh`

Create `03-exercises/session-01/service_preflight_status.sh` from the requirements, hints, fixture instructions, and validation matrix in [`exercises/README.md`](exercises/README.md). It reports the readiness of a **fictional** service maintenance request and never performs maintenance. The exercise defines its own final statuses: 0 for all prerequisites passed, 1 for one or more prerequisite failures, and 2 for invalid or missing required input.

The exercise brief guides students through decisions and tests but does not contain a complete implementation.

## 14. Validation instructions

From the repository root, parse and lint every example individually:

```bash
for script in 01-lessons/bash/09-exit-status-codes/examples/*.sh
do
    printf '\n%s\n' "$script"
    bash -n "$script" || break
    shellcheck "$script" || break
done
```

Each file is a separate Bash program; a clean check for one does not validate the others. `bash -n` parses without running a script. ShellCheck checks each file for likely Bash mistakes. The loop prints the file being checked and stops at the first diagnostic.

Run the examples and inspect their statuses separately. The intentional script statuses are: Example 02 = 1, Example 05 = 2, and Example 06 = 7; all other examples are expected to exit 0 with their default settings. A nonzero status is an expected demonstration result for those three scripts, not a failed validation. Example 10 must exit 0 only when its match, no-match, and error searches return their expected status classes; test controlled unexpected results and fixture/cleanup failures as instructor-led validation. Example 12 defaults to both prerequisites passing; change each simulation variable independently to 1 and verify that the report is `NOT READY` and the script returns 1.

```bash
bash 01-lessons/bash/09-exit-status-codes/examples/02-failed-command.sh
observed_status=$?
printf 'Observed script status: %s\n' "$observed_status"
```

Run the exercise's positive, negative, and error cases on the assigned Linux lab and record observed statuses. macOS testing is useful but is not a substitute for Linux validation. Do not claim Linux results unless the checks were run there.

For the optional status demonstrations, confirm 126 for a known non-executable regular script and 127 for a nonexistent command. Confirm child statuses 0, 1, and 2, and that `bash -c 'exit 256'` and `bash -c 'exit 257'` are observed as 0 and 1. Do not terminate real processes to test signal-related statuses.

## 15. Acceptance criteria

- [ ] All 20 sections in this lesson are present and in the established curriculum order.
- [ ] Status 0, nonzero statuses, common values 1, 2, 126, 127, 128+N, 130, 137, and 143 are explained with command-specific qualifications.
- [ ] The output/status distinction, immediate `$?` capture, overwriting, negation, explicit exit, and implicit exit are explained.
- [ ] `true`, `false`, `echo $?`, `status=$?`, `exit 0`, `exit 1`, `exit 2`, `if COMMAND`, `if ! COMMAND`, `&&`, `||`, `grep -q`, `command -v`, and `bash -c` are explained.
- [ ] All 12 required example filenames exist and each has a Bash shebang, purpose comment, understandable output, and documented script exit status.
- [ ] The examples do not use elevated privileges or modify production data; temporary log cleanup preserves a prior failure and reports cleanup errors.
- [ ] Expected outputs and intentional nonzero example statuses are documented accurately.
- [ ] Example 10 checks `grep` availability before fixture creation, validates each observed status against the expected result, tests a single input file per `grep -q` call, and cleans only its private temporary directory.
- [ ] Example 12 supports both simulated prerequisite failures, reports `NOT READY` for either failure, and returns status 1 when any prerequisite fails.
- [ ] The optional independent demonstrations cover statuses 126, 127, 0–2, observable 256/257 wrapping, immediate `else`-branch capture, and safe use of child Bash processes.
- [ ] The exercise defines its 0/1/2 status contract, has at least 20 meaningful cases with expected and observed-result columns, and contains no completed solution.
- [ ] The required live demonstrations total 15 minutes, and remaining examples plus the exercise are independent practice.
- [ ] The lesson includes at least 15 knowledge-check questions and seven Copilot learning prompts.
- [ ] The Git checkpoint follows Personal workstation → Personal GitHub fork → Linux lab and uses the approved fast-forward-only pull.
- [ ] The connection to `poofuser.sh` explains why archive creation and verification failures must stop account changes.

## 16. Knowledge check

Predict each answer before running a command; then verify it with a safe example.

1. What does an exit status tell the calling shell?
2. How is command output different from its exit status?
3. What status conventionally means success?
4. Does every nonzero status mean an operational error?
5. What does `$?` contain?
6. Why should `status=$?` immediately follow the command being checked?
7. Why can a later `printf` cause `$?` to show 0 after an earlier failure?
8. What does `true` return, and does it print anything?
9. What does `false` return?
10. In `if COMMAND; then`, which status selects the `then` branch?
11. What does `!` do to a command's status in a conditional?
12. Why might `$?` inside `if ! COMMAND; then` not be the original command status?
13. When does the right side of `COMMAND_A && COMMAND_B` run?
14. When does the right side of `COMMAND_A || COMMAND_B` run?
15. What are the usual `grep` statuses for a match, no match, and an error?
16. What does `grep -q` suppress, and what does it continue to report through its status?
17. How does an implicit script status differ from `exit 0`?
18. What do statuses 126 and 127 commonly indicate?
19. Why are 130, 137, and 143 commonly associated with signal termination?
20. What range of statuses can Bash expose, and why should scripts document predictable values?

## 17. Copilot learning prompts

Use Copilot to question and review your reasoning, not to generate the complete exercise solution.

1. “Quiz me on the difference between printed output and exit status; make me predict results before explaining.”
2. “Show a short command sequence and ask me when `$?` changes. Do not write a full script.”
3. “Explain the difference between the original status of a command and the status after `!`; ask me to reason through a new example.”
4. “Give me a `grep -q` match, no-match, and error scenario and ask me to predict each status.”
5. “Review my explanation of why status 1 is not always an operational error.”
6. “Help me design positive, negative, and error cases for my own service preflight exercise without writing its solution.”
7. “Inspect my own test matrix and ask questions that could uncover missing status or final-exit cases.”

## 18. Git checkpoint

Use the approved **Personal workstation → Personal GitHub fork → Linux lab** workflow. This is a submission checkpoint, not a separate Git lesson. Use your assigned student branch and never push to the instructor repository.

### Personal workstation: verify branch and fork

```bash
git branch --show-current
git remote -v
git status --short
```

`git branch --show-current` prints the checked-out branch. `git remote -v` displays fetch and push URLs; verify that `origin` points to your personal fork. `git status --short` lists changed paths. **Stop** if branch verification fails, the branch is not your assigned branch, `origin` is not your personal fork, or unexpected changes are present.

### Selective staging and review

Stage only the exercise script:

```bash
git add -- 03-exercises/session-01/service_preflight_status.sh
git diff --cached --name-only
git diff --cached --stat
git diff --cached --check
git diff --cached -- 03-exercises/session-01/service_preflight_status.sh
```

`git add -- PATH` stages only the named file; `--` ends option parsing. `git diff --cached --name-only` verifies staged filenames; stop if an unrelated path is listed. `git diff --cached --stat` summarizes the staged change. `git diff --cached --check` checks staged whitespace. Stop if staged whitespace validation fails; correct the script, stage it again, and rerun the check. `git diff --cached -- PATH` reviews the staged script. Do not stage other files with this exercise.

### Commit, push, and verify the GitHub branch

```bash
git commit -m "Add service preflight status exercise"
git push -u origin STUDENT_BRANCH
git fetch origin
```

`git commit -m "message"` records staged work. `git push -u origin STUDENT_BRANCH` pushes the branch to your personal fork and sets upstream tracking. `git fetch origin` retrieves remote references without changing the worktree. On GitHub, open your personal fork, select `STUDENT_BRANCH`, and verify the exercise filename and commit.

### Linux lab: verify remote and worktree

```bash
git remote -v
git status --porcelain
git fetch origin
```

`git status --porcelain` produces concise status output; no output means a clean worktree. **Stop** if `origin` is not your personal fork, the worktree is not clean before pulling, or fetch fails.

If `STUDENT_BRANCH` **does not exist locally**, use:

```bash
git switch --track origin/STUDENT_BRANCH
git branch --show-current
git status --porcelain
git pull --ff-only origin STUDENT_BRANCH
git log -1 --oneline
```

If `STUDENT_BRANCH` **already exists locally**, use instead:

```bash
git switch STUDENT_BRANCH
git branch --show-current
git status --porcelain
git pull --ff-only origin STUDENT_BRANCH
git log -1 --oneline
```

Do not run both branch-switch procedures. `git switch --track` creates a local branch tracking the fetched remote branch; `git switch` selects the existing local branch. **Stop immediately if switching branches fails or `git branch --show-current` does not show your assigned branch.** After switching, inspect `git status --porcelain`; **stop if the worktree is not clean before pulling**. `git pull --ff-only origin STUDENT_BRANCH` updates only if Git can fast-forward and refuses divergent history. **Stop if the fast-forward-only pull fails**; do not merge or reset as a workaround. Resolve the cause with the instructor, then verify the branch and clean worktree before retrying. `git log -1 --oneline` verifies the latest commit.

### Validate on Linux

On the Linux lab, run `bash -n` and ShellCheck on the exercise, execute the complete validation matrix, and fill in the observed-result cells. Report actual Linux results only after running the checks there.

## 19. Connection to `poofuser.sh`

The final employee-offboarding project will use command statuses to control a sequence of safety checks and account actions:

- An account lookup such as `getent passwd USERNAME` must be interpreted by its documented status before the script decides whether the account exists.
- Archive creation must return success before the script attempts archive verification.
- Archive verification must also return success before any account modification for that user.
- Account expiration must be checked and reported before the script considers any later action.
- If explicit deletion is requested, account deletion's actual status must be checked and reported.
- A failed prerequisite or operation must stop later account modifications for that user; a later successful `printf` must not overwrite and hide the failed status.

If archiving was requested and archive creation or verification fails, `poofuser.sh` must report the problem and **must not expire or delete that user's account**. These checks are safety gates, not just status messages. The project will also define documented script-level statuses and preserve dry-run behavior; this lesson does not implement it.

## 20. Lesson summary

Commands communicate outcomes through exit statuses independently of their printed output. Status 0 conventionally means success; nonzero values have command-specific meanings and may represent a normal result such as no `grep` match. Capture `$?` immediately, use command statuses directly in conditions when appropriate, and choose explicit, documented final statuses for scripts. These habits let administrators build automation that reports honestly and stops before unsafe follow-on actions.
