# Student Exercise: `file_processor.sh`

**Type:** Required independent practice for Lesson 10
**Submission:** `03-exercises/session-01/file_processor.sh`
**Environment:** Personal workstation → personal GitHub fork → assigned RHEL-compatible Linux lab. Use Bash on macOS, Git Bash on Windows, or the Linux lab; Linux is the target environment for system-administration work and required Linux runtime validation. Native Windows Command Prompt and PowerShell are not Bash.

## Scenario

The infrastructure operations team needs a utility that accepts one filename and writes its contents to stdout for later processing. Invalid input and read failures belong on stderr. The program must never modify the input or read a directory, device, pipe, or socket.

## Requirements

1. Accept exactly one filename argument.
2. Reject missing, additional, empty, and exact `-` arguments.
3. Accept readable regular files, including empty files, and symbolic links resolving to regular files.
4. Reject directories, broken links, named pipes, sockets, and devices.
5. Support relative and absolute paths, spaces, glob characters, and hyphen-prefixed names.
6. Write file contents only to stdout on success; write usage and errors to stderr.
7. Return status `0` for a successful read and status `1` for validation or read failure.
8. Check the actual read operation. A read can fail after partial bytes have already reached stdout; do not promise an empty stdout on every read failure.
9. Never modify the input. Verify this with a checksum before and after a successful read.
10. Use `cat -- "$filename"` or an equivalent safe read so a hyphen-prefixed filename is not treated as an option.

`-f "$filename"` follows symbolic links and tests whether the target is a regular file. It is a point-in-time check, not a guarantee that a later read succeeds. Permissions, replacement, removal, mount state, ACL changes, or a filesystem race can change the result between validation and use. `-r "$filename"` checks whether the current process can read the path; it also cannot guarantee the later read will succeed.

### Input/output contract

| Item | Contract |
|---|---|
| `$0` | Script name/path used to invoke the script. |
| `$1` | The single filename operand. |
| `$#` | Number of positional parameters. |
| stdout | File bytes on success; partial bytes are possible on read failure. |
| stderr | Usage and error diagnostics. |
| status `0` | One valid file was read successfully. |
| status `1` | Validation or read failed. |

Use these diagnostic lines so test output is reproducible:

```text
Usage: SCRIPT-PATH FILENAME
ERROR: filename must not be empty.
ERROR: '-' is not a supported filename operand.
ERROR: input is not a readable regular file: PATH
ERROR: read failed: PATH
```

Replace `SCRIPT-PATH` and `PATH` with the exact invoked script path and operand. Send each line to stderr. Validation failures produce no stdout; an actual read failure may have partial stdout.

## Positional-parameter preview

```bash
if [[ "$#" -ne 1 ]]; then
    printf 'Usage: %s FILENAME\n' "$0" >&2
    exit 1
fi
filename=$1
```

Check `$#` before accessing `$1`. Quote `"$filename"` in every test, read, and diagnostic. This is a syntax preview, not the complete solution. See [Lesson 13](../../13-positional-parameters/README.md).

## Hints

- Keep argument-count, empty-name, dash-name, file-type, and read checks separate.
- Reject exact `-` before file tests. `--` only ends option parsing: `cat -- -` still reads standard input because `cat` treats an operand equal to `-` as stdin. This exercise accepts a named file, not stdin, and must not wait for interactive input. A filename such as `-hyphen.txt` is different and can be safely passed as `cat -- "$filename"`.
- Use `-f` to accept regular files and symlinks to regular files while rejecting directories, FIFOs, sockets, and devices.
- A symlink to a directory or named pipe does not pass `-f`.
- Check the exit status from the actual read. A file-type test alone is insufficient.
- Preserve partial stdout if a read fails; report the failure on stderr and return 1.
- Do not use sudo, alter files outside the private fixtures, or provide a complete solution through Copilot.

## Safe fixture preparation

The fixture setup below is intended to be entered in an interactive Bash session. It defines functions and creates a private directory, but does not install an EXIT trap or call `exit`, so it will not close the student's shell. This explicit-cleanup form avoids leaving a trap installed in the interactive shell; it must be followed by `finish_validation` after testing. If preparation fails, stop; partial fixtures are cleaned, the failure is recorded in `preparation_status`, and `fixtures_ready` remains `0`. Do not run matrix tests unless `fixtures_ready` is `1`.

