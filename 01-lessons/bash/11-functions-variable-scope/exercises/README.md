# Student Exercise: `maintenance_readiness_report.sh`

**Submission path:** `03-exercises/session-02/maintenance_readiness_report.sh`
**Environment:** Develop on your personal workstation, push to your personal GitHub fork, then retrieve and validate on the assigned RHEL-compatible Linux lab. macOS with modern Bash and Windows with Git Bash are suitable for initial practice; PowerShell is not Bash.
**Safety:** This exercise is fictional and read-only. Do not use root privileges, run the supplied command, modify the configuration file, or perform maintenance.

## Scenario

An infrastructure operations team needs a reusable readiness report before a fictional maintenance activity. The script must check that a configuration file is readable and that a required command name is available. Organize the work into functions so each responsibility can be reviewed and tested independently.

Design and write the script yourself. The responsibilities, output contract, hints, and validation cases below are requirements, not a complete implementation.

## Required function responsibilities

Create functions that are responsible for:

1. Validating the script's argument count and rejecting empty required arguments.
2. Validating that the configuration path is a readable regular file.
3. Checking the availability of the supplied command name without executing it.
4. Generating the readiness report.
5. Reporting validation failures to stderr.

Choose the function names and call structure yourself. Pass data explicitly between functions. Use local variables for function-specific state, quote expansions, check function statuses, and propagate failures to the report logic.

## Arguments and validation

The script accepts exactly two arguments, in this order:

1. Configuration file path.
2. Required command name.

Reject:

- Any argument count other than two.
- An empty configuration path.
- An empty command name.
- A configuration path that is not a readable regular file.
- A command name that is not available in the Bash process running the script.

Accept a readable empty regular file. A symbolic link to a readable regular file is accepted because Bash's `-f` and `-r` file tests follow a valid link. Reject a directory and a broken symbolic link. `-r` reports readability for the current process when the test runs; it does not guarantee that a later open or read will succeed, and an effective root user may read a file despite ordinary permission bits.

### Command availability contract

Use Bash `command -v -- "$command_name"` as a **lookup only**; do not invoke the supplied name as a command and do not use `eval`. A name counts as available when `command -v` resolves it in this script's Bash environment. Depending on the environment, that can include:

- External commands found through `PATH`.
- Bash builtins.
- Shell functions defined in the current Bash process.
- Aliases recognized by Bash when alias expansion is enabled.

`command -v` checks how Bash resolves a name; it does not prove that an external command can run successfully or that the command is appropriate for maintenance. This exercise must not execute it.

Quoting `"$command_name"` preserves the supplied value as one argument; it does **not** stop the receiving command from interpreting a leading hyphen as an option. For example, with `command_name='-p'`, `command -v "$command_name"` interprets `-p` as an option to Bash's `command` builtin, not as the literal requested name. The `--` before the variable terminates option parsing, so `command -v -- "$command_name"` looks up the literal name `-p`. Test the literal names `-p`, `-v`, `-V`, `--`, and `-grep`; each is expected to be unavailable and produce the ordinary command-prerequisite failure, not an option-handling result.

A command string containing spaces, shell metacharacters, or command-substitution-looking text is one literal name argument, not shell code. A name beginning with `-` is also just supplied data. Always use both quoting and the option terminator. Never execute a supplied name or use `eval`.

Test a standard external command and a Bash builtin. The validation matrix also includes controlled function and alias definitions through `BASH_ENV`; that fixture contains only a function definition and an alias definition, and neither is invoked. Do not accept only external commands unless you intentionally change the stated contract and all related test expectations with instructor approval.

## Exact output and exit-status contract

For valid arguments, always print exactly three stdout lines in this order:

```text
Maintenance readiness: READY
Configuration: PASS
Required command: PASS
```

Use `FAIL` in place of `PASS` for each failed prerequisite. Print `READY` only if both prerequisites pass; otherwise print `NOT READY`. Example when configuration fails but the command is available:

```text
Maintenance readiness: NOT READY
Configuration: FAIL
Required command: PASS
```

For invalid argument count or an empty argument, print no stdout, return status 2, and write the applicable diagnostic to stderr. Use these exact messages:

```text
ERROR: expected exactly two arguments: CONFIG_FILE COMMAND
ERROR: CONFIG_FILE must not be empty
ERROR: COMMAND must not be empty
```

For valid argument count but failed prerequisites, return status 1. Write one diagnostic per failure to stderr, in this order when both fail:

```text
ERROR: configuration is not a readable regular file: PATH
ERROR: required command is not available: NAME
```

Replace `PATH` and `NAME` with the exact supplied values. For example, an unavailable command emits:

```text
ERROR: required command is not available: workshop_command_not_installed
```

When both prerequisites pass, stderr is empty and the script returns status 0. Normal report lines go only to stdout; diagnostics go only to stderr.

### Status summary

