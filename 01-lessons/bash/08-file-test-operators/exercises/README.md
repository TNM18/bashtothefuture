# Student Exercise: `backup_preflight_check.sh`

**Type:** Required independent practice for Lesson 08

**Submission path:** `03-exercises/session-01/backup_preflight_check.sh`

**Environment:** Develop on your personal workstation, push to your personal GitHub fork, then retrieve and validate on the assigned RHEL-compatible Linux lab.

**Safety:** The submitted script validates supplied paths only. It must not create or modify its input fixtures, create an archive, copy a backup, read or alter production data, or change accounts, services, permissions, or system configuration.

## Scenario

An infrastructure operations team needs a preflight validation script before a fictional backup operation. The team needs a separate result for every required path and policy check, plus a clear final readiness result. Your script reports readiness only; it never performs a backup.

## Business requirements

1. Report every validation independently, even when earlier checks fail.
2. Report `READY` only if all 13 required checks pass and all three supplied path strings comply with the trailing-slash policy below.
3. Give operators actionable messages that distinguish missing paths, wrong object types, access failures, and symbolic-link policy failures.
4. Do not create or modify any of the paths being checked.
5. Do not perform an actual backup, archive, deployment, maintenance operation, log review, or account/service/system change.

## Path input

Choose one supported beginner-friendly approach:

- Define editable path variables near the top of the script and change them between test runs; or
- Collect paths with `read` only if interactive input has already been covered in class.

Do not require positional parameters: they have not been covered yet. Quote every path expansion. An empty path must be reported as a failed prerequisite, not treated as a valid path.

## Technical requirements: 13 independent checks

Create `backup_preflight_check.sh` at the exact submission path. It must start with `#!/usr/bin/env bash`, include a short purpose comment, and report these checks separately:

### Nine primary path checks

1. The source path exists (`-e`).
2. The source path is a directory (`-d`).
3. The configuration path exists (`-e`).
4. The configuration path is a regular file (`-f`).
5. The configuration file is readable by the process running the script (`-r`).
6. The configuration file is nonempty (`-s`).
7. The destination path exists (`-e`).
8. The destination path is a directory (`-d`).
9. The destination directory is writable by the running process (`-w`).

### Three independent final-component symbolic-link checks

10. The supplied source path's final component is not a symbolic link (`! -L`).
11. The supplied configuration path's final component is not a symbolic link (`! -L`).
12. The supplied destination path's final component is not a symbolic link (`! -L`).

**Policy:** Reject symbolic links in the final component of each supplied path, including broken links. `-L` checks that final component; `-e`, `-f`, and `-d` can follow a link to its target.

Also reject any supplied source, configuration, or destination path that ends in `/`, except the exact path `/`. Report each trailing-slash policy failure, set readiness to `NOT READY`, and continue reporting all 13 required checks. Keep this path-format policy separate from the 13 checks; it does not replace a final-component `! -L` result.

A trailing slash asks the system to resolve the preceding component as a directory. For a symbolic link to a directory, this can cause the target to be followed before `-L` inspects the final component. Rejecting that input form helps make the final-component check meaningful, but the policy still does **not** reject symbolic links in parent path components and is not a comprehensive filesystem security boundary. The exact `/` string is exempt from the trailing-slash rejection; that exception does not by itself establish that a path is appropriate for a real operation.

### Destination search check

13. The destination directory is searchable/traversable by the running process (`-x`).

The destination needs both write and search access for the usual operation of creating a new file inside it. `-w` alone is not enough. This remains a preflight, not a guarantee: later filesystem or permission changes can still cause an operation to fail.

Continue after failures. One failed condition must not suppress any of the other 12 reports. Keep readiness false if any required check or any supplied-path format policy fails. Do not combine independent reports into one result.

## Hints

