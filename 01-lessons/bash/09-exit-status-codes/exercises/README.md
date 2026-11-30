# Student Exercise: `service_preflight_status.sh`

**Type:** Required independent practice for Lesson 09

**Submission path:** `03-exercises/session-01/service_preflight_status.sh`

**Environment:** Personal workstation → Personal GitHub fork → assigned RHEL-compatible Linux lab.

## Scenario

An infrastructure operations team needs a script that checks prerequisites before a fictional service maintenance operation. The script must report command availability, configuration-file state, and whether a required setting can be found. It reports readiness only: it must never restart, stop, configure, or otherwise modify a service.

## Business requirements

1. Report each prerequisite independently, even if an earlier check fails.
2. Report `READY` only when `grep` resolves, the configuration checks pass, and the required setting is found.
3. Distinguish a search match, a normal no-match result, and a search error.
4. Choose a documented final exit status after all applicable checks have been reported.
5. Do not modify the configuration fixtures or perform service maintenance.

## Exercise-specific final status contract

These are conventions defined for **this exercise only**; they are not universal Linux meanings:

| Final status | Exercise meaning |
|---:|---|
| `0` | All prerequisites passed and the required fictional setting was found. |
| `1` | One or more prerequisites failed, including unavailable `grep`, a missing file at a supplied path, an unreadable or empty config, a no-match result, or a search error. |
| `2` | A required input value is missing or invalid before its prerequisite can be checked, such as an empty configuration-path value, a configuration path exactly equal to `-`, or an empty setting-pattern value. |

Use this priority: an invalid or missing required input produces final status 2; otherwise any failed prerequisite produces 1; only a completely successful preflight produces 0. For this exercise, status 2 covers an empty configuration-path value, a configuration path exactly equal to `-`, or an empty setting-pattern value. A different nonempty configuration path that points to a missing file is a failed prerequisite and therefore produces final status 1. A nonempty but malformed grep pattern is a search error and maps to final status 1. An unavailable `grep` is a prerequisite failure and maps to final status 1.

**Important:** `grep` commonly returns 2 for a search error, but this exercise maps a search error to final status 1. Final status 2 is reserved for invalid or missing input values and takes priority when another prerequisite also fails. Do not blindly use `grep`'s error status as the exercise's final status.

## Input and scope

- Choose editable variables near the top of the script, or previously covered interactive input.
- Do not require positional parameters, functions, loops, `getopts`, or advanced error-handling features.
- Use a descriptive variable for the configuration path and required setting pattern. The required search command is always `grep`; check it with `command -v grep`. Do not let students supply an arbitrary command name or execute a command name supplied as input. Require the complete line `maintenance_window=approved`.
- Treat an empty configuration-path value or setting-pattern value as invalid/missing input.
- Reject a configuration-path value consisting of exactly `-` as invalid input; do not test it as a filesystem path or pass it to grep.
- The required setting is one complete line exactly equal to `maintenance_window=approved`; a comment, surrounding whitespace, or a longer near-match does not count.
- For a grep basic-regular-expression pattern, use the start/end anchors in `^maintenance_window=approved$`.
- Do not create, truncate, or change fixtures from the submitted script. Fixture preparation is a separate manual activity below.
- A symbolic link that resolves to a regular file is permitted and is checked/searched through its target. A broken link is handled as a controlled missing path.

## Technical requirements

Your script must:

