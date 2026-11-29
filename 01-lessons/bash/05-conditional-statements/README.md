# Lesson 05: Conditional Statements

**Session:** 1 — Bash and Git Fundamentals
**Required classroom exercise:** Create [`maintenance_check.sh`](exercises/README.md)
**Required live classroom demonstrations:** 20 minutes total. Additional examples are independent study.
**Environment:** Bash on the assigned RHEL-compatible Linux lab; Git Bash is suitable for initial practice. On Windows, use Git Bash for Bash syntax; PowerShell is a different shell.

## 1. Introduction

Conditional statements let a script choose what to do based on a test or a command's result. Administrators use decisions to avoid continuing when a prerequisite is missing, to report different system states, and to limit an operation to an approved situation. This lesson uses simulated, read-only examples.

## 2. Learning objectives

By the end of this lesson, you can:

- Explain how an exit status controls an `if` statement.
- Write `if`, `then`, `elif`, `else`, and `fi` structures.
- Use a simple nested condition and explain its decision path.
- Use `test`, `[ ]`, and Bash `[[ ]]` for simple conditions.
- Explain required spacing, quoting, and portable string-comparison syntax.
- Combine conditions with `&&`, `||`, and `!`.
- Explain short-circuit evaluation in conditional expressions and command lists.
- Explain how assignment differs from comparison and how an `if`/`elif` chain selects a branch.
- Use basic string, numeric, and file tests while recognizing that detailed operator coverage comes later.
- Test both branches of a non-destructive script.

## 3. Why this matters to a Linux System Administrator

An administration script should not blindly continue after a required check fails. A conditional can stop a simulated maintenance plan when approval is absent, report that a file is missing, or select a suitable next message. Correct branch design makes an automation workflow more understandable and testable.

Conditional syntax does not automatically make a script safe. A test can be wrong, a value can be unexpected, and a later command can still fail. Build each condition from understood requirements and verify each path.

## 4. Real-world scenario

An operations team has a proposed maintenance window. Before work is scheduled, the request must have approval and the maintenance window must be open. A script should report whether the simulated request is ready for an authorized human to review. It must not perform maintenance, restart services, modify configuration, or change accounts.

## 5. Detailed technical explanation

### Exit status and `if`

Commands return an exit status: a small integer describing whether the command completed according to its contract. Zero means success because Unix command conventions reserve the single zero value for “no error”; non-zero values can distinguish errors or other outcomes. Bash `if` treats status zero as true and any non-zero status as false. This lets a script branch directly on a command's result without parsing its printed text:

- If it returns status zero, Bash runs the commands after `then`.
- If it returns non-zero, Bash checks the next `elif`, if present; otherwise it runs `else`, if present.
- `fi` ends the conditional structure.

An `if` condition is not limited to `[ ]`; any command can be used. This is how scripts react to command success or failure. Detailed exit-status behavior is covered in [Lesson 09](../09-exit-status-codes/README.md).

### `if`, `elif`, and `else`

```bash
if condition; then
    commands
elif another_condition; then
    other_commands
else
    fallback_commands
fi
```

`elif` means “else if.” Bash tests the conditions in order and runs the commands under the first condition that returns status zero. It does not evaluate later `elif` conditions after finding a match, so only one branch in the chain can run. `else` is optional and handles all remaining cases. Each keyword has a specific position; `fi` closes the entire structure.

Assignment and comparison are different operations. `application_environment='staging'` assigns a value; it does not test anything. `[[ "$application_environment" == 'staging' ]]` compares the current value and returns a status. Do not write spaces around `=` in an assignment; use a comparison operator inside a test expression.

### Nested conditions

A conditional may appear inside another branch. This is useful when one decision only matters after an earlier decision is satisfied. Deep nesting can become difficult to read, so use the simplest structure that expresses the policy clearly.

```bash
if [[ "$request_status" == 'received' ]]; then
    if [[ "$approval_status" == 'approved' ]]; then
        printf '%s\n' 'The fictional request is approved.'
    else
        printf '%s\n' 'The fictional request needs approval.'
    fi
else
    printf '%s\n' 'No fictional request has been received.'
fi
```

The inner `if` is evaluated only when the outer request-status test succeeds. Each `fi` closes its own `if`; indentation shows which branch contains the nested condition. The example only prints fictional status messages.