```bash
practice_dir=''
original_practice_dir=''
unreadable_mode_change_attempted=0
fixtures_ready=0

prepare_fixtures() {
    local absolute_practice_dir
    if [[ -n "$original_practice_dir" ]]; then
        printf '%s\n' 'ERROR: clean the existing fixture directory before preparing another.' >&2
        return 1
    fi
    if practice_dir=$(mktemp -d) &&
        [[ -n "$practice_dir" && -d "$practice_dir" ]]; then
        original_practice_dir="$practice_dir"
    else
        printf '%s\n' 'ERROR: fixture directory creation failed; stop validation.' >&2
        return 1
    fi
    if absolute_practice_dir=$(cd "$practice_dir" && pwd -P); then
        practice_dir="$absolute_practice_dir"
        original_practice_dir="$absolute_practice_dir"
    else
        status=$?
        printf '%s\n' 'ERROR: could not resolve the temporary directory path.' >&2
        return "$status"
    fi

    if printf 'maintenance_window=approved\nowner=fictional\n' > "$practice_dir/ready.txt" &&
        printf 'one line\nsecond line\n' > "$practice_dir/multiline.txt" &&
        printf 'maintenance_window=approved' > "$practice_dir/no-final-newline.txt" &&
        printf 'wildcard literal [*] filename test\n' > "$practice_dir/file[*].txt" &&
        printf 'maintenance_window=approved\n' > "$practice_dir/-hyphen.txt" &&
        printf 'maintenance_window=approved\n' > "$practice_dir/spaced name.txt" &&
        touch "$practice_dir/empty.txt" &&
        mkdir "$practice_dir/config-directory" &&
        ln -s "$practice_dir/ready.txt" "$practice_dir/ready-link.txt" &&
        ln -s "$practice_dir/config-directory" "$practice_dir/directory-link.txt" &&
        ln -s "$practice_dir/not-present.txt" "$practice_dir/broken-link.txt" &&
        mkfifo "$practice_dir/config-pipe" &&
        ln -s "$practice_dir/config-pipe" "$practice_dir/pipe-link.txt" &&
        printf 'maintenance_window=approved\n' > "$practice_dir/unreadable.txt"; then
        :
    else
        printf '%s\n' 'ERROR: fixture creation failed; stop validation and clean partial fixtures.' >&2
        return 1
    fi

    unreadable_mode_change_attempted=1
    if chmod 000 "$practice_dir/unreadable.txt"; then
        :
    else
        status=$?
        printf 'ERROR: unreadable fixture permission change failed (status %s).\n' "$status" >&2
        return "$status"
    fi
}

cleanup_fixtures() {
    local cleanup_status=0
    fixtures_ready=0

    if [[ -z "$original_practice_dir" ]]; then
        if [[ -n "$practice_dir" ]]; then
            printf '%s\n' 'ERROR: temporary directory path is unverified; cleanup refused.' >&2
            cleanup_status=1
        fi
    elif [[ "$practice_dir" != "$original_practice_dir" ]]; then
        printf 'ERROR: temporary directory variable changed; cleanup refused: %s -> %s\n' \
            "$original_practice_dir" "$practice_dir" >&2
        cleanup_status=1
    elif [[ ! -d "$original_practice_dir" ]]; then
        printf 'ERROR: recorded temporary directory is missing: %s\n' "$original_practice_dir" >&2
        cleanup_status=1
    else
        if [[ "$unreadable_mode_change_attempted" -eq 1 &&
              -f "$original_practice_dir/unreadable.txt" ]]; then
            if ! chmod 600 "$original_practice_dir/unreadable.txt"; then
                printf '%s\n' 'ERROR: unreadable fixture permission restoration failed.' >&2
                cleanup_status=1
            fi
        fi
        if rm -rf -- "$original_practice_dir"; then
            printf '%s\n' 'Practice fixtures removed.'
            practice_dir=''
            original_practice_dir=''
            unreadable_mode_change_attempted=0
        else
            printf 'ERROR: fixture cleanup failed: %s\n' "$original_practice_dir" >&2
            cleanup_status=1
        fi
    fi
    return "$cleanup_status"
}

finish_validation() {
    local original_status=$1
    local cleanup_status=0

    if cleanup_fixtures; then
        :
    else
        cleanup_status=$?
    fi
    if [[ "$original_status" -ne 0 ]]; then
        return "$original_status"
    fi
    if [[ "$cleanup_status" -ne 0 ]]; then
        return 1
    fi
    return 0
}

if prepare_fixtures; then
    fixtures_ready=1
    printf 'Fixtures ready: %s\n' "$practice_dir"
else
    preparation_status=$?
    fixtures_ready=0
    printf 'STOP: fixture preparation failed with status %s; do not run the validation matrix.\n' \
        "$preparation_status" >&2
    if cleanup_fixtures; then
        :
    else
        cleanup_status=$?
        printf 'Fixture cleanup also failed (status %s).\n' "$cleanup_status" >&2
    fi
fi
```