| Situation | stdout | stderr | Status |
|---|---|---|---:|
| Exactly two nonempty arguments; both prerequisites pass | Three `READY`/`PASS` lines | Empty | 0 |
| Exactly two nonempty arguments; one or both prerequisites fail | Three `NOT READY`/`PASS`/`FAIL` lines | One diagnostic for each failed prerequisite | 1 |
| Wrong argument count | Empty | Argument-count diagnostic | 2 |
| Empty required argument | Empty | Diagnostic for each empty required argument | 2 |

If both arguments are empty, report both empty-argument diagnostics in argument order and return 2. Invalid arguments take precedence: do not run prerequisite checks or print a readiness report for invalid input.

## Hints

- Start with pseudocode: validate arguments, check each prerequisite independently, report results, then select the final status.
- Check the argument count before reading positional parameters. Within each function, `$1`, `$2`, and `$#` refer to that function's arguments.
- Give each function only the arguments it needs. Keep function-specific values local.
- A conditional such as `if validate_config "$config_path"; then ...` checks a function's status without losing it to an intervening command.
- When a failed status must be propagated, capture `$?` immediately inside the `else` branch, before printing or assigning anything else.
- Test file type and readability separately or as a clear compound condition. Quote paths so spaces remain intact.
- A valid symlink to a regular readable file passes `-f` and `-r`; a broken symlink does not.
- `command -v -- "$name"` receives one quoted name after the option terminator. It looks up the name and does not execute the command it finds.
- Quoting preserves one argument; `--` prevents a leading-hyphen argument from being parsed as a `command` option.
- Check `command -v --`'s status directly. Keep lookup output out of the report unless your design requires it.
- Make stdout and stderr independently testable with redirection. Avoid mixing diagnostics into captured report data.
- Do not use `eval`, `bash -c "$command_name"`, or any other method that executes the supplied command name/string.
- A successful final `printf` can hide an earlier failed command if you rely on an implicit function status. Return or propagate the prerequisite status deliberately.

## Validation setup: safe temporary fixtures

First, from the repository-root terminal, start a dedicated child Bash session:

```bash
bash
```

Run the setup and test commands below in that child Bash, not in the original shell. This matters because the setup installs an `EXIT` trap and may call `exit` on a setup or test-runner error. After testing, run the final status command shown below; cleanup runs, then `exit` returns you to the original shell. Do not copy the setup into a terminal where losing the current shell would lose unsaved work.

Run the setup from the repository root after creating your own script. It creates fictional fixtures only inside a uniquely created temporary directory. It verifies the returned path is nonempty and is a directory before separately recording that path and installing cleanup.