### `test`, `[ ]`, and `[[ ]]`

`test` evaluates an expression and returns a status. In Bash, square brackets are an alternate spelling of the `test` command:

```bash
test -n "$request_name"
[ -n "$request_name" ]
```

In the bracket form, `[` is the command name and `]` is a required final argument. Spaces are required so Bash sees separate command and argument tokens.

Bash also provides `[[ ... ]]`, a conditional compound command:

```bash
[[ -n "$request_name" ]]
```

`[[ ]]` is Bash-specific and generally safer and more expressive in Bash scripts: it does not perform ordinary word splitting or filename expansion on its operands, and it supports `&&`, `||`, and pattern matching inside the expression. Variables should still be quoted for clarity and predictable string comparisons. For this workshop's Bash scripts, prefer `[[ ]]` unless demonstrating portable `test` syntax. Do not mix `[` and `[[` closing markers.

Use `=` for portable string equality with `test` and `[ ]`; Bash also accepts `==` there, but it is not portable across all `test` implementations. Inside Bash `[[ ... ]]`, both `=` and `==` perform string equality. If the right side of `==` in `[[ ... ]]` is unquoted, Bash treats wildcard characters such as `*` and `?` as a pattern. Quote the right side when you want literal equality; leave it unquoted only when pattern matching is intended. For example, `[[ "$config_name" == *.conf ]]` matches any value ending in `.conf`.

### Basic test operators

These are introductory examples only; detailed string, numeric, and file operator lessons follow:

| Category | Example | Meaning |
|---|---|---|
| String | `[[ -n "$approval" ]]` | `-n` is true if the string has nonzero length. |
| String | `[[ "$approval" == 'approved' ]]` | `==` checks whether the two strings match. |
| Numeric | `[[ "$retry_count" -ge 2 ]]` | `-ge` means the left integer is greater than or equal to the right integer. |
| File | `[[ -f "$report_file" ]]` | `-f` is true when the path exists and is a regular file. |
| File | `[[ -d "$report_dir" ]]` | `-d` is true when the path exists and is a directory. |

Use numeric operators for integer comparisons; do not use string ordering to compare numbers. File tests report properties of a path; they do not prove that the file's contents are correct. See [string tests](../06-string-test-operators/README.md), [numeric tests](../07-numeric-test-operators/README.md), and [file tests](../08-file-test-operators/README.md) for detailed coverage.

### Logical operators

Within `[[ ... ]]`, logical operators connect expressions:

- `condition1 && condition2` is true when both conditions are true.
- `condition1 || condition2` is true when at least one condition is true.
- `! condition` negates a condition: true becomes false and false becomes true.

The same operators can connect whole commands outside `[[ ]]`. In a command list, `first_command && next_command` runs the next command only if the first succeeds; `first_command || next_command` runs it only if the first fails. Bash short-circuits: it skips a command whose result is already determined by the left side. For example, it does not run the right side of `true || ...`, or the right side of `false && ...`. Inside `[[ ... ]]`, these operators combine tests; outside, they control whether another command runs.

### Required spaces and quoting

The expression must be separated into tokens. In `[ -f "$path" ]`, spaces after `[` and before `]` are required: `[` and `]` are command tokens, not decorative punctuation. The variable is quoted so a path containing spaces remains one argument. In `[[ -f "$path" ]]`, keep spaces between `[[`, each expression token, and `]]`; the markers are part of Bash syntax, not the single-bracket command. Quoting differs too: an unquoted expansion in `[ ]` can split into multiple arguments or expand wildcard characters, often causing errors; `[[ ]]` suppresses those ordinary expansions, but quoting variable values remains the clear, reliable habit.

## 6. Syntax breakdown

```bash
archive_available='yes'
checksum_verified='yes'

if [[ "$archive_available" == 'yes' && "$checksum_verified" == 'yes' ]]; then
    printf '%s\n' 'Both simulated backup checks passed.'
else
    printf '%s\n' 'A simulated backup check failed.'
fi
```