All fixture writes and object creations are checked. The `&&` chain stops after the first failed fixture operation; partial work remains within the recorded private directory so the cleanup function can remove it. Permission restoration runs only if the mode was changed and the regular fixture still exists. Removal is attempted even if restoration fails, and both outcomes are reported.

String comparison only notices a changed shell variable; it does not prove filesystem identity. The cleanup function refuses empty, changed, or missing paths and only removes the exact recorded generated directory. It does not use a guessed path or wildcard.

After the matrix, set `test_status` to the status you are preserving and call `finish_validation "$test_status"`. It runs cleanup, returns the original nonzero test status if one exists, and returns 1 when cleanup alone failed. In an interactive session, inspect that return value with `if finish_validation "$test_status"; then ...; else status=$?; ...; fi`; do not use `exit`.

## Validation matrix

Set paths after successful fixture preparation:

```bash
repo_root=$(git rev-parse --show-toplevel)
student_script="$repo_root/03-exercises/session-01/file_processor.sh"
missing_file="$practice_dir/not-present.txt"
```

Check `git rev-parse` succeeded before using its output. Run each command against the student's script, not `cat` directly. Expected text below uses the exact diagnostic contract above; replace `PATH` with the operand and `SCRIPT-PATH` with the invoked path. Record actual results in the final column. All rows except row 22 are required; permission-dependent row 16 may be N/A if the effective user or ACL still permits reading. Row 22 is an optional socket test. For FIFO rows 20–21, use the Linux lab's `timeout`, macOS `gtimeout` if installed, or the optional Python wrapper below; if no timeout wrapper is available locally, defer those checks to the Linux lab.

