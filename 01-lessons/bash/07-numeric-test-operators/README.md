# Lesson 07: Numeric Test Operators

**Session:** 1 — Bash and Git Fundamentals
**Required independent practice:** Complete [`resource_threshold_monitor.sh`](exercises/README.md) and its full validation matrix.
**Required live classroom demonstrations:** 15 minutes total.
**Environment:** Bash on an assigned RHEL-compatible Linux lab or local Bash environment.

## 1. Introduction

Numeric test operators compare integer values. Linux administrators use them for resource thresholds, IDs, ports, status counts, and boundary checks. This lesson uses fictional values only. The scripts do not monitor real resources or change accounts, services, filesystems, or configuration.

## 2. Learning objectives

By the end of this lesson, you can:

- Explain `-eq`, `-ne`, `-gt`, `-lt`, `-ge`, and `-le`.
- Use numeric tests with `test`, `[ ]`, `[[ ]]`, and `(( ))`.
- Explain arithmetic truth values and command exit statuses.
- Distinguish string equality, numeric tests, arithmetic conditions, and arithmetic expansion.
- Validate integer input before arithmetic evaluation.
- Apply bounded nine-digit input policy and inclusive/exclusive boundaries.
- Explain leading zeros, negative integers, zero, and decimals.

## 3. Why this matters to a Linux System Administrator

Administrators compare CPU, disk, memory, ports, UIDs, counts, and limits. A malformed value can cause a false warning or an arithmetic error. Numeric input must be validated, bounded, and compared with the intended operator. A warning must use the exact inclusive or exclusive boundary required by policy.

## 4. Real-world scenario

An operations team wants a fictional server check that reports CPU, disk, and memory warnings. An application team also needs to validate a fictional port. The examples calculate no real measurements and make no system changes.

## 5. Detailed technical explanation

### Numeric versus string comparisons

String equality compares text:

```bash
[[ '8' == '08' ]]
```

This is false because the strings have different characters. Inside `[ ]`, `-eq` compares integers:

```bash
[ 8 -eq 08 ]
[[ 8 -eq 08 ]]
```

Both examples evaluate integer values and can accept `08` as decimal 8 in tested Bash implementations, although leading-zero arithmetic behavior is context-dependent. Do not rely on that behavior. Use a validated canonical decimal string instead.

This comparison uses arithmetic truth:

```bash
(( 8 == 8 ))
```

It returns status zero because the arithmetic expression is true. It is not string comparison.

Compare these four forms exactly:

| Expression | Meaning | Typical Bash result |
|---|---|---|
| `[[ 8 == 08 ]]` | String equality | False: `8` and `08` are different text |
| `[ 8 -eq 08 ]` | Integer equality in `test`/`[` | True in Bash when `08` is converted as integer 8 |
| `[[ 8 -eq 08 ]]` | Integer test with arithmetic evaluation | It can report an arithmetic base error for `08` rather than a reliable comparison |
| `(( 8 == 8 ))` | Arithmetic equality condition | True with exit status 0 |

The leading-zero behavior is a reason to reject `08` through workshop format validation before arithmetic. Do not depend on the exact conversion behavior of `[ ]` or `[[ ]]`.

Trusted fixed values can demonstrate negative integers and zero:

```bash
[[ -5 -lt 0 ]]
[[ 0 -ge 0 ]]
(( 0 == 0 ))
(( -1 < 0 ))
```

The first and third conditions are true. Bash fixed-width arithmetic uses integers and does not directly support decimal fractions.

### Numeric test operators

| Operator | Meaning | Example |
|---|---|---|
| `-eq` | Integers are equal | `[[ "$uid" -eq 1000 ]]` |
| `-ne` | Integers differ | `[[ "$status" -ne 0 ]]` |
| `-gt` | Left integer is greater | `[[ "$cpu" -gt 90 ]]` |
| `-lt` | Left integer is less | `[[ "$memory" -lt 512 ]]` |
| `-ge` | Left integer is greater than or equal | `[[ "$disk" -ge 85 ]]` |
| `-le` | Left integer is less than or equal | `[[ "$port" -le 65535 ]]` |

### `test`, `[ ]`, `[[ ]]`, and arithmetic evaluation

`test` and `[ ]` are equivalent command forms:

```bash
test "$disk" -ge 85
[ "$disk" -ge 85 ]
```

In `[ "$disk" -ge 85 ]`, `[` is the command name and `]` is the final required argument. Spaces around `[` and `]` are required.