- `if` begins the branch structure.
- `[[ ... ]]` evaluates a Bash conditional expression.
- `archive_available='yes'` and `checksum_verified='yes'` assign fictional values; the variable names describe two independent verification results.
- `"$archive_available"` and `"$checksum_verified"` expand those values. Quoting keeps each expansion a single string.
- `==` compares each string for equality inside `[[ ]]`.
- `&&` requires both comparisons to be true; if either is false, Bash selects `else`.
- `;` is a command separator. Here it ends the condition so `then` can follow on the same physical line.
- `then` begins the commands for a true condition.
- `printf` prints the selected message; `'%s\n'` is its format string.
- `else` begins the fallback branch.
- `fi` ends the full conditional.

Expected output is `Both simulated backup checks passed.` If either variable is changed to a value other than the expected one, the `else` message prints. The example only reports simulated results; it neither creates nor reads an archive.

## 7. Command, operator, and special syntax explanations

| Item | Explanation |
|---|---|
| `if` | Starts a conditional command list and tests the status of the command or expression that follows. |
| `then` | Marks the start of commands for a successful condition. |
| `elif` | Adds another condition when earlier conditions were unsuccessful. |
| `else` | Starts the fallback branch if earlier conditions were unsuccessful. |
| `fi` | Ends an `if` structure. |
| `test expression` | Evaluates a test and returns status; no closing bracket is used. |
| `[ expression ]` | `[` is the test command; the closing `]` is a required argument. Spaces separate each token. |
| `[[ expression ]]` | Bash conditional compound command; `[[` and `]]` are the opening and closing tokens. |
| `true` / `false` | Bash built-in commands that return success / non-zero status without performing an operation; used here only to demonstrate branching. |
| `.` | A path component meaning the current working directory. |
| `$0` | A special parameter containing the script name or path as invoked; its exact value depends on how the script was started. |
| `-n STRING` | String test true when the string length is greater than zero. |
| `=` / `==` | String equality. Use portable `=` with `test` and `[ ]`; Bash `[[ ]]` accepts both. An unquoted right-hand `==` operand in `[[ ]]` is a pattern. |
| `!=` | String inequality operator. |
| `-eq` / `-ge` / `-lt` | Integer equality / greater-than-or-equal / less-than tests. |
| `-f PATH` / `-d PATH` | Tests for a regular file / directory. |
| `&&` | Logical AND inside `[[ ]]`; as a command-list operator, runs the next command only after success. |
| `||` | Logical OR inside `[[ ]]`; as a command-list operator, runs the next command only after failure. |
| `!` | Negates the status of a conditional expression or command. |
| `"$VARIABLE"` | Quoted variable expansion, preserving the value as one argument. |

## 8. Practical examples

Each linked Bash file contains complete, runnable code. From the repository root, replace `PATH` with the example's relative filename and run `bash PATH`; Bash reads and runs the script, so the file does not need its execute bit set. Validate an example with `bash -n PATH` (`-n` parses without running it), `shellcheck PATH` (static analysis), and then `bash PATH`. The examples only print messages, read simulated values, or check an existing path; none changes system state. For alternatives, edit the named sample value in a local practice copy rather than changing the shared lesson example.

### Example 1: `if/else` — simulated maintenance-window status

- **Scenario and complete code:** Report an open simulated window; [01-window-status.sh](examples/01-window-status.sh).
- **Syntax and variables:** `window_open='yes'` assigns a sample string. `if [[ ... ]]; then` tests the condition; `then` begins the successful branch, and `else` begins the fallback branch when the test returns non-zero. `fi` closes the complete conditional. `==` compares strings in Bash `[[ ]]`.
- **Expected output:** With `window_open='yes'`:
  ```text
  The simulated maintenance window is open.
  ```
- **Alternative and branch:** Change `window_open` to `no`; the test fails and the `else` branch prints:
  ```text
  The simulated maintenance window is closed.
  ```
- **Common mistake:** Describing this as a simple `if` without `else`, or assuming the `else` branch runs when the condition succeeds. The script contains both `then` and `else` branches; exactly one runs.

### Example 2: two independent `if` statements — path checks

