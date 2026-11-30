# Lesson 10: Standard Streams, Pipes, and Redirection

**Session:** 1 — Bash and Git Fundamentals
**Required independent practice:** [`file_processor.sh`](exercises/README.md), submitted to `03-exercises/session-01/file_processor.sh`.
**Required live classroom demonstrations:** 15 minutes total.
**Environment:** Bash on macOS, Windows with Git Bash, or the assigned RHEL-compatible Linux lab. Linux is the target environment for system-administration work; use the lab for required Linux runtime validation. Native Windows Command Prompt and PowerShell are not Bash. Examples use fictional text and temporary fixtures only.

## 1. Introduction

Linux commands communicate through standard input, standard output, and standard error. Bash can redirect streams and connect commands with pipes. Administrators use these mechanisms to read configuration, separate diagnostics, process logs, and retain operational evidence.

[Lesson 09](../09-exit-status-codes/README.md) introduced exit statuses. This lesson adds pipeline status, `pipefail`, and immediate `PIPESTATUS` capture.

## 2. Learning objectives

By the end of this lesson, students can:

- Explain stdin, stdout, stderr, file descriptors 0, 1, and 2, and inherited destinations.
- Demonstrate output and input redirection, including overwrite, append, duplication, and combined streams.
- Explain left-to-right redirection order.
- Demonstrate here-documents, tab-stripping here-documents, and Bash here-strings.
- Build pipelines with `|` and `|&` and explain each component.
- Interpret default pipeline status, `pipefail`, and `PIPESTATUS`.
- Safely accept and read exactly one filename using positional parameters.

## 3. Why this matters to a Linux System Administrator

Normal output and diagnostics often need separate destinations. Automated tools must detect failures in upstream pipeline components instead of allowing a later successful command to hide them. Redirection retains or isolates output; pipes combine small utilities without losing track of their statuses.

## 4. Real-world scenario

An operations team reviews fictional application logs, counts warning records, saves a report, and separates normal output from diagnostics. Administrators must know whether each processing stage succeeded before acting on the results. No production service or log is changed.

## 5. Detailed technical explanation

### Standard streams and inherited destinations

| Stream | File descriptor | Typical interactive destination |
|---|---:|---|
| stdin | `0` | Terminal input, a file, or a pipe |
| stdout | `1` | Terminal display, a file, or a pipe |
| stderr | `2` | Terminal display or a redirected destination |

A process normally inherits its descriptors and their destinations from its parent. A terminal is common for an interactive command, not guaranteed. A descriptor can be redirected or closed; a process is not guaranteed to start with all three descriptors open.

### Output redirection

`>` creates or truncates a file and redirects stdout. `>>` creates or appends. Prefixing the descriptor makes the target explicit: `1>` and `1>>` are stdout; `2>` and `2>>` are stderr.

Redirections are evaluated from left to right. In `COMMAND > FILE 2>&1`, stdout is first directed to `FILE`, then stderr is duplicated to stdout's current destination, also `FILE`. In `COMMAND 2>&1 > FILE`, stderr first duplicates stdout's current destination; stdout is then redirected to `FILE`. The original stdout destination can be a terminal, file, or pipe.

`2>&1` duplicates the current stdout destination; it does not mean “send stderr to the terminal.” `1>&2` sends stdout to stderr's current destination. `>&2` is the shorthand form. Bash-supported `&> FILE` overwrites one file with both streams; `&>> FILE` appends both streams. These forms are non-POSIX syntax but are not exclusive to Bash.

```bash
printf 'stdout sent with 1>&2\n' 1>&2
printf 'stdout sent with the >&2 shorthand\n' >&2
```

Try both orders with the same command:

```bash
bash examples/06-redirection-order.sh
```

### Input redirection and documents

`< FILE` and `0< FILE` make a command read stdin from a file; `0<` names the descriptor explicitly. `<<` supplies a here-document. `<<-` is a POSIX here-document form that strips leading tab characters from body lines and the terminator; ordinary spaces are not stripped. An unquoted delimiter permits parameter, command, and arithmetic expansion. A quoted delimiter such as `<<'END'` prevents those expansions.

`<<<` is a Bash-supported here-string, not POSIX shell syntax. Other shells may support it too. Bash appends a newline to the expanded here-string.

### Pipes and pipeline commands