`[[ "$disk" -ge 85 ]]` is a Bash conditional expression. Numeric operators inside `[[ ]]` can evaluate operands as Bash arithmetic expressions. **Quoting does not prevent arithmetic evaluation.** An expression in a variable can contain unexpected operations or substitutions, so format validation must happen first.

For this reason, this is unsafe for untrusted input:

```bash
[[ "$untrusted" -gt 10 ]]
(( untrusted > 10 ))
```

Even if quoted in `[[ ]]`, the left operand may still be evaluated as an arithmetic expression. Never evaluate untrusted input in `[[ ]]`, `(( ))`, or `$(( ))` before validation.

The operators `<` and `>` can be interpreted as shell redirection operators with `[ ]` or `test`. Use numeric operators there:

```bash
[ "$port" -ge 1024 ]
[ "$port" -le 65535 ]
```

Inside Bash `[[ ]]`, `<` and `>` perform string ordering, not the numeric test behavior described above. Inside `(( ))`, they are arithmetic comparison operators.

### Arithmetic conditions and arithmetic expansion

An arithmetic condition uses `(( ))` and returns a command exit status:

```bash
if (( port >= 1024 && port <= 65535 )); then
    printf '%s\n' 'Port is in range.'
fi
```

An arithmetic truth value is either zero or nonzero:

- Zero means false.
- A nonzero result means true.

A command exit status is also a status convention:

- Exit status zero means success/true.
- Any nonzero status means failure/false.

These conventions align by design but are different concepts. `(( 8 == 9 ))` has arithmetic result zero and exits false. `(( 8 == 8 ))` has a nonzero arithmetic result and exits success.

Arithmetic expansion uses `$(( ))` and substitutes calculated text:

```bash
next_port=$(( port + 1 ))
```

Do not place untrusted input in arithmetic expansion until it passes format and length validation.

### Arithmetic comparison operators

Inside `(( ))`, use `==`, `!=`, `>`, `<`, `>=`, and `<=`. These are arithmetic operators. Example 08 demonstrates a true and false branch for all six.

### Leading zeros, negative integers, and zero

Leading zeros can trigger octal interpretation in Bash arithmetic contexts. For example, `08` is invalid as octal in some arithmetic evaluations, while `010` can be interpreted as octal 8. This lesson avoids ambiguity with a canonical decimal policy:

- `0` is accepted.
- Positive decimal integers without leading zeros are accepted.
- Negative values and signs are rejected.
- Decimal fractions are rejected.
- Whitespace is rejected.
- Arithmetic expressions are rejected.

The accepted form is validated by:

```bash
[[ "$value" =~ ^(0|[1-9][0-9]{0,8})$ ]]
```

The expression components are:

- `^` anchors the match to the start.
- `(` starts a group.
- `0` matches the value exactly zero.
- `|` means OR.
- `[1-9]` matches the first digit from 1 through 9.
- `[0-9]` matches any decimal digit.
- `{0,8}` means the previous `[0-9]` may repeat 0 through 8 times.
- `)` ends the group.
- `$` anchors the match to the end.

Together, the alternatives permit `0` or a number from 1 through 999999999. The nine-digit limit is a conservative teaching policy, not Bash's actual maximum integer size. Bash uses fixed-width integer arithmetic and does not automatically detect all overflow situations. The workshop policy prevents values beyond the policy before arithmetic evaluation.

### Integer and decimal limitations

Positive integers include `1`, `42`, and `65535`. Negative integers include `-1` and `-512`; this lesson rejects negatives as resource input. Zero is neither positive nor negative. Bash integer arithmetic does not directly support decimal fractions such as `85.5`. Formatting and range checks must use integer policy before numeric comparison.

### Boundary conditions

Inclusive and exclusive comparisons differ:

```bash
[[ "$disk" -ge 85 ]]  # 85 passes
[[ "$cpu" -gt 80 ]]   # 80 fails
[[ "$memory" -lt 512 ]] # 511 passes
```

### Safe validation and overflow

Format validation and length validation happen before arithmetic evaluation:

```bash
if [[ ! -v value ]]; then
    printf '%s\n' 'Value is unset.'
elif [[ -z "$value" ]]; then
    printf '%s\n' 'Value is empty.'
elif [[ ${#value} -gt 9 ]]; then
    printf '%s\n' 'Value exceeds nine digits.'
elif [[ "$value" =~ ^(0|[1-9][0-9]{0,8})$ ]]; then
    printf '%s\n' 'Value has the accepted format.'
else
    printf '%s\n' 'Value has an invalid format.'
fi
```

