# Lesson 12: Root Privileges and UID Validation

**Session:** 2 — Building Smarter Bash Scripts
**Required lesson exercise:** Design `admin_privilege_preflight.sh` using [`exercises/README.md`](exercises/README.md). Submit it to `03-exercises/session-02/admin_privilege_preflight.sh`. This supporting exercise does not replace Session 2's required `process_args.sh`.
**Suggested live classroom focus:** 15 minutes. Complete the other examples and the exercise as required independent practice.
**Environment:** Bash on the assigned RHEL-compatible Linux lab or a personal workstation with Bash. Identity values vary by machine, account database, and launch context. Privileged demonstrations are optional, authorized-lab-only, and limited to read-only identity commands.

## 1. Introduction

Linux processes run with user and group identities. A Bash script that needs to make an administrative change must first understand whose identity it is using, check the privilege actually required, and stop safely when that requirement is not met.

This lesson distinguishes account names from numeric IDs, real IDs from effective IDs, and a root identity from the broader ability to perform every operation. All examples are read-only or simulated. They do not create accounts, change passwords, modify `sudoers`, alter security settings, or perform administrative operations.

## 2. Learning objectives

By the end of this lesson, you can:

- Identify the current account and its numeric user and group identities.
- Explain root, regular, system, and service accounts without assuming every non-root account is a person.
- Distinguish real UID from effective UID and describe saved set-user-ID as an optional advanced concept.
- Explain primary and supplementary groups, process identity, and file ownership.
- Use `whoami`, `id`, and its requested options to inspect identity.
- Explain Bash's `UID` and `EUID` variables and why `USER` and `LOGNAME` are not privilege checks.
- Check whether the current Bash process has effective UID 0.
- Validate external identity-command output and handle command failure before comparing numbers.
- Write a reusable privilege-validation function that returns status and writes diagnostics to stderr.
- Explain sudo authentication, authorization, run-as behavior, and least privilege.

## 3. Why this matters to a Linux System Administrator

Account administration can change access, disable a login, expire credentials, or remove data. A script that runs under the wrong identity can fail halfway through a workflow or make an unintended change. A clear privilege check makes the prerequisite visible and allows the caller to stop before an administrative operation.

The check is only one prerequisite. UID 0 does not guarantee that a command will succeed, and it does not replace account validation, input validation, archive verification, or status checking. Conversely, many useful checks only need the current user's existing read or write permission; requiring root for those checks violates least privilege and makes testing harder.

## 4. Real-world scenario

An infrastructure operations team is reviewing an employee offboarding request. The script must identify its current process identity and determine whether a later account-management step would be authorized. Before any real account action, the operator must also validate the target account, protect system accounts, check archives, and preserve the required safe defaults.

The lesson simulates only the preflight. It prints identity information and fictional status messages. It never changes an account, calls an account-management utility, or asks a student to elevate a script.

## 5. Detailed technical explanation

### Linux accounts and numeric identities

Linux processes use numeric user IDs (UIDs) and group IDs (GIDs). Account names are readable labels resolved through the system's account databases. A name is not the security identity itself: names can be changed, account databases can vary, and more than one name could theoretically map to UID 0. Check the process's numeric identity when a privilege decision is required.

- **Root account:** conventionally the account named `root` with UID 0. UID 0 normally represents root-level identity, but it does not bypass every control.
- **Regular user account:** often represents a person, but the term does not guarantee that the account is interactive or human-owned.
- **System or service account:** commonly used by operating-system components or services. Some have login shells; many do not. UID ranges and account policy vary by distribution, so do not classify an account solely by a guessed UID boundary.
- **UID 0:** the special user identity conventionally associated with root. An effective UID of 0 can still be constrained by Linux capabilities, user namespaces, SELinux, filesystem mount options, containers, and other security controls.
- **Primary group:** the process's effective GID is commonly the account's primary group in a normal login session. Group changes and process-launch context can make the effective GID differ from the account database's configured primary group.
- **Supplementary groups:** additional group identities granted to a process. They can provide access to files or resources without changing the owner of those resources.

File ownership is metadata on a file or directory; it is not the process identity. Access decisions generally use the process's credentials (including effective user/group IDs and supplementary groups) together with mode bits, ACLs, capabilities, namespaces, and security policy. A file being owned by `root` does not mean every process is root, and a root-owned file can still be readable by other users.

### Real UID, effective UID, and saved set-user-ID

A process's **real UID** identifies the user context from which it originated. Its **effective UID (EUID)** is the identity normally used for many permission checks. They often match, but can differ for processes started through mechanisms such as set-user-ID programs or privilege-management tools. Always inspect the current process rather than assuming how it was launched.

The **saved set-user-ID** is an additional process credential that some programs can use to switch back to a previously held effective identity. This is an advanced operating-system concept; ordinary Bash administration scripts should not attempt to manipulate it.

Linux access checks can involve more than EUID, including filesystem UID, capabilities, namespaces, groups, ACLs, and SELinux policy. EUID is the right Bash-level check for the specific question “what is this Bash process's effective user ID?” It is not proof that a particular operation will succeed.

### Identity inspection commands

`whoami` displays the effective account name for the current process. `id` can display numeric IDs, names, and group membership. The options `-u`, `-g`, and `-G` select user, group, or all group IDs; `-n` requests names; and `-r` requests real rather than effective IDs when used with a user or group selector.

Representative output, with environment-dependent values:

```text
$ whoami
student
$ id -u
1001
$ id -ru
1001
$ id -un
student
$ id -run
student
$ id -g
1001
$ id -gn
student
$ id -G
1001 10 20
$ id -Gn
student wheel operators
```

In this example, the real and effective UIDs happen to match, and the effective GID matches the configured primary group. That is common in an ordinary login session, not a promise for every process. `id -G` reports the process's group list; it may include the effective/primary group along with supplementary groups. `id -Gn` renders that list as names. Actual group ordering, names, and counts differ by host.

`whoami` and `id -un` normally report the same effective account name. `id -u` reports the effective UID as a number, while `id -ru` reports the real UID. Their numeric output is more suitable than a username comparison for a root-privilege check.

### Bash identity variables

Bash provides special variables for its own process:

- `$UID` is Bash's real user ID.
- `$EUID` is Bash's effective user ID.

Bash manages both as read-only variables. Do not try to change either in the current shell. Example 06 demonstrates rejected assignments only in separate child Bash processes.