`COMMAND_A | COMMAND_B` connects the left command's stdout to the right command's stdin. Ordinary `|` does not connect stderr. `|&` connects stdout and stderr to the next command's stdin. It is a Bash-supported non-POSIX extension that other shells may also support. Bash applies the implicit stderr-to-pipe duplication after the left command's explicit redirections. Thus explicit redirections can be overridden by `|&`.

`grep` selects matching lines; `sort` orders lines; `uniq` removes adjacent duplicate lines; `uniq -c` prefixes each adjacent repeated group with its count. `sort` before `uniq` groups equal records. `wc -l` counts newline characters, which can differ from logical records when the final record has no newline. `head -n N` prints the first N lines and `tail -n N` the last N. On larger or faster pipelines, `head` can close the pipe early and an upstream writer can receive SIGPIPE. Small examples may finish before that occurs.

### Pipeline status and arrays

By default, a pipeline's status is the rightmost command's status. `set -o pipefail` changes the result to the rightmost nonzero component status, or zero if all components succeeded. `set +o pipefail` disables that option. `pipefail` changes a pipeline's status; it does not by itself terminate a script.

`PIPESTATUS` is a Bash array of component statuses and can be overwritten by the next command. This one assignment captures the pipeline status and component statuses before another command runs:

```bash
captured_statuses=( "$?" "${PIPESTATUS[@]}" )
```

The array assignment stores values; Bash array indices start at zero. Here index 0 is the overall status and index 1 is the first component. Quoted `"${array[@]}"` expands each value as a separate word; quoted `"${array[*]}"` joins values into one word using the first character of `IFS`. `${array[@]:1}` is a slice starting at zero-based index 1.

### `/dev/null`

`/dev/null` discards bytes written to it. Redirecting output there does not change the command's underlying exit status. Do not discard diagnostics until they are understood.

### Groups, functions, substitution, and positional parameters

`{ COMMANDS; }` groups commands in the current shell; braces require surrounding spaces and a separator before `}`. `( COMMANDS )` runs in a subshell. `name() { COMMANDS; }` defines a function, called by writing its name. `return STATUS` ends a function with a status. Example 05 uses a function so its stream-producing commands share a redirection.

`$(COMMAND)` captures command stdout and removes trailing newline characters. Check the command's exit status before trusting captured content. `$((EXPRESSION))` evaluates integer arithmetic. A function's `local name=value` declares a function-local variable; `$?` is the latest command status.

Positional parameters are a limited preview: `$0` is the invoked script name, `$1` the first argument, and `$#` the argument count. Check `$#` before accessing `$1`.

```bash
if [[ "$#" -ne 1 ]]; then
    printf 'Usage: %s FILENAME\n' "$0" >&2
    exit 1
fi
filename=$1
```

`[[ ... ]]` tests a condition; `-ne` compares integers for inequality; `>&2` sends stdout to stderr; `exit 1` ends the script with failure. See [Lesson 13](../13-positional-parameters/README.md) for positional parameter instruction.

## 6. Syntax breakdown

```bash
COMMAND > FILE       COMMAND >> FILE
COMMAND 1> FILE      COMMAND 1>> FILE
COMMAND 2> FILE      COMMAND 2>> FILE
COMMAND > FILE 2>&1  COMMAND 2>&1 > FILE
COMMAND 1>&2         COMMAND >&2
COMMAND &> FILE      COMMAND &>> FILE
COMMAND < FILE       COMMAND 0< FILE
COMMAND <<'END'
literal body
END
COMMAND <<-END
	leading tab is stripped
	END
COMMAND <<< "$value"
COMMAND_A | COMMAND_B
COMMAND_A |& COMMAND_B
set -o pipefail      set +o pipefail
captured_statuses=( "$?" "${PIPESTATUS[@]}" )
```

## 7. Command, operator, and special syntax explanations