```bash
repository_root=$PWD
script_path="$repository_root/03-exercises/session-02/maintenance_readiness_report.sh"
fixture_dir=''
original_fixture_dir=''
validation_status=0
last_student_status=''

record_validation_failure() {
    validation_status=1
    printf 'VALIDATION FAILURE: %s\n' "$1" >&2 || return $?
}

verify_fixture_directory() {
    if [[ -z "$original_fixture_dir" ]]; then
        record_validation_failure 'Recorded temporary directory path is empty.'
        return 1
    fi
    if [[ "$fixture_dir" != "$original_fixture_dir" ]]; then
        record_validation_failure 'Temporary directory path changed unexpectedly.'
        return 1
    fi
    if [[ ! -d "$original_fixture_dir" ]]; then
        record_validation_failure 'Recorded temporary directory no longer exists.'
        return 1
    fi
    return 0
}

check_marker_absent() {
    if [[ "$#" -ne 2 || -z "$1" || -z "$2" ||
          "$1" == '.' || "$1" == '..' || "$1" == */* ]]; then
        record_validation_failure 'Marker check requires a simple name and description.'
        return 2
    fi

    local marker_name=$1
    local marker_description=$2
    local marker_path="$original_fixture_dir/$marker_name"

    if ! verify_fixture_directory; then
        return 1
    fi
    if [[ -e "$marker_path" ]]; then
        record_validation_failure "$marker_description was executed unexpectedly."
        printf 'FAIL: %s marker exists: %s\n' \
            "$marker_description" "$marker_path" >&2
        return 1
    fi
    if ! printf 'PASS: %s was not executed.\n' "$marker_description"; then
        record_validation_failure "Could not report marker check for $marker_description."
        return 1
    fi
    return 0
}

cleanup_fixtures() {
    local original_status=$?
    local cleanup_status=0
    trap - EXIT

    if [[ "$original_status" -eq 0 && "$validation_status" -ne 0 ]]; then
        original_status=$validation_status
    fi

    if [[ -z "$original_fixture_dir" ]]; then
        printf '%s\n' 'ERROR: Recorded temporary directory path is empty; refusing cleanup.' >&2
        cleanup_status=1
    else
        if [[ "$fixture_dir" != "$original_fixture_dir" ]]; then
            printf '%s\n' 'ERROR: Temporary directory path changed; cleaning only the recorded original path.' >&2
            cleanup_status=1
        fi
        if [[ ! -d "$original_fixture_dir" ]]; then
            printf 'ERROR: Recorded test directory is missing: %s\n' "$original_fixture_dir" >&2
            cleanup_status=1
        elif ! rm -rf -- "$original_fixture_dir"; then
            printf 'ERROR: Could not remove recorded test directory: %s\n' "$original_fixture_dir" >&2
            cleanup_status=1
        fi
    fi

    if [[ "$original_status" -ne 0 ]]; then
        exit "$original_status"
    fi
    if [[ "$cleanup_status" -ne 0 ]]; then
        exit 1
    fi
    exit 0
}

if ! fixture_dir=$(mktemp -d); then
    printf '%s\n' 'ERROR: Could not create a temporary test directory.' >&2
    exit 1
fi
if [[ -z "$fixture_dir" ]]; then
    printf '%s\n' 'ERROR: Temporary directory command returned an empty path.' >&2
    exit 1
fi
if [[ ! -d "$fixture_dir" ]]; then
    printf 'ERROR: Temporary directory does not exist: %s\n' "$fixture_dir" >&2
    exit 1
fi
original_fixture_dir=$fixture_dir
trap cleanup_fixtures EXIT

if ! verify_fixture_directory; then
    exit 1
fi

config_ok="$original_fixture_dir/config with spaces.conf"
config_wildcard="$original_fixture_dir/config *.conf"
config_empty="$original_fixture_dir/empty.conf"
config_unreadable="$original_fixture_dir/unreadable.conf"
config_link="$original_fixture_dir/config-link.conf"
config_broken_link="$original_fixture_dir/broken-link.conf"
config_missing="$original_fixture_dir/missing.conf"
config_directory="$original_fixture_dir/config-directory"

if ! printf '%s\n' 'fictional setting=enabled' > "$config_ok" ||
   ! printf '%s\n' 'fictional setting=wildcard path' > "$config_wildcard" ||
   ! : > "$config_empty" ||
   ! printf '%s\n' 'fictional setting=restricted' > "$config_unreadable" ||
   ! mkdir "$config_directory" ||
   ! ln -s "$config_ok" "$config_link" ||
   ! ln -s "$original_fixture_dir/no-such-target" "$config_broken_link"; then
    printf '%s\n' 'ERROR: Could not create all test fixtures.' >&2
    exit 1
fi

if ! chmod 000 "$config_unreadable"; then
    printf '%s\n' 'ERROR: Could not set the unreadable fixture mode.' >&2
    exit 1
fi

resolver_env="$original_fixture_dir/bash-env"
if ! cat > "$resolver_env" <<'BASH_ENV'
shopt -s expand_aliases
lesson11_fixture_function() {
    printf '%s\n' 'function invoked' > "$LESSON11_FIXTURE_DIR/function-marker"
}
alias lesson11_fixture_alias='printf "%s\n" "alias invoked" > "$LESSON11_FIXTURE_DIR/alias-marker"'
BASH_ENV
then
    printf '%s\n' 'ERROR: Could not create command-resolution fixture.' >&2
    exit 1
fi

config_relative='./config with spaces.conf'
```

`mktemp -d` creates a temporary directory and prints its path. The code checks the command's status, that the returned string is nonempty, and that the path is a directory, then records it separately as `original_fixture_dir`. All fixture and capture writes use that recorded path. `printf` writes fictional data, `: > FILE` uses Bash's `:` builtin (which succeeds without output) plus output redirection to create an empty file, and `mkdir` creates the fixture directory. `ln -s TARGET LINK` makes a symbolic link; both links stay inside the temporary test directory. Every fixture-creation command is checked.

`chmod 000` removes ordinary read/write/execute permission bits; an effective root user may still be able to read the file, so the unreadable-file case is permission-dependent. `BASH_ENV` names a file Bash reads when starting a noninteractive shell. The quoted here-document delimiter (`<<'BASH_ENV'`) prevents the setup shell from expanding variables while it writes this fixed, trusted fixture. When the exercise's child Bash sources the file, the function and alias would write marker files inside the controlled temporary directory **if accidentally invoked**. `shopt -s expand_aliases` enables alias expansion for the noninteractive Bash process so `command -v --` can resolve the fixture alias; the availability check must not execute it. Command resolution does not prove a command will execute successfully.

`verify_fixture_directory` detects an empty or changed path string and a missing recorded directory before test output is written. Comparing path strings does not prove that the filesystem object at a path is the same object originally created; do not make that identity claim. Cleanup removes only the separately recorded original path, reports if the active variable changed, and never uses the changed value as a deletion target.

The `EXIT` trap is installed only in the dedicated child Bash and only after the temporary directory has been created and verified. `trap - EXIT` disables that trap while cleanup runs. If tests fail, call `record_validation_failure 'description'` before leaving the child shell; it records an overall nonzero validation status. Cleanup preserves an incoming nonzero status, and if testing otherwise succeeded but cleanup fails, the child exits nonzero.

Use a small runner to capture stdout, stderr, and status separately. It writes capture files only in the temporary directory and never changes the configuration fixture:

```bash
run_case() {
    local case_name=$1
    shift
    local stdout_file="$original_fixture_dir/$case_name.stdout"
    local stderr_file="$original_fixture_dir/$case_name.stderr"
    local student_status

    if ! verify_fixture_directory; then
        return 1
    fi
    if ! : > "$stdout_file"; then
        record_validation_failure "Could not create stdout capture for $case_name."
        return 1
    fi
    if ! : > "$stderr_file"; then
        record_validation_failure "Could not create stderr capture for $case_name."
        return 1
    fi

    if bash "$script_path" "$@" > "$stdout_file" 2> "$stderr_file"; then
        student_status=0
    else
        student_status=$?
    fi
    last_student_status=$student_status
    if [[ ! -f "$stdout_file" || ! -r "$stdout_file" ||
          ! -f "$stderr_file" || ! -r "$stderr_file" ]]; then
        record_validation_failure "Capture files are missing or unreadable for $case_name."
        return 1
    fi

    if ! printf '\n=== %s (student script status %s) ===\n' \
        "$case_name" "$student_status"; then
        record_validation_failure "Could not print the heading for $case_name."
        return 1
    fi
    if ! printf '%s\n' 'stdout:'; then
        record_validation_failure "Could not label stdout for $case_name."
        return 1
    fi
    if [[ -s "$stdout_file" ]]; then
        cat "$stdout_file" || {
            record_validation_failure "Could not read stdout capture for $case_name."
            return 1
        }
    else
        if ! printf '%s\n' '<empty>'; then
            record_validation_failure "Could not print empty stdout for $case_name."
            return 1
        fi
    fi
    if ! printf '%s\n' 'stderr:'; then
        record_validation_failure "Could not label stderr for $case_name."
        return 1
    fi
    if [[ -s "$stderr_file" ]]; then
        cat "$stderr_file" || {
            record_validation_failure "Could not read stderr capture for $case_name."
            return 1
        }
    else
        if ! printf '%s\n' '<empty>'; then
            record_validation_failure "Could not print empty stderr for $case_name."
            return 1
        fi
    fi

    if ! printf 'Student script exit status: %s\n' "$student_status"; then
        record_validation_failure "Could not print the status for $case_name."
        return 1
    fi
}

run_combined_case() {
    local combined_file="$original_fixture_dir/combined.log"
    local student_status

    if ! verify_fixture_directory; then
        return 1
    fi
    if ! : > "$combined_file"; then
        record_validation_failure 'Could not create combined-stream capture.'
        return 1
    fi

    if bash "$script_path" "$config_missing" grep > "$combined_file" 2>&1; then
        student_status=0
    else
        student_status=$?
    fi
    if [[ ! -f "$combined_file" || ! -r "$combined_file" ]]; then
        record_validation_failure 'Combined-stream capture is missing or unreadable.'
        return 1
    fi

    if ! printf '%s\n' 'Combined child streams (inter-stream order is not tested):'; then
        record_validation_failure 'Could not label combined child streams.'
        return 1
    fi
    cat "$combined_file" || {
        record_validation_failure 'Could not read combined-stream capture.'
        return 1
    }
    if ! printf 'Student script exit status: %s\n' "$student_status"; then
        record_validation_failure 'Could not print the combined-case student status.'
        return 1
    fi
    if [[ "$student_status" -ne 1 ]]; then
        record_validation_failure "Combined-stream case expected student status 1; observed $student_status."
        return 1
    fi
    return 0
}

run_case_from_fixture_dir() {
    local case_name=$1
    local runner_status
    shift

    if ! verify_fixture_directory; then
        return 1
    fi
    if ! cd "$original_fixture_dir"; then
        record_validation_failure 'Could not enter the controlled fixture directory.'
        return 1
    fi
    if run_case "$case_name" "$@"; then
        runner_status=0
    else
        runner_status=$?
    fi
    if ! cd "$repository_root"; then
        record_validation_failure 'Could not return to the repository root.'
        return 1
    fi
    return "$runner_status"
}

verify_config_unchanged() {
    local before
    local after

    if ! before=$(cksum "$config_ok"); then
        record_validation_failure 'Could not compute the initial config checksum.'
        return 1
    fi
    run_case checksum-preservation "$config_ok" grep || return $?
    if [[ "$last_student_status" -ne 0 ]]; then
        record_validation_failure "Checksum case expected student status 0; observed $last_student_status."
        return 1
    fi
    if ! after=$(cksum "$config_ok"); then
        record_validation_failure 'Could not compute the final config checksum.'
        return 1
    fi
    if [[ "$before" != "$after" ]]; then
        printf '%s\n' 'CHECKSUM FAIL: configuration changed.' >&2
        record_validation_failure 'Configuration checksum changed.'
        return 1
    fi
    if ! printf '%s\n' 'CHECKSUM PASS: configuration unchanged.'; then
        record_validation_failure 'Could not print the checksum result.'
        return 1
    fi
    return 0
}
```