`$USER` and `$LOGNAME` are environment-style account labels. Depending on the login method and environment, either may be missing, inherited from a parent, or changed by a caller. They are useful for display when appropriate, but they are not authoritative credentials. A script must not decide that it is root because `USER=root` or `LOGNAME=root`.

Use `$EUID` to check the effective identity of the current Bash process. If you need external evidence, use `id -u`, check that the command succeeded, and validate its output before making a root-identity decision. A username alone or a writable environment variable is not a substitute.

### Root checks and external identity validation

For a Bash script, a direct check is:

```bash
if [[ "$EUID" -eq 0 ]]; then
    printf '%s\n' 'Effective UID is zero.'
fi
```

`-eq` is a numeric equality test. `-ne` is numeric inequality. Bash arithmetic conditionals provide another form:

```bash
if (( EUID != 0 )); then
    printf '%s\n' 'This process is not running with effective UID 0.' >&2
fi
```

Use `EUID` only for this Bash process's effective identity. For an external check, `id -u` prints the effective UID by default. Bash's `$EUID` remains the preferred source for the effective identity of the current Bash process. If using `id`, capture and preserve the command's status first. A successful command can still produce malformed output, so validate its output before comparing it; validation does not establish that the external command itself is trustworthy.

For this lesson's RHEL-oriented validation, the canonical decimal format is exactly `0` or a nonzero digit followed by zero or more digits, with a value from `0` through `4294967294`. Reject empty output, signs, whitespace other than `id`'s one normal final line feed, non-digits, leading-zero forms (`00`, `08`, `09`), and out-of-range values. UID `4294967295` is reserved as an invalid/sentinel value in the Linux UID interface. Example 10 captures `id -u` output in a `mktemp`-created file rather than command substitution: Bash command substitution discards NUL bytes, which could otherwise make malformed output look valid. It checks the file with `IFS= read -r -d ''`; an empty `-d` delimiter makes Bash `read` stop at a NUL byte, so a successful read means the output is rejected with status 2. At EOF without a NUL, `read` leaves the complete text—including trailing line feeds—in the variable. The script removes at most one normal line feed; any additional whitespace remains and is rejected. Its EXIT cleanup trap removes only the saved temporary-file path, verifies that the target still matches that path, and preserves an earlier nonzero status. Check the digit-string length before comparing it with the maximum: values shorter than 10 digits are in range, while 10-digit values are compared lexicographically under the `C` locale. Equal-length canonical decimal strings have the same ordering lexicographically as numerically, and no arithmetic is performed on untrusted UID text. After validation, decide root identity with exact string equality against `0`. Example 10 returns status 2 for malformed, NUL-containing, or out-of-range output while preserving a failed `id` command's original status.

A check should run before any privileged operation. This ordering avoids beginning work that the process cannot complete. It does not mean every script should require root: first decide which individual operation actually needs additional permissions.

### Reusable validation functions and status handling

A validation function should report a failed prerequisite on stderr and return a documented nonzero status. It should not exit the entire script. Returning lets the caller decide whether to stop, retry, report an aggregate result, or continue with a safe non-privileged path.

```bash
require_effective_root() {
    if (( EUID == 0 )); then
        return 0
    fi

    printf '%s\n' 'ERROR: this operation requires effective UID 0.' >&2 || return $?
    return 77
}

if require_effective_root; then
    printf '%s\n' 'Privilege preflight passed.'
else
    validation_status=$?
    if [[ "$validation_status" -eq 77 ]]; then
        printf 'Caller received expected privilege-rejection status %s; no privileged operation will run.\n' \
            "$validation_status" || exit $?
    else
        printf 'ERROR: privilege validator failed unexpectedly with status %s.\n' \
            "$validation_status" >&2 || exit $?
        exit "$validation_status"
    fi
fi
```

Status 77 is a documented example value for the “required privilege is absent” result; choose and document a status appropriate to a script's interface. The function returns it. The caller decides whether to `exit` with it. If writing the diagnostic fails, the checked `printf` returns its nonzero status from the function instead of returning 77. Callers must recognize only documented validation statuses as expected; any other nonzero status is an unexpected failure and must stop the workflow. The student exercise intentionally uses a separate status contract (0, 1, and 2) explained in its brief.

### Understanding sudo

`sudo` requests that an authorized command run with a selected target identity, commonly root. **Authentication** verifies the invoking user's identity; **authorization** is the policy decision about whether that user may run that command as that target. Configuration may require authentication, cache it, or allow a command without a password; authorization still depends on policy.

| Form | Meaning |
|---|---|
| `sudo COMMAND` | Run the selected command as the default target user, normally root, if policy authorizes it. |
| `sudo -i` | Start a login shell as the selected target user (root by default). This is an interactive shell, not a command to embed in an administration script. |
| `sudo -u USER COMMAND` | Run a command as the specified user, if policy authorizes that run-as identity and command. |

Membership in a group named `wheel` does not by itself guarantee sudo authorization. The active sudo policy must grant the required command and target-user permission. Policy differs between systems.

Scripts should not automatically elevate themselves. An automatic elevation attempt can change the security context for every later line, obscure who launched the script, and bypass an operator's opportunity to review the requested action. Ask for additional privilege only when the specific operation requires it, and prefer running only that operation with the minimum authorized identity. Root privileges do not guarantee success: command errors, read-only filesystems, missing capabilities, namespaces, SELinux, ACLs, and other controls still apply.

### Platform comparison

| Platform | Identity and privilege notes |
|---|---|
| RHEL-compatible Linux | This is the target environment for the lesson's Linux identity and UID-range material. Use `$EUID` for the Bash process and validate actual privileged behavior only in the authorized Linux lab. `sudo` policy, Linux capabilities, SELinux, namespaces, and account administration are Linux-specific controls; they still vary by host configuration. |
| macOS | Bash and `id` can report Unix identity values, but these do not make macOS account administration or authorization identical to Linux. Do not assume Linux sudo policy, capabilities, SELinux, or Linux account utilities behave the same way. Use macOS only for safe, read-only identity demonstrations unless explicitly authorized otherwise. |
| Windows Git Bash | Git Bash may expose Unix-like UID/EUID values for compatibility. Those values do **not** establish whether the Windows process is an Administrator or can perform a Windows administrative action. Do not use them to infer Windows authorization. Keep actual privileged validation in the authorized Linux lab. |