`[[ -v value ]]` tests whether the variable named `value` is set, even if it is empty. The `-v` test requires Bash 4.2 or newer and is not POSIX syntax. `${#value}` gives the string length. These checks do not evaluate the value as an arithmetic expression.

With `set -u` (also written `set -o nounset`), expanding an unset variable directly can stop the script with an error. Use the parameter expansion `${NAME-}` when a value may be unset:

```bash
set -u
safe_value=${NUMERIC_INPUT-}
printf 'Input: <%s>\n' "$safe_value"
```

`${NAME-}` expands to `NAME`'s value when set and to an empty string when unset; it does not change the variable. A set-but-empty variable also expands to an empty string, so use `[[ -v NAME ]]` when the distinction between unset and empty matters. Do not treat direct expansion of a possibly unset variable as universally safe under `set -u`.

Arithmetic expressions can contain operators and command substitutions. For example, input should never be directly placed into `(( "$input" ))`, `$((input))`, or `eval`. Validate against the bounded regular expression first.

## 6. Syntax breakdown

```bash
disk_usage=85

if [[ "$disk_usage" -ge 85 ]]; then
    printf '%s\n' 'Disk warning.'
fi
```

- `disk_usage=85` assigns the trusted fixed integer text.
- `if` begins the conditional.
- `[[` opens a Bash conditional expression.
- `"$disk_usage"` safely expands and quotes the operand.
- `-ge` compares two integers for greater than or equal.
- `85` is the threshold operand.
- `]]` closes the expression.
- `then` begins commands after success.
- `printf '%s\n' 'Disk warning.'` prints the message and newline.
- `fi` closes the conditional.

## 7. Command, operator, and special syntax explanations

- `-eq`, `-ne`, `-gt`, `-lt`, `-ge`, and `-le` are numeric test operators.
- `(( ))` evaluates arithmetic and returns an exit status.
- `$(( ))` evaluates arithmetic and substitutes the calculated text.
- `=~` starts a Bash regular-expression match.
- `${#value}` expands to the number of characters in `value`.
- `{0,8}` in the bounded regex repeats the preceding digit expression.
- `&&` inside `[[ ]]` requires both expressions to succeed.
- `||` inside `[[ ]]` succeeds if either expression succeeds.
- `[[ -v NAME ]]` tests whether `NAME` is set and is available in Bash 4.2 and newer.
- The Bash 3.2 included with many macOS installations does not support `[[ -v NAME ]]`; use Bash 4.2 or newer when running this example.
- `${NAME-}` expands to the value of a set variable or to an empty string if it is unset; it is safe for optional input under `set -u`.
- `set -u` enables unset-variable checking. It helps catch mistakes but requires safe handling of optional variables.

## 8. Practical examples

All scripts are in [`examples/`](examples/) and run from the repository root.

### 1. Equal UID

Script: [`01-equal-user-id.sh`](examples/01-equal-user-id.sh)

The script fixes `fictional_uid=1000` and demonstrates `-eq`. It accepts no external input.

```bash
bash 01-lessons/bash/07-numeric-test-operators/examples/01-equal-user-id.sh
```

Expected output:

```text
Fictional UID: 1000
UID matches the fictional employee account.
```

Positive test: fixed UID 1000 equals expected UID 1000. Negative test: change the fixed fictional value to 1001 in the script and expect `UID does not match the fictional employee account.` This educational edit occurs in the practice copy only.

Common mistakes: using `==` in `[ ]` for numeric policy or accepting an external UID without validation.

Troubleshooting: display both values and verify the fixed value is an integer.

### 2. Exit status not equal

Script: [`02-not-equal-exit-status.sh`](examples/02-not-equal-exit-status.sh)

The fixed fictional status is 1. `-ne` compares it with success status 0.

Expected output:

```text
Simulated exit status: 1
The simulated command failed or returned a nonzero status.
```

Change the fixed value to 0 for a negative test. Expected: `The simulated command succeeded with status 0.`

Common mistake: treating exit status 0 as arithmetic false. Troubleshoot by remembering that exit status 0 means success.

### 3. CPU above threshold

Script: [`03-greater-than-cpu-usage.sh`](examples/03-greater-than-cpu-usage.sh)