`run_case LABEL ARGUMENTS...` runs the student script using the absolute `script_path` and prints its captured streams and exit status. It checks capture creation, readability, and `cat` read status. A nonzero **student script status** is an expected test result and does not by itself make `run_case` fail; `run_case` returns nonzero for runner/capture problems and records those failures in `validation_status`. `shift` removes the label from the test helper's positional parameters so only test arguments are passed to the exercise. `local` limits helper variables to that function. `cat FILE` writes the captured contents to stdout; `-s FILE` tests whether a file has nonzero size.

`run_case_from_fixture_dir LABEL ARGUMENTS...` changes to the controlled fixture directory, runs the same capture helper, then returns to `repository_root`. `cd DIRECTORY` changes the current shell's working directory; this helper does not use a subshell, so `record_validation_failure` updates persist in the dedicated child Bash. It saves the runner status before changing directories again and returns that status to the caller.

The cleanup function is registered with `trap cleanup_fixtures EXIT`, so Bash calls it when the dedicated child shell exits. In `rm -rf -- "$original_fixture_dir"`, `-r` removes entries recursively, `-f` suppresses prompts and ignores an absent target, and `--` ends option parsing. Cleanup uses only the separately recorded path returned by the successful `mktemp -d`; do not adapt this command to a broad or unverified path. `cksum FILE` prints a checksum and file size for comparison; it is not a cryptographic integrity guarantee. `return "$?"` propagates a runner failure immediately. The final status command should run only after all applicable tests and observations are complete.

## Validation matrix

Run each case after the fixture setup and helper functions above. Paths shown in the expected diagnostics use temporary variables, so their actual prefixes vary. The `Expected status` column refers to the **student script** unless explicitly marked otherwise. `run_case` returns 0 when it successfully captures the script, even when the script's expected status is nonzero; its output labels the child's status. Runner/capture failures return nonzero and set `validation_status`.

Compare actual child stdout, stderr, and status with every row. If any result differs, call `record_validation_failure 'case N: describe the mismatch'` before leaving the child Bash. Do not mark an unreadable-file test as failed unless the current execution identity actually cannot read it.