Across platforms, do not use a local demo as proof of Linux root authorization. Never request unauthorized privilege to complete this lesson.

### Least privilege

Root is normally required for actions such as changing protected account databases or modifying system-owned files. It is usually unnecessary to display `id`, inspect a readable file, validate an argument, or produce a report. A permission test such as `[[ -r PATH ]]` or `[[ -w PATH ]]` may answer whether the current process can access a particular resource without requiring a root check.

Permission tests report a current condition; they do not guarantee a later open or write will succeed. Check the actual command's status too. Validate prerequisites individually and stop before a dependent privileged action if any required check fails.

## 6. Syntax breakdown

```bash
if [[ "$EUID" -eq 0 ]]; then
    printf '%s\n' 'Root-level effective identity detected.'
else
    printf '%s\n' 'Root-level effective identity not detected.' >&2
fi

if (( EUID != 0 )); then
    printf '%s\n' 'A privileged step would be skipped.' >&2
fi

# Example 10 also registers trap cleanup_uid_output EXIT to remove this file.
if uid_output_file=$(mktemp); then
    :
else
    temporary_file_status=$?
    if printf '%s\n' 'ERROR: could not create a UID-output temporary file.' >&2; then
        :
    fi
    exit "$temporary_file_status"
fi

if id -u >"$uid_output_file"; then
    :
else
    id_status=$?
    if printf 'ERROR: id -u failed with status %s.\n' "$id_status" >&2; then
        :
    fi
    exit "$id_status"
fi

effective_uid=''
if IFS= read -r -d '' effective_uid <"$uid_output_file"; then
    printf '%s\n' 'ERROR: id -u output contains a NUL byte.' >&2 || exit $?
    exit 2
fi
effective_uid=${effective_uid%$'\n'}

maximum_uid='4294967294'
# Equal-length canonical decimal strings are compared lexically under LC_ALL=C.
# shellcheck disable=SC2071
if [[ "$effective_uid" == '0' ]]; then
    printf '%s\n' 'External identity check reports UID 0.'
elif [[ ! "$effective_uid" =~ ^[123456789][0123456789]*$ ]] ||
    [[ "${#effective_uid}" -gt "${#maximum_uid}" ]] ||
    { [[ "${#effective_uid}" -eq "${#maximum_uid}" ]] &&
        (export LC_ALL=C; [[ "$effective_uid" > "$maximum_uid" ]]); }; then
    printf '%s\n' 'ERROR: id -u returned malformed or out-of-range UID data.' >&2 || exit $?
    exit 2
else
    printf '%s\n' 'External identity check reports a canonical non-root UID.'
fi

require_effective_root() {
    if (( EUID == 0 )); then
        return 0
    fi
    printf '%s\n' 'ERROR: effective UID 0 is required.' >&2 || return $?
    return 77
}
```

- `if ...; then ...; else ...; fi` selects a branch based on a command or test status; status 0 selects `then`.
- `:` is Bash's null command; it performs no action and returns status 0. Example 10 uses it for the successful branch when the important result is the checked command's status.
- `[[ "$EUID" -eq 0 ]]` uses Bash's numeric equality operator. Quoting is clear and safe because Bash supplies the numeric identity value.
- `(( EUID != 0 ))` evaluates an arithmetic condition. It returns status 0 when the expression is nonzero/true and nonzero when it is false.
- `uid_output_file=$(mktemp)` captures the name of a unique temporary file. `id -u >"$uid_output_file"` writes the external command's bytes directly to that file, so command substitution cannot silently discard NUL bytes.
- `trap cleanup_uid_output EXIT` registers cleanup for normal and error exits. The cleanup function saves the original status, disables its own EXIT trap, verifies the saved target, and removes only that exact file.
- `local original_status=$?` saves the status that caused the EXIT trap to run before cleanup commands change `$?`. `trap - EXIT` disables this trap inside its handler so the handler's own `exit` does not invoke cleanup recursively.
- `rm -f -- "$cleanup_target"` removes the named temporary file. `-f` avoids a prompt, and `--` ends option parsing so the path is treated as an operand; the script first confirms the path matches the saved original file.
- `[[ -f PATH ]]`, `[[ -L PATH ]]`, and `[[ -z VALUE ]]` test for a regular file, a symbolic link, and an empty string. Example 10 refuses unsafe temporary-file paths before reading or removing them.
- `IFS= read -r -d '' effective_uid <"$uid_output_file"` reads the file without trimming whitespace or interpreting backslashes. Bash treats the empty `-d` delimiter as NUL; `read` returns success if it encounters a NUL, which Example 10 rejects with status 2. EOF without a NUL returns nonzero and leaves the full contents, including line feeds, in `effective_uid`.
- `${effective_uid%$'\n'}` removes at most one final line feed. If the file contains additional trailing line feeds, they remain and fail canonical decimal validation.
- `$'\n'` is Bash ANSI-C quoting for one line-feed character.
- `id_status=$?` saves `id`'s result immediately after a failed invocation; the script exits with that exact status even if printing its diagnostic also fails.
- `=~ ^[123456789][0123456789]*$` matches ASCII digits in a canonical nonzero decimal UID. The exact string `0` is handled separately; leading zeros are rejected. Example 10 checks length and range before deciding identity.
- `${#value}` gives the string length. Example 10 checks it before range comparison, so extremely long values are rejected without numeric conversion.
- `(export LC_ALL=C; [[ "$uid" > "$maximum_uid" ]])` performs a bytewise string comparison in a subshell. For canonical decimal strings of equal length, this safely compares their numeric magnitude without integer overflow.
- `# shellcheck disable=SC2071` tells ShellCheck not to treat this intentional string-order comparison as an accidental numeric comparison; it is safe because the UID strings are canonical, equal-length decimals and the comparison runs in the `C` locale.
- `[[ "$effective_uid" == '0' ]]` compares the validated UID text exactly with zero for the root identity decision.
- `require_effective_root()` defines a function; its body runs only when called.
- `return 0` reports success to the caller. `return 77` reports the documented missing-privilege result without terminating the script.
- `>&2` sends the diagnostic to stderr. `|| return $?` preserves a failed diagnostic write instead of replacing it with a later status.
- `sudo -u USER COMMAND` selects a run-as user; `sudo -i` requests a login shell. These forms are explained in Section 5; do not run an interactive root shell for this lesson.