1. Start with `#!/usr/bin/env bash` and a brief purpose comment.
2. Check whether `grep` can be resolved with `command -v grep`; the check is tied to `grep`, not an editable command-name variable.
3. Independently report whether the supplied path exists (`-e`), except that the exact invalid input `-` skips path-based checks.
4. Independently report whether it is a regular file (`-f`), except that the exact invalid input `-` skips path-based checks.
5. Independently report whether it is readable by the running process (`-r`), except that the exact invalid input `-` skips path-based checks.
6. Independently report whether it is nonempty (`-s`), except that the exact invalid input `-` skips path-based checks.
7. Reject a configuration path exactly equal to `-` as invalid input, set final status 2, and skip filesystem checks and the grep search for that path.
8. Search for the required setting with `grep -q -e "$required_pattern" -- "$configuration_path"` when the search policy permits it.
9. Capture each relevant command status immediately, before `printf` or another command can overwrite `$?`.
10. Distinguish a search match (grep status 0), no match (grep status 1), and search error (grep status greater than 1).
11. Continue reporting independent checks after a failure. If a check or search is skipped, state why.
12. Report the final readiness result and return the exercise-specific status 0, 1, or 2 defined above. Never perform service maintenance or modify any fixture.

The file tests are covered in [Lesson 08](../../08-file-test-operators/README.md). Use one conditional per check so a failure in one result does not hide another. When a command's original nonzero status is needed, do not negate it and then read `$?`; capture it directly or save it in the `else` branch before running another command.

### Search policy

For paths other than the exact invalid input `-`, report all required file checks independently, whether or not a search can run. An empty path remains a missing required input; report its applicable failed file checks and skip the grep search. If the path is exactly `-`, report invalid input and status 2, and mark all path-based checks as skipped rather than treating `-` as a filesystem path. Skip searching when the required setting or configuration-path input is empty, the configuration path is exactly `-`, `grep` is unavailable, or the supplied path resolves to an existing object that is not a regular file. Never search a directory, named pipe, socket, or device file. A symbolic link resolving to a regular file is allowed. To demonstrate grep errors, permit controlled searches of a missing-file path and an unreadable regular-file fixture; a fixture known to be a regular file behind a deliberately restricted parent may also be searched for the permission-error case. These are deliberate validation exceptions, not a reason to search arbitrary object types. A file test is only a point-in-time check and does not guarantee a later search or other operation will succeed.

Use the required invocation exactly as shown:

```bash
grep -q -e "$required_pattern" -- "$configuration_path"
```

`-q` suppresses matching lines while preserving grep's status. `-e` tells grep that the next argument is the pattern, including when a pattern begins with a hyphen. `--` ends option parsing, but it does not change grep's special meaning for a file operand of exactly `-`: grep reads standard input for that operand. Passing `-` could therefore make the script wait for terminal input instead of reading a configuration file. This exercise requires a configuration file path, so reject exactly `-` as invalid input, return status 2, and skip the search. Quotes keep a pattern or path containing spaces together as one argument. Capture `$?` immediately after the search command. Do not execute arbitrary command names supplied by a student; the only search command is `grep`.

## Hints

- `command -v grep` returns status 0 when the current shell resolves `grep` and nonzero when it does not. If grep is unavailable, report the prerequisite failure and skip searching; an available command with another name does not satisfy this requirement.
- Check the configuration path conditions separately: existence, regular-file type, readability, and nonempty size. A later successful status message must not replace a failed result in your final readiness decision.
- Use a grep pattern with `^` and `$` anchors around the required setting so only a complete matching line passes. These anchors mean start-of-line and end-of-line in grep's basic regular expressions.
- `grep -q` does not print matching lines. Its status communicates match, no match, or error.
- A path variable containing spaces must be quoted.
- Use a readiness/final-status variable. Start from the success convention and change it when a failure is found; handle the status-2 input case according to the priority rule above.
- If `grep` is unavailable or the setting input is empty, report that searching was skipped. Skip an empty path, a path exactly equal to `-`, and an existing non-regular target; never send directories, pipes, sockets, or device files to grep. The missing-file and unreadable-regular-file cases are controlled error demonstrations only.
- Do not copy a complete solution from an example. Build each check, predict its result, then test it.

## Safe fixture preparation

Prepare all fictional test files outside the submitted script, in one private temporary directory. Run this setup in a Bash shell and do not continue if it fails. Do not use `sudo` or obtain elevated privileges:

```bash
practice_dir=''
original_practice_dir=''
if ! practice_dir=$(mktemp -d) || [[ -z "$practice_dir" ]]; then
    printf '%s\n' 'ERROR: temporary directory creation failed or returned an empty path.' >&2
else
    original_practice_dir="$practice_dir"
    printf 'Practice fixtures: %s\n' "$practice_dir"
fi
```

`mktemp` creates a uniquely named temporary filesystem object; `-d` asks it to create a directory. Command substitution `$(...)` captures the returned path in `practice_dir`; `original_practice_dir=''` initializes the variable that will record it. The `if ! COMMAND` condition detects a failed creation; `|| [[ -z ... ]]` also detects a successful command that returned an empty path. `-z` tests whether a string is empty. The `printf ... >&2` sends the setup error to standard error. On success, the `else` branch saves the exact returned path. A nonempty check verifies only that the saved path has a value; it does not prove that the path still exists or names a directory. If this check fails or prints no path, stop immediately; do not continue with any fixture creation.

After successful setup, run the following fixture-creation chain. `&&` runs each next command only if the previous one succeeded; if any command fails, the `else` branch reports the failure and you must stop fixture preparation. Run the permission-restriction commands below only after the entire fixture chain succeeds. If fixture creation fails, no restrictive permissions have been applied yet: verify the recorded path and intended directory, skip permission restoration, then use the guarded removal step below. `if` evaluates the whole chain, `then` marks the successful path, and `else` handles a nonzero result:

```bash
if mkdir "$practice_dir/restricted-parent" &&
    printf '%s\n' 'owner=fictional-operations' 'maintenance_window=approved' 'timezone=UTC' > "$practice_dir/ready.conf" &&
    printf '%s\n' 'maintenance_window=pending' > "$practice_dir/no-match.conf" &&
    printf '%s\n' 'maintenance_window=approved' > "$practice_dir/spaced name.conf" &&
    printf '%s' 'maintenance_window=approved' > "$practice_dir/no-final-newline.conf" &&
    printf '%s\n' 'maintenance_window=approved' 'maintenance_window=approved' > "$practice_dir/multiple-matches.conf" &&
    printf '%s\n' '# maintenance_window=approved' > "$practice_dir/comment-only.conf" &&
    printf '%s\n' 'maintenance_window=approved-extra' > "$practice_dir/near-match.conf" &&
    printf '%s\n' ' maintenance_window=approved ' > "$practice_dir/space-around-setting.conf" &&
    touch "$practice_dir/empty.conf" &&
    mkdir "$practice_dir/config-directory" &&
    printf '%s\n' 'maintenance_window=approved' > "$practice_dir/unreadable.conf" &&
    printf '%s\n' 'maintenance_window=approved' > "$practice_dir/restricted-parent/hidden.conf" &&
    ln -s "$practice_dir/ready.conf" "$practice_dir/config-link" &&
    ln -s "$practice_dir/not-present.conf" "$practice_dir/broken-config-link" &&
    mkfifo "$practice_dir/config-pipe"; then
    printf 'Fictional fixtures created under: %s\n' "$practice_dir"
else
    printf '%s\n' 'ERROR: fixture creation failed; stop and do not continue testing.' >&2
fi
```

`printf` writes fictional text; `>` redirects its output to the named fixture, replacing that fixture's contents. The `'%s'` format in the no-final-newline case prints the text without adding a newline; `'%s\n'` prints a newline. `touch` creates a zero-byte regular file. `mkdir` creates a directory. `ln -s TARGET LINK` makes a symbolic link; it does not copy the target. `mkfifo` creates a named pipe for testing and must never be passed to grep. All fixture paths are inside the temporary directory. The deliberately missing paths (`not-present.conf` and the matrix's missing config path) are not created.

For the unreadable-file and inaccessible-parent cases, check the result of each permission change and use these modes **only** on the named fixtures:

```bash
if chmod 000 "$practice_dir/unreadable.conf" && chmod 600 "$practice_dir/restricted-parent"; then
    printf '%s\n' 'Restricted fixture permissions are ready.'
else
    printf '%s\n' 'ERROR: a fixture permission change failed; stop testing and follow the guarded cleanup steps.' >&2
fi
```

`chmod 000` removes ordinary read/write/execute bits from the regular file. `chmod 600` gives the directory owner read and write bits but no search/execute permission, so its child path normally cannot be traversed. `chmod 700` on a directory gives its owner read/write/search permission; on a regular file it gives the owner read/write/execute permission. Access-test results depend on the running identity and host controls. Students must not use `sudo` or obtain elevated privileges. If you are already running as a privileged identity, record that fact and do not assume the restrictive mode will cause a failure.

Before restoring permissions, verify that the recorded path is nonempty, the working variable still matches the recorded path, and the recorded path currently names a directory. The recorded path is the output saved directly from the successful `mktemp -d` call; only that practice directory is the intended target. Do not restore permissions if any check fails:

```bash
if [[ -z "$original_practice_dir" ||
    "$practice_dir" != "$original_practice_dir" ||
    ! -d "$original_practice_dir" ]]; then
    printf '%s\n' 'ERROR: original temporary path verification failed; do not restore permissions or remove fixtures.' >&2
else
    if chmod 700 "$practice_dir/restricted-parent" &&
        chmod 600 "$practice_dir/unreadable.conf"; then
        printf '%s\n' 'Restricted fixture permissions restored.'
    else
        printf '%s\n' 'ERROR: permission restoration failed; do not remove fixtures; ask the instructor for help.' >&2
    fi
fi
```

The checks serve different purposes: `-z` rejects an empty saved path; `"$practice_dir" != "$original_practice_dir"` detects if the working path string no longer matches the recorded path; and `-d "$original_practice_dir"` checks that a directory currently exists at that path. The path's intended origin comes from saving `mktemp -d` output, not from `-d` alone. `-ef` compares two path operands and is true when they refer to the same filesystem object (device and inode). It is useful when comparing two different pathnames, but using the same recorded path twice does not independently verify identity. This cleanup only needs the recorded path, string match, and directory check, so it does not use `-ef`.

Before removing fixtures, repeat the same recorded-path, string-match, and directory checks. Only if they pass and permission restoration succeeded, remove the recorded practice directory and check the command's result:

```bash
if [[ -z "$original_practice_dir" ||
    "$practice_dir" != "$original_practice_dir" ||
    ! -d "$original_practice_dir" ]]; then
    printf '%s\n' 'ERROR: original temporary path verification failed; cleanup was not run.' >&2
else
    if rm -rf -- "$original_practice_dir"; then
        printf '%s\n' 'Temporary fixtures removed.'
    else
        printf '%s\n' 'ERROR: temporary fixture cleanup failed.' >&2
    fi
fi
```

`rm -rf -- "$original_practice_dir"` removes only the directory whose path was recorded from `mktemp -d`: `-r` removes its contents recursively, `-f` avoids prompting for absent entries, and `--` ends option parsing. The quotes keep a path with spaces as one argument. Do not add a wildcard or substitute a guessed path. If path verification, permission restoration, or cleanup fails, stop and ask the instructor for help. The submitted exercise script must not run these fixture-creation or cleanup commands.

## Validation matrix

Run all cases with temporary fixtures. Fill in the **Observed result** column with the actual independent reports, whether search ran or was skipped, the grep outcome where applicable, and the final status. Unless a row says otherwise, assume `grep` is available, both required input values are nonempty, the configuration path is a valid nonempty path, and all unmentioned conditions pass. Fixture names refer to the files created in the setup section; the missing path is intentionally not created.