- Each `if` can report one condition. Use a readiness value to remember failures, then report the final result after all checks.
- Empty input fails existence and type checks. A separate `! -L` may pass for an empty string because the empty string is not a link; that does not make the path valid.
- `-f` and `-d` follow symbolic links to their targets. Keep each explicit `-L` policy test independent.
- A broken link fails `-e` but passes `-L`; include both results in the report.
- `-r`, `-w`, and `-x` depend on the effective user/group credentials and host access controls. Ordinary-user permission tests are required. Students must not use `sudo` or obtain elevated privileges. Cases 21, 23, and 25 are optional instructor-led privileged-user demonstrations.
- Check the supplied path text for the trailing-slash policy independently from the file tests. A path-format failure must not stop the remaining reports.
- Mode 500 is owner read/search without write. Mode 200 is owner write without read/search. Test these only on temporary directories.
- Use a separate fixture directory and never create fixtures in the submitted script.
- Do not use positional parameters. Use editable variable assignments or previously covered `read`.

## Separate test-fixture instructions

These commands are for preparing disposable test inputs outside the submitted script. Run them one at a time from Bash, stop if a command fails, and use only the generated temporary directory. Do not use `sudo` or obtain elevated privileges. First create and validate a temporary directory:

```bash
practice_dir=''
if ! practice_dir=$(mktemp -d) || [[ -z "$practice_dir" ]]; then
    printf '%s\n' 'ERROR: temporary directory creation failed or returned an empty path.' >&2
else
    original_practice_dir="$practice_dir"
    printf 'Practice fixtures: %s\n' "$practice_dir"
fi
```

Do not continue with fixture creation unless this check succeeds and prints a nonempty path.

| Syntax | What it does |
|---|---|
| `practice_dir=''` | Initializes the variable to an empty string so it cannot accidentally hold a stale path from an earlier attempt. |
| `if ...; then ... else ... fi` | Runs the `then` block when the condition is true and the `else` block when it is false; here, a true condition means setup failed. `fi` ends the conditional. |
| `! COMMAND` | Negates a command's exit status. Here, `! practice_dir=$(mktemp -d)` is true if the assignment command fails. |
| `$(COMMAND)` | Command substitution runs the command and places its standard output into the assignment. Here it captures the path printed by `mktemp`. |
| `mktemp -d` | `mktemp` creates a uniquely named temporary filesystem object; `-d` requests a directory instead of a file. The temporary directory isolates fictional fixtures from real system paths. |
| `||` | Logical OR; the empty-path test is also checked if `mktemp` succeeded. The failure branch runs if either command failure or an empty result is detected. |
| `[[ -z "$practice_dir" ]]` | Bash conditional expression that is true when the quoted string has zero length. |
| `printf ... >&2` | Prints a clear setup error to file descriptor 2, standard error. |
| `original_practice_dir="$practice_dir"` | Saves the exact path returned by `mktemp` so it can be compared before cleanup. |
| `printf 'Practice fixtures: %s\n' ...` | Prints the path for inspection; `%s` formats it as text and `\n` adds a newline. |

If creation fails or the path is empty, stop and do not run any fixture-creation command. The fixture commands below use `mkdir -p` to create directories, `printf` with `>` to write fictional text files, `touch` to create an empty file, `ln -s` to create symbolic links, and `chmod` to change permissions on these temporary fixtures only. The `>` operator redirects output into the named fixture file, replacing its contents if it already exists.

Create ordinary fixtures only after the checked setup succeeds:

```bash
mkdir -p "$practice_dir/source data" "$practice_dir/backup destination"
printf '%s\n' 'mode=fictional' > "$practice_dir/app settings.conf"
touch "$practice_dir/empty.conf"
printf '%s\n' 'restricted config' > "$practice_dir/unreadable.conf"
mkdir -p "$practice_dir/read-only-destination" "$practice_dir/no-search-destination"
mkdir -p "$practice_dir/inaccessible-parent/source"
```

Create symbolic-link fixtures:

```bash
ln -s "$practice_dir/source data" "$practice_dir/source-link"
ln -s "$practice_dir/not-present-source" "$practice_dir/source-broken-link"
ln -s "$practice_dir/backup destination" "$practice_dir/destination-link"
ln -s "$practice_dir/not-present-destination" "$practice_dir/destination-broken-link"
mkdir -p "$practice_dir/source-parent/source"
ln -s "$practice_dir/source-parent" "$practice_dir/source-parent-link"
ln -s "$practice_dir/app settings.conf" "$practice_dir/config-link"
```

