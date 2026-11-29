# Student Exercise: `resource_threshold_monitor.sh`

**Type:** Required independent practice for Lesson 07
**Submission path:** `03-exercises/session-01/resource_threshold_monitor.sh`
**Environment:** Develop on a personal workstation; retrieve and validate on the assigned RHEL-compatible Linux lab.
**Safety:** Use fixed assignments or previously taught `read` techniques. Never perform real monitoring or modify accounts, services, filesystems, or configuration.

## Real-world scenario

An infrastructure operations team needs a script that evaluates fictional server resource metrics and reports whether each resource requires attention.

## Required thresholds

| Resource | Warning condition |
|---|---|
| CPU utilization | Greater than or equal to 80% |
| Disk utilization | Greater than or equal to 85% |
| Available memory | Less than 512 MB |

## Requirements

Create `resource_threshold_monitor.sh` at the exact submission path. The script must:

1. Start with `#!/usr/bin/env bash` and include a brief purpose comment.
2. Represent CPU utilization, disk utilization, and available memory using fixed assignments or previously taught `read` techniques.
3. Use this canonical numeric format for every resource:

   ```text
   ^(0|[1-9][0-9]{0,8})$
   ```

   - Accept `0`.
   - Accept positive decimal integers without leading zeros.
   - Accept no more than nine digits.
   - Reject negative values, signs, decimal fractions, whitespace, arithmetic expressions, and values longer than nine digits.
4. Validate format and length before numeric arithmetic or comparison.
5. Reject negative values through the canonical format policy.
6. Reject CPU and disk percentages greater than 100.
7. Validate memory as an accepted numeric value; memory has no upper percentage limit.
8. Report CPU, disk, and memory independently.
9. Print a clear field-specific invalid-input message.
10. Test normal values, exact boundaries, invalid values, and combined cases.
11. Perform no actual monitoring or system changes.
12. Pass `bash -n`, ShellCheck, and every matrix case.

Do not require positional parameters; they belong to a later lesson. Do not use `$((unvalidated_input))`, `(( unvalidated_input ))`, or `eval`.

## Numeric policy

The regular expression must match only:

- `0`
- Positive decimal integers from 1 through 999999999
- A first digit of 1–9
- No leading zero except for `0`

`{0,8}` permits the remaining 0 through 8 digits. The nine-digit maximum is a conservative teaching policy, not Bash's actual fixed-width integer limit.

Before numeric comparison, check unset or empty state when applicable, check that the string contains no more than nine characters, and match the bounded regex.

Arithmetic-expression test values must be tested as literal strings, not evaluated as shell arithmetic. For example, assign `cpu='6*7'` or `memory='$((400+112))'` with quotes so the value remains text; do not enter an unquoted arithmetic expansion that turns it into a number before the script receives it.

## Hints

- CPU warning: `[[ "$cpu" -ge 80 ]]`
- Disk warning: `[[ "$disk" -ge 85 ]]`
- Memory warning: `[[ "$memory" -lt 512 ]]`
- At 80 CPU, the warning is true.
- At 85 disk, the warning is true.
- At 512 MB, memory is not below the warning threshold.
- CPU and disk must also pass a 0–100 range check.
- One invalid resource must not prevent independent reporting for the other resources.

## Validation matrix

Run and record every case. Replace fictional assignments or `read` values, but do not use real monitoring data.