| # | Test setup / condition | Expected checks and final status | Observed result |
|---:|---|---|---|
| 1 | Readable, nonempty regular `ready.conf` contains `maintenance_window=approved`; grep resolves | All checks pass; grep status 0; `READY`, final status 0. | |
| 2 | `ready.conf` has unrelated lines before and after the required setting | Search finds the complete line; all checks pass; status 0. | |
| 3 | `spaced name.conf` contains the required setting | Quoted path stays one argument; checks pass; grep status 0; final status 0. | |
| 4 | `no-match.conf` contains `maintenance_window=pending` instead | File checks pass; grep status 1 (no match); `NOT READY`, final status 1. | |
| 5 | `empty.conf` is an empty regular file | Existence/type/readability pass; `-s` fails; the permitted search returns status 1 (no match); final status 1. | |
| 6 | Nonempty configuration-path value names an uncreated path such as `$practice_dir/missing.conf` | Existence/type/access/size fail as applicable; controlled search is allowed and grep reports an error (>1); final status 1. | |
| 7 | Configuration-path variable is empty | Report invalid input; report applicable independent checks; skip search because path input is empty; final status 2. | |
| 8 | Required-pattern variable is empty; config is otherwise valid | Report invalid input; file checks run; skip search; final status 2. | |
| 9 | Controlled `PATH` resolves `bash` but not grep | `command -v grep` fails; do not substitute or execute another command; report search skipped; final status 1. Use the safe setup below. | |
| 10 | Configuration path names `config-directory` | Existence may pass; regular-file check fails; search is skipped because the existing object is a directory; final status 1. | |
| 11 | `unreadable.conf` is mode 000; run as the ordinary owner | Readability normally fails; controlled search is allowed and normally errors; final status 1. Before restoring permissions, verify the recorded path and intended directory, then use the guarded restoration steps. | |
| 12 | `ready.conf` is mode 600 and the script runs as its ordinary owner | Readability passes; with all other conditions passing, grep status 0 and final status 0. | |
| 13 | `config-link` points to the valid `ready.conf` | The symlink resolves to a regular file; file tests and grep follow the target; final status 0. | |
| 14 | `broken-config-link` points to an uncreated target | Path checks fail; this controlled missing-path search reports a grep error; final status 1. | |
| 15 | `no-final-newline.conf` contains the required setting without a final newline | `grep -q` finds the line; all checks pass; final status 0. | |
| 16 | `multiple-matches.conf` contains the required setting twice | Search succeeds; repeated matches do not create a failure; final status 0. | |
| 17 | Grep is unavailable and the config path names an uncreated file | Report grep and file-check failures independently; skip search because grep is unavailable; final status 1. | |
| 18 | Required-pattern variable is empty and the configuration path names an uncreated file | Report invalid input and file failures; status-2 input rule takes priority; skip search; final status 2. | |
| 19 | Valid, readable `no-match.conf` has no required setting | Search status 1 means no match, not a grep execution error; final status 1. | |
| 20 | `restricted-parent/hidden.conf` is beneath the mode-600 directory; run as an ordinary user | Parent traversal normally fails; report file checks and controlled search error; final status 1. Before restoring the parent mode, verify the recorded path and intended directory, then use the guarded restoration steps. | |
| 21 | Temporarily use invalid grep pattern `[` with a valid regular-file fixture | Grep reports a search error (>1); final status 1. Restore the required pattern after testing. | |
| 22 | `comment-only.conf` contains the setting text only in a comment | Anchored complete-line search returns no match (status 1); final status 1. | |
| 23 | Grep is unavailable and `empty.conf` also fails the nonempty check | Report both independent failures; skip search because grep is unavailable; final status 1. | |
| 24 | Both configuration-path and required-pattern values are empty | Report both invalid inputs and other applicable results; skip search; final status 2. | |
| 25 | Required-pattern variable is empty and `empty.conf` also fails `-s` | Report invalid input and the empty-file prerequisite failure; skip search; status 2 takes priority. | |
| 26 | `space-around-setting.conf` has leading and trailing spaces around the setting | The anchored pattern does not match; grep status 1; final status 1. | |
| 27 | `near-match.conf` has `maintenance_window=approved-extra` | Additional characters mean the complete-line pattern does not match; grep status 1; final status 1. | |
| 28 | Configuration path names the `config-pipe` named pipe | Existence may pass; regular-file check fails; skip search (never read a FIFO); final status 1. | |
| 29 | Configuration-path value is exactly `-` | Report invalid input; do not run filesystem tests or the grep search; do not read terminal input; final status 2. | |