The source, destination, and config links test supplied final components; the broken links test missing targets. For the parent-component case, use `source-parent-link/source`: the final component `source` is a directory, while a parent component is a symlink. The stated policy allows that parent link.

For controlled permission cases, use only these temporary fixtures:

```bash
chmod 000 "$practice_dir/unreadable.conf"
chmod 500 "$practice_dir/read-only-destination"
chmod 200 "$practice_dir/no-search-destination"
chmod 600 "$practice_dir/inaccessible-parent"
```

- `chmod 000` removes ordinary read/write/execute bits from the fictional config.
- `chmod 500` gives the directory owner read and search but no write permission.
- `chmod 200` gives the directory owner write but no read or search permission.
- `chmod 600` removes search permission from the temporary parent so its child path cannot normally be traversed.

Ordinary-user permission cases are mandatory. Students must not use `sudo` or obtain elevated privileges. Cases 21, 23, and 25 are optional instructor-led demonstrations; if an instructor does not conduct them, enter `Not applicable — instructor demonstration` in their observed-result cells. A privileged identity may pass access tests despite these mode bits, which is why those cases are not student requirements.

Before removing the fixtures, restore permissions so cleanup can traverse the test tree:

```bash
chmod 700 "$practice_dir/inaccessible-parent"
chmod 700 "$practice_dir/read-only-destination"
chmod 700 "$practice_dir/no-search-destination"
chmod 600 "$practice_dir/unreadable.conf"
```

Before cleanup, verify that the variable still matches the saved original path and that the path is still a directory. If this check fails, do not run `rm`; ask the instructor for help. If it succeeds, remove only the saved original path:

```bash
if [[ -z "$original_practice_dir" || "$practice_dir" != "$original_practice_dir" || ! -d "$practice_dir" ]]; then
    printf '%s\n' 'ERROR: temporary path verification failed; cleanup was not run.' >&2
else
    rm -rf -- "$original_practice_dir"
fi
```

The condition checks that the saved path is nonempty, the working variable still contains exactly that path, and it still names a directory (`-d`). `||` means any failed safety check prevents cleanup. `rm -rf -- "$original_practice_dir"` uses `rm` to remove the exact directory tree: `-r` removes contents recursively, `-f` avoids prompts for missing entries, and `--` ends option parsing so a path beginning with `-` is not treated as an option. Quoting keeps the path with spaces as one argument. Do not add a wildcard or substitute a guessed path. The submitted preflight script itself must not run this cleanup or create/modify any input fixtures.

## Validation matrix

Run all **30 cases** using only temporary fixtures. The 27 ordinary-user cases are required student tests; cases 21, 23, and 25 are optional instructor-led privileged-user demonstrations. If those demonstrations are not conducted, record `Not applicable — instructor demonstration` in their observed-result cells. Fill in **Observed result** with actual independent check messages and the final status. Unless a row says otherwise, all unmentioned paths are valid non-symlink fixtures and all other checks pass. The final result is deterministic except for rows explicitly marked identity-dependent.