| Syntax / command | Meaning and practical effect |
|---|---|
| `0`, `1`, `2` | stdin, stdout, stderr file descriptors. |
| `>`, `>>`, `1>`, `1>>` | Create/truncate or append stdout. |
| `2>`, `2>>` | Create/truncate or append stderr. |
| `2>&1` | Duplicate stdout's current destination onto stderr. |
| `1>&2`, `>&2` | Send stdout to stderr's current destination; the latter is shorthand. |
| `&>`, `&>>` | Bash-supported, non-POSIX combined-stream overwrite and append forms; other shells may also support them. |
| `<`, `0<` | Read stdin from a file; `0<` names stdin explicitly. |
| `<<`, `<<-` | Here-document; `<<-` strips leading tabs, not spaces. Both are POSIX shell features. |
| `<<<` | Bash-supported here-string; appends a newline and is not POSIX syntax. |
| `|`, `|&` | Connect stdout, or stdout and stderr, to the next command's stdin. `|&` is a Bash-supported non-POSIX extension also found in other shells; its implicit duplication follows explicit redirections. |
| `grep -F PATTERN` | Search for a fixed string rather than a regular expression. |
| `grep -q PATTERN` | Search quietly; status 0 means found, 1 means no match, greater than 1 means an operational error. A match can still produce status 0 even if another input error occurs, so status 0 alone may not prove every input was processed. |
| `grep -c PATTERN` | Print matching-line count; check the status separately. |
| `printf FORMAT ARGUMENTS` | Print formatted text; `\n` is a newline, `%s` formats text, and `%d` formats an integer. |
| `cat -- FILE` | Copy file contents to stdout; `--` ends option parsing so a dash-prefixed path is treated as an operand. `cat -- -` still reads stdin because `cat` assigns that meaning to an operand consisting of `-`. |
| `read -r VARIABLE < FILE` | Read a line into a variable; `-r` prevents backslash interpretation and `< FILE` supplies stdin. |
| `sort` / `uniq` | Sort lines / remove adjacent duplicates. |
| `uniq -c` | Count adjacent repeated records. |
| `wc -l` | Count newline characters. |
| `head -n N` / `tail -n N` | Print the first / last N lines. |
| `tee FILE` / `tee -a FILE` | Copy stdin to stdout and overwrite / append a file. |
| `set -o pipefail` / `set +o pipefail` | Enable / disable pipeline failure propagation. |
| `true` / `false` | Return status 0 / 1 without meaningful output. |
| `[[ CONDITION ]]`, `-ne` | Test a Bash condition; `-ne` compares integer values for inequality. |
| `exit STATUS` / `return STATUS` | End a script/subshell / return from a function with a status. |
| `${PIPESTATUS[@]}` | Expand component statuses as separate array elements. Capture before another command runs. |
| `ARRAY=( ITEMS )` | Assign values to a Bash indexed array. |
| `${ARRAY[INDEX]}` / `${ARRAY[@]:OFFSET}` | Expand an element / a slice beginning at a zero-based offset. |
| `"${ARRAY[@]}"` / `"${ARRAY[*]}"` | Separate quoted words / one joined word using the first character of `IFS`. |
| `/dev/null` | Discard redirected bytes; it does not change a command's exit status. |
| `mktemp -d` | Create a uniquely named temporary directory; `-d` requests a directory. |
| `rm -rf -- PATH` | `-r` removes directories recursively; `-f` suppresses prompts and ignores missing paths; `--` ends option parsing. Example cleanup checks the recorded path and restricts removal to the generated fixture directory. |
| `trap cleanup EXIT` | Run `cleanup` when the example script exits. |
| `$?`, `local`, `return`, `exit` | Latest status; function-local variable; function status; script/subshell status. |
| `$0`, `$1`, `$#` | Script name; first positional parameter; positional-parameter count. |

Examples use functions and EXIT traps for reliable fixture cleanup. This is supporting infrastructure borrowed from earlier lessons, not a requirement to master functions or traps in Lesson 10. Cleanup checks the recorded directory path before removal, preserves an earlier failure, and returns status 1 if cleanup alone fails. Comparing path strings detects a changed variable; it does not prove filesystem identity.

## 8. Practical examples

Run each script independently with `bash`:

| Example | File | Demonstration |
|---:|---|---|
| 01 | [`01-standard-streams.sh`](examples/01-standard-streams.sh) | Separate stdout and stderr. |
| 02 | [`02-output-redirection.sh`](examples/02-output-redirection.sh) | `>` truncates existing content. |
| 03 | [`03-append-redirection.sh`](examples/03-append-redirection.sh) | `>>` preserves and appends audit records. |
| 04 | [`04-error-redirection.sh`](examples/04-error-redirection.sh) | Genuine stderr, `2>`, and `2>>`. |
| 05 | [`05-combined-redirection.sh`](examples/05-combined-redirection.sh) | Separate capture, `> FILE 2>&1`, `&>`, and `&>>`. |
| 06 | [`06-redirection-order.sh`](examples/06-redirection-order.sh) | Left-to-right redirection order. |
| 07 | [`07-input-redirection.sh`](examples/07-input-redirection.sh) | `<` and `0<`. |
| 08 | [`08-here-documents.sh`](examples/08-here-documents.sh) | Expansion, quoted delimiter, tabs, and spaces. |
| 09 | [`09-here-strings.sh`](examples/09-here-strings.sh) | Grep statuses and appended newline. |
| 10 | [`10-basic-pipelines.sh`](examples/10-basic-pipelines.sh) | `grep`, `sort`, `uniq`, `wc`, `head`, `tail`, `|`, and `|&`. |
| 11 | [`11-log-processing-pipeline.sh`](examples/11-log-processing-pipeline.sh) | Fictional log processing with pipefail. |
| 12 | [`12-tee-output.sh`](examples/12-tee-output.sh) | `tee` overwrite and append. |
| 13 | [`13-pipeline-exit-status.sh`](examples/13-pipeline-exit-status.sh) | Default pipeline status and component capture. |
| 14 | [`14-pipefail.sh`](examples/14-pipefail.sh) | Pipefail disabled, enabled, and disabled again. |
| 15 | [`15-pipestatus.sh`](examples/15-pipestatus.sh) | Overall/component capture, arrays, and overwrite. |
| 16 | [`16-dev-null.sh`](examples/16-dev-null.sh) | Selective and complete stream discard. |

## 9. Expected output

The output below is the actual result of running each script independently on macOS with Bash 5.3.20. No Linux result is claimed. Each normal example run is expected to return status 0 and did return 0; component pipeline statuses are listed separately. Temporary paths do not appear in successful output. `uniq -c` spacing can vary by implementation.

| Example | Bash syntax | ShellCheck | Expected exit | Observed macOS exit |
|---|---|---|---:|---:|
| 01 | Pass | Pass | 0 | 0 |
| 02 | Pass | Pass | 0 | 0 |
| 03 | Pass | Pass | 0 | 0 |
| 04 | Pass | Pass | 0 | 0 |
| 05 | Pass | Pass | 0 | 0 |
| 06 | Pass | Pass | 0 | 0 |
| 07 | Pass | Pass | 0 | 0 |
| 08 | Pass | Pass | 0 | 0 |
| 09 | Pass | Pass | 0 | 0 |
| 10 | Pass | Pass | 0 | 0 |
| 11 | Pass | Pass | 0 | 0 |
| 12 | Pass | Pass | 0 | 0 |
| 13 | Pass | Pass | 0 | 0 |
| 14 | Pass | Pass | 0 | 0 |
| 15 | Pass | Pass | 0 | 0 |
| 16 | Pass | Pass | 0 | 0 |

The following per-example sections record the actual stdout and stderr captured during those runs.

### Example 01 — `bash 01-lessons/bash/10-standard-streams-pipes-redirection/examples/01-standard-streams.sh`

stdout:
```text
FD 1: fictional operational result
```
stderr:
```text
FD 2: fictional operational warning
```
Exit: `0`. To capture independently, set `script=01-lessons/bash/10-standard-streams-pipes-redirection/examples/01-standard-streams.sh`, create `capture_dir=$(mktemp -d)`, and run `bash "$script" > "$capture_dir/stdout.txt" 2> "$capture_dir/stderr.txt"`. The expected stdout-file content is:

```text
FD 1: fictional operational result
```

The expected stderr-file content is:

```text
FD 2: fictional operational warning
```

Check both files before removing the temporary directory.

### Example 02 — `bash 01-lessons/bash/10-standard-streams-pipes-redirection/examples/02-output-redirection.sh`

stdout:
```text
Original content:
fictional original content
Replacement content:
replacement content after truncation
```
stderr: empty. Exit: `0`. The transient result file ends with exactly `replacement content after truncation\n`; the original text was verified absent after `>`.

### Example 03 — `bash 01-lessons/bash/10-standard-streams-pipes-redirection/examples/03-append-redirection.sh`