| # | Reproducible command | Expected stdout | Expected stderr | Expected student status | Observed result |
|---:|---|---|---|---:|---|
| 1 | `run_case both-pass "$config_ok" printf` | `READY; Configuration: PASS; Required command: PASS` | Empty | 0 | |
| 2 | `run_case config-only-fails "$config_directory" grep` | `NOT READY; Configuration: FAIL; Required command: PASS` | `ERROR: configuration is not a readable regular file: $config_directory` | 1 | |
| 3 | `run_case command-only-fails "$config_ok" workshop_command_not_installed` | `NOT READY; Configuration: PASS; Required command: FAIL` | `ERROR: required command is not available: workshop_command_not_installed` | 1 | |
| 4 | `run_case both-prerequisites-fail "$config_directory" workshop_command_not_installed` | `NOT READY; Configuration: FAIL; Required command: FAIL` | Configuration diagnostic for `$config_directory`, then command diagnostic for `workshop_command_not_installed` | 1 | |
| 5 | `run_case no-arguments` | Empty | `ERROR: expected exactly two arguments: CONFIG_FILE COMMAND` | 2 | |
| 6 | `run_case one-argument "$config_ok"` | Empty | `ERROR: expected exactly two arguments: CONFIG_FILE COMMAND` | 2 | |
| 7 | `run_case extra-argument "$config_ok" grep extra` | Empty | `ERROR: expected exactly two arguments: CONFIG_FILE COMMAND` | 2 | |
| 8 | `run_case empty-config '' grep` | Empty | `ERROR: CONFIG_FILE must not be empty` | 2 | |
| 9 | `run_case empty-command "$config_ok" ''` | Empty | `ERROR: COMMAND must not be empty` | 2 | |
| 10 | `run_case both-empty '' ''` | Empty | `ERROR: CONFIG_FILE must not be empty` then `ERROR: COMMAND must not be empty` | 2 | |
| 11 | `run_case missing-file "$config_missing" grep` | `NOT READY; Configuration: FAIL; Required command: PASS` | Configuration diagnostic with `$config_missing` | 1 | |
| 12 | `run_case directory-not-file "$config_directory" grep` | `NOT READY; Configuration: FAIL; Required command: PASS` | Configuration diagnostic with `$config_directory` | 1 | |
| 13 | `run_case unreadable-file "$config_unreadable" grep` | If unreadable: `NOT READY; Configuration: FAIL; Required command: PASS`; otherwise the READY/PASS lines | If unreadable: configuration diagnostic; otherwise empty | If unreadable: 1; otherwise 0 | |
| 14 | `run_case readable-empty-file "$config_empty" grep` | `READY; Configuration: PASS; Required command: PASS` | Empty | 0 | |
| 15 | `run_case filename-with-spaces "$config_ok" grep` | `READY; Configuration: PASS; Required command: PASS` | Empty | 0 | |
| 16 | `run_case filename-with-wildcard "$config_wildcard" grep` | `READY; Configuration: PASS; Required command: PASS` | Empty | 0 | |
| 17 | `run_case_from_fixture_dir relative-path "$config_relative" grep` | `READY; Configuration: PASS; Required command: PASS` | Empty | 0 | |
| 18 | `run_case absolute-path "$config_ok" grep` | `READY; Configuration: PASS; Required command: PASS` | Empty | 0 | |
| 19 | `run_case valid-symlink "$config_link" grep` | `READY; Configuration: PASS; Required command: PASS` | Empty | 0 | |
| 20 | `run_case broken-symlink "$config_broken_link" grep` | `NOT READY; Configuration: FAIL; Required command: PASS` | Configuration diagnostic with `$config_broken_link` | 1 | |
| 21 | `run_case external-command "$config_ok" grep` | `READY; Configuration: PASS; Required command: PASS` | Empty | 0 | |
| 22 | `run_case unavailable-command "$config_ok" workshop_command_not_installed` | `NOT READY; Configuration: PASS; Required command: FAIL` | `ERROR: required command is not available: workshop_command_not_installed` | 1 | |
| 23 | `run_case command-name-with-wildcard "$config_ok" 'grep*'` | `NOT READY; Configuration: PASS; Required command: FAIL` | `ERROR: required command is not available: grep*` | 1 | |
| 24 | `run_case command-name-with-spaces "$config_ok" 'grep --version'` | `NOT READY; Configuration: PASS; Required command: FAIL` | `ERROR: required command is not available: grep --version` | 1 | |
| 25 | `run_case literal-minus-p "$config_ok" -p` | `NOT READY; Configuration: PASS; Required command: FAIL` | `ERROR: required command is not available: -p` | 1 | |
| 26 | `run_case literal-minus-v "$config_ok" -v` | `NOT READY; Configuration: PASS; Required command: FAIL` | `ERROR: required command is not available: -v` | 1 | |
| 27 | `run_case literal-minus-capital-v "$config_ok" -V` | `NOT READY; Configuration: PASS; Required command: FAIL` | `ERROR: required command is not available: -V` | 1 | |
| 28 | `run_case literal-double-hyphen "$config_ok" --` | `NOT READY; Configuration: PASS; Required command: FAIL` | `ERROR: required command is not available: --` | 1 | |
| 29 | `run_case literal-minus-grep "$config_ok" -grep` | `NOT READY; Configuration: PASS; Required command: FAIL` | `ERROR: required command is not available: -grep` | 1 | |
| 30 | `run_case_from_fixture_dir literal-metacharacters "$config_ok" 'grep; touch SHOULD_NOT_EXIST'` | `NOT READY; Configuration: PASS; Required command: FAIL` | `ERROR: required command is not available: grep; touch SHOULD_NOT_EXIST` | 1 | |
| 31 | `run_case_from_fixture_dir literal-command-substitution "$config_ok" '$(touch SHOULD_NOT_EXIST)'` | `NOT READY; Configuration: PASS; Required command: FAIL` | `ERROR: required command is not available: $(touch SHOULD_NOT_EXIST)` | 1 | |
| 32 | `BASH_ENV="$resolver_env" LESSON11_FIXTURE_DIR="$original_fixture_dir" run_case resolved-function "$config_ok" lesson11_fixture_function` | `READY; Configuration: PASS; Required command: PASS` | Empty | 0 | |
| 33 | `BASH_ENV="$resolver_env" LESSON11_FIXTURE_DIR="$original_fixture_dir" run_case resolved-alias "$config_ok" lesson11_fixture_alias` | `READY; Configuration: PASS; Required command: PASS` | Empty | 0 | |
| 34 | `check_marker_absent function-marker 'Command-resolution function'` after case 32 | `PASS: Command-resolution function was not executed.` | Empty | 0 | |
| 35 | `check_marker_absent alias-marker 'Command-resolution alias'` after case 33 | `PASS: Command-resolution alias was not executed.` | Empty | 0 | |
| 36 | `run_case separate-streams "$config_missing" grep` | `Maintenance readiness: NOT READY`; `Configuration: FAIL`; `Required command: PASS` | Configuration diagnostic with `$config_missing` | 1 | |
| 37 | `run_combined_case` | Contains the configuration diagnostic and all three report lines; inter-stream ordering is not an acceptance requirement; ends with `Student script exit status: 1` | Empty | Child: 1; runner: 0 when capture/check succeeds | |
| 38 | `verify_config_unchanged` | Includes `CHECKSUM PASS: configuration unchanged.` | Empty | Child: 0; helper: 0 on pass | |
| 39 | `bash -n "$script_path"` | Empty | Empty | 0 | |
| 40 | `shellcheck "$script_path"` | Empty | Empty | 0 | |
| 41 | `bash -n "$script_path" && shellcheck "$script_path" && run_case linux-positive "$config_ok" grep && run_case linux-negative "$config_missing" grep` on the assigned Linux lab | Syntax/lint are silent; positive/negative output matches cases 1 and 11 | Empty for checks; negative case has configuration diagnostic | Child cases: 0 and 1; runner: 0 if capture succeeds | |
| 42 | `check_marker_absent SHOULD_NOT_EXIST 'Command-looking input'` after cases 30–31 | `PASS: Command-looking input was not executed.` | Empty | 0 | |