| # | Reproducible test procedure | Expected stdout | Expected stderr | Expected status/result | Observed result |
|---:|---|---|---|---|---|
| 1 | `bash "$student_script" "$practice_dir/ready.txt"` | `maintenance_window=approved\nowner=fictional\n` | Empty | Script 0 | |
| 2 | `bash "$student_script" "$practice_dir/empty.txt"` | Empty | Empty | Script 0 | |
| 3 | `bash "$student_script" "$practice_dir/multiline.txt"` | `one line\nsecond line\n` | Empty | Script 0 | |
| 4 | `bash "$student_script" "$practice_dir/no-final-newline.txt"` | `maintenance_window=approved` with no final LF | Empty | Script 0 | |
| 5 | `bash "$student_script" "$practice_dir/spaced name.txt"` | Fixture contents exactly | Empty | Script 0 | |
| 6 | `bash "$student_script" "$practice_dir/file[*].txt"` | `wildcard literal [*] filename test\n` | Empty | Script 0 | |
| 7 | `(cd "$practice_dir" && bash "$student_script" ready.txt)` | Ready fixture contents | Empty | Script 0 | |
| 8 | `(cd / && bash "$student_script" "$practice_dir/ready.txt")` | Ready fixture contents | Empty | Absolute path succeeds from another working directory; Script 0 | |
| 9 | `(cd "$practice_dir" && bash "$student_script" -hyphen.txt)` | `maintenance_window=approved\n` | Empty | Script 0 | |
| 10 | `bash "$student_script" "$missing_file"` | Empty | `ERROR: input is not a readable regular file: PATH\n` | Script 1 | |
| 11 | `bash "$student_script" "$practice_dir/config-directory"` | Empty | Invalid regular-file diagnostic with path | Script 1 | |
| 12 | `bash "$student_script"` | Empty | `Usage: SCRIPT-PATH FILENAME\n` | Script 1 | |
| 13 | `bash "$student_script" "$practice_dir/ready.txt" extra` | Empty | `Usage: SCRIPT-PATH FILENAME\n` | Script 1 | |
| 14 | `bash "$student_script" ""` | Empty | `ERROR: filename must not be empty.\n` | Script 1 | |
| 15 | `bash "$student_script" - </dev/null` | Empty | `ERROR: '-' is not a supported filename operand.\n` | Script 1; redirected stdin prevents a defective version from waiting at the terminal | |
| 16 | As a non-root ordinary user: `bash "$student_script" "$practice_dir/unreadable.txt"` | Empty | `ERROR: input is not a readable regular file: PATH\n` | Script 1; record N/A if permissions do not deny this identity | |
| 17 | `bash "$student_script" "$practice_dir/ready-link.txt"` | Ready fixture contents | Empty | Script 0 | |
| 18 | `bash "$student_script" "$practice_dir/broken-link.txt"` | Empty | Invalid regular-file diagnostic with path | Script 1 | |
| 19 | `bash "$student_script" "$practice_dir/directory-link.txt"` | Empty | Invalid regular-file diagnostic with path | Script 1 | |
| 20 | Run the `config-pipe` command below under a timeout | Empty | Invalid regular-file diagnostic with path | Script 1; timeout must not occur | |
| 21 | Run the `pipe-link.txt` command below under a timeout | Empty | Invalid regular-file diagnostic with path | Script 1; timeout must not occur | |
| 22 (optional) | Follow the optional Unix-socket test below | Empty | `ERROR: input is not a readable regular file: PATH\n` | Script 1 | |
| 23 | `bash "$student_script" "$practice_dir/ready.txt" > "$practice_dir/stdout.txt"` | Terminal empty; file has ready contents | Empty | Script 0 | |
| 24 | `bash "$student_script" "$practice_dir/ready.txt" 2> "$practice_dir/stderr.txt"` | Ready contents | Terminal empty; stderr file empty | Script 0 | |
| 25 | `bash "$student_script" "$practice_dir/ready.txt" > "$practice_dir/stdout.txt" 2> "$practice_dir/stderr.txt"` | Terminal empty; stdout file has ready contents | stderr file empty | Script 0 | |
| 26 | `bash "$student_script" "$missing_file" > "$practice_dir/stdout.txt" 2> "$practice_dir/validation-error.txt"` | Terminal empty; stdout file empty | Terminal empty; error file has validation diagnostic | Script 1 | |
| 27 | `bash "$student_script" "$practice_dir/ready.txt" > "$practice_dir/combined.txt" 2>&1` | Terminal empty; combined file has ready contents | Combined file has no error text | Script 0 | |
| 28 | `bash "$student_script" "$practice_dir/ready.txt" &> "$practice_dir/combined.txt"` | Terminal empty; combined file has ready contents | Combined file has no error text | Script 0 | |
| 29 | `bash "$student_script" "$missing_file" &> "$practice_dir/combined-error.txt"` | Terminal empty; combined capture file contains no stdout bytes | Terminal empty; combined capture file contains the validation diagnostic from stderr | Script 1 | |
| 30 | Run failed-script-to-`wc -l` pipeline below with pipefail disabled | Exactly `0\n` | Student validation diagnostic | Student 1; wc 0; overall 0 | |
| 31 | Run the same failed-script-to-`wc -l` pipeline with pipefail enabled | Exactly `0\n` | Student validation diagnostic | Student 1; wc 0; overall 1 | |
| 32 | Run the successful matching grep pipeline below | `maintenance_window=approved\n` | Empty | Script 0; grep 0; overall 0 | |
| 33 | Run a successful file read with the no-match grep pipeline below | Empty | Empty | Script 0; grep 1; overall 1 with pipefail disabled | |
| 34 | Record `cksum` before and after test 1 | `Input checksum unchanged.\n` | Empty | Script 0; complete checksum output unchanged | |

For rows 20 and 21, a defective script that opens a FIFO can block forever. On GNU/Linux with coreutils, use:

```bash
timeout 3s bash "$student_script" "$practice_dir/config-pipe"
timeout 3s bash "$student_script" "$practice_dir/pipe-link.txt"
```

`timeout` is a Linux/coreutils utility, not a Bash builtin; `3s` is its time limit. If the command times out, GNU `timeout` normally returns 124, which is a failed test. macOS does not include GNU `timeout` by default; use `gtimeout 3s` if GNU coreutils is installed, or the portable Python 3 wrapper below. The wrapper captures both streams and returns the student's status; a timeout returns 124.