For case 9, create a temporary command directory inside `practice_dir` with only a symlink named `bash`, then invoke the student script with that directory as its temporary `PATH`:

```bash
test_bin="$practice_dir/no-grep-bin"
exercise_script='03-exercises/session-01/service_preflight_status.sh'
if mkdir "$test_bin" && ln -s "$BASH" "$test_bin/bash"; then
    PATH="$test_bin" "$BASH" "$exercise_script"
    observed_status=$?
    printf 'Observed final status with grep unavailable: %s\n' "$observed_status"
else
    printf '%s\n' 'ERROR: controlled PATH fixture setup failed; stop this test.' >&2
fi
```

`mkdir` creates the temporary command directory, and `ln -s TARGET LINK` makes the `bash` symlink. The assignment `PATH="$test_bin" COMMAND` sets `PATH` only for that one command; the absolute `$BASH` path starts the shell even though the test PATH is restricted. Bash remains resolvable inside the child, while `grep` is absent from that PATH. The script must check specifically for `grep`, skip searching, and report status 1. The fixture is inside the existing temporary directory and is removed by its guarded cleanup.

Cases 11, 12, and 20 depend on effective UID/GID, ACLs, filesystem, and host policy. Ordinary-user permission tests are required; do not use `sudo` or obtain elevated privileges. If you are already running as a privileged identity, record that fact and the observed result; privilege may make a mode-000 file readable or permit traversal. Discuss any difference with the instructor. Case 20 is expected to fail for an ordinary user. All other final statuses are deterministic under the stated setup.

## Troubleshooting

| Symptom | Likely cause | Safe diagnostic step |
|---|---|---|
| Final status is 0 even though an earlier check failed | A later successful message command overwrote `$?`, or the final-status variable was not updated. | Capture each status immediately and review the final readiness rule. |
| A config path containing spaces fails | The expansion was not quoted or the path variable is wrong. | Print it with `printf '<%s>\n' "$configuration_path"` and quote it in each check. |
| `grep` status 1 is reported as an error | No-match and search-error results were combined. | Treat 1 as no match; treat values greater than 1 as search errors. |
| `grep` returns 2 for an exercise case | The path may be missing, a controlled unreadable regular file, or the invocation may be invalid. | Inspect the actual diagnostic and path; ensure a directory or other existing non-regular object was skipped; map the search failure to exercise final status 1. |
| Search results are missing when grep is unavailable | The script attempted to invoke an unavailable command or exited early. | Report the grep failure and search as skipped; keep reporting other independent checks. |
| The empty configuration path reports status 1 instead of 2 | Missing-input handling was not given priority. | Distinguish an empty path value (status 2) from a nonempty value naming a missing file (status 1). |
| The script waits for terminal input when the path is `-` | Grep interpreted `-` as standard input because the input policy did not reject it. | Reject this exact path as invalid, skip filesystem checks and the grep search, and return exercise status 2. |
| Mode 000 still passes readability | The process may be privileged or host policy differs. | Record the actual identity and result; do not use `sudo` or change system files. |
| Later checks do not appear after one failure | The script exits too early or groups independent tests. | Report each check separately and determine the final status after all applicable checks. |
| Temporary cleanup cannot traverse the fixtures | A restrictive permission was not restored, or cleanup began before the target was verified. | First confirm the recorded path is nonempty, still matches the working path, and names the intended practice directory with `-d`. Then restore permissions on restricted fixtures, repeat the path checks, remove only the recorded directory, and check the removal status. |

## Reflection questions