stdout:
```text
audit=login
audit=logout
```
stderr: empty. Exit: `0`. The transient audit file contains `audit=login\n` followed by `audit=logout\n`.

### Example 04 — `bash 01-lessons/bash/10-standard-streams-pipes-redirection/examples/04-error-redirection.sh`

stdout:
```text
Captured stderr contents:
fictional operational warning
fictional operational second diagnostic
Normal stdout remains separate.
```
stderr: empty. Exit: `0`. The captured error file contains the two diagnostic lines in order.

### Example 05 — `bash 01-lessons/bash/10-standard-streams-pipes-redirection/examples/05-combined-redirection.sh`

stdout:
```text
Separate stdout: separate stdout message
Separate stderr: separate stderr message
Combined with > FILE 2>&1:
separate stdout message
separate stderr message
Combined after &> FILE then &>> FILE:
separate stdout message
separate stderr message
separate stdout message
separate stderr message
```
stderr: empty. Exit: `0`. Separate files contain one respective message. The `> FILE 2>&1` and `&>` files contain stdout then stderr; the final `&>>` result contains two repetitions in that order. Every emitting function and file read is checked.

### Example 06 — `bash 01-lessons/bash/10-standard-streams-pipes-redirection/examples/06-redirection-order.sh`

stdout:
```text
diagnostic result
COMMAND > FILE 2>&1 file:
normal result
diagnostic result
COMMAND 2>&1 > FILE stdout file:
normal result
Second-form diagnostic was written to the original stdout destination.
```
stderr: empty. Exit: `0`. First file has both lines. Second file has only `normal result`; the second form's diagnostic went to the original stdout destination. A narrowly scoped ShellCheck suppression preserves this intentional order demonstration.

### Example 07 — `bash 01-lessons/bash/10-standard-streams-pipes-redirection/examples/07-input-redirection.sh`

stdout:
```text
Using <:
maintenance_window=approved
owner=fictional
Using 0<:
maintenance_window=approved
owner=fictional
```
stderr: empty. Exit: `0`. Both reads use the same two-line fixture.

### Example 08 — `bash 01-lessons/bash/10-standard-streams-pipes-redirection/examples/08-here-documents.sh`

stdout:
```text
maintenance_window=approved
owner=fictional-operations
command_result=generated by command substitution
next_record=3
literal_parameter=$fictional_owner
literal_command=$(printf 'not executed')
literal_arithmetic=$((record_count + 1))
indented_here_document=leading tab removed
    ordinary_spaces=    leading spaces remain
```
stderr: empty. Exit: `0`. The `<<-` tab characters are stripped; spaces remain.

### Example 09 — `bash 01-lessons/bash/10-standard-streams-pipes-redirection/examples/09-here-strings.sh`

stdout:
```text
Successful match status: 0
No-match status: 1 (1 means no match)
Execution error status: 2 (distinct from no-match status 1)
Here-string newline count from wc -l: 1
Here-string text: <maintenance_window=approved>
```
stderr: empty. Exit: `0`. Grep statuses are match `0`, no match `1`, and operational error `2`; the `wc -l` check observes the here-string's newline.

### Example 10 — `bash 01-lessons/bash/10-standard-streams-pipes-redirection/examples/10-basic-pipelines.sh`

stdout:
```text
Ordinary pipe: expected no-match succeeded (component statuses 0 1).
Unexpected-match validation: unexpected match correctly rejected (component statuses 0 0).
Grep execution error correctly rejected (status 2).
Pipe with |&: stderr record
Grouped matching records with sort and uniq -c:
   3 WARN disk threshold
Total matching records from grep -c:
3
Distinct grouped record count from uniq and wc -l:
1
First two matching records from head -n 2:
WARN disk threshold
WARN disk threshold
Last two matching records from tail -n 2:
WARN disk threshold
WARN disk threshold
```
stderr:
```text
stderr record
```
Exit: `0`. Ordinary-pipe components are `0 1` for the expected no-match; the deliberate matching check is `0 0`; `|&` is `0 0`; the `uniq -c` grouping pipeline is `0 0 0 0`; the distinct-count pipeline is `0 0 0 0 0`; `head` and `tail` pipelines are each `0 0 0`. Total matching records are 3, while distinct grouped records are 1. On larger data, `head` may close early and an upstream component may receive SIGPIPE.