```bash
python3 - "$student_script" "$practice_dir/config-pipe" <<'PY'
import subprocess
import sys

try:
    result = subprocess.run(
        ["bash", sys.argv[1], sys.argv[2]],
        capture_output=True,
        text=True,
        timeout=3,
        check=False,
    )
except subprocess.TimeoutExpired:
    print("ERROR: student script timed out after 3 seconds.", file=sys.stderr)
    raise SystemExit(124)

sys.stdout.write(result.stdout)
sys.stderr.write(result.stderr)
raise SystemExit(result.returncode)
PY
```

Repeat with `pipe-link.txt` for row 21. `subprocess.run` starts the actual student script; `capture_output` keeps its streams separate; `timeout=3` bounds runtime; `sys.argv` supplies the two path arguments.

For rows 30 and 31, run the failed student script through `wc -l` in an isolated Bash. The snippets normalize `wc`'s display to exactly `0\n`, retain the student's diagnostic on stderr, and save `[overall, student, wc]` statuses in the status file. Capturing the array immediately prevents a later command from overwriting `PIPESTATUS`.

```bash
bash -c '
    set +o pipefail
    bash "$1" "$2" | wc -l > "$3"
    captured=( "$?" "${PIPESTATUS[@]}" )
    if read -r count < "$3"; then :; else status=$?; exit "$status"; fi
    printf "%d\n" "$count" || exit $?
    printf "%s\n" "${captured[@]}" > "$4" || exit $?
' _ "$student_script" "$missing_file" "$practice_dir/wc-count-no-pipefail.txt" "$practice_dir/wc-status-no-pipefail.txt"

bash -c '
    set -o pipefail
    bash "$1" "$2" | wc -l > "$3"
    captured=( "$?" "${PIPESTATUS[@]}" )
    if read -r count < "$3"; then :; else status=$?; exit "$status"; fi
    printf "%d\n" "$count" || exit $?
    printf "%s\n" "${captured[@]}" > "$4" || exit $?
' _ "$student_script" "$missing_file" "$practice_dir/wc-count-pipefail.txt" "$practice_dir/wc-status-pipefail.txt"
```

The first status file must contain `0\n1\n0\n`; the second must contain `1\n1\n0\n`. The pipeline stdout is exactly `0\n`, while its stderr is the student's validation diagnostic. `wc`'s formatted output is redirected to a fixture file and normalized with `read -r` and `printf`, so the displayed count is consistently `0`.

For rows 32 and 33, capture the overall and component statuses immediately in isolated Bash processes. The status files contain `[overall, student, grep]` in that order:

```bash
bash -c '
    set +o pipefail
    bash "$1" "$2" | grep -Fx "maintenance_window=approved"
    captured=( "$?" "${PIPESTATUS[@]}" )
    printf "%s\n" "${captured[@]}" > "$3" || exit $?
' _ "$student_script" "$practice_dir/ready.txt" "$practice_dir/match-status.txt"

bash -c '
    set +o pipefail
    bash "$1" "$2" | grep -Fx "not_present"
    captured=( "$?" "${PIPESTATUS[@]}" )
    printf "%s\n" "${captured[@]}" > "$3" || exit $?
' _ "$student_script" "$practice_dir/ready.txt" "$practice_dir/no-match-status.txt"
```

The matching pipeline prints one line, has no stderr, and records `0\n0\n0\n`. The no-match pipeline prints nothing, has no stderr, and records `1\n0\n1\n`. Both student-script invocations succeed; status 1 belongs to grep's valid no-match result. `grep -F` uses a literal pattern and `-x` requires the entire line to match.

For row 34, check each command status and compare the entire `cksum` output:

```bash
verify_input_unchanged() {
    if before=$(cksum "$practice_dir/ready.txt"); then
        :
    else
        status=$?
        printf '%s\n' 'ERROR: pre-read cksum failed.' >&2
        return "$status"
    fi
    if bash "$student_script" "$practice_dir/ready.txt" > "$practice_dir/checksum-read.txt"; then
        :
    else
        status=$?
        printf 'ERROR: student read failed with status %s.\n' "$status" >&2
        return "$status"
    fi
    if after=$(cksum "$practice_dir/ready.txt"); then
        :
    else
        status=$?
        printf '%s\n' 'ERROR: post-read cksum failed.' >&2
        return "$status"
    fi
    if [[ "$before" == "$after" ]]; then
        printf '%s\n' 'Input checksum unchanged.'
    else
        printf '%s\n' 'ERROR: input changed.' >&2
        return 1
    fi
}
verify_input_unchanged
```

For a real validation run, stop after any failed operation rather than continuing to compare empty variables. `cksum` prints a portable checksum and byte count; it detects accidental changes here but is not a cryptographic integrity guarantee.