| # | Test setup / condition | Expected checks and final readiness | Observed result |
|---:|---|---|---|
| 1 | All three paths are valid: source directory, readable nonempty regular config, writable/searchable destination; no final component is a link | All 13 pass; `READY`. | |
| 2 | Source path is absent | Source existence and directory checks fail; other checks still report; `NOT READY`. | |
| 3 | Source path names a regular file | Source exists passes, source-directory fails; `NOT READY`. | |
| 4 | Source is an existing empty directory | Source existence/type pass; empty content is not a requirement; with other valid fixtures, `READY`. | |
| 5 | Source input is an empty string | Source existence/type fail; source `! -L` can pass; all checks report; `NOT READY`. | |
| 6 | Configuration path is absent | Config existence/type/readability/nonempty fail as applicable; remaining checks report; `NOT READY`. | |
| 7 | Configuration path names a directory | Config exists passes, regular-file fails; do not treat it as a valid config; `NOT READY`. | |
| 8 | Configuration is an empty regular file | Exists/type/readability pass for ordinary owner; nonempty fails; `NOT READY`. | |
| 9 | Configuration is a readable, nonempty regular file | All config checks pass; with other valid fixtures, `READY`. | |
| 10 | Configuration filename contains spaces, such as `app settings.conf` | Quoted path remains one argument; with other valid fixtures, `READY`. | |
| 11 | Destination path is absent | Destination existence/type/write/search fail as applicable; `NOT READY`. | |
| 12 | Destination path names a regular file | Destination exists passes; directory check fails; `NOT READY`. | |
| 13 | Existing destination directory has ordinary write and search access | Destination existence/type/write/search pass; with other valid fixtures, `READY`. | |
| 14 | Destination directory name contains spaces | Quoted path remains one argument; if the directory is writable/searchable and other checks pass, `READY`. | |
| 15 | Configuration is a symlink to a valid readable, nonempty regular file | Target-based checks may pass; config final-link check fails; `NOT READY`. | |
| 16 | Source is a symlink to an existing directory | Target-based existence/type may pass; source final-link check fails; `NOT READY`. | |
| 17 | Destination is a symlink to an existing writable/searchable directory | Target-based checks may pass; destination final-link check fails; `NOT READY`. | |
| 18 | Source is a broken symbolic link | `-e`/`-d` fail, source `-L` passes so its `! -L` policy fails; `NOT READY`. | |
| 19 | Destination is a broken symbolic link | `-e`/`-d`/access tests fail as applicable, destination `-L` passes so its `! -L` policy fails; `NOT READY`. | |
| 20 | Config is mode 000 and the script runs as an ordinary owner | `-r` fails; `NOT READY`. | |
| 21 | **Optional instructor demonstration:** config is mode 000 and the script runs as root/privileged identity | If not demonstrated, record `Not applicable — instructor demonstration`. If demonstrated, identity-dependent: if `-r` passes and all other checks and path policies pass, `READY`; otherwise `NOT READY`. Students do not run this case. | |
| 22 | Destination is mode 500 and the script runs as an ordinary owner | `-w` fails, `-x` passes; `NOT READY`. | |
| 23 | **Optional instructor demonstration:** destination is mode 500 and the script runs as root/privileged identity | If not demonstrated, record `Not applicable — instructor demonstration`. If demonstrated, identity-dependent: if both access checks pass and all other checks and path policies pass, `READY`; otherwise `NOT READY`. Students do not run this case. | |
| 24 | Destination is mode 200: writable bit set but search bit absent; ordinary owner | `-w` may pass, `-x` fails; `NOT READY`. Verify actual `-w` result on the lab filesystem. | |
| 25 | **Optional instructor demonstration:** destination is mode 200 and script runs as root/privileged identity | If not demonstrated, record `Not applicable — instructor demonstration`. If demonstrated, identity-dependent: if `-x` passes and all other checks and path policies pass, `READY`; otherwise `NOT READY`. Students do not run this case. | |
| 26 | Source exists below a parent directory changed to mode 600; run as an ordinary user | Parent is not searchable, so child-path existence/type checks fail and readiness is `NOT READY`. Restore parent mode after the test. This ordinary-user test is required. | |
| 27 | Source exists below a symbolic-link parent, but the supplied final component is the real directory name | The final-component source `! -L` passes; parent links are outside this policy. With other valid fixtures, `READY`. | |
| 28 | Multiple failures together: source missing, config empty, destination a regular file | Report each applicable failure independently; final status `NOT READY`. | |
| 29 | Source is a valid directory supplied with a trailing slash, such as `"$practice_dir/source data/"` | Report the source trailing-slash policy failure and continue all 13 required checks. The directory tests may pass; final status is `NOT READY` because the supplied path violates policy. | |
| 30 | Destination is a symlink to an existing directory supplied with a trailing slash, such as `"$practice_dir/destination-link/"` | Report the destination trailing-slash policy failure and continue all 13 required checks. Target-based tests may pass, and the observed `! -L` result may be affected by trailing-slash resolution; record it. Final status is deterministically `NOT READY` because the supplied path violates policy. | |