The `if`, numeric operators, arithmetic condition, redirection, function, trap, and status behavior build on [Lesson 05](../05-conditional-statements/README.md), [Lesson 07](../07-numeric-test-operators/README.md), [Lesson 09](../09-exit-status-codes/README.md), [Lesson 10](../10-standard-streams-pipes-redirection/README.md), and [Lesson 11](../11-functions-variable-scope/README.md). Review those lessons rather than treating this short syntax sample as a replacement.

## 7. Command, operator, and special syntax explanations

| Syntax | Purpose and practical effect |
|---|---|
| `whoami` | Prints the account name associated with the current process's effective UID. It prints a name, not a numeric privilege proof. |
| `id` | Displays current user and group identity information. Its exact punctuation, names, and group ordering vary by platform and account database. |
| `id -u` | `-u` selects the effective user ID; output is numeric unless `-n` is also used. |
| `id -ru` | `-r` selects the real ID and `-u` selects the user ID; output is the real UID. |
| `id -un` | `-u` selects the effective user ID and `-n` requests its account name. This normally agrees with `whoami`. |
| `id -run` | Combines `-r`, `-u`, and `-n`: request the real user ID and print its account name. |
| `id -g` | `-g` selects the effective group ID and prints it numerically by default. In a normal login session it often matches the primary GID, but effective and configured primary groups are not universally identical. |
| `id -gn` | `-g` selects the effective group; `-n` prints its group name instead of its numeric ID. |
| `id -G` | `-G` prints the process's group-ID list, including its effective/primary group and supplementary memberships as reported by the platform. |
| `id -Gn` | Combines `-G` and `-n` to print that group list as names. |
| `-u`, `-g`, `-G` | With `id`, select user ID, one group ID, or the group list, respectively. |
| `-n` | With `id`, request a name instead of a numeric ID. Use it with a selected ID such as `-u` or `-g`. |
| `-r` | With `id -u` or `id -g`, request the real rather than effective ID. It does not mean “root.” |
| `UID`, `$UID` | Bash special variable containing the current Bash process's real UID. Bash manages it as read-only. |
| `EUID`, `$EUID` | Bash special variable containing the current Bash process's effective UID. Bash manages it as read-only. |
| `USER`, `LOGNAME` | Common environment identity labels. They may be missing, inherited, or changed; do not use them to authorize an operation. |
| `[[ "$EUID" -eq 0 ]]` / `-ne` | Bash numeric tests for effective UID equal to or not equal to zero. `-eq` means equal; `-ne` means not equal. |
| `(( EUID != 0 ))` | Arithmetic conditional; `!=` means not equal, and the compound command's status reflects whether its numeric expression is true. |
| `[[ "$value" =~ ^(0\|[123456789][0123456789]*)$ ]]` | Bash regular-expression match for canonical decimal syntax: exactly `0` or a nonzero ASCII digit followed by ASCII digits; no signs, whitespace, non-digits, or leading zeros. |
| `${#value}` | Expands to the number of characters in a string. Example 10 checks the length before comparing it with the supported maximum. |
| `LC_ALL=C` | Selects the C locale for a bytewise string comparison in Example 10; it is set only in a subshell so the parent environment is unchanged. |
| `mktemp` | Creates a unique temporary file and prints its path. Example 10 stores external command output there so Bash cannot discard embedded NUL bytes during command substitution. |
| `trap FUNCTION EXIT` | Registers a function to run when the current script exits. Example 10 uses it for guarded cleanup while preserving the original exit status. |
| `trap - EXIT` | Removes the current shell's EXIT trap. The cleanup function disables its own trap before calling `exit`, preventing recursive cleanup. |
| `rm -f -- PATH` | Removes a named file without prompting; `--` ends option parsing. Example 10 runs it only after confirming the path equals the saved temporary-file path. |
| `IFS= read -r -d '' VARIABLE <FILE` | Reads file bytes into a variable without splitting or backslash processing. With an empty delimiter, Bash stops at NUL and returns success if one is present; EOF without NUL returns nonzero. |
| `[[ -f PATH ]]`, `[[ -L PATH ]]`, `[[ -z VALUE ]]` | Test for a regular file, a symbolic link, or an empty string, respectively. Example 10 uses them to validate the temporary-file path. |
| `${value%PATTERN}` | Removes the shortest matching suffix. Example 10 removes at most one normal line-feed terminator; any extra line feed stays in the value and is rejected. |
| `$'\n'` | Bash ANSI-C quoting for a line-feed character; Example 10 uses it to remove only one expected output terminator. |
| `4294967294` | Maximum UID used by this lesson's RHEL-oriented validator. `4294967295` is reserved as an invalid/sentinel UID in the Linux UID interface. |
| `env NAME=VALUE COMMAND` | Runs a command with the named environment value set for that command. Example 05 uses fictional `USER` and `LOGNAME` values in a child Bash. |
| `bash -c 'COMMANDS'` | Starts a child Bash to run the quoted commands. Example 06 uses separate child processes to demonstrate readonly assignments without touching the current shell. |
| `command -v -- NAME` | Looks up a command name without running it. `--` ends option parsing so a supplied name beginning with `-` is treated as data. |
| `sudo COMMAND` | Requests an authorized command under sudo's default target identity, normally root. |
| `sudo -i` | `-i` requests a login shell as the target identity. It is interactive and not a self-elevation pattern for scripts. |
| `sudo -u USER COMMAND` | `-u USER` chooses the target user for an authorized command. |
| `local NAME` | Declares function-specific Bash state. Use it for a saved validation status so that value does not leak into or collide with the caller. |
| `return STATUS` | Ends the function and returns a numeric status to its caller; it does not end the script. |
| `exit STATUS` | Ends the current script/process. The caller, not a reusable validation function, decides whether to use it. |
| `$?` | Most recently completed command's status. Save it before printing or running another command. |
| `printf FORMAT ARGUMENTS` | Predictably formats output. Check its status when a failed write must stop the workflow. |
| `>&2` | Redirects the preceding command's stdout to file descriptor 2 (stderr), keeping diagnostics separate from normal output. |
| `[[ -r PATH ]]`, `[[ -w PATH ]]` | Test whether the current process presently reports a path readable or writable. They do not guarantee a later operation will succeed. |
| `$PWD` | Bash's current working-directory path. Example 10 compares its temporary-file path with `$PWD` as one guard against an unsafe cleanup target. |