## Optional advanced tests and platform notes

- The Python timeout wrapper is an optional macOS fallback when neither `gtimeout` nor another trusted timeout utility is available. Python is not required to complete the exercise; the assigned Linux lab provides GNU `timeout`.
- Permission row 16 depends on the effective user and ACL. Do not use sudo. Record N/A if the test account can still read the fixture.
- The fixture script does not create device nodes because doing so may require privileges. The implementation must reject devices through its regular-file validation; do not test against uncontrolled system paths.
- `/dev/full` is optional and Linux-specific; it is not needed for this exercise. macOS does not generally provide it.
- The `timeout` command is GNU/Linux-specific. Use `gtimeout` or the documented Python timeout wrapper on macOS.
- Filesystem-race testing remains optional; the ordinary file-type check and later read cannot be made atomic by this beginner exercise.

### Optional Unix-socket test (Python 3; not required)

Run this only after fixture preparation succeeds and `fixtures_ready` is `1`. It creates a socket inside the verified fixture directory. Skip it if Python 3 or Unix-domain sockets are unavailable; it is not part of mandatory fixture preparation.

```bash
socket_path="$practice_dir/config-socket"
if python3 - "$socket_path" <<'PY'
import socket
import sys

sock = socket.socket(socket.AF_UNIX)
try:
    sock.bind(sys.argv[1])
finally:
    sock.close()
PY
then
    if bash "$student_script" "$socket_path" \
        > "$practice_dir/socket.stdout" 2> "$practice_dir/socket.stderr"; then
        socket_status=0
    else
        socket_status=$?
    fi
    printf 'Observed student status: %s\n' "$socket_status"
    printf '%s\n' 'Captured stdout:'
    if cat "$practice_dir/socket.stdout"; then :; else
        status=$?
        printf 'ERROR: could not read captured socket stdout (status %s).\n' "$status" >&2
    fi
    printf '%s\n' 'Captured stderr:'
    if cat "$practice_dir/socket.stderr"; then :; else
        status=$?
        printf 'ERROR: could not read captured socket stderr (status %s).\n' "$status" >&2
    fi
else
    status=$?
    printf 'ERROR: optional socket fixture creation failed (status %s).\n' "$status" >&2
fi
```

Expected student status is 1, captured stdout is empty, and captured stderr is `ERROR: input is not a readable regular file: PATH\n`. `python3 -` reads Python statements from stdin; `socket.AF_UNIX` selects a local Unix-domain socket; `sys.argv[1]` is the supplied fixture path; `bind` creates its filesystem entry; `finally` ensures `close` releases the socket even if binding fails. The `if` condition checks Python's exit status before the student script is tested. `socket_status` stores the student script's exit status; `status` stores Python's fixture-creation failure status.

### Optional controlled read-failure test

Run this only after fixture preparation succeeds and `fixtures_ready` is `1`. It is for an instructor-guided check of implementations that call an external `cat` by name. `mock_bin` names a directory inside the private fixture directory. It substitutes a tiny mock only for the child script's `PATH`; it does not modify the student's script or system commands. If the student's implementation uses a different read mechanism, skip this test or have the instructor adapt the mock. The mandatory test is to check the actual read status and report failure; no particular implementation is required.

```bash
mock_bin="$practice_dir/mock-bin"
if mkdir "$mock_bin"; then
    if printf '%s\n' \
        '#!/usr/bin/env bash' \
        "printf '%s\\n' 'partial bytes'" \
        'exit 1' > "$mock_bin/cat" &&
        chmod 700 "$mock_bin/cat"; then
        PATH="$mock_bin:$PATH" bash "$student_script" "$practice_dir/ready.txt" \
            > "$practice_dir/read-failure.stdout" 2> "$practice_dir/read-failure.stderr"
        read_status=$?
        printf 'Observed read status: %s\n' "$read_status"
        printf '%s\n' 'Captured stdout:'
        if cat "$practice_dir/read-failure.stdout"; then :; else
            status=$?
            printf 'ERROR: could not read captured failure stdout (status %s).\n' "$status" >&2
        fi
        printf '%s\n' 'Captured stderr:'
        if cat "$practice_dir/read-failure.stderr"; then :; else
            status=$?
            printf 'ERROR: could not read captured failure stderr (status %s).\n' "$status" >&2
        fi
    else
        printf '%s\n' 'ERROR: could not prepare the optional mock reader.' >&2
    fi
else
    printf '%s\n' 'ERROR: could not create the optional mock directory.' >&2
fi
```