### Example 11 — `bash 01-lessons/bash/10-standard-streams-pipes-redirection/examples/11-log-processing-pipeline.sh`

stdout:
```text
Warning matches: 3
Distinct warning records:
   3 WARN disk threshold
No-match check: No match is valid (component statuses 1 0 0; pipefail status 1).
Operational-error check: Grep execution error was captured (component statuses 2 0 0; pipefail status 2).
```
stderr: empty. Exit: `0`. Matching pipeline components are `0 0 0`; no-match components are `1 0 0`, overall `1`; missing-log components are `2 0 0`, overall `2`. The missing-file diagnostic is deliberately captured and checked.

### Example 12 — `bash 01-lessons/bash/10-standard-streams-pipes-redirection/examples/12-tee-output.sh`

stdout:
```text
WARN disk
WARN disk
APPENDED WARN
Verified report contents:
WARN disk
WARN disk
APPENDED WARN
```
stderr: empty. Exit: `0`. Overwrite pipeline components are `0 0 0`; append components are `0 0`. The fictional old report is verified before `tee` overwrites it, then verified absent from the saved report.

### Example 13 — `bash 01-lessons/bash/10-standard-streams-pipes-redirection/examples/13-pipeline-exit-status.sh`

stdout:
```text
false | true: overall expected 0, observed 0; components expected 1 0, observed 1 0
true | false: overall expected 1, observed 1; components expected 0 1, observed 0 1
success
Successful match pipeline: overall expected 0, observed 0; components expected 0 0, observed 0 0
Example script final status: expected 0 after all checks.
```
stderr: empty. Exit: `0`. `pipefail` is explicitly disabled; the final script status is distinct from the demonstrated pipeline statuses.

### Example 14 — `bash 01-lessons/bash/10-standard-streams-pipes-redirection/examples/14-pipefail.sh`

stdout:
```text
With pipefail disabled: overall expected 0, observed 0; components expected 3 7 0, observed 3 7 0
With pipefail enabled: overall expected 7, observed 7; components expected 3 7 0, observed 3 7 0
The script continues after observing status 7 because pipefail does not enable errexit.
After disabling pipefail: overall expected 0, observed 0; components expected 3 7 0, observed 3 7 0
```
stderr: empty. Exit: `0`. The rightmost nonzero component is 7, not the earlier 3.

### Example 15 — `bash 01-lessons/bash/10-standard-streams-pipes-redirection/examples/15-pipestatus.sh`

stdout:
```text
Overall status at index 0: expected 0, observed 0
Components from array slice [@]:1: expected 3 7 0, observed 3 7 0
Quoted [@] keeps captured elements separate: <0> <3> <7> <0>
Quoted [*] joins elements with the first IFS character: <0:3:7:0>
Pipefail capture: expected overall 7 and components 3 7 0, observed 7 3 7 0
Immediately captured component statuses: expected 1 0, observed 1 0
PIPESTATUS after the preceding printf: expected 0, observed 0
```
stderr: empty. Exit: `0`. The printf between the pipeline and the second capture overwrites `PIPESTATUS`.

### Example 16 — `bash 01-lessons/bash/10-standard-streams-pipes-redirection/examples/16-dev-null.sh`

stdout:
```text
Verified stdout was discarded; stderr follows:
Verified stderr was discarded; stdout follows:
preserved stdout message
Discarding both streams kept the failing command status 7.
All /dev/null demonstrations completed.
```
stderr:
```text
preservable stderr diagnostic
```
Exit: `0`. Discarded messages do not appear; the command whose output is discarded still returns status 7.

## 10. Required live classroom demonstrations

Complete these five demonstrations in **15 minutes total**:

| Time | Concrete demonstration |
|---:|---|
| 3 minutes | Example 01; capture stdout with `>` and stderr with `2>`. |
| 3 minutes | Examples 04 and 05. |
| 3 minutes | Examples 06 and 07. |
| 3 minutes | Examples 10 and 11. |
| 3 minutes | Examples 13, 14, and 15. |

**Required independent practice:** All examples and [`file_processor.sh`](exercises/README.md).

## 11. Common mistakes