- **Scenario and complete code:** Report whether the current directory and running script path exist; [02-path-check.sh](examples/02-path-check.sh).
- **Syntax and variables:** Each `if` is separate, so both tests run independently. `-d .` tests the current directory; `-f "$0"` tests whether `$0` (the script path as invoked) is a regular file. `printf` only reports results.
- **Expected output:** `The current directory is available.` then `This script file exists.`
- **Alternative and branch:** In a local copy, replace `.` with a nonexistent directory to suppress the first message; use a nonexistent path instead of `"$0"` to suppress the second.
- **Common mistake:** Treating two separate `if` statements as one `if`/`else` chain. The first result does not prevent the second test.

### Example 3: command success and failure — simulated prerequisite

- **Scenario and complete code:** Show that command status selects a branch; [03-command-result.sh](examples/03-command-result.sh).
- **Syntax and variables:** Bash built-ins `true` and `false` return success and failure without changing anything. They are commands used directly as each `if` condition; no variables are needed.
- **Expected output:** `The simulated prerequisite passed.` then `The simulated prerequisite did not pass.`
- **Alternative and branch:** Swap `true` and `false` in a local copy to observe the other branch for each `if`.
- **Common mistake:** Assuming a command must print text for its status to be tested. The status, not its output, controls the branch.

### Example 4: simple `if` — backup verification

- **Scenario and complete code:** Report only a simulated successful backup check; [04-simple-if-backup.sh](examples/04-simple-if-backup.sh).
- **Syntax and variables:** `backup_verified` stores a fictional yes/no state. `[[ "$backup_verified" == 'yes' ]]` compares it with the expected string; a simple `if` has no fallback branch.
- **Expected output:** `The simulated backup passed verification.`
- **Alternative and branch:** Change the value to `no`; the condition fails and this script prints nothing.
- **Common mistake:** Adding real archive or checksum commands to an example intended to model a condition only.

### Example 5: `if/else` — simulated disk-utilization threshold

- **Scenario and complete code:** Compare fake utilization with a warning threshold; [05-if-else-disk-usage.sh](examples/05-if-else-disk-usage.sh).
- **Syntax and variables:** `disk_usage` and `warning_threshold` are simulated integer percentages. `-ge` means greater than or equal to; `else` handles the below-threshold result. `%%` in the `printf` format prints a literal percent sign.
- **Expected output:** `Warning: simulated disk usage is 82% (threshold: 80%).`
- **Alternative and branch:** Set usage to `70` for the `else` message; set it to `80` to confirm equality meets the threshold.
- **Common mistake:** Comparing numeric values as strings or testing against a real disk when the demonstration calls for simulated input. Detailed numeric operators are covered in [Lesson 07](../07-numeric-test-operators/README.md).

### Example 6: `if/elif/else` — application environment

- **Scenario and complete code:** Select one status message for a simulated application environment; [06-if-elif-else-environment.sh](examples/06-if-elif-else-environment.sh).
- **Syntax and variables:** `application_environment` holds the environment name. Bash evaluates the `if` and then `elif` conditions in order; `else` handles unrecognized values.
- **Expected output:** `Staging environment selected.`
- **Alternative and branch:** Use `production` for the first branch or `development` for `else`. Only the first successful condition runs; later conditions are skipped.
- **Common mistake:** Expecting both a matching `if` branch and a later `elif` branch to run.

### Example 7: nested `if` — simulated service readiness

- **Scenario and complete code:** Report readiness only when the simulated service is active and its simulated health check passes; [07-nested-if-service-readiness.sh](examples/07-nested-if-service-readiness.sh).
- **Syntax and variables:** `service_active` controls the outer branch. Only when it is `yes` does Bash evaluate the nested condition using `health_check_passed`. Each `if` has its own `then` and `fi`.
- **Expected output:** `The simulated service is active but not ready.`
- **Alternative and branch:** Set both values to `yes` for ready; set `service_active` to `no` for the outer fallback. Set health to `yes` while service is `no` to confirm the inner check is skipped.
- **Common mistake:** Misplacing a `fi` so it closes the wrong `if`, or assuming the inner test runs when the outer condition fails.

### Example 8: `test` command — configuration-file existence