The examples use a small subset of these commands. All identity values and group lists are machine-dependent; use the expected-output placeholders in Section 9 rather than copying a peer's UID or GID.

## 8. Practical examples

All 16 scripts in `examples/` are safe to run independently with Bash. They use read-only identity commands or fictional values; none requires root or invokes sudo. Examples 05 and 06 use child processes for safe demonstrations. Example 13 changes only a local simulated value; it never changes process credentials.

### Required live classroom demonstrations

Use the 15-minute plan in Section 10. Ask learners to predict identity values, statuses, and streams before running the relevant examples.

### Required independent practice

Run all 16 example scripts independently. Record the current host's real/effective UIDs and groups, and explain which output is numeric, which is an account label, and why the environment labels are not trusted for authorization.

### Optional independent learning

On an authorized Linux lab only, an instructor may demonstrate `sudo id -u` or `sudo -u USER id -un` if the lab policy allows it. These are read-only identity commands. Do not run `sudo -i` for the demonstration, modify sudo policy, or elevate a lesson script. On macOS and Git Bash, explain that sudo policy and Linux account-management behavior differ.

## 9. Expected output

Run each example from the repository root with `bash 01-lessons/bash/12-root-privileges-uid-validation/examples/NN-name.sh`. Replace angle-bracketed fields with values from the current host. The values for UIDs, GIDs, names, groups, and permission checks vary. Unless an example notes otherwise, its script process returns status 0 after its own demonstration assertions pass.

### Example 01 — `01-current-user-identity.sh`

Representative output:

```text
whoami (effective account name): <EFFECTIVE_ACCOUNT>
id (current process identity): <PLATFORM-DEPENDENT ID OUTPUT>
id -un (effective account name): <EFFECTIVE_ACCOUNT>
```

### Example 02 — `02-numeric-user-identities.sh`

```text
Real UID (id -ru): <REAL_UID>
Effective UID (id -u): <EFFECTIVE_UID>
Real and effective UIDs match: <yes-or-no>
```

### Example 03 — `03-group-identities.sh`

```text
Effective group ID (id -g): <EFFECTIVE_GID>
Effective group name (id -gn): <EFFECTIVE_GROUP>
Process group IDs (id -G): <PLATFORM-DEPENDENT IDS>
Process group names (id -Gn): <PLATFORM-DEPENDENT NAMES>
```

### Example 04 — `04-bash-identity-variables.sh`

```text
Bash real UID ($UID): <REAL_UID>
Bash effective UID ($EUID): <EFFECTIVE_UID>
```

### Example 05 — `05-environment-identity-variables.sh`

```text
Case USER=root only: USER=root LOGNAME=<unset> child EUID=<EFFECTIVE_UID> (matches expected EUID)
Case LOGNAME=root only: USER=<unset> LOGNAME=root child EUID=<EFFECTIVE_UID> (matches expected EUID)
Case both labels root: USER=root LOGNAME=root child EUID=<EFFECTIVE_UID> (matches expected EUID)
Case conflicting labels: USER=operator LOGNAME=root child EUID=<EFFECTIVE_UID> (matches expected EUID)
Case empty labels: USER= LOGNAME= child EUID=<EFFECTIVE_UID> (matches expected EUID)
Case unset labels: USER=<unset> LOGNAME=<unset> child EUID=<EFFECTIVE_UID> (matches expected EUID)
Environment labels do not change the child Bash EUID.
```

### Example 06 — `06-readonly-identity-variables.sh`

```text
Current Bash UID/EUID: <REAL_UID>/<EFFECTIVE_UID>
Isolated child rejected UID assignment (status 1; readonly diagnostic confirmed).
Isolated child rejected EUID assignment (status 1; readonly diagnostic confirmed).
Parent Bash UID and EUID remain unchanged.
```

The child diagnostics are captured under the `C` locale and must specifically identify the attempted variable as readonly; an arbitrary nonzero child status is not enough.

### Example 07 — `07-root-identity-check.sh`

```text
Effective UID: <EUID>
Root-level effective identity detected: <yes-or-no>
```

### Example 08 — `08-non-root-detection.sh`

```text
Insufficient-privilege detector returned status <0-or-1> as expected.
```

On non-root processes, stderr also contains the function's diagnostic. The detector returns 1 for the expected insufficient-privilege result and the example itself exits 0 after asserting it. If writing the diagnostic fails, the detector returns the distinct demonstration status 2 and the example exits 2; it never counts that failure as the expected status 1. On effective UID 0, the detector reports status 0 and stderr is empty.

### Example 09 — `09-numeric-privilege-comparison.sh`

```text
Double-bracket numeric equality (-eq 0): <root-or-non-root>
Double-bracket numeric inequality (-ne 0): <non-root-or-root>
(( EUID != 0 )) result: <non-root-or-root>
```

### Example 10 — `10-external-identity-validation.sh`

```text
Effective UID: <EFFECTIVE_UID>
```

If `id` fails, the script reports an error on stderr and preserves `id`'s original status. If it succeeds but emits malformed data, an embedded NUL, additional trailing newlines, or anything other than canonical decimal `0` or a value from `1` through `4294967294` without leading zeros, the script returns status 2. A string longer than 10 digits is rejected before range comparison; `4294967295` is the reserved invalid/sentinel value. The root decision is exact string equality with `0`.

### Example 11 — `11-privilege-validation-function.sh`

```text
Caller received privilege-check status <0-or-77>.
No privileged operation was performed.
```

On non-root processes, stderr contains the function's diagnostic and the caller handles the documented status 77; the example itself exits 0 after the demonstration. An unexpected validator status, including a failed diagnostic write, is propagated as a nonzero example result rather than accepted as a successful demonstration.

### Example 12 — `12-privilege-failure-diagnostics.sh`

```text
Caller captured privilege status <0-or-77>.
```

On non-root processes, stderr contains `ERROR: effective UID 0 is required.` and the script returns status 77. With effective UID 0, it prints the status line and returns 0. Neither path performs an administrative operation.

### Example 13 — `13-simulated-privilege-scenarios.sh`

```text
PASS: accepted UID 0 (status 0)
PASS: accepted UID 1 (status 0)
PASS: accepted UID 1000 (status 0)
PASS: accepted UID 65534 (status 0)
PASS: accepted UID 4294967294 (status 0)
PASS: empty value (status 2)
... one PASS line for each rejected input case ...
All simulated UID assertions passed; values are fictional data, not process credentials.
```