- Assuming stderr enters an ordinary `|` pipeline.
- Forgetting `>` truncates before the command executes.
- Assuming `2>&1` always means a terminal.
- Assuming `<<-` strips ordinary spaces.
- Treating `wc -l` as a count of logical records regardless of newline characters.
- Assuming `uniq` groups duplicates that are not adjacent.
- Capturing `PIPESTATUS` after another command.
- Treating `pipefail` as automatic script termination.
- Suppressing diagnostics before understanding them.

## 12. Troubleshooting

| Symptom | Likely cause | Action |
|---|---|---|
| Diagnostic remains on stderr | Redirection order or stream selection | Compare Example 06 forms. |
| Pipeline appears successful | Rightmost component succeeded under default behavior | Capture `PIPESTATUS` or enable pipefail. |
| `PIPESTATUS` changed | Another command ran first | Capture immediately in an array assignment. |
| `tee` report is wrong | Upstream or tee failure, or wrong fixture | Check every component and reread the saved report. |
| `uniq` count is unexpected | Equal records were not adjacent | Sort before `uniq`. |
| Tab remains in `<<-` output | Leading character was a space | `<<-` strips tabs only. |

## 13. Student exercise

Create `03-exercises/session-01/file_processor.sh`. Follow [`exercises/README.md`](exercises/README.md). The brief contains requirements, hints, and tests, not the complete student solution.

## 14. Validation instructions

Run checks in a subshell so a failed check cannot close an interactive shell:

```bash
(
    for script in 01-lessons/bash/10-standard-streams-pipes-redirection/examples/*.sh
    do
        bash -n "$script" || exit $?
        shellcheck "$script" || exit $?
    done
)
```

`bash -n` parses without executing. ShellCheck checks likely errors and portability. Also run every script independently, capture stdout and stderr separately, verify its exit status, inspect transient expected file contents, and check pipeline component statuses. The expected output above is a macOS capture; Linux validation is separate.

## 15. Acceptance criteria

- [ ] All 20 sections and all 16 example filenames remain present.
- [ ] The 15-minute demonstration plan and required `file_processor.sh` milestone remain.
- [ ] Stream destinations, syntax, redirection order, and pipeline semantics are accurate.
- [ ] Pipeline failures, cleanup failures, and original failures are surfaced correctly.
- [ ] The exercise contains at least 30 required validation cases and an observed-result column.
- [ ] macOS and Linux results are reported separately; unexecuted tests are not claimed.

## 16. Knowledge check

1. What is stdin, and which descriptor represents it?
2. Which descriptors represent stdout and stderr?
3. Are all three descriptors guaranteed open and connected to a terminal?
4. What do `>` and `>>` do?
5. What is the difference between `1>` and `2>`?
6. What does `2>&1` duplicate?
7. Why can `COMMAND > FILE 2>&1` differ from `COMMAND 2>&1 > FILE`?
8. What do `1>&2` and `>&2` do?
9. How do `&>` and `&>>` differ?
10. What do `<` and `0<` redirect?
11. What is the difference between `<<` and `<<-`?
12. What does a quoted here-document delimiter prevent?
13. Why is `<<<` non-POSIX syntax, and what newline does Bash add?
14. What does a normal `|` connect? What does `|&` connect?
15. What is the order of `|&`'s implicit stderr duplication relative to explicit redirections?
16. What does `uniq` remove, and why sort before it?
17. What does `uniq -c` count?
18. What does `wc -l` count, and how can it differ from logical lines?
19. What does `tee` do differently from direct output redirection?
20. What does `tee -a` change?
21. What status does grep use for a match, no match, and operational error?
22. What does `set -o pipefail` change?
23. Does pipefail automatically terminate a script?
24. What does `PIPESTATUS` contain, and why capture it immediately?
25. What is the difference between quoted array `[@]` and `[*]` expansion?
26. What is the first character of `IFS` used for in quoted `[*]` expansion?
27. What do `$0`, `$1`, and `$#` mean, and why check `$#` first?
28. What does `/dev/null` discard, and what does it not change?

## 17. Copilot learning prompts

1. “Quiz me on stdin, stdout, stderr, and inherited destinations.”
2. “Ask me to predict output and stderr for both redirection orders.”
3. “Compare `|` and `|&`; ask me where stderr goes after explicit redirection.”
4. “Help me predict every component status in a fictional log pipeline.”
5. “Ask why `PIPESTATUS` must be captured immediately.”
6. “Help me test pipefail without writing the exercise solution.”
7. “Explain why `wc -l` and `uniq -c` may not equal logical record counts.”
8. “Help me reason about safe stdout/stderr handling in `file_processor.sh`.”