`check_marker_absent MARKER_NAME DESCRIPTION` constructs the marker path under the separately recorded fixture directory, verifies the fixture path, then prints the PASS line only if the marker does not exist; otherwise it must call `record_validation_failure` and return nonzero. If the runner, a marker check, Bash syntax, ShellCheck, or a manual output/status comparison fails, call `record_validation_failure` with the case number before continuing. This records the overall failure before cleanup. The matrix is a proposed validation plan until a student completes the script and runs it.

The test runner launches the student script with the absolute `script_path`, including when the working directory is changed for cases 17, 30, and 31. The helper restores the repository root before returning, while keeping failure-state updates in the dedicated child Bash. In cases 30 and 31, both the command-looking input and the checked marker are relative to the controlled fixture directory. Single quotes keep `grep; touch SHOULD_NOT_EXIST` and `$(touch SHOULD_NOT_EXIST)` literal in the test shell; the student script must pass each as one argument to `command -v --` and never evaluate it. The fixed `BASH_ENV` function and alias also create marker files if executed; rows 34–35 verify they were only resolved, not invoked.

For combined streams, the contract governs the contents of stdout and stderr separately. Once both are redirected to one file, their relative ordering is not an acceptance requirement. `run_combined_case` captures the child status separately, checks it is 1, and returns runner status 0 only when the capture and expected child status check succeed. Do not confuse those two statuses.

The checksum helper prints `CHECKSUM PASS: configuration unchanged.` only when the before/after `cksum` strings match; on mismatch it prints `CHECKSUM FAIL: configuration changed.` to stderr and records an overall failure. `cksum` is a comparison aid, not a cryptographic proof. The mode-000 unreadable case depends on the current identity and filesystem; root may still read it despite ordinary permission bits. Report actual observed results and do not claim Linux validation based on macOS or Git Bash.

## Validation commands

Run syntax and lint checks independently:

```bash
bash -n 03-exercises/session-02/maintenance_readiness_report.sh
shellcheck 03-exercises/session-02/maintenance_readiness_report.sh
```

`bash -n` asks Bash to parse the file without running it. ShellCheck inspects likely shell mistakes. Then complete every applicable matrix row and record the actual output, stderr, and status in the Observed result column. Do not mark the Linux case complete based on a macOS or Git Bash run.

After comparing every applicable result, call `record_validation_failure 'case N: description'` for each mismatch or failed validation command. Then print the overall result and exit the dedicated child Bash with the saved status:

```bash
if [[ "$validation_status" -eq 0 ]]; then
    printf '%s\n' 'VALIDATION SUMMARY: PASS' || record_validation_failure 'Could not print validation summary.'
else
    printf '%s\n' 'VALIDATION SUMMARY: FAIL' >&2 || validation_status=1
fi
exit "$validation_status"
```

The `EXIT` trap cleans only the separately recorded fixture directory before control returns to the original shell. Do not report the matrix as passing until the student implementation exists and every applicable case has an observed result.

The checksum case uses `cksum`, a standard utility that reports a checksum and file size, to compare the same fixture before and after the exercise. The values depend on the fixture contents and platform, so compare the full before/after strings rather than expecting a particular number. `[[ "$before" == "$after" ]]` compares the captured strings literally in Bash. The marker case confirms the supplied shell metacharacter string was never executed. `bash -n FILE` parses the script without running it; `shellcheck FILE` checks likely shell mistakes.

## Troubleshooting

| Symptom | Likely cause | What to check |
|---|---|---|
| No readiness report for a valid-looking call | Argument validation rejected the call or the script exited early. | Check argument count, empty strings, exact stderr, and status before prerequisite logic. |
| A path with spaces is treated as multiple values | The path was expanded without quotes. | Quote it at every function call, test, and diagnostic. |
| A readable empty file is rejected | The script used a nonempty-file test such as `-s` instead of regular-file/readability checks. | Use the stated contract: readable regular file; empty content is allowed. |
| A later read fails after `-r` passed | Readability was tested at one moment; permissions or the file may change before a later operation. | Treat `-r` as a current-process test, not a guarantee of a future open/read; report the actual failure rather than assuming success. |
| A valid symlink fails | The implementation rejects all symlinks or tests the wrong path property. | `-f` and `-r` follow a valid link; a broken link still fails. |
| `printf` is rejected as unavailable | The implementation checks only external files. | `printf` is a Bash builtin; test `command -v` in the same Bash context. |
| A literal name such as `-p` does not produce an ordinary unavailable result | Quoting preserved the name as one argument, but `command` still parsed it as an option. | Use `command -v -- "$command_name"` and run each leading-hyphen matrix case. |
| The command-looking string appears to run | The script evaluated or invoked user input. | Remove `eval`, dynamic command execution, and unquoted command substitutions. Availability checks must only resolve a name. |
| Shell function or alias case differs | The names were not established in the script's Bash environment or alias expansion was not enabled. | Check `BASH_ENV`, confirm the resolver fixture is read, and inspect `command -v` behavior without invoking the name. |
| Status is 0 after a prerequisite failed | A later successful command replaced the earlier status. | Check directly in an `if`, or save and propagate the failure before reporting. |
| stdout includes diagnostics | A diagnostic was printed to stdout. | Send the diagnostic to stderr and capture each stream separately. |
| Unreadable test passes | The current identity (commonly root) can read despite mode bits. | Record the identity and treat the result as permission-dependent; do not alter system permissions. |
| Configuration checksum changes | The script wrote to the configuration file. | Remove all writes to the supplied path; restore the fixture only by recreating the private test directory. |
| Linux differs from workstation | Filesystem permissions or Bash/environment behavior differs. | Repeat the matrix on the assigned Linux lab and record both environments separately. |