Expected status is 1, stdout contains `partial bytes\n`, and stderr contains the exercise's `ERROR: read failed: PATH\n` diagnostic. The mock intentionally emits partial data and returns 1, demonstrating why read failure does not guarantee empty stdout. `PATH=... COMMAND` temporarily prepends the mock directory for that command only; `read_status=$?` saves its immediately preceding status. Keep all mock files inside the private fixture directory and remove them with the normal fixture cleanup.

## Fixture and validation command reference

| Syntax / command | Purpose |
|---|---|
| `mktemp -d` | Create a unique temporary directory; `-d` requests a directory. |
| `$(COMMAND)` | Command substitution captures stdout; an assignment inherits the command's status. |
| `[[ -n "$value" ]]`, `[[ -d "$path" ]]`, `[[ -f "$path" ]]` | Test nonempty string, directory, or regular file; `-f` follows a symlink target. |
| `&&` | Run the next command only if the prior command succeeds. |
| `cd DIR` | Change the current directory; the matrix wraps it in `( ... )` so the interactive shell's directory is unchanged. |
| `pwd -P` | Print the current directory's physical absolute path; `-P` resolves symbolic links. |
| `touch FILE`, `mkdir DIR` | Create an empty file or directory fixture. |
| `ln -s TARGET LINK` | Create a symbolic-link fixture. |
| `mkfifo PATH` | Create a named-pipe fixture. |
| `python3 -c CODE ARG` / `python3 - ARG` | Run Python code supplied as an argument / read Python statements from stdin; used only by optional checks. |
| `chmod 000 FILE`, `chmod 600 FILE`, `chmod 700 FILE` | Remove all permission bits / restore owner read-write permission / grant the owner read, write, and execute permission on generated fixtures only. |
| `rm -rf -- "$path"` | `-r` removes recursively; `-f` suppresses prompts and ignores missing paths; `--` ends option parsing. Remove only the exact recorded generated directory. |
| `bash "$student_script" ARG` | Run the actual student script in a child Bash process. |
| `bash -c 'COMMANDS' _ ARG...` | Run commands in an isolated Bash; `_` becomes `$0`, later values become `$1`, `$2`, etc. |
| `set -o pipefail`, `set +o pipefail` | Enable or disable pipeline status propagation in that Bash process. |
| `captured=( "$?" "${PIPESTATUS[@]}" )` | Immediately capture overall and component pipeline statuses in one array assignment. |
| `read -r variable < FILE` | Read a line from a file; `-r` keeps backslashes literal. |
| `printf '%s\n'` / `printf '%d\n'` | Print text or an integer followed by a newline. |
| `wc -l` | Count newline characters in stdin. |
| `grep -Fx PATTERN` | Fixed-string, whole-line match; status 1 means no match, not script failure. |
| `cksum FILE` | Compare a portable checksum and byte count before/after reading; not cryptographic. |
| `timeout 3s COMMAND` | GNU/Linux utility that bounds command execution to three seconds. |
| `git rev-parse --show-toplevel` | Print the repository root. |

## Troubleshooting

| Symptom | Likely cause | Safe diagnostic |
|---|---|---|
| Script waits for input | Exact `-` was not rejected or FIFO was opened | Stop with timeout; reject `-` and non-regular files before reading. |
| Hyphen filename fails | Operand interpreted as an option | Use `cat -- "$filename"`. |
| Filename is split or glob-expanded | Missing quotes | Quote every pathname expansion. |
| Usage appears on stdout | Missing `>&2` | Send usage/errors to stderr. |
| Directory accepted | No regular-file check | Reject a failed `-f` test. |
| File test passed but read failed | Filesystem changed or I/O failed | Check the actual read status and report stderr; partial output is possible. |
| Pipeline seems successful after script failure | Rightmost command succeeded | Capture `PIPESTATUS`; compare pipefail disabled/enabled cases. |

## Reflection questions

1. Why are stdin, stdout, and stderr separate?
2. Why check `$#` before `$1`?
3. Why reject exact `-`?
4. Why use `cat -- "$filename"`?
5. Why can a valid `-f` check be followed by a failed read?
6. Why can a failed read have partial stdout?
7. Why is a symlink to a directory not accepted?
8. Why does a no-match grep not mean the student script failed?
9. How can `wc -l` report 0 even when a student script failed?
10. How does pipefail change that pipeline's overall status?
11. Why compare checksums before and after?
12. What does `/dev/null` do, and what does it not change?