Permission outcomes can vary with effective UID/GID, ACLs, filesystem, mount settings, and platform. Cases 21, 23, and 25 are optional instructor-led demonstrations; if omitted, record the exact not-applicable text shown above. Students must not use `sudo` or obtain elevated privileges. Required permission cases use an ordinary user; case 26 in particular must be run without elevated privileges. Case 24 requires an ordinary owner: even if its `-w` result varies, missing search access makes readiness `NOT READY`. For deterministic cases, the readiness result shown in the matrix is required. Cases 29 and 30 must be `NOT READY` because their supplied path strings violate the trailing-slash policy, regardless of the 13 file-check results.

## Troubleshooting

| Symptom | Likely cause | Safe next step |
|---|---|---|
| A path with spaces fails unexpectedly | Expansion was split or a path variable was assigned incorrectly. | Quote it and print it as `printf '<%s>\n' "$path"` while checking the fixture. |
| A symlink to a directory passes `-d` | `-d` follows the link. | Keep the corresponding final-component `! -L` check independent. |
| A broken link was reported only as missing | Only `-e` was checked. | Report `-L` separately; broken links fail `-e` but pass `-L`. |
| A parent symlink is accepted | The policy checks only the final component and supplied path format. | This is expected under this exercise's policy; do not claim parent links are rejected or that the policy is a complete security boundary. |
| A path ending in `/` is reported as a file-test failure only | The trailing-slash input policy was not reported independently. | Report the policy failure, set readiness to `NOT READY`, and continue all 13 required checks. |
| An empty path passes the link-policy test | Empty text is not itself a symlink. | The existence/type checks must still fail; readiness remains `NOT READY`. |
| Mode 000 still passes `-r` | The process may be root/privileged or host policy differs. | Record the actual identity and output; do not change system permissions. |
| Mode 500 or 200 gives unexpected access output | Effective credentials and filesystem rules affect `-w`/`-x`. | Record each result separately; test only on the prepared temporary fixture. |
| Child path appears absent while it exists | A parent directory is not searchable by the current process. | Restore the fixture parent to mode 700, verify the child, then restore the restrictive mode for a controlled retest. |
| A writable destination cannot create a file | Search permission or another filesystem control is missing. | Require both `-w` and `-x`, then check the future operation's real status. This exercise must not perform that operation. |
| Later results are missing after one failure | Script exits early or combines independent tests. | Report all 13 conditions separately and update readiness without stopping the report. |
| Cleanup fails after a permission test | A restricted parent/directory mode was not restored. | Restore mode 700 on the temporary parent/destination before removing the exact verified practice directory. |

## Reflection questions

1. Why should each of the 13 checks be reported independently?
2. Why can a path pass `-e` but fail `-f` or `-d`?
3. Why do `-f` and `-d` not enforce the final-component link policy?
4. Why does a broken link fail `-e` but pass `-L`?
5. What does the link policy not say about parent path components?
6. Why can a trailing slash change how a symbolic link is tested?
7. Why must configuration readability and nonempty size be separate checks?
8. Why is destination search (`-x`) required in addition to destination write (`-w`)?
9. Why could root and an ordinary user report different access results?
10. Why can a successful preflight still be followed by an operation failure?
11. How does quoting protect a filename containing spaces?
12. How should the script behave when several checks fail simultaneously?
13. Which result messages would help an operator remediate a failed preflight?

## Copilot learning prompts

Do your own implementation and testing. Ask Copilot to help you reason, not to produce the complete exercise script.

1. “Quiz me on all 13 checks and ask what each proves without writing Bash for me.”
2. “Explain how `-e`, `-f`, `-d`, and `-L` differ for working and broken links; ask me to predict results.”
3. “Review my own check order and ask whether all 13 results remain independent after a failure.”
4. “Help me add a test case for a path containing spaces without generating the exercise script.”
5. “Explain why checking the final component with `-L` does not reject symlinks in parent components.”
6. “Help me reason about mode 000, mode 500, and mode 200 under my current identity.”
7. “Review my readiness rule against the matrix and identify cases I should test, without supplying a solution.”

## Git submission workflow

Use the approved **Personal workstation → Personal GitHub fork → Linux lab** workflow. Work on your assigned student branch. Do not push to the instructor repository.