The fixed CPU value is 91 and the threshold is 90. `-gt` is exclusive.

Expected output:

```text
Simulated CPU usage: 91%
CPU usage is above 90%; a critical-review warning applies.
```

Change the fixed value to 90 for the negative boundary. The exact output is `CPU usage is not above 90%.`

### 4. Available memory below threshold

Script: [`04-less-than-available-memory.sh`](examples/04-less-than-available-memory.sh)

The fixed value is 511 MB. `-lt` makes 512 the first value that is not low.

Expected output:

```text
Available memory: 511 MB
Available memory is below 512 MB.
```

Change the fixed value to 512 for the negative boundary: `Available memory is at least 512 MB.`

### 5. Disk usage at inclusive threshold

Script: [`05-disk-usage-threshold.sh`](examples/05-disk-usage-threshold.sh)

The fixed value is 85 and `-ge` includes 85.

Expected output:

```text
Simulated disk usage: 85%
Disk warning: utilization is at or above 85%.
```

Change the fixed value to 84 for the negative branch: `Disk utilization is below 85%.`

### 6. Available storage capacity

Script: [`06-available-storage-check.sh`](examples/06-available-storage-check.sh)

Both fixed values are 700 GB. `-le` makes equality pass.

Expected output:

```text
Requested: 700 GB; available: 700 GB
The fictional storage request fits capacity.
```

Change the requested value to 701 for a negative result: `The fictional storage request exceeds capacity.`

### 7. Application port range

Script: [`07-numeric-range-validation.sh`](examples/07-numeric-range-validation.sh)

This example validates external input and uses bounded numeric format:

```bash
SIMULATED_PORT=8080 bash 01-lessons/bash/07-numeric-test-operators/examples/07-numeric-range-validation.sh
```

Expected output:

```text
Simulated application port: 8080
The port is within the accepted range.
```

Also test 1024 and 65535, both valid; 1023 and 65536, outside; and malformed values. `&&` joins the lower and upper range tests. `||` joins outside-range tests.

The 1024–65535 range is a fictional application policy for this example, not the complete range of valid TCP and UDP port numbers or a universal port rule.

Lower-bound command:

```bash
SIMULATED_PORT=1024 bash 01-lessons/bash/07-numeric-test-operators/examples/07-numeric-range-validation.sh
```

Upper-bound command:

```bash
SIMULATED_PORT=65535 bash 01-lessons/bash/07-numeric-test-operators/examples/07-numeric-range-validation.sh
```

Both print `The port is within the accepted range.`

Invalid lower command:

```bash
SIMULATED_PORT=1023 bash 01-lessons/bash/07-numeric-test-operators/examples/07-numeric-range-validation.sh
```

It prints `The port is outside the range 1024 through 65535.`

### 8. Arithmetic comparisons

Script: [`08-arithmetic-comparisons.sh`](examples/08-arithmetic-comparisons.sh)

It uses trusted fictional integers and demonstrates a true and false branch for `==`, `!=`, `>`, `<`, `>=`, and `<=`.

Expected output:

```text
left=80 right=80 greater=81
==: left and right are equal.
!=: left and greater value are not equal.
> : greater value is greater than left.
< : left is less than greater value.
>=: left is greater than or equal to right.
<=: left is less than or equal to right.
== false branch: left is not equal to greater value.
!= false branch: left and right are equal.
> false branch: smaller value is not greater than left.
< false branch: greater value is not less than left.
>= false branch: smaller value is less than left.
<= false branch: greater value is greater than left.
```

Common mistake: placing untrusted text into `(( ))`. Troubleshooting: use fixed values in this example or validated integers in an external-input script.

### 9. Safe numeric input validation

Script: [`09-numeric-input-validation.sh`](examples/09-numeric-input-validation.sh)

Supply a shell environment variable to a single command:

```bash
NUMERIC_INPUT=512 bash 01-lessons/bash/07-numeric-test-operators/examples/09-numeric-input-validation.sh
```

The assignment exists only in the environment of that command. To guarantee the variable is unset, remove it from the environment before Bash starts:

```bash
env -u NUMERIC_INPUT bash 01-lessons/bash/07-numeric-test-operators/examples/09-numeric-input-validation.sh
```

Here, `env -u NUMERIC_INPUT` removes that variable from the command's environment, and `bash PATH` runs the specified script with Bash. This script distinguishes unset input, explicitly empty input, and all other malformed values.

Expected results:

| Input command or state | Exact output |
|---|---|
| `NUMERIC_INPUT=512 bash ...` | `Numeric input: <512>` then `Valid integer: at or above the 80 threshold.` |
| `env -u NUMERIC_INPUT bash ...` | `Numeric input: <>` then `Invalid: NUMERIC_INPUT is unset.` |
| `NUMERIC_INPUT='' bash ...` | `Numeric input: <>` then `Invalid: NUMERIC_INPUT is explicitly empty.` |
| `NUMERIC_INPUT=079 bash ...` | `Numeric input: <079>` then `Invalid: enter a canonical nonnegative integer; decimals and signs are not accepted.` |
| `NUMERIC_INPUT=-1 bash ...` | `Numeric input: <-1>` then `Invalid: enter a canonical nonnegative integer; decimals and signs are not accepted.` |
| `NUMERIC_INPUT=8.5 bash ...` | `Numeric input: <8.5>` then `Invalid: enter a canonical nonnegative integer; decimals and signs are not accepted.` |
| `NUMERIC_INPUT=abc bash ...` | `Numeric input: <abc>` then `Invalid: enter a canonical nonnegative integer; decimals and signs are not accepted.` |
| `NUMERIC_INPUT='   ' bash ...` | `Numeric input: <   >` then `Invalid: enter a canonical nonnegative integer; decimals and signs are not accepted.` |
| `NUMERIC_INPUT='6*7' bash ...` | `Numeric input: <6*7>` then `Invalid: enter a canonical nonnegative integer; decimals and signs are not accepted.` |
| `NUMERIC_INPUT=1234567890 bash ...` | `Numeric input: <1234567890>` then `Invalid: integer length exceeds nine digits.` |

The script checks existence and emptiness before format, and checks length before comparing the bounded regex. It does not use the untrusted text in arithmetic until format and length validation succeed.

Examples 07 and 09 print invalid-input messages but still return exit status 0: the demonstration scripts report the result, and their final `printf` succeeds. Production error handling and choosing meaningful nonzero exit statuses are covered in Lesson 09.

### 10. Boundary condition testing

Script: [`10-boundary-condition-testing.sh`](examples/10-boundary-condition-testing.sh)

The script demonstrates values 79, 80, and 81. A `for` loop in Bash repeats commands for a list of values. This is only a short demonstration; complete loop instruction is in [Lesson 17: For and While Loops](../17-for-and-while-loops/README.md).

Expected output:

```text
Value: 79; inclusive (-ge)=no warning; exclusive (-gt)=no warning
Value: 80; inclusive (-ge)=warning; exclusive (-gt)=no warning
Value: 81; inclusive (-ge)=warning; exclusive (-gt)=warning
```

## 9. Expected output

The expected output for each of the ten examples is shown in Section 8. Examples 01–06, 08, and 10 use fixed fictional values, so their output is stable unless their sample assignments are changed. Examples 07 and 09 depend on the input supplied in the command; their valid, boundary, unset, empty, and invalid outputs are listed with those examples. No example measures a real system or changes system state.

## 10. Required live classroom demonstrations

Required live allocation: 15 minutes.

| Minutes | Required demonstration |
|---:|---|
| 4 | Fixed-values `-eq` and `-ne`; positive and negative branches |
| 4 | Fixed-values `-gt`, `-lt`, `-ge`, and `-le`; boundary values |
| 3 | Compare leading-zero string and numeric examples, `(( ))`, and `$(( ))` |
| 4 | Example 09: unset, empty, valid, malformed, and excessive input |

### Required independent study

Complete these example demonstrations outside the 15-minute classroom allocation:

- Test ports 1023, 1024, 65535, and 65536.
- Test Example 09 with a decimal, whitespace, and arithmetic expression.
- Compare `[[ 8 == 08 ]]`, `[ 8 -eq 08 ]`, `[[ 8 -eq 08 ]]`, and `(( 8 == 8 ))`.

### Optional independent practice

- Test additional valid integers, including `0` and `999999999`, with Example 09.
- Predict whether a value should pass before running each input example; explain which validation check determines the result.
- In a temporary practice copy, compare a safe `${NAME-}` expansion with the set-variable check under `set -u`. Do not directly expand a possibly unset variable.

## 11. Common mistakes