## Copilot learning prompts

1. “Quiz me on `$0`, `$1`, and `$#` without writing the solution.”
2. “Ask me to predict stdout, stderr, and status for a missing file.”
3. “Explain why `-f` does not prove the subsequent read will succeed.”
4. “Help me test a hyphen-prefixed filename without changing directories unsafely.”
5. “Help me capture stdout and stderr separately for my script.”
6. “Explain the difference between grep no-match status and a script error.”
7. “Help me reason about partial output from a failed read.”
8. “Review my test matrix, but do not write `file_processor.sh`.”

## Acceptance criteria

- [ ] Exactly one filename argument is accepted.
- [ ] Missing, additional, empty, and exact `-` operands are rejected.
- [ ] Readable regular files, empty files, and symlinks to regular files are accepted.
- [ ] Directories, broken links, FIFOs, sockets, and devices are rejected.
- [ ] Relative/absolute, spaced, glob-containing, and hyphen-prefixed paths are handled.
- [ ] stdout, stderr, and statuses follow the contract.
- [ ] The actual read status is checked; partial output is not misrepresented.
- [ ] The input remains unchanged.
- [ ] All required matrix cases have an observed result; row 16 may be N/A with a reason, and row 22 is optional.
- [ ] macOS/Linux results are clearly distinguished.

## Git submission workflow

Follow the approved Lesson 09 workflow. Do not stage or commit unrelated files.

### Personal workstation

Inspect the branch, fork remote, and status:

```bash
git branch --show-current
git remote -v
git status --short
git diff --cached --name-only
```

`git branch --show-current` prints the current branch; `git remote -v` shows remote names and URLs; `git status --short` summarizes changed paths; `git diff --cached --name-only` lists staged paths. Verify that `origin` is your personal fork. The intended exercise file is an expected unstaged or untracked change; do not require a completely clean workstation. Stop for unexpected unrelated changes, unrelated staged paths, wrong fork, or uncertainty about the branch.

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

Use only the command appropriate to whether that local branch exists. If branch switching fails, stop; do not stage or commit. Verify that `git branch --show-current` prints `STUDENT_BRANCH` before proceeding. Check the active branch again immediately before staging and before committing. Stage only the exercise and inspect it:

```bash
git branch --show-current
git add -- 03-exercises/session-01/file_processor.sh
git diff --cached --name-only
git diff --cached --stat
git diff --cached --check
git diff --cached -- 03-exercises/session-01/file_processor.sh
```

`git add --` stages only the named path, and `--` stops option parsing. `git diff --cached` reviews staged content; `--name-only` lists paths, `--stat` summarizes changes, and `--check` detects whitespace errors. Stop if anything else is staged or the diff is not your exercise. Before committing, confirm the active branch again:

```bash
git branch --show-current
git commit -m "Add file processor exercise"
git push -u origin STUDENT_BRANCH
git fetch origin
```

`git commit -m` records the reviewed changes. `git push -u` pushes and sets the upstream branch; `-u` sets that tracking relationship. `git fetch` updates remote-tracking references. Verify the branch and commit on your personal fork.

### Linux lab

Verify the remote and require a clean worktree before pulling. `git status --porcelain` prints a stable machine-readable list of changed paths:

```bash
git remote -v
git status --porcelain
git fetch origin
```

If `git status --porcelain` prints anything, stop and resolve it without discarding work. `git fetch origin` updates remote-tracking references. Select the branch: use `git switch STUDENT_BRANCH` if it exists locally; otherwise use `git switch --track origin/STUDENT_BRANCH` to create a local branch tracking the fetched remote branch. Verify `git branch --show-current` and `git status --porcelain` again. Stop for wrong branch, dirty worktree, wrong fork, or failed branch selection.

```bash
git pull --ff-only origin STUDENT_BRANCH
git log -1 --oneline
bash -n 03-exercises/session-01/file_processor.sh
shellcheck 03-exercises/session-01/file_processor.sh
```

`git pull --ff-only origin STUDENT_BRANCH` applies only a fast-forward and refuses to create a merge commit. `git log -1 --oneline` shows the latest commit; `bash -n` parses the script without running it; ShellCheck checks likely shell errors. Stop on failure; do not force a merge. Run Linux validation and report the observed results.