- **Scenario and complete code:** Check the conventional host configuration file without reading or editing it; [08-test-config-file.sh](examples/08-test-config-file.sh).
- **Syntax and variables:** `config_file` contains the path. `test -f "$config_file"` returns success when it is a regular file; `test` has no closing bracket.
- **Expected output:** On the assigned RHEL-compatible Linux lab, `/etc/hosts` should produce `Configuration file exists: /etc/hosts`. If the file is absent, the fallback message prints. The existence of a file does not verify its contents.
- **Alternative and branch:** Change `config_file` in a local copy to a nonexistent path to run the negative branch. On macOS, `/etc/hosts` is also normally present.
- **Common mistake:** Adding `]` to the `test` command form or assuming existence means a configuration is valid. Detailed file tests are covered in [Lesson 08](../08-file-test-operators/README.md).

### Example 9: single brackets `[ ]` — required directory

- **Scenario and complete code:** Check the current directory as a required working directory; [09-single-bracket-directory.sh](examples/09-single-bracket-directory.sh).
- **Syntax and variables:** `required_directory='.'` stores the current-directory path. `[ -d "$required_directory" ]` is the `test` command form: `[` is the command and `]` its required final argument. `-d` checks for a directory.
- **Expected output:** `Required directory is available: .`
- **Alternative and branch:** Set the variable to a nonexistent path in a local copy; the `else` message runs.
- **Common mistake:** Omitting a required space after `[` or before `]`, or leaving the variable unquoted so a path containing spaces becomes multiple arguments.

### Example 10: double brackets `[[ ]]` — configuration-name pattern

- **Scenario and complete code:** Recognize a simulated configuration filename by its suffix; [10-double-bracket-pattern.sh](examples/10-double-bracket-pattern.sh).
- **Syntax and variables:** `config_name` stores a sample filename. Bash `[[ ... ]]` is a compound conditional; the unquoted right side `*.conf` is a pattern, where `*` matches any sequence of characters.
- **Expected output:** `Recognized configuration file: backup.conf`
- **Alternative and branch:** Set the value to `backup.txt` to select `else`; set it to `app.conf` to match.
- **Common mistake:** Quoting `*.conf` when pattern matching is intended—then the asterisk is literal. Conversely, leave a pattern unquoted only when matching is intended.

### Example 11: logical AND `&&` — backup checks

- **Scenario and complete code:** Report success only when a simulated archive is available and its checksum is verified; [11-logical-and-backup.sh](examples/11-logical-and-backup.sh).
- **Syntax and variables:** `archive_available` and `checksum_verified` represent independent fictional checks. Inside `[[ ]]`, `&&` means both comparisons must be true.
- **Expected output:** `Both simulated backup checks passed.`
- **Alternative and branch:** Set either variable to a failing value; the `else` branch runs. Set both to failing values; it still runs.
- **Common mistake:** Using `||` when the policy requires both checks to pass. No archive is created or inspected.

### Example 12: logical OR `||` — alert escalation

- **Scenario and complete code:** Flag a simulated alert when severity is critical or the on-call lead requests review; [12-logical-or-alert.sh](examples/12-logical-or-alert.sh).
- **Syntax and variables:** `alert_severity` and `on_call_requested` are fictional states. Inside `[[ ]]`, `||` means at least one comparison must be true.
- **Expected output:** `Route the simulated alert for human review.`
- **Alternative and branch:** Set severity to `warning` and `on_call_requested` to `no` to run `else`; either `critical` or `yes` alone selects the first branch.
- **Common mistake:** Reading OR as “both.” Translate the policy into plain language before choosing the operator.

### Example 13: logical NOT `!` — required directory

- **Scenario and complete code:** Report when a required staging directory is absent; the script never creates it; [13-logical-not-directory.sh](examples/13-logical-not-directory.sh).
- **Syntax and variables:** `required_directory` stores a deliberately nonexistent sample path. `!` reverses the status of `[[ -d ... ]]`, so the first branch runs when the directory test fails.
- **Expected output:** `Required directory is missing: /path/that/does/not/exist`
- **Alternative and branch:** Set the variable to `.`; the negated condition is false and `else` reports the directory as available.
- **Common mistake:** Forgetting that `!` reverses the whole test result; read the condition aloud as “not a directory.”

### Example 14: short-circuit evaluation — command lists