- Using `<` or `>` with `[ ]` as though they are numeric operators.
- Assuming quoting stops arithmetic evaluation in `[[ ]]`.
- Passing unvalidated text to `(( ))` or `$(( ))`.
- Using `-gt` when policy requires the threshold itself to pass.
- Using `-ge` for a strict “greater than” requirement.
- Accepting leading zeros inconsistently.
- Assuming Bash detects integer overflow.
- Using decimal values under an integer-only policy.
- Treating a short string as automatically safe for arithmetic.

## 12. Troubleshooting

| Symptom | Likely cause | Safe next step |
|---|---|---|
| `integer expression expected` | Empty, malformed, or unvalidated operand reached arithmetic evaluation. | Stop arithmetic; validate format and length first. |
| Leading-zero result differs | Bash arithmetic interpreted a leading zero in an arithmetic context. | Use canonical decimal validation and reject leading zeros except `0`. |
| A boundary unexpectedly fails | The operator is exclusive instead of inclusive. | Use `-ge` or `-le` for an inclusive boundary. |
| `[[: not found` or direct `<` behaves oddly | Script is not run by Bash or redirection is used with `[ ]`. | Run as Bash and use numeric test operators. |
| A whitespace-only value passes | Format validation used only `-n` or did not anchor a regex. | Use the bounded anchored regex. |
| Excessive integer reaches comparison | Length was not checked first. | Check `${#value}` before regex or arithmetic. |
| An arithmetic expression changes state | Untrusted text reached arithmetic evaluation. | Remove it, validate format, and retest in an isolated script. |

## 13. Student exercise

**Required independent practice:** Complete [`resource_threshold_monitor.sh`](exercises/README.md) and run and record the full validation matrix there. The complete exercise and all matrix cases are not required during the 15-minute classroom demonstration. It evaluates fictional CPU, disk, and memory values independently, validates the bounded numeric format, and does not monitor real resources or change a system.

## 14. Validation instructions

From the repository root:

```bash
for script in 01-lessons/bash/07-numeric-test-operators/examples/*.sh; do
    printf '\n%s\n' "$script"
    bash -n "$script" || break
    shellcheck "$script" || break
done

bash 01-lessons/bash/07-numeric-test-operators/examples/01-equal-user-id.sh
bash 01-lessons/bash/07-numeric-test-operators/examples/07-numeric-range-validation.sh
NUMERIC_INPUT=512 bash 01-lessons/bash/07-numeric-test-operators/examples/09-numeric-input-validation.sh
bash 01-lessons/bash/07-numeric-test-operators/examples/10-boundary-condition-testing.sh
git diff --check
```

`for script in .../*.sh` iterates over each filename matched by the `*.sh` wildcard, storing the current filename in `script`; the quotes preserve it as one argument. `printf '\n%s\n' "$script"` prints a blank line and the filename. `bash -n PATH` parses one script without executing it. Passing multiple filenames to `bash -n` does not parse every file: Bash treats the first filename as its script and subsequent filenames as arguments to that script. The loop therefore checks each matching script separately. `|| break` stops the loop if either check fails. `shellcheck PATH` analyzes one script, and `bash PATH` executes a script; `PATH` here means a script's pathname, not the environment variable. `git diff --check` checks changed lines for whitespace errors.

## 15. Acceptance criteria

- [ ] All ten example scripts exist with `#!/usr/bin/env bash`.
- [ ] Examples 01–06 use fixed trusted fictional integers.
- [ ] Examples 07 and 09 use validated external input safely.
- [ ] The bounded regex accepts at most nine digits.
- [ ] Leading zeros, negative values, decimals, whitespace, and arithmetic expressions are rejected.
- [ ] Example 07 validates the 1024–65535 port range.
- [ ] Example 08 demonstrates true and false outcomes for all six arithmetic comparisons.
- [ ] Example 10 demonstrates 79, 80, and 81.
- [ ] All scripts pass `bash -n` and ShellCheck.
- [ ] No script performs real monitoring or modifies a system.
- [ ] Relative links resolve and `git diff --check` passes.

## 16. Knowledge check

1. Which operator means integer equality?
2. What is the difference between `-gt` and `-ge` at 80?
3. Why can quoting an operand in `[[ ]]` not prevent arithmetic evaluation?
4. What does `(( 8 == 8 ))` return in arithmetic and exit-status terms?
5. What is the difference between `$(( ))` and `(( ))`?
6. Why is `[[ '8' == '08' ]]` false while numeric comparisons may treat the values as 8?
7. What happens to `<` and `>` when used incorrectly with `[ ]` or `test`?
8. What does `{0,8}` mean in the bounded regex?
9. Why is the nine-digit policy not Bash's actual maximum integer size?
10. Why can Bash arithmetic overflow without an automatic warning?
11. Why must input be validated before arithmetic expansion?
12. How do unset and explicitly empty values differ in Example 09?
13. What does negative integer input mean for this lesson's resource policy?
14. How do inclusive and exclusive threshold checks differ?