The rejected cases include missing/additional arguments, signs, empty/whitespace values, leading zeros, nonnumeric and expression-looking strings, the reserved UID, values above range, and an extremely long digit string. Each assertion compares both expected and observed statuses and output. A simulated zero is only a data example; no simulated value can authorize an operation.

### Example 14 — `14-least-privilege-check.sh`

```text
Current script readable by this process: <yes-or-no>
Current working directory writable by this process: <yes-or-no>
No root check was required for these permission tests.
```

### Example 15 — `15-administrative-preflight.sh`

```text
Read-only administrative preflight:
id command available: PASS
/etc/passwd readable: PASS
No privileged operation was requested.
```

If a prerequisite fails on a particular environment, the script reports it on stderr and returns nonzero; do not elevate it just to make the check pass.

### Example 16 — `16-privilege-aware-workflow.sh`

```text
Privilege-aware preflight status: <0-or-77>
Fictional administrative action: <simulated-or-skipped>
```

On a non-root process, stderr contains the missing-privilege diagnostic, the simulated action is skipped, and the script returns 77. An unexpected validator or diagnostic-write failure stops before the fictional step and returns nonzero. On effective UID 0, it prints only a fictional simulation message and returns 0. It never performs an administrative operation.

## 10. Required live classroom demonstrations

**15 minutes total.** Ask students to predict the output and status before running each example.

| Time | Demonstration |
|---:|---|
| 2 min | Compare `whoami`, `id -un`, `id -u`, and `id -ru`; explain account names versus numeric IDs (Examples 01–02). |
| 3 min | Identify effective/primary and supplementary group output; explain that group IDs and names vary by host (Example 03). |
| 2 min | Compare Bash-managed `UID`/`EUID` with child `USER`/`LOGNAME` values; discuss read-only variables safely (Examples 04–06). |
| 2 min | Predict root and non-root branches using the three numeric comparison forms (Examples 07–09). |
| 3 min | Trace a reusable validation function's stderr, return status, and caller decision (Examples 11–12). |
| 3 min | Contrast permission checks with a root requirement and trace a simulated privilege-aware workflow (Examples 14–16). |

Total: 15 minutes. The remaining examples and the student exercise are required independent practice. The optional sudo identity demonstration in Section 8 is not part of this timed plan.

## 11. Common mistakes

| Mistake | Why it happens | Better practice |
|---|---|---|
| Checking `whoami == root` to authorize an operation | A username is a label, not a numeric process credential. | Check the current Bash process's EUID or safely validated `id -u` output. |
| Trusting `$USER` or `$LOGNAME` | Environment labels may be inherited, missing, or modified. | Use `$EUID` for the current Bash process's effective identity. |
| Treating `$UID` and `$EUID` as synonyms | Real and effective identities can differ. | State which identity the operation requires and test that one. |
| Assuming UID 0 guarantees every command will work | Capabilities, namespaces, SELinux, mount flags, ACLs, and command-specific errors still apply. | Check each operation's actual status and report its failure. |
| Assuming every non-root account is a person | System and service accounts are also non-root. | Describe account role from policy and context, not only UID range. |
| Calling `id -u` and comparing its output without checking status | Failed command substitution can leave empty or invalid data. | Check the command status, validate decimal output, then compare. |
| Treating `id -G` as only supplementary groups | The reported process group list can include the effective/primary group. | Label it as the process's group list and inspect `id -g` separately. |
| Treating digits-only `id -u` output as safe | Leading zeros are noncanonical, and a large number may exceed the supported range. | Require canonical decimal form, check the length, compare same-length strings safely, then test exact equality with `0`. |
| Comparing raw external UID text with a numeric operator | Empty, signed, whitespace, malformed, or sentinel values may not represent a valid UID. | Preserve `id`'s status, validate canonical form and range, and prefer Bash `$EUID` for the process itself. |
| Assuming the group `wheel` automatically authorizes sudo | Sudo policy is separately configured and can restrict commands and target users. | Check the active policy through an administrator; do not edit it for this lesson. |
| Adding `sudo` or `sudo -i` inside a script | It silently changes the security context and may expose every later step to root. | Fail clearly or request only the minimum authorized command from an operator. |
| Exiting from a reusable validator | `exit` terminates the caller's whole script. | Return a documented status and let the caller decide. |
| Assuming a permission test guarantees a later write | Files, permissions, and policies can change between test and operation. | Check the actual operation status and handle failure. |
| Trying to assign `UID` or `EUID` in the current shell | Bash marks these variables read-only. | Keep the current shell untouched; use the isolated child demonstration. |

## 12. Troubleshooting

| Symptom | Likely cause | Actionable diagnostic steps |
|---|---|---|
| `whoami` and `$USER` disagree | Environment label does not match the process's effective account. | Compare `id -u`, `id -ru`, `id -un`, and `$EUID`; do not use `$USER` for authorization. |
| `id -u` output is empty | The external command failed, or its output was not captured as expected. | Preserve the command status in an `if`; inspect stderr and command availability before comparing. |
| `id -u` prints `08`, `00`, a sign, whitespace, an embedded NUL, extra trailing newlines, or a very long value | External output is not in this lesson's canonical UID representation or is out of range. | Reject it with status 2; enforce canonical decimal syntax, reject NUL and extra line feeds, check length before range comparison, and accept only 0..4294967294. |
| Real and effective UIDs differ | The process was launched with a different credential context. | Use `id -ru`, `id -u`, and `id`; identify the launcher or authorized privilege tool. |
| UID is 0 but a protected operation fails | UID 0 is not the only control involved. | Inspect the command's status and diagnostic, capabilities, namespace, SELinux, mount options, and target permissions with an authorized administrator. |
| Sudo rejects a user in `wheel` | Group membership alone may not grant the requested command or target user. | Ask the system administrator to review policy; do not edit sudoers or broaden privileges. |
| Linux sudo behavior or account commands differ on macOS or Git Bash | These platforms do not share identical Linux policy and account semantics; macOS may provide `sudo`, but its policy is not proof of Linux behavior. | Run Linux-specific privileged demonstrations only in the authorized Linux lab; continue with read-only identity examples elsewhere. |
| Child assignment to `UID` or `EUID` fails | Bash treats these identity variables as readonly. | Confirm the assignment ran in the separate child process and that the parent process was not changed. |
| A privilege function reports a nonzero status | The current process does not satisfy its documented privilege requirement. | Capture the function's status immediately; confirm the operation really requires root before considering an authorized escalation. |
| The privilege function returns zero but the operation fails | The identity check was only one prerequisite. | Check the operation's own status and other policy, permission, and resource constraints. |
| A readable/writable path test differs across systems | Ownership, ACLs, mounts, effective IDs, or OS behavior differ. | Record the platform and process identity; validate the real operation without making system changes. |