- **Scenario and complete code:** Demonstrate status-gated command lists using harmless Bash built-ins and `printf`; [14-short-circuit-command-lists.sh](examples/14-short-circuit-command-lists.sh).
- **Syntax and variables:** No variables are used. Outside `[[ ]]`, `&&` runs its right-hand command only after success and `||` only after failure. The built-ins `true` and `false` provide fixed statuses.
- **Expected output:**
  ```text
  AND list:
  This message runs after success.
  OR list:
  This message runs after failure.
  ```
- **Alternative and branch:** `false && ...` and `true || ...` skip their `printf` commands because the left command already determines the result.
- **Common mistake:** Treating command-list operators as merely punctuation inside an `if` test. Here they decide whether a whole command executes.

## 9. Expected output

The default values in Examples 1–14 produce the outputs described in Section 8. The configuration-file example depends on whether `/etc/hosts` exists in the execution environment; the given RHEL-compatible Linux lab and macOS normally provide it. Change only simulated values or paths in a local practice copy to exercise alternate branches. No example performs maintenance, contacts a real service, or modifies system state.

## 10. Required live classroom demonstrations

1. **4 minutes:** Run Examples 3 and 6; predict how command status and first-match `elif` selection work.
2. **4 minutes:** Compare `test -d .`, `[ -d . ]`, and `[[ -d . ]]`; identify each closing token and required spaces.
3. **6 minutes:** Predict Example 11's outcome, then change one simulated backup value and explain why the result changes.
4. **6 minutes:** Run Example 14 and identify which commands short-circuit; contrast these command lists with `&&` and `||` inside `[[ ]]`.

### Required classroom exercise

Complete `maintenance_check.sh` and run all four approval/window combinations listed in the exercise guide. The ready outcome requires approval **and** an open window; do not perform actual maintenance.

### Optional independent learning

Run all remaining examples. In local copies, change each simulated value to exercise every branch, then explain the outcome before running it. Compare simple tests using `test`, `[ ]`, and `[[ ]]`; review the later lessons for detailed operator behavior.

## 11. Common mistakes

- Omitting spaces after `[` or before `]`.
- Writing `if condition` but forgetting `then` or `fi`.
- Using `]]` to close a single-bracket test or `]` to close `[[`.
- Confusing assignment (`name=value`) with comparison (`[[ "$name" == value ]]`); whitespace around an assignment's `=` changes its meaning.
- Assuming only one spelling works everywhere: `=` is portable in `test`/`[ ]`; Bash `[[ ]]` accepts both `=` and `==`.
- Quoting a `[[ ]]` right-hand pattern when wildcard matching is intended, or leaving a pattern unquoted when literal equality is intended.
- Comparing numbers as strings.
- Forgetting quotes around values used with `[ ]`.
- Assuming `&&` and `||` have the same role inside `[[ ]]` as between commands.
- Forgetting short-circuiting can skip the right-hand command.
- Treating a successful condition as proof that a later operation will succeed.
- Writing a condition whose positive and negative outcomes are not both tested.

## 12. Troubleshooting

| Symptom | Likely cause | Safe next step |
|---|---|---|
| `syntax error near unexpected token` | Missing `then`, `fi`, a closing bracket, or required space. | Check the structure and run `bash -n path/to/script.sh`. |
| `[[: command not found` | The script may be running under a shell other than Bash. | Invoke it with `bash path/to/script.sh` and inspect the shebang. |
| `missing ']'` or `too many arguments` | A bracket test may lack spaces or an expansion may split into multiple arguments. | Ensure spaces around `[` and `]`, and quote variables in `[ ]` tests. |
| Wrong branch runs for numeric values | Values may be compared as strings or contain unexpected text. | Use numeric test operators and verify the simulated integer values. Detailed validation comes later. |
| Both required conditions are not enforced | `||` may have been used instead of `&&`, or the conditions do not represent the policy. | Translate the requirement into plain language: “both” means AND; “either” means OR. |
| A file test passes but the program still fails | File existence does not guarantee readability, correct contents, or successful later commands. | State exactly what the test proves; add later validation as the lesson sequence progresses. |
| An expected message is skipped after `&&` or `||` | Short-circuit evaluation skipped a right-hand command. | Check the left command's exit status and decide whether the right side belongs on success (`&&`) or failure (`||`). |
| A pattern comparison behaves like exact text | The right-hand pattern may be quoted. | In a local copy, inspect whether the intended `[[ ... == pattern ]]` right operand is quoted. |