## 17. Copilot learning prompts

1. Quiz me on `-eq`, `-ne`, `-gt`, `-lt`, `-ge`, and `-le` without writing a script.
2. Explain why quoting does not make untrusted arithmetic safe.
3. Give me boundary test pairs for 79, 80, and 81 and ask me to choose operators.
4. Review my bounded regex and explain each component.
5. Compare my Bash arithmetic condition with a numeric test in `[[ ]]`.
6. Help me design a test matrix for the resource exercise without providing the solution.

## 18. Git checkpoint

Use the approved Lesson 06 student-workstation → personal-fork → Linux-lab workflow.

Verify the branch and personal fork:

```bash
git branch --show-current
git remote -v
```

`git branch --show-current` prints the checked-out local branch. `git remote -v` prints fetch and push locations. Stop if the branch is wrong or `origin` is not your personal fork.

Inspect and stage only the exercise:

```bash
git status --short
git add -- 03-exercises/session-01/resource_threshold_monitor.sh
git diff --cached --name-only
git diff --cached --stat
git diff --cached --check
git diff --cached -- 03-exercises/session-01/resource_threshold_monitor.sh
```

`git status --short` lists working-tree changes. `git add -- PATH` stages only the named path; `--` ends option parsing. `git diff --cached --name-only` lists every staged filename. Stop if any unrelated file is staged. `git diff --cached --stat` summarizes staged changes. `git diff --cached --check` detects staged whitespace errors. `git diff --cached -- PATH` shows the staged exercise.

Commit and push:

```bash
git commit -m "Add resource threshold monitor exercise"
git push -u origin STUDENT_BRANCH
git fetch origin
```

`git commit -m "message"` creates the local commit. `git push -u origin STUDENT_BRANCH` pushes and establishes upstream tracking. `git fetch origin` downloads remote references without changing the checked-out branch.

On GitHub, open the personal fork, select **Branch: STUDENT_BRANCH**, and confirm the exercise commit.

On Linux, verify the remote and worktree:

```bash
git remote -v
git status --porcelain
git fetch origin
```

Stop if `origin` is not the personal fork or the Linux worktree is not clean.

If the branch does not exist locally:

```bash
git switch --track origin/STUDENT_BRANCH
git branch --show-current
git status --porcelain
git pull --ff-only origin STUDENT_BRANCH
git log -1 --oneline
```

If it already exists locally:

```bash
git switch STUDENT_BRANCH
git branch --show-current
git status --porcelain
git pull --ff-only origin STUDENT_BRANCH
git log -1 --oneline
```

Do not run both switch procedures. `git switch --track` creates a local branch tracking `origin/STUDENT_BRANCH`. `git switch` selects an existing branch. `git pull --ff-only` rejects divergent histories instead of creating merge commits. `git log -1 --oneline` verifies the latest commit.

Then run `bash -n`, ShellCheck, and the exercise matrix on Linux. The environment-specific Linux result should be reported only after it is performed.

## 19. Connection to `poofuser.sh`

`poofuser.sh` will use numeric comparisons to check UIDs and verify root privileges (the root UID is 0); numeric tests alone do not prove an account is safe to change. It will also check argument counts: Bash's special variable `$#` contains the number of command-line arguments, allowing the script to distinguish missing input from one or more requested usernames. Exit status 0 conventionally reports success, while nonzero statuses report failure; production error handling is covered in Lesson 09. The final project must still protect system and service accounts, validate archives, and preserve its dry-run and destructive-operation safeguards.

## 20. Lesson summary

- Numeric operators compare integer values; string operators compare text.
- Quoting a value in `[[ ]]` does not prevent arithmetic evaluation.
- Validate format and length before `[[ ]]`, `(( ))`, or `$(( ))`.
- Accept canonical nonnegative integers with at most nine digits under this workshop policy.
- Use `-ge` and `-le` for inclusive boundaries and `-gt` and `-lt` for exclusive boundaries.
- Arithmetic conditions return command statuses that follow the zero-success/nonzero-failure convention.