## 18. Git checkpoint

Follow the [Lesson 09 Git workflow](../09-exit-status-codes/README.md). Never stage the whole repository for this exercise.

### Personal workstation

Inspect the current branch, fork remote, and worktree:

```bash
git branch --show-current
git remote -v
git status --short
git diff --cached --name-only
```

`git branch --show-current` prints the current branch; `git remote -v` lists remote names and URLs; `git status --short` summarizes changed paths; `git diff --cached --name-only` lists staged paths. Verify that `origin` is the student's personal fork. The intended new or modified `03-exercises/session-01/file_processor.sh` is expected as an unstaged or untracked change; do not require a completely clean workstation. Stop for unexpected unrelated changes, unrelated staged paths, wrong fork, or uncertainty about the branch.

Create a new branch, or switch to an existing local branch:

For a new branch:

```bash
git switch -c STUDENT_BRANCH
git branch --show-current
```

For an existing local branch:

```bash
git switch STUDENT_BRANCH
git branch --show-current
```

Use only the command appropriate to whether that local branch exists. If branch switching fails, stop; do not stage or commit. Verify that `git branch --show-current` prints `STUDENT_BRANCH` before proceeding. Check the active branch again immediately before staging and before committing. Stage only the exercise, then inspect exactly what is staged:

```bash
git branch --show-current
git add -- 03-exercises/session-01/file_processor.sh
git diff --cached --name-only
git diff --cached --stat
git diff --cached --check
git diff --cached -- 03-exercises/session-01/file_processor.sh
```

`git add --` stages only the named path, and `--` ends option parsing. `git diff --cached` reviews the staging area; `--name-only` lists paths, `--stat` summarizes changes, and `--check` detects whitespace errors. Stop if any other path is staged or the diff is not your exercise. Before committing, confirm the active branch again:

```bash
git branch --show-current
git commit -m "Add file processor exercise"
git push -u origin STUDENT_BRANCH
git fetch origin
```

`git commit -m` records the reviewed changes. `git push -u` pushes and sets the upstream branch; `-u` sets that tracking relationship. `git fetch` updates remote-tracking references. Verify the pushed branch and commit on the personal fork.

### Linux lab

Verify the fork remote and require a clean worktree before switching or pulling. `git status --porcelain` prints a stable machine-readable list of worktree changes; `git fetch origin` updates local references to the fork:

```bash
git remote -v
git status --porcelain
git fetch origin
```

Stop if `git status --porcelain` prints anything; do not discard work. Select the correct branch: use `git switch STUDENT_BRANCH` if it exists locally, or `git switch --track origin/STUDENT_BRANCH` to create a local branch tracking the fetched remote branch. If branch switching fails, stop. Verify `git branch --show-current` and run `git status --porcelain` again; stop if the branch is wrong or the worktree is not clean. Then:

```bash
git pull --ff-only origin STUDENT_BRANCH
git log -1 --oneline
bash -n 03-exercises/session-01/file_processor.sh
shellcheck 03-exercises/session-01/file_processor.sh
```

`git pull --ff-only origin STUDENT_BRANCH` fetches and applies only a fast-forward; it refuses to create a merge commit. `git log -1 --oneline` shows the latest commit in one line. `bash -n` parses the script without running it, and ShellCheck checks likely shell errors. Stop on pull failure rather than forcing a merge. Run the required Linux validation cases before submission.

## 19. Connection to `poofuser.sh`

Safe offboarding depends on these concepts. A failed account lookup or archive pipeline must not be hidden by a later successful command. Archive output must be verified before an account is changed. Audit records should append without replacing existing evidence. Diagnostics belong on stderr so normal report output can be captured without concealing errors. These practices support the safety requirements of `poofuser.sh`; this lesson does not implement that project.

## 20. Lesson summary

Standard streams describe command communication independently of exit status. Redirection chooses destinations in order; pipes connect command streams. `pipefail` and `PIPESTATUS` expose component failures. Verify reads, writes, and cleanup, preserve diagnostics, and validate before destructive follow-on work.