## 13. Student exercise

### Required lesson exercise: `admin_privilege_preflight.sh`

Design and write `03-exercises/session-02/admin_privilege_preflight.sh` using the requirements, hints, exact output contract, and validation cases in [`exercises/README.md`](exercises/README.md). The exercise accepts zero arguments only, validates arguments before privileges, and uses statuses 0/1/2. Those exercise statuses intentionally differ from status 77 in selected teaching examples. Example 16 is a separate fictional teaching demonstration and does not satisfy or provide the student exercise solution. The brief defines observable behavior, not a code template. Do not copy a complete example or ask Copilot to generate the finished script.

The exercise is read-only. It practices reusable argument and effective-UID validation functions, exact stream/status handling, and a caller that decides the result. It must not call `sudo`, modify account or security configuration, or perform a privileged operation. This supporting exercise does not replace the required Session 2 practical exercise `process_args.sh`.

## 14. Validation instructions

From the repository root, parse, lint, and run every example separately:

```bash
for script in 01-lessons/bash/12-root-privileges-uid-validation/examples/*.sh
do
    printf '\n%s\n' "$script"
    bash -n "$script" || exit $?
    shellcheck "$script" || exit $?
    if bash "$script"; then
        observed_status=0
    else
        observed_status=$?
    fi
    printf 'Observed status: %s\n' "$observed_status"
done
```

`bash -n` parses without executing. ShellCheck checks likely shell mistakes. The `if` preserves each example's status without stopping the loop for documented nonzero results. Examples 12 and 16 intentionally return status 77 when the current Bash process is not root; Example 08 demonstrates the detector's status 1 but exits 0 after its assertion. If Example 08 cannot write its diagnostic, it returns the distinct demonstration status 2. Follow Section 9 for expected streams and statuses.

Run Example 13's internal boundary assertions and record its actual result. Exercise Example 10 with temporary mock `id` commands placed first in a private temporary `PATH`: one mock should fail with a known status, and separate mocks should emit an embedded NUL, additional trailing newlines, and malformed values such as `08`, `00`, `4294967295`, and a very long digit string. Confirm the original failing command status is preserved and malformed outputs return 2. Do not replace system binaries or alter system configuration; clean up only the exact temporary directory created for the mocks.

Run Examples 05 and 06 to test environment labels and read-only variables in child Bash processes. Test output failures by running selected examples with stdout or stderr closed; expect a nonzero status, not a successful demonstration. Test relative Markdown links and whitespace on both tracked and new Lesson 12 files. Check scope with `git status --short`; do not modify any other lesson or the unrelated `03-exercises/session-01/` directory.

For the student exercise, use the harness and 36-case matrix in [`exercises/README.md`](exercises/README.md). Record the real outcome; do not create or claim a completed exercise passed as part of lesson validation. Do not change `UID` or `EUID`, use simulated values as authorization, or claim a root branch was tested if it was not. Sudo demonstrations remain optional and limited to read-only identity commands on an authorized Linux lab.

## 15. Acceptance criteria

- [ ] All 20 sections are present in order.
- [ ] Root, regular, system, and service accounts; usernames; UIDs; UID 0; real/effective IDs; saved set-user-ID; GIDs; groups; process identity; file ownership; and UID 0 limitations are explained accurately.
- [ ] Every requested `whoami`, `id`, and `id` option form is explained, with representative environment-dependent output.
- [ ] `whoami` versus `id -un`, effective versus real UID, numeric IDs versus names, and primary versus supplementary groups are distinguished.
- [ ] `$UID`, `$EUID`, `$USER`, and `$LOGNAME` are explained; readonly assignments occur only in isolated child processes.
- [ ] Root checks using `[[ ]]`, `(( ))`, and safely validated `id -u` output are demonstrated.
- [ ] External UID validation rejects embedded NUL bytes and additional trailing newlines, enforces canonical decimal form and the range 0..4294967294, checks length before a non-overflowing range comparison, and compares exactly against `0`.
- [ ] Examples 05, 06, 08, 10, 11, 13, and 16 check child identity, readonly diagnostics, malformed values, and unexpected failures as documented.
- [ ] Reusable validators return documented statuses, write diagnostics to stderr, and leave the exit decision to the caller.
- [ ] Sudo authentication, authorization, run-as forms, wheel-group limitations, and non-self-elevation are explained.
- [ ] Least privilege and actual operation status checks are emphasized.
- [ ] All 16 named examples exist, are read-only/simulated, pass `bash -n` and ShellCheck, and match their documented streams and statuses.
- [ ] The exercise brief does not include a complete student solution.
- [ ] The exercise brief defines its own 0/1/2 status contract, exact output, at least 30 meaningful validation cases, reflection questions, Copilot prompts, troubleshooting, and a result-recording template without supplying its solution.
- [ ] Platform comparison explains RHEL-compatible Linux, macOS, and Windows Git Bash, and keeps actual privileged validation in the authorized Linux lab.
- [ ] The live classroom plan totals 15 minutes; independent practice and optional sudo activity are clearly separated.
- [ ] The Git checkpoint stages only the student exercise after review and does not change `process_args.sh`.
- [ ] Linux-only results are reported only after running the checks on the authorized Linux lab.

## 16. Knowledge check

Predict each answer before running the examples, then explain your reasoning.