| Test | CPU | Disk | Memory | Expected behavior | Observed result |
|---|---|---|---|---|---|
| 1 | 79 | 84 | 513 | CPU normal; disk normal; memory normal | |
| 2 | 80 | 84 | 513 | CPU warning; disk normal; memory normal | |
| 3 | 81 | 84 | 513 | CPU warning; disk normal; memory normal | |
| 4 | 79 | 84 | 511 | CPU normal; disk normal; memory warning | |
| 5 | 79 | 84 | 512 | CPU normal; disk normal; memory normal | |
| 6 | 40 | 50 | 999999999 | CPU normal; disk normal; memory normal; maximum permitted memory value is accepted | |
| 7 | 79 | 85 | 513 | CPU normal; disk warning; memory normal | |
| 8 | 79 | 86 | 513 | CPU normal; disk warning; memory normal | |
| 9 | 100 | 84 | 513 | CPU warning at exact 100; disk normal; memory normal | |
| 10 | 79 | 100 | 513 | CPU normal; disk warning at exact 100; memory normal | |
| 11 | 0 | 0 | 0 | CPU normal; disk normal; memory warning | |
| 12 | -1 | 70 | 1024 | CPU invalid; disk normal; memory normal | |
| 13 | 70 | -1 | 1024 | CPU normal; disk invalid; memory normal | |
| 14 | 70 | 70 | -1 | CPU normal; disk normal; memory invalid | |
| 15 | unset CPU | 70 | 1024 | CPU unset/invalid; disk normal; memory normal | |
| 16 | 70 | unset disk | 1024 | CPU normal; disk unset/invalid; memory normal | |
| 17 | 70 | 70 | unset memory | CPU normal; disk normal; memory unset/invalid | |
| 18 | empty CPU | 70 | 1024 | CPU explicitly empty/invalid; disk normal; memory normal | |
| 19 | 70 | empty disk | 1024 | CPU normal; disk explicitly empty/invalid; memory normal | |
| 20 | 70 | 70 | empty memory | CPU normal; disk normal; memory explicitly empty/invalid | |
| 21 | `079` | 70 | 1024 | CPU invalid leading zero; disk normal; memory normal | |
| 22 | 70 | `085` | 1024 | CPU normal; disk invalid leading zero; memory normal | |
| 23 | 70 | 70 | `0512` | CPU normal; disk normal; memory invalid leading zero | |
| 24 | `79.5` | 70 | 1024 | CPU invalid decimal; disk normal; memory normal | |
| 25 | 70 | `85.5` | 1024 | CPU normal; disk invalid decimal; memory normal | |
| 26 | 70 | 70 | `512.0` | CPU normal; disk normal; memory invalid decimal | |
| 27 | `'   '` | 70 | 1024 | CPU invalid whitespace-only value; disk normal; memory normal | |
| 28 | 70 | `'   '` | 1024 | CPU normal; disk invalid whitespace-only value; memory normal | |
| 29 | 70 | 70 | `'   '` | CPU normal; disk normal; memory invalid whitespace-only value | |
| 30 | `'6*7'` | 70 | 1024 | CPU invalid arithmetic-expression text; disk normal; memory normal | |
| 31 | 70 | `'70+15'` | 1024 | CPU normal; disk invalid arithmetic-expression text; memory normal | |
| 32 | 70 | 70 | `'$((400+112))'` | CPU normal; disk normal; memory invalid arithmetic-expression text | |
| 33 | `1234567890` | 70 | 1024 | CPU invalid because it exceeds nine digits; disk normal; memory normal | |
| 34 | 70 | `1234567890` | 1024 | CPU normal; disk invalid because it exceeds nine digits; memory normal | |
| 35 | 70 | 70 | `1234567890` | CPU normal; disk normal; memory invalid because it exceeds nine digits | |
| 36 | 101 | 101 | 400 | CPU invalid above 100; disk invalid above 100; memory warning | |
| 37 | 101 | 50 | 1024 | CPU invalid above 100; disk normal; memory normal | |
| 38 | 70 | 101 | 1024 | CPU normal; disk invalid above 100; memory normal | |
| 39 | `abc` | 70 | 1024 | CPU invalid nonnumeric text; disk normal; memory normal | |
| 40 | 70 | `xyz` | 1024 | CPU normal; disk invalid nonnumeric text; memory normal | |
| 41 | 70 | 70 | `abc` | CPU normal; disk normal; memory invalid nonnumeric text | |
| 42 | `'+80'` | 70 | 1024 | CPU invalid signed positive input; disk normal; memory normal | |
| 43 | `abc` | `xyz` | `-1` | CPU invalid; disk invalid; memory invalid independently | |
| 44 | 90 | 70 | 400 | CPU warning; disk normal; memory warning | |
| 45 | 90 | 90 | 400 | CPU warning; disk warning; memory warning | |

Record the exact input state and the script's observed behavior in the final column. Values shown as quoted strings must remain literal text when assigned; do not let the shell evaluate them before the script receives them.

## Validation instructions

From the repository root:

```bash
bash -n 03-exercises/session-01/resource_threshold_monitor.sh
shellcheck 03-exercises/session-01/resource_threshold_monitor.sh
bash 03-exercises/session-01/resource_threshold_monitor.sh
```

- `bash -n PATH` parses the script without executing commands.
- `shellcheck PATH` analyzes the script.
- `bash PATH` executes the script with Bash.

Run all matrix cases and confirm independent reporting.

## Common mistakes

- Using `-gt 80` instead of `-ge 80`.
- Using `-gt 85` instead of `-ge 85`.
- Using `-gt 512` instead of `-lt 512`.
- Comparing decimals with Bash integer arithmetic.
- Comparing leading-zero text under assumptions about octal interpretation.
- Allowing CPU or disk above 100.
- Evaluating input before format and length validation.
- Using one generic status to hide field-specific invalid inputs.
- Stopping later resource reports after one resource is invalid.

## Troubleshooting