1. Why should command output and exit status be treated as separate information?
2. Why must `$?` be captured immediately?
3. How can `printf` make `$?` differ from an earlier failed command?
4. Why is grep status 1 different from a grep search error?
5. Why does this exercise map grep errors to final status 1 even when grep commonly returns 2?
6. How does `if COMMAND` determine which branch runs?
7. What changes when a condition is written as `if ! COMMAND`?
8. Why is a nonempty but nonexistent configuration path status 1, while an empty path value is status 2 in this exercise?
9. Why should command availability be checked before trying to search?
10. Why do the file checks remain separate rather than one combined message?
11. Why does a valid symlink to a regular config pass this exercise's file checks?
12. How would a command missing from `PATH` affect the maintenance readiness report?
13. Why must a failed prerequisite prevent the fictional maintenance operation?

## Copilot learning prompts

Use Copilot to check your reasoning and test design, not to produce the complete script.

1. “Ask me to predict the exit status after each command in a short sequence; explain only after I answer.”
2. “Quiz me on grep match, no-match, and error statuses using fictional config content.”
3. “Review my explanation of why the exercise maps grep errors to final status 1.”
4. “Help me find gaps in my test matrix without writing Bash for the exercise.”
5. “Ask me how an empty path and a nonempty missing-file path should differ under my documented status contract.”
6. “Review my own status-capture order and point out where a later command might overwrite `$?`.”
7. “Help me troubleshoot a failing validation case by asking for the status and observed output; do not generate the full solution.”

## Git submission workflow

Use the approved **Personal workstation → Personal GitHub fork → Linux lab** workflow. Work on your assigned student branch and do not push to the instructor repository.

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

`git add -- PATH` stages only the named file; `--` ends option parsing. `git diff --cached --name-only` verifies staged filenames; stop if an unrelated path appears. `git diff --cached --stat` summarizes the staged change. `git diff --cached --check` checks staged whitespace; **stop if this check fails**, correct the script, stage it again, and rerun the check. `git diff --cached -- PATH` reviews the staged script. Do not stage other files with this exercise.

### Commit, push, and verify on GitHub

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

Do not run both branch-switch procedures. `git switch --track` creates a local branch tracking the fetched remote branch; `git switch` selects the existing local branch. **Stop immediately if branch switching fails or `git branch --show-current` does not show your assigned branch.** After switching, inspect `git status --porcelain`; **stop if the worktree is not clean before pulling**. `git pull --ff-only origin STUDENT_BRANCH` updates only if Git can fast-forward and refuses divergent history. **Stop if the fast-forward-only pull fails**; do not merge or reset as a workaround. Resolve the cause with the instructor, then verify the branch and clean worktree before retrying. `git log -1 --oneline` verifies the latest commit.

### Validate on Linux

Run `bash -n`, ShellCheck, and the complete 29-case matrix on the Linux lab. Record the observed results and executing identity. A macOS run is not Linux validation.

## Acceptance criteria

- [ ] The exercise script is saved at `03-exercises/session-01/service_preflight_status.sh`.
- [ ] It uses the Bash shebang and a purpose comment.
- [ ] It checks command availability and independently reports config existence, regular-file type, readability, and nonempty size.
- [ ] It distinguishes grep match, no match, and search error and captures statuses before another command runs.
- [ ] It reports each applicable validation independently and does not perform maintenance or modify fixtures.
- [ ] Final statuses follow the documented exercise contract: 0 all passed, 1 prerequisite failure, and 2 invalid/missing input, including a configuration path exactly equal to `-`.
- [ ] The 29-case matrix has expected outcomes and an observed-result column; test results are recorded for all cases, including exact `-` path rejection.
- [ ] The script uses no required positional parameters, functions, loops, or advanced error handling.
- [ ] `bash -n`, ShellCheck, and functional cases are run on the Linux lab before claiming Linux validation.
- [ ] The exercise includes the Git workflow, troubleshooting guidance, reflection questions, and seven Copilot learning prompts.