1. What numeric UID conventionally identifies the root account?
2. Why does a username alone not prove that the current process is root?
3. What kinds of accounts may use non-root UIDs besides human users?
4. What is the real UID of a process?
5. What is the effective UID, and why does Bash expose it as `$EUID`?
6. When can the real and effective UIDs differ?
7. What is the saved set-user-ID, and why is it optional advanced material here?
8. What does `whoami` report?
9. How does `whoami` normally compare with `id -un`?
10. What does `id -u` print?
11. What does adding `-r` do in `id -ru`?
12. What does `id -run` request?
13. What does `id -g` report, and why might it not equal an account's configured primary GID?
14. What does `id -G` report?
15. What changes when `-n` is added to an `id` selector?
16. What are primary and supplementary groups?
17. Does a root-owned file make the current process root?
18. Can an EUID of 0 still be restricted from an operation?
19. Why are `$UID` and `$EUID` not ordinary writable variables?
20. Why are `$USER` and `$LOGNAME` unsuitable for a privilege check?
21. What exactly does `[[ "$EUID" -eq 0 ]]` test?
22. What is the difference between `-eq` and `-ne`?
23. What does the status of `(( EUID != 0 ))` mean in an `if`?
24. Why must a script check whether `id -u` succeeded before comparing its output?
25. Why validate external numeric output before a range or root-identity comparison?
26. Why should a privilege check precede a privileged operation?
27. What is the difference between returning from a validator and exiting the script?
28. Why should a failed privilege diagnostic go to stderr?
29. How do sudo authentication and authorization differ?
30. What do `sudo COMMAND`, `sudo -i`, and `sudo -u USER COMMAND` do?
31. Why does membership in `wheel` not guarantee permission to run every sudo command?
32. Why should an administration script not elevate itself automatically?
33. Why can a command still fail after an effective UID 0 check passes?
34. When might a file-permission check be more appropriate than requiring root?
35. Why should every privileged command's own exit status still be checked?

## 17. Copilot learning prompts

Use Copilot to ask questions and review your reasoning, not to generate the exercise.

1. “Quiz me on real UID versus effective UID; ask me to predict `id -u` and `id -ru` first.”
2. “Explain why `whoami` and `id -un` normally agree, and ask me for a case where a username is not a safe privilege check.”
3. “Ask me to classify the output from `id -g`, `id -G`, and `id -Gn` without assuming a particular group list.”
4. “Review my explanation of why `$USER` and `$LOGNAME` are not trusted for authorization.”
5. “Ask me to predict each branch for `[[ "$EUID" -eq 0 ]]`, `[[ "$EUID" -ne 0 ]]`, and `(( EUID != 0 ))`.”
6. “Help me reason about what my script should do if `id -u` fails or prints nonnumeric output; do not write the function for me.”
7. “Review my function's return-status contract and ask who should decide to exit; distinguish example status 77 from the exercise status contract.”
8. “Explain the difference between sudo authentication and authorization using a fictional operator example.”
9. “Ask me to identify which operations need root and which can use file-permission checks.”
10. “Review my preflight order and ask which command status must be checked before the next step; do not generate the exercise.”

## 18. Git checkpoint

Follow the development path **Personal workstation → Personal GitHub fork → Linux lab**. This checkpoint supports the lesson exercise; it does not replace the Session 2 `process_args.sh` exercise. Use your authorized student branch. Do not stage or commit until the exact path and diff have been reviewed.

### Personal workstation: verify branch and fork

```bash
git branch --show-current
git remote -v
git status --short
git diff --cached --name-only
```

`git branch --show-current` prints the active branch. `git remote -v` shows fetch/push URLs; verify `origin` is your personal fork. `git status --short` shows changed paths; `git diff --cached --name-only` lists already staged paths. Stop if branch selection is wrong, the remote is incorrect, or unrelated files are staged. Do not discard files to obtain a clean status.

Create a new branch or switch to an existing local student branch:

```bash
git switch -c STUDENT_BRANCH
git branch --show-current
```

Use `git switch -c` only to create a branch. If the branch already exists locally, use `git switch STUDENT_BRANCH` instead. Stop immediately if switching fails; confirm the authorized branch before staging.

### Stage only the exercise and review it

```bash
git branch --show-current
git add -- 03-exercises/session-02/admin_privilege_preflight.sh
git diff --cached --name-only
git diff --cached --stat
git diff --cached --check
git diff --cached -- 03-exercises/session-02/admin_privilege_preflight.sh
```

`git add -- PATH` stages only the named exercise; `--` ends option parsing. Review the complete staged diff and confirm no other path is staged. Stop if the path or contents are unexpected. Commit and push only after your review and instructor requirements.

### Commit, push, and verify on GitHub

```bash
git branch --show-current
git commit -m "Add admin privilege preflight exercise"
git push -u origin STUDENT_BRANCH
git fetch origin
```

`git commit -m` records the reviewed staged change. `git push -u` sends the student branch to the personal fork and sets upstream tracking. Verify the branch and commit on that fork; never push the exercise to the instructor repository.

### Linux lab: verify a clean tree and retrieve the branch

```bash
git remote -v
git status --porcelain
git fetch origin
```

No output from `git status --porcelain` means the worktree is clean. Confirm `origin` is your personal fork. Stop if the tree is not clean, the remote is wrong, or fetching fails; do not discard files.

If the branch already exists locally, use `git switch STUDENT_BRANCH`; otherwise use `git switch --track origin/STUDENT_BRANCH`. Stop if switching fails. Verify the branch and clean tree before continuing.

```bash
git pull --ff-only origin STUDENT_BRANCH
git log -1 --oneline
bash -n 03-exercises/session-02/admin_privilege_preflight.sh
shellcheck 03-exercises/session-02/admin_privilege_preflight.sh
```

`git pull --ff-only` accepts only a fast-forward update. Do not force a merge or reset as a workaround. Run the exercise's functional checks on Linux and record the actual results.

## 19. Connection to `poofuser.sh`

The capstone must validate root privileges before account modifications, but the EUID check is only a gate, not a complete safety policy. `poofuser.sh` must still validate each username, protect system and service accounts, check command statuses, and report failures clearly.

The safe sequence matters: when the archive option `-a` is selected, create and verify that user's home-directory archive before modifying that user's account; if archive creation or verification fails, do not change that account. Archiving is not required when `-a` was not selected. Expiration remains the default; deletion requires `-d`, and home-directory removal requires both `-r` and `-d`. A privilege validator should return a status to the workflow so it can stop before unsafe follow-on actions. This lesson does not implement the capstone.

## 20. Lesson summary

Check the current process's numeric identity, not a username or environment label. Bash's `$EUID` identifies its effective UID; `id` provides external identity information that must be checked for command failure. UID 0 is not a promise that every operation is permitted or will succeed. Use a reusable validator that reports to stderr and returns a documented status, let the caller decide whether to exit, and request only the privilege each operation needs.