### Personal workstation: verify branch and fork

```bash
git branch --show-current
git remote -v
git status --short
```

`git branch --show-current` prints the local branch. `git remote -v` shows fetch and push URLs; confirm `origin` points to your personal fork. `git status --short` lists changes. **Stop** if branch verification fails, the checked-out branch is not your assigned branch, `origin` is not your personal fork, or unexpected changes are present.

### Selective staging and review

```bash
git add -- 03-exercises/session-01/backup_preflight_check.sh
git diff --cached --name-only
git diff --cached --stat
git diff --cached --check
git diff --cached -- 03-exercises/session-01/backup_preflight_check.sh
```

`git add -- PATH` stages only the named exercise; `--` ends option parsing. `git diff --cached --name-only` verifies every staged filename; stop if anything unrelated is listed. `git diff --cached --stat` summarizes the staged change. `git diff --cached --check` checks staged whitespace. `git diff --cached -- PATH` reviews the staged script. Do not stage other files with this exercise.

### Commit, push, and verify the GitHub branch

```bash
git commit -m "Add backup preflight check exercise"
git push -u origin STUDENT_BRANCH
git fetch origin
```

`git commit -m "message"` creates a local commit. `git push -u origin STUDENT_BRANCH` pushes it to your personal fork and configures upstream tracking. `git fetch origin` retrieves remote references without changing your worktree. On GitHub, open the personal fork, select `STUDENT_BRANCH` in the branch selector, and verify the exercise filename and commit.

### Linux lab: verify remote and worktree

```bash
git remote -v
git status --porcelain
git fetch origin
```

`git status --porcelain` has no output for a clean worktree. **Stop** if `origin` is not your personal fork, the worktree is not clean, or `git fetch origin` fails. Do not continue with a stale or unexpected remote branch.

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

Do not run both branch-switch procedures. `git switch --track` creates a local branch tracking the fetched remote branch; `git switch` selects the existing local branch. The required `git pull --ff-only origin STUDENT_BRANCH` updates only when Git can fast-forward it and refuses divergent history. **Stop if the pull fails**; do not merge or reset as a workaround. Resolve the cause with the instructor, then verify the branch and clean worktree before retrying. `git log -1 --oneline` verifies the latest commit.

### Validate on Linux

On the Linux lab, run `bash -n` and ShellCheck on the exercise, execute all 27 required student cases, and fill in their observed-result cells. Cases 21, 23, and 25 are optional instructor-led demonstrations; if omitted, enter `Not applicable — instructor demonstration`. Report actual Linux results only after running the checks there. Permission behavior on macOS is not a substitute for Linux validation.

## Acceptance criteria

- [ ] The script is saved at `03-exercises/session-01/backup_preflight_check.sh`.
- [ ] It uses the required Bash shebang and a purpose comment.
- [ ] It independently reports all nine primary checks, all three final-component symbolic-link checks, and destination search.
- [ ] It continues after failures and reports all 13 required checks independently; readiness requires all 13 to pass and no supplied path to violate the trailing-slash policy.
- [ ] It reports a trailing-slash policy failure separately, marks the preflight `NOT READY`, and still reports all 13 checks.
- [ ] The symbolic-link policy is limited accurately to the final component of each supplied path; parent-component symlinks remain outside its scope.
- [ ] Students complete all 27 required ordinary-user matrix cases without `sudo` or elevated privileges; the three privileged-user cases are optional instructor-led demonstrations.
- [ ] Paths can be supplied through editable variables or previously covered interactive input; positional parameters are not required.
- [ ] The submitted script never creates/modifies input fixtures or performs a backup.
- [ ] The 30-case matrix has observed results for all 27 required student cases; cases 21, 23, and 25 are either instructor-demonstrated or recorded as `Not applicable — instructor demonstration`.
- [ ] The two trailing-slash cases are `NOT READY` even when their independent file-test outcomes pass.
- [ ] The exercise contains 13 reflection questions and seven Copilot learning prompts.
- [ ] `bash -n`, ShellCheck, and the complete functional matrix pass on the Linux lab.