## 13. Student exercise

Complete [Student Exercise: `maintenance_check.sh`](exercises/README.md). It evaluates a simulated maintenance request and reports whether it is ready for review. It must not run actual maintenance or change system configuration.

## 14. Validation instructions

Run `bash -n` and ShellCheck on the exercise. Execute all four simulated approval/window combinations and record each observed branch. Confirm that only the approved-and-open combination reports readiness, every other combination reports not ready, and no state-changing command is present.

## 15. Acceptance criteria

- [ ] The exercise exists at `03-exercises/session-01/maintenance_check.sh`.
- [ ] Both approval and an open maintenance window are required for readiness.
- [ ] `&&`, `||`, or `!` is used appropriately and explained.
- [ ] Conditions produce readable, distinct status messages.
- [ ] All four approval/window combinations have been executed and recorded.
- [ ] `bash -n` and ShellCheck pass.
- [ ] The script performs no actual maintenance or system changes.
- [ ] The student can explain spaces, brackets, operators, and command-status branching.

## 16. Knowledge check

1. Why does status zero mean success in the Unix command convention, and how does `if` use it?
2. What does Bash do when an `if` test fails and an `elif` is present?
3. Why does only the first successful branch run in an `if`/`elif`/`else` chain?
4. How do assignment (`state=value`) and comparison (`[[ "$state" == value ]]`) differ?
5. Why are spaces required around the expression in `[ -d "$path" ]`?
6. How do quoting and word splitting differ between `[ ]` and `[[ ]]`?
7. When is `=` more portable than `==`, and where does Bash accept both?
8. What does an unquoted right-hand pattern such as `*.conf` do in `[[ "$name" == *.conf ]]`?
9. How do `&&`, `||`, and `!` behave inside `[[ ]]`?
10. How does command-list `&&` differ from `&&` inside a conditional expression?
11. What does short-circuit evaluation skip in `false && command`?
12. What can `test -f /etc/hosts` establish, and what does it not establish?
13. In the maintenance exercise, which of the four combinations may report ready, and why?
14. Why must a conditional script test negative cases as well as a positive case?

## 17. Copilot learning prompts

1. “Give me fictional test values and ask me to predict every branch before explaining.”
2. “Explain the token, quoting, and spacing differences between `test`, `[ ... ]`, and `[[ ... ]]`.”
3. “Quiz me on why `=` is portable in `[ ]` while Bash `[[ ]]` also supports `==`.”
4. “Show a harmless `[[ ]]` filename-pattern condition and ask me to predict whether it matches.”
5. “Contrast `&&` and `||` inside `[[ ]]` with command-list short-circuiting; ask me to explain which command runs.”
6. “Review my condition against a plain-language requirement and identify logical mismatches without rewriting it.”
7. “Help me build a four-row test matrix for approval and window states without writing my exercise solution.”
8. “Inspect this example for system-changing commands and explain exactly what it reads or executes.”

## 18. Git checkpoint

Follow the detailed personal-workstation → personal-fork → Linux-lab workflow in [the exercise Git instructions](exercises/README.md). Verify your current branch and personal-fork `origin`, review status, stage only the exercise using `git add -- PATH`, inspect staged changes, commit, and push to your authorized student branch. On GitHub, open your personal fork and use its branch selector (or the branch list) to locate and verify the pushed student branch. On Linux, fetch the branch and, if it does not yet exist as a local branch, create a local tracking branch before validating the exercise.

## 19. Connection to `poofuser.sh`

The final project will need conditions for account existence, permissions, options, archive verification, and safe operation decisions. This lesson teaches branching mechanics only. The backup examples model how to express multiple prerequisites, but they do not create or verify real archives. Later lessons add detailed test operators, privilege checks, account lookup, and error handling; do not infer or implement the capstone's full logic now.

## 20. Lesson summary

- An `if` condition branches based on a command or test's exit status.
- `then`, `elif`, `else`, and `fi` define the branch structure.
- `test`, `[ ]`, and Bash `[[ ]]` have related but distinct syntax.
- Use `&&`, `||`, and `!` to express combined logic clearly.
- Test every decision path with harmless simulated values.
- A condition proves only what its test expresses; it does not guarantee later work succeeds.