## Reflection questions

1. Which function owns the decision that there are exactly two arguments?
2. How do you keep a configuration path with spaces intact across function calls?
3. Why does the command-validation function receive the command name as data rather than execute it?
4. What does `command -v -- "$command_name"` tell you, and what does it not prove?
5. Why does this contract include Bash builtins as available commands?
6. Under what circumstances can a function or alias be recognized by `command -v` in the script's process?
7. Why is the test matrix not allowed to use `eval` or run a command string?
8. How does your design preserve the original failure status while printing a report?
9. Why should validation diagnostics use stderr?
10. How does a valid symlink differ from a broken symlink under `-f`?
11. How can you establish that the exercise did not modify the configuration file?
12. Which cases might differ when the script runs as root, on macOS, or on Linux, and how will you report those differences?
13. What could go wrong if the report function reads a hidden global variable instead of receiving statuses as arguments?
14. How would you change your tests to detect a function that prints a diagnostic to stdout?

## Exercise Copilot learning prompts

Use Copilot to reason about your own design; do not ask it to generate the complete script.

1. “Ask me to write pseudocode for validating the two arguments, but do not write Bash code.”
2. “Quiz me on which function's `$1` is being used at each point in this call chain.”
3. “Help me predict the three report lines and stderr for a missing configuration file.”
4. “Explain what `command -v -- "$name"` checks without executing a name; ask me to predict the result for `printf` and `-p`.”
5. “Review my command availability test cases and point out any that accidentally execute a supplied name or omit `--`.”
6. “Help me reason about readable empty files and symlinks without writing the implementation.”
7. “Ask me to explain how my caller preserves status 1 after reporting NOT READY.”
8. “Review my stdout/stderr capture plan and ask how I will prove the config file stayed unchanged.”
9. “Inspect my validation matrix for missing edge cases, but do not write or rewrite the exercise script.”
10. “Give me debugging questions for a function failure that is hidden by a later successful `printf`.”

## Acceptance criteria

- [ ] The script is saved only at `03-exercises/session-02/maintenance_readiness_report.sh`.
- [ ] The script accepts exactly two arguments and rejects either empty argument.
- [ ] Functions have distinct responsibilities for arguments, configuration, command lookup, reporting, and diagnostics.
- [ ] Function arguments are passed explicitly and internal variables are local.
- [ ] The configuration check accepts readable regular files, including empty files and valid links, and rejects invalid paths.
- [ ] Command availability uses quoted `command -v -- "$command_name"` lookup and never invokes or evaluates the supplied name.
- [ ] stdout contains exactly the three specified report lines for valid arguments; stderr contains only required diagnostics.
- [ ] Status 0 means both prerequisites pass, status 1 means one or more prerequisites fail, and status 2 means invalid arguments.
- [ ] Failed function statuses are checked and propagated; invalid arguments skip prerequisite checks and the report.
- [ ] The configuration file remains unchanged, and the script does not use elevated privileges or perform maintenance.
- [ ] All applicable matrix rows include an observed result, with permission/platform-dependent cases identified.
- [ ] Bash syntax and ShellCheck pass; required Linux checks are actually run and recorded on the Linux lab.
- [ ] No complete solution was copied from lesson examples or generated by Copilot.

## Git submission checkpoint

Follow the workstation → personal fork → Linux lab workflow in [Lesson 11, Section 18](../README.md#18-git-checkpoint). Before staging, confirm your authorized student branch and personal `origin`; check for unrelated staged changes. Stage only `03-exercises/session-02/maintenance_readiness_report.sh`, inspect `git diff --cached --name-only`, `git diff --cached --check`, and the full staged diff, then commit and push only after review. On Linux, require a clean worktree, fetch, select the correct branch, and use `git pull --ff-only origin STUDENT_BRANCH`; stop if branch switching or the fast-forward pull fails. Run Bash syntax validation, ShellCheck, and the complete exercise matrix on Linux.