| Symptom | Likely cause | Safe next step |
|---|---|---|
| Script compares `abc` as an integer | Validation did not run before numeric comparison. | Reject format, then use comparison only after validation succeeds. |
| `079` changes behavior | Bash arithmetic may interpret leading zeros contextually. | Reject leading zeros except exact `0`. |
| `85.5` produces an error or false result | This is a decimal, not an accepted integer. | Reject it under the integer policy. |
| One resource prevents later reports | Validation or warning logic returns too early. | Validate and report each resource independently. |
| CPU or disk 101 receives a warning | Range validation is missing or occurs after warning logic. | First validate format and length, then enforce 0–100, then warn. |
| Excessive integer reaches arithmetic | Length validation is missing or too late. | Reject when `${#value}` is greater than 9 before regex/arithmetic. |

## Acceptance criteria

- [ ] The script exists at `03-exercises/session-01/resource_threshold_monitor.sh`.
- [ ] The `#!/usr/bin/env bash` shebang and purpose comment are present.
- [ ] CPU, disk, and memory are validated independently.
- [ ] The accepted format and nine-digit maximum are enforced before arithmetic.
- [ ] Negative, decimal, whitespace, leading-zero, arithmetic-expression, empty, and unset values are rejected or reported.
- [ ] CPU and disk are additionally restricted to 0–100.
- [ ] CPU 80 and 100 produce warnings.
- [ ] Disk 85 and 100 produce warnings.
- [ ] Memory 512 is normal and 511 is a warning.
- [ ] Every matrix case has an observed result.
- [ ] `bash -n` and ShellCheck pass.
- [ ] No real monitoring or system modification occurs.

## Reflection questions

1. Why should format validation occur before numeric comparison?
2. Why can a quoted value still be interpreted as arithmetic by `[[ ]]`?
3. How does `-ge 80` differ from `-gt 80`?
4. Why does the script need separate validation and reporting for all three resources?
5. Why should an unset variable be distinguished from an explicitly empty variable?
6. Which field-specific behavior should remain unchanged when another resource is invalid?

## Copilot learning prompts

1. “Quiz me on the resource thresholds and ask me to choose `-ge`, `-gt`, or `-lt`.”
2. “Explain the bounded regular expression to me without giving my exercise solution.”
3. “Give me an alternate boundary case and ask whether it is inclusive.”
4. “Review my own validation order and explain whether arithmetic can execute first.”
5. “Check whether my messages identify each invalid resource separately.”

## Git checkpoint

Work on the personal workstation and preserve the personal-fork → Linux-lab workflow.

Verify branch and origin:

```bash
git branch --show-current
git remote -v
```

Inspect and stage only the exercise:

```bash
git status --short
git add -- 03-exercises/session-01/resource_threshold_monitor.sh
git diff --cached --name-only
git diff --cached --stat
git diff --cached --check
git diff --cached -- 03-exercises/session-01/resource_threshold_monitor.sh
```

`git branch --show-current` prints the local branch. `git remote -v` prints fetch and push URLs.
`git status --short` lists working-tree changes. `git add -- PATH` stages only the named exercise; `--` ends option parsing.
`git diff --cached --name-only` lists all staged filenames. Stop if any filename is unrelated.
`git diff --cached --stat` summarizes staged changes. `git diff --cached --check` validates staged whitespace.
`git diff --cached -- PATH` prints the staged exercise for review.

Stop if the branch is incorrect, `origin` is not the personal fork, or unrelated files are staged.

Commit and push:

```bash
git commit -m "Add resource threshold monitor exercise"
git push -u origin STUDENT_BRANCH
git fetch origin
```

`git commit -m "message"` creates a local commit. `git push -u origin STUDENT_BRANCH` pushes the branch and records upstream tracking. `git fetch origin` downloads remote references without updating the checked-out local branch.

On GitHub, open the personal fork and use the branch selector to select `STUDENT_BRANCH`. Confirm that the exercise commit appears.

On Linux:

```bash
git remote -v
git status --porcelain
git fetch origin
```

Stop if `origin` is not the personal fork or the worktree is not clean.

If the student branch does not exist locally:

```bash
git switch --track origin/STUDENT_BRANCH
git branch --show-current
git status --porcelain
git pull --ff-only origin STUDENT_BRANCH
git log -1 --oneline
```

If the branch already exists locally:

```bash
git switch STUDENT_BRANCH
git branch --show-current
git status --porcelain
git pull --ff-only origin STUDENT_BRANCH
git log -1 --oneline
```

Do not run both switch procedures. `git switch --track` creates a local tracking branch from the fetched `origin/STUDENT_BRANCH` reference; `git switch` selects a branch that already exists locally. In either procedure, `git pull --ff-only origin STUDENT_BRANCH` fetches from `origin` and updates the checked-out local branch only when Git can fast-forward it. `git log -1 --oneline` displays the latest commit.

Finish by running `bash -n`, ShellCheck, and the complete matrix on Linux.

## Connection to `poofuser.sh`

Future automation must validate numeric and string input before arithmetic or destructive actions. Independent resource reporting is also a model for reporting each simulated resource outcome without hiding other results.
