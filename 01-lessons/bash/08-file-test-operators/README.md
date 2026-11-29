# Lesson 08: File Test Operators

**Session:** 1 — Bash and Git Fundamentals

**Required independent practice:** Complete [`backup_preflight_check.sh`](exercises/README.md) at `03-exercises/session-01/backup_preflight_check.sh`.

**Required live classroom demonstrations:** 15 minutes total.
**Environment:** Bash on an assigned RHEL-compatible Linux lab or a local Bash workstation. Examples create fictional files only in private temporary directories; they do not use `sudo` or change system configuration, accounts, services, or production paths.

## 1. Introduction

File test operators let a Bash script ask focused questions about a path: Does it exist? Is it a regular file or directory? Can the current user read, write, or execute/search it? Is a file nonempty? Is the path a symbolic link? Linux administrators use these checks before processing configuration, reviewing logs, preparing backups, or validating deployment prerequisites.

File tests describe what Bash can observe at the time of the test. They do not prove that a later operation will succeed, that a file has valid content, or that a destructive operation is authorized.

## 2. Learning objectives

By the end of this lesson, you can:

- Explain and use `-e`, `-f`, `-d`, `-r`, `-w`, `-x`, `-s`, `-L`, and `-h`.
- Distinguish an existing path, a regular file, a directory, an empty file, and a nonempty file.
- Explain how symbolic links, including broken links, affect path tests.
- Explain how permissions on files differ from permissions on directories.
- Quote paths correctly, including paths containing spaces.
- Combine file tests with `&&`, `||`, and `!` using Bash `[[ ]]`.
- Explain the differences between `test`, `[ ]`, and `[[ ]]`.
- Build and test a safe preflight check without performing a backup.

## 3. Why this matters to a Linux System Administrator

An administrative script should check that an expected configuration file is readable before attempting to parse it, that a backup destination is a writable directory, and that an archive exists and is nonempty before a later verification step. Checking object type matters: a directory named `settings.conf` is not a regular configuration file, and a zero-byte log may not contain the expected records.

These checks are a preflight, not a guarantee. A path can change after the check, access controls can change, a filesystem can fill, or a program can still reject the content. Use checks to give useful early feedback, then handle and report errors from the actual operation too.

## 4. Real-world scenario

An infrastructure team is preparing a fictional deployment and backup job. Before any job is allowed to proceed, its script should confirm that a source directory and configuration file are present, that the configuration is readable and nonempty, and that the destination is a directory the current user can write to. The lesson examples model these checks with disposable files under a temporary directory. They never run a deployment or backup.

## 5. Detailed technical explanation

### Paths: absolute and relative

An **absolute path** starts at `/`, the filesystem root, such as `/etc/ssh/sshd_config`. A **relative path** is interpreted from the process's current working directory, such as `config/app.conf`. `$PWD` normally names the current working directory. A relative path in a script is not automatically relative to the script's own directory.

For `test` and `[ ]`, quote a path variable so it remains one argument:

```bash
[ -f "$configuration_file" ]
```

Without quotes in `test` or `[ ]`, a path containing spaces can split into multiple arguments, and wildcard characters can expand to filenames. Bash `[[ ... ]]` suppresses ordinary word splitting and pathname expansion, but consistently quoting expansions is still recommended for readability and to avoid surprises as code changes. Quoting preserves a path as one value; it does not make an invalid path valid.

`-e` can return false when any parent directory cannot be searched by the process, even when the final object exists. Access checks generally use the process's effective user and group credentials; the exact result can also be affected by ACLs and host policy.

### Regular files, directories, existence, and size

| Operator | Meaning and how it works | Positive example and expected result | Negative example and expected result | Administrator use |
|---|---|---|---|---|
| `-e PATH` | True when `PATH` resolves to an existing filesystem object. A symbolic link is followed to its target; a broken link therefore fails `-e`. | `[[ -e "$present_path" ]]` prints `Path exists.` when the target exists. | `[[ -e "$missing_path" ]]` prints `Path is missing.` for an absent path or broken link. | Detect a missing prerequisite before trying to open it. |
| `-f PATH` | True when the resolved object is a regular file. It follows symbolic links, so a link to a regular file can pass. | A file containing a fictional application setting passes and prints `Regular file.` | A directory fails and prints `Not a regular file.` | Require a configuration or log input to have regular-file type. |
| `-d PATH` | True when the resolved object is a directory. It follows a symbolic link to a directory. | A prepared backup directory prints `Directory.` | A regular file or missing path prints `Not a directory.` | Check source and destination object types. |
| `-s PATH` | True when the resolved object exists and has a size greater than zero bytes. It is not a regular-file test; combine it with `-f` when a nonempty regular file is required. | A file containing `mode=full` prints `File is nonempty.` | A zero-byte file or missing path prints `File is empty or missing.` | Reject an empty configuration or archive before further validation. |

`-e` answers only an existence question. It does not show that the path is the expected type, readable, well-formed, current, or safe to process. A regular file can contain invalid data, and a directory can have a filename that looks like a configuration file.

### Permissions and access checks

`-r`, `-w`, and `-x` ask whether the process can access the path at the time of the test. Bash file access tests generally use the process's **effective user and group credentials**. The answer depends on those credentials, ownership, mode bits, ACLs, mount options, and other system policy. It is not a prediction that a later operation must succeed.

| Operator | Meaning and how it works | Positive example and expected result | Negative example and expected result | Administrator use |
|---|---|---|---|---|
| `-r PATH` | True when the current user can read the resolved path. For a file, reading also requires access through parent directories. | A readable fictional config prints `Readable by this process.` | A missing or inaccessible path prints `Not readable by this process.` | Check config/log readability before parsing or reporting. |
| `-w PATH` | True when the current process can write the resolved path. A writable file is not the same as a writable directory; creating a new file generally needs both write and search access on its parent directory. | A writable temporary destination directory prints `Writable by this process.` | A missing or inaccessible path prints `Not writable by this process.` | Check a backup/deployment destination before attempting output. |
| `-x PATH` | For a regular file, true when the current user may execute it. For a directory, true when the current user may search/traverse it. | An admin script with an execute bit prints `Executable.`; a searchable directory prints `Directory is searchable.` | A non-executable regular file prints `Not executable.` | Check whether a tool script can be invoked, or whether a directory can be traversed. |

Files and directories use permissions differently. File read permission permits reading file contents; file write permission permits modifying contents; file execute permission permits execution (subject to the file format and other controls). A directory's read permission permits listing names, while its write permission permits changing directory entries when the needed other permissions are present. Directory execute permission means **search/traversal**: resolving a name inside it or passing through it. A directory can be searchable without being listable. Directory `-w` alone does not guarantee a file can be created inside it; search permission is generally needed too, and the actual creation can still fail.

Root may see different results from an ordinary user because its credentials and Linux capabilities can bypass many discretionary permission checks. On Linux, execute checks have nuances: for a regular file, root generally still needs at least one execute bit set; directory traversal and read/write checks may be permitted despite ordinary mode bits. macOS and other Unix-like systems have their own access-control details. Do not design an authorization policy around a permission test's result under root.

Even a successful `-r`, `-w`, or `-x` check can become stale before the next command (a time-of-check/time-of-use race). The operation itself remains authoritative: check its exit status and report errors. ACLs, SELinux, filesystem state, mount settings, quotas, and races can also affect the operation. Never use these tests alone to authorize account deletion or another destructive action.

### Symbolic links, including broken links

A symbolic link stores a path to another object. `-L` and `-h` inspect the **final path component** and test whether it is a symbolic link; they both return true for a link whose target exists and for a **broken symbolic link** whose target is missing. In Bash, `-h` is a synonym for `-L`; use `-L` for clarity.

`-e` normally follows a symbolic link and asks whether its target exists. Therefore, a broken symbolic link makes `-e` false while `-L` and `-h` are true. By contrast, `-f`, `-d`, and the access tests follow a link to its target. If a policy rejects a symbolic link in the supplied path's final component, test `! -L "$path"` separately; `-f` by itself does not reject a link to a regular file. This check does not reject symbolic links in parent path components; resolving the path may still traverse them.

A trailing slash can change path resolution: it asks the system to resolve the preceding component as a directory, and a symbolic link to a directory may be followed before `-L` tests the final component. The Lesson 08 exercise therefore rejects supplied paths ending in `/`, except the exact root path `/`, and reports that policy separately from the file tests. Its policy only concerns the supplied path string and final component; symbolic links in parent components remain outside scope, so this is not a comprehensive filesystem security boundary.

```bash
if [[ -L "$candidate" ]]; then
    printf '%s\n' 'Path is a symbolic link.'
elif [[ -e "$candidate" ]]; then
    printf '%s\n' 'Path exists and is not a symbolic link.'
else
    printf '%s\n' 'Path is missing.'
fi
```

The order matters when classifying a broken link: checking only `-e` would report it as missing without revealing that a link object is present.

### Test syntax and combining conditions

`test EXPRESSION` and `[ EXPRESSION ]` are command forms. The `[` character is the command name and `]` is a required final argument, so spaces are required:

```bash
test -f "$configuration_file"
[ -f "$configuration_file" ]
```

`[[ EXPRESSION ]]` is Bash conditional syntax. It suppresses ordinary word splitting and pathname expansion within the expression, supports grouping and `&&` / `||`, and is the preferred form in this Bash lesson. `[[ ]]` is not POSIX `sh` syntax. Quote variable expansions in all forms as a consistent coding practice, and as a requirement for safe arguments in `test` and `[ ]`.

```bash
if [[ -f "$configuration_file" && -r "$configuration_file" && -s "$configuration_file" ]]; then
    printf '%s\n' 'Configuration is a readable, nonempty regular file.'
fi
```

- `&&` means AND: every test in the group must succeed.
- `||` means OR: the condition succeeds when at least one side succeeds.
- `!` negates the following test: `! -e "$path"` is true when the path does not exist.
- Parentheses can group expressions inside `[[ ... ]]`; escape them as `\(` and `\)` when using the external-style `test`/`[ ]` grammar, or use separate conditions for clarity.

Within `[[ ... ]]`, `&&` and `||` use short-circuit evaluation from left to right. With `A && B`, Bash does not evaluate `B` if `A` is false because the result is already false. With `A || B`, Bash does not evaluate `B` if `A` is true because the result is already true. Keep tests free of side effects; use this behavior to avoid unnecessary checks, not to hide work that must always happen.

An `if` statement branches on command status: status 0 means the test succeeded, and nonzero means it did not. The `then` block runs for a true test. `else` handles the false result, and `fi` ends the conditional. For reusable test syntax and quoting, see [Lesson 06: String Test Operators](../06-string-test-operators/README.md); for integer comparisons, see [Lesson 07: Numeric Test Operators](../07-numeric-test-operators/README.md).

### Optional independent-study file operators

These operators are not required for the classroom demonstrations. They are useful when inspecting specialized filesystem objects. A positive or negative example below is an expression to test against a controlled object; expected messages indicate the corresponding branch.

| Operator | Meaning, mechanism, and administrator use | Positive / expected output | Negative / expected output |
|---|---|---|---|
| `-nt` | `FILE1 -nt FILE2` is true when FILE1 is newer than FILE2 by modification time, or when FILE1 exists and FILE2 does not. Useful for deciding whether a generated configuration needs refresh; timestamp comparison does not prove content correctness. | `[[ "$new_file" -nt "$old_file" ]]` → `First file is newer.` | Reverse the two existing files → `First file is not newer.` |
| `-ot` | `FILE1 -ot FILE2` is true when FILE1 is older than FILE2 by modification time, or when FILE2 exists and FILE1 does not. Useful for identifying a stale generated file. | `[[ "$old_file" -ot "$new_file" ]]` → `First file is older.` | Reverse the existing files → `First file is not older.` |
| `-ef` | `FILE1 -ef FILE2` is true when both names refer to the same device and inode (the same filesystem object). Hard links normally pass; two separate copies do not. Useful when checking whether two paths alias the same object. | `[[ "$original" -ef "$hard_link" ]]` → `Paths name the same object.` | Compare the original with an independent copy → `Paths name different objects.` |
| `-b` | True when the resolved path is a block device, which transfers data in blocks. Administrators may identify a storage device, but should not probe or modify real devices during this lesson. | A deliberately supplied block-device fixture in an isolated Linux test → `Block device.` | A regular file → `Not a block device.` |
| `-c` | True when the resolved path is a character device, which transfers data as a stream of characters. Device nodes require care and are not created by this lesson. | A deliberately supplied character-device fixture in an isolated Linux test → `Character device.` | A regular file → `Not a character device.` |
| `-p` | True for a named pipe (FIFO), a filesystem object used for process-to-process streaming. Useful when validating a pipeline endpoint. | A named pipe created only in a private test directory → `Named pipe.` | A regular file → `Not a named pipe.` |
| `-S` | True for a Unix-domain socket filesystem object. It does not prove a service is healthy or accepting connections. Useful for a preliminary local socket-path check. | A known socket path in a controlled test → `Socket.` | A regular file → `Not a socket.` |

Optional operators are Bash-supported file tests. Device nodes, pipes, sockets, and timestamps vary by platform and test setup; use a RHEL-compatible Linux lab for the intended filesystem demonstrations. Do not create, open, or modify system device nodes.

### Operator-specific mistakes and troubleshooting

| Operator | Common mistake | Troubleshooting |
|---|---|---|
| `-e` | Treating existence as proof of the required type, or assuming a broken link passes. | Compare `-L` with `-e`, then test the required type with `-f` or `-d`. |
| `-f` | Assuming it rejects symlinks or accepts directories. | Test `-L` separately for link policy; use `-d` for a directory. |
| `-d` | Assuming the path itself is a directory rather than a link to one. | Check `-L` first when the distinction matters. |
| `-r` | Assuming root and an ordinary user get the same answer. | Repeat only with an authorized account against a temporary fixture and check parent-directory traversal. |
| `-w` | Testing a writable file when the operation needs to create a new file in its parent directory. | Test the destination directory and handle the actual create/write command's status. |
| `-x` | Reading directory execute permission as permission to list names. | Check `-r` separately for listing; `-x` is search/traversal on directories. |
| `-s` | Treating a nonempty directory or special object as a nonempty regular file. | Combine `-f` and `-s` when the policy requires a regular file with bytes. |
| `-L` | Assuming the target must exist for the link test to succeed. | Compare with `-e`; a broken link passes `-L` but fails `-e`. |
| `-h` | Assuming it means something different from `-L`. | Treat it as the Bash synonym for `-L`; use `-L` for clearer scripts. |
| `-nt` | Treating a newer timestamp as proof that content is valid or changed meaningfully. | Compare only controlled fixture files and validate content separately. |
| `-ot` | Reversing the operands and describing the wrong file as older. | Read the expression as “left operand is older than right operand”; compare known test files. |
| `-ef` | Assuming equal contents mean the paths identify the same object. | Compare an original and a hard link with `-ef`, then compare a separate copy. |
| `-b` | Testing for any file instead of a block device. | Use a known instructor-provided disposable Linux fixture; never experiment on a real device. |
| `-c` | Confusing a character device with a regular file or block device. | Use a known controlled Linux fixture and do not create or alter system device nodes. |
| `-p` | Assuming any pipe syntax or regular file is a named pipe. | Test only a named-pipe fixture created under a temporary directory. |
| `-S` | Assuming a socket pathname proves its service is healthy. | Treat it as object-type detection only; a separate safe connection check is needed to assess service behavior. |

## 6. Syntax breakdown

```bash
configuration_file='/tmp/fictional-app.conf'

if [[ -e "$configuration_file" && -f "$configuration_file" &&
      -r "$configuration_file" && -s "$configuration_file" ]]; then
    printf '%s\n' 'Configuration exists, is a regular file, is readable, and is nonempty.'
else
    printf '%s\n' 'Configuration is missing or does not meet the preflight checks.'
fi
```

- `configuration_file=...` assigns a sample path; do not put spaces around the assignment `=`.
- `[[ ... ]]` starts and ends a Bash conditional expression.
- `-e`, `-f`, `-r`, and `-s` are file test operators.
- `"$configuration_file"` is a quoted variable expansion, passed as one path even if it contains spaces.
- `&&` requires all four tests to succeed.
- `if`, `then`, `else`, and `fi` choose and close the result branches.
- `printf '%s\n'` prints a fixed message and a newline; it does not interpret the message as a format string.

This syntax is illustrative, not an instruction to create `/tmp/fictional-app.conf`. The runnable examples use their own temporary directories.

## 7. Command, operator, and special syntax explanations

| Syntax / command | Meaning and practical effect |
|---|---|
| `-e PATH` | Succeeds if the path resolves to an existing object; follows symbolic links. A broken link does not pass. |
| `-f PATH` | Succeeds if the resolved object is a regular file; a symlink to a regular file can pass. |
| `-d PATH` | Succeeds if the resolved object is a directory; a symlink to a directory can pass. |
| `-r PATH`, `-w PATH`, `-x PATH` | Test current-process read, write, and execute/search access. Results depend on identity and access-control policy. |
| `-s PATH` | Succeeds if the resolved object has nonzero size. It does not prove regular-file type or valid contents. |
| `-L PATH`, `-h PATH` | Succeeds if the path itself is a symbolic link, including a broken link. The two forms are synonyms in Bash. |
| `FILE1 -nt FILE2`, `FILE1 -ot FILE2`, `FILE1 -ef FILE2` | Optional timestamp and object-identity comparisons described in section 5. |
| `-b`, `-c`, `-p`, `-S` | Optional block device, character device, named pipe, and socket tests. |
| `test EXPR` | Runs a test expression as a command. Exit status 0 means true; nonzero means false. |
| `[ EXPR ]` | `test` command spelling. `[` and `]` are separate tokens with required spaces; quote expansions. |
| `[[ EXPR ]]` | Bash conditional expression. Supports file tests, logical combination, and grouping without ordinary word splitting or pathname expansion. |
| `&&`, `||`, `!` | Within `[[ ]]`, AND, OR, and logical negation. Outside it, `&&` / `||` can also join commands; context determines their role. |
| `mktemp -d` | `mktemp` creates a uniquely named temporary object; `-d` requests a directory. The examples capture its output and check both command success and that the returned path is nonempty before using it. |
| `$(COMMAND)` | Command substitution: runs a command and replaces this syntax with its standard output. `practice_dir=$(mktemp -d)` stores the generated directory path. |
| `if ! COMMAND; then ... fi` | Runs COMMAND as the condition; `!` reverses its status, so the `then` block handles a failure. The examples use this to stop before using a path or fixture that could not be created. |
| `cleanup() { COMMANDS; }` | Defines a Bash function named `cleanup`; the empty parentheses mean it takes no arguments, and braces enclose its commands. The examples keep this function focused on restoring a restricted fixture, removing the temporary directory, reporting cleanup errors, and choosing the final status. |
| `local NAME=VALUE` | Creates a variable limited to the current function. `original_status` and `cleanup_status` do not overwrite similarly named variables outside `cleanup`. |
| `$?` | Expands to the previous command's exit status. The first cleanup-function command, `local original_status=$?`, captures the script's status before cleanup commands can change it. |
| `trap cleanup EXIT` | Registers the function name `cleanup` to run when Bash exits. `EXIT` is the shell-exit condition; Bash calls the function with the script's current exit status available as `$?`. |
| `trap - EXIT` | Removes the EXIT trap. The cleanup function does this before it eventually runs `exit`, preventing recursive cleanup. |
| `trap 'COMMANDS' EXIT` | An alternate trap form that stores commands as text. Single quotes defer expansion such as `"$practice_dir"` until the trap runs. The examples use `trap cleanup EXIT` so the cleanup steps stay in a named function. |
| `>` | Redirects a command's standard output into a file, creating it or replacing its previous contents. The examples use it only for fictional files under the temporary directory and check the whole `printf` command for failure. |
| `>&2` | Redirects standard output to file descriptor 2, standard error. Setup errors therefore appear on the error stream rather than looking like normal results. |
| `printf '%s\n' TEXT` | Prints text followed by a newline. `%s` treats the supplied text as a string. |
| `mkdir -p PATH` | Creates the named directory and missing parent directories; `-p` avoids an error if those directories already exist. In examples the path is inside the private temporary directory. |
| `touch PATH` | Creates an empty file if absent or updates its modification time if present. Examples use it only to create empty fictional fixtures. |
| `chmod 600 PATH` | Sets owner read/write permission and removes group/other permissions. On a directory, it also removes search permission because no execute bit remains. |
| `chmod 000 PATH` | Removes read, write, and execute/search permission bits for owner, group, and other. Root or other privileged identities may still pass an access test. |
| `chmod 700 PATH` | Grants the owner read, write, and execute permission and removes group/other permissions. On a regular file, execute means it may be invoked subject to its contents and other controls; on a directory, execute means search/traversal. The examples also use it to restore temporary directories. |
| `chmod 500 PATH` | Grants the owner read and execute/search permission but removes write permission. Used for the fictional backup destination directory. |
| `chmod u+rwx PATH` | Adds read, write, and execute/search permission for the owning user (`u`). Examples restore this on restricted temporary directories before cleanup. |
| `ln -s TARGET LINK` | Creates a symbolic link named LINK pointing to TARGET. Examples use only temporary paths. |
| `rm -rf -- "$practice_dir"` | Removes that exact temporary directory tree; `-r` is recursive, `-f` avoids prompts for missing entries, and `--` marks the end of options so later text is treated as a path. Used only in the `EXIT` cleanup for a nonempty path returned by this script's successful `mktemp -d`; never copy it with an unverified path. |
| `exit 1` | Stops the example with status 1 to report setup failure. It is not used for a file-test result that is intentionally being demonstrated. |
| `-z STRING` | Succeeds when the string is empty. The setup guard uses `[[ -z "$practice_dir" ]]` to reject an empty `mktemp` result; see [Lesson 06](../06-string-test-operators/README.md) for string tests. |

All examples use `#!/usr/bin/env bash` to ask the environment to locate Bash. They check `mktemp -d` success and the nonempty returned path, then register cleanup immediately. The cleanup function refuses to run `rm` if the path variable is empty, and otherwise operates only on the captured temporary directory. Examples 05 and 06 also restore permissions on their restricted fixture directory inside the function before removal. Every fixture-creation command is checked; on setup failure the script prints an error to standard error and exits with status 1, which still triggers cleanup. `rm -rf` is confined to the captured temporary path; no example uses `sudo` or changes production files.

The cleanup function captures `$?` immediately, disables its own EXIT trap, and records restoration/removal failures. It prints a meaningful error to standard error for a failed permission restoration or failed `rm`. If the script already has a nonzero status, cleanup preserves it. If the script was otherwise successful but cleanup fails, the function exits 1; only successful execution and cleanup preserve status 0. `exit "$original_status"` returns the status captured before cleanup.

The function definition does not run cleanup by itself; `trap cleanup EXIT` invokes its name when the script exits. General function design is covered later in the curriculum. For this lesson, focus on how this small, no-argument cleanup helper protects temporary practice data and preserves meaningful exit status; students do not need to add this cleanup function to the exercise script.

The `>` redirection creates fictional fixtures; the `>&2` redirection separates setup errors from normal output. `if ! COMMAND`, traps, and these simple redirections are introduced only as needed for safe demonstrations. More advanced error handling and redirection will receive dedicated coverage in later lessons.

## 8. Practical examples

The 12 scripts are in [`examples/`](examples/). Each script creates fictional fixtures in its own temporary directory, prints results, and uses an EXIT cleanup function to remove only that directory. Run a script with `bash PATH`; no executable bit is required for that form.

1. [`01-path-existence.sh`](examples/01-path-existence.sh) — check a fictional configuration path with `-e`.
2. [`02-regular-file-check.sh`](examples/02-regular-file-check.sh) — distinguish a regular configuration file from a directory with `-f`.
3. [`03-directory-check.sh`](examples/03-directory-check.sh) — check a backup directory with `-d`.
4. [`04-readable-file-check.sh`](examples/04-readable-file-check.sh) — check fictional application-log readability with `-r`.
5. [`05-writable-file-check.sh`](examples/05-writable-file-check.sh) — check temporary destination access with `-w`.
6. [`06-executable-file-check.sh`](examples/06-executable-file-check.sh) — check an administrative helper and directory traversal with `-x`.
7. [`07-nonempty-file-check.sh`](examples/07-nonempty-file-check.sh) — distinguish empty and nonempty configuration files with `-s`.
8. [`08-symbolic-link-check.sh`](examples/08-symbolic-link-check.sh) — compare `-e`, `-L`, and `-h`, including a broken link.
9. [`09-combined-file-tests.sh`](examples/09-combined-file-tests.sh) — demonstrate positive and negative AND/OR configuration checks.
10. [`10-negated-file-tests.sh`](examples/10-negated-file-tests.sh) — use `!` to report a missing backup marker.
11. [`11-paths-with-spaces.sh`](examples/11-paths-with-spaces.sh) — quote paths with spaces in a fictional deployment tree.
12. [`12-file-and-directory-validation.sh`](examples/12-file-and-directory-validation.sh) — independently check fictional application-log review prerequisites.

### Independent study: optional operators

After the required examples, read the optional operator table in section 5 and, where your platform supports it, test `-nt`, `-ot`, and `-ef` using two temporary files. Test `-b`, `-c`, `-p`, and `-S` only with controlled Linux objects provided by an instructor or already available in a disposable lab. Do not access or modify real device nodes, service sockets, or production paths.

## 9. Expected output

Run each command from the repository root. Output below is the actual normal result observed on macOS with Bash 5.3.20 as an ordinary user (effective UID 501). Unique temporary directory names are not printed.

### 1. Path existence

Command:

```bash
bash 01-lessons/bash/08-file-test-operators/examples/01-path-existence.sh
```

Expected output:

```text
Path exists: fictional application configuration.
Missing path correctly reported.
```

The first line demonstrates `-e` on a created file; the second demonstrates false for a missing path.

### 2. Regular-file check

Command: `bash 01-lessons/bash/08-file-test-operators/examples/02-regular-file-check.sh`

```text
Configuration is a regular file.
Backup directory correctly fails the regular-file test.
```

The file passes `-f`; the directory does not.

### 3. Directory check

Command: `bash 01-lessons/bash/08-file-test-operators/examples/03-directory-check.sh`

```text
Backup destination is a directory.
Application log correctly fails the directory test.
```

The destination passes `-d`; the regular log fixture does not.

### 4. Readability

Command: `bash 01-lessons/bash/08-file-test-operators/examples/04-readable-file-check.sh`

Observed normal output:

```text
Existing readable log: readable by this process.
Mode 600 log: readable by this process.
Mode 000 log: not readable by this process.
Missing log: not readable by this process.
```

The mode-600 file belongs to the running user, so its owner can read it. On macOS as this ordinary user, the mode-000 test returned false. Students should run this example as a regular user to observe ordinary read restrictions. Root or another privileged identity may bypass those restrictions and report the mode-000 file readable; use the script's actual message rather than assuming it must fail.

### 5. Writability

Command: `bash 01-lessons/bash/08-file-test-operators/examples/05-writable-file-check.sh`

Observed normal output:

```text
Existing backup directory: writable by this process.
Mode 500 directory: not writable by this process.
Mode 500 directory: searchable by this process.
Missing directory: not writable by this process.
```

Mode 500 leaves owner read/search access but removes write access, so the ordinary user fails `-w` and passes `-x`. A privileged identity may pass `-w` despite mode bits. The trap restores owner `rwx` on the restricted temporary directory before removing the practice tree.

### 6. Executability and directory search

Command: `bash 01-lessons/bash/08-file-test-operators/examples/06-executable-file-check.sh`

Observed normal output:

```text
Mode 700 regular file: executable by this process; file was not run.
Mode 600 regular file: not executable by this process.
Searchable directory: searchable by this process.
Mode 600 directory: not searchable by this process.
```

Mode 700 gives the file owner an execute bit; mode 600 gives the notes file no execute bit. The directories demonstrate search permission. Root may pass the mode-600 directory's `-x` test. Passing `-x` only reports access permission: it does not prove that the file contains a valid executable program. The fictional helper is never run, and the trap restores the restricted directory before cleanup.

### 7. Nonempty file

Command: `bash 01-lessons/bash/08-file-test-operators/examples/07-nonempty-file-check.sh`

```text
Nonempty configuration detected.
Zero-byte configuration correctly fails the size test.
```

The populated fixture passes `-s`; the zero-byte fixture fails it.

### 8. Symbolic links

Command: `bash 01-lessons/bash/08-file-test-operators/examples/08-symbolic-link-check.sh`

```text
Working symbolic link: -e=true, -L=true, -h=true.
Broken symbolic link: -e=false, -L=true, -h=true.
```

The working target exists; the broken link itself still exists even though its target does not.

### 9. Combined AND/OR conditions

Command: `bash 01-lessons/bash/08-file-test-operators/examples/09-combined-file-tests.sh`

```text
AND passed: application and logging configurations are ready.
AND failed as expected: a required configuration is missing.
OR passed: a regional override is available.
OR failed as expected: neither override is available.
```

The two AND checks require both designated configuration conditions. The OR checks pass when at least one of two alternative override paths is readable. “Failed” here describes a deliberately false file-test condition, not a script setup failure; the example reports these outcomes and exits successfully.

### 10. Negated file test

Command: `bash 01-lessons/bash/08-file-test-operators/examples/10-negated-file-tests.sh`

```text
No completion marker exists; a backup is not being claimed.
Existing marker correctly makes the negated test false.
```

`! -e` is true for the absent marker and false for the existing one.

### 11. Paths with spaces

Command: `bash 01-lessons/bash/08-file-test-operators/examples/11-paths-with-spaces.sh`

```text
Quoted paths with spaces passed the deployment checks.
```

Quoting keeps each space-containing path as one value.

### 12. Application-log review prerequisites

Command: `bash 01-lessons/bash/08-file-test-operators/examples/12-file-and-directory-validation.sh`

```text
PASS: application log path is a directory.
PASS: application log is a regular file.
PASS: application log is readable by this process.
PASS: maintenance marker is not a symbolic link.
Log review prerequisites: READY. No log was read or processed.
```

Each condition is reported separately and contributes to readiness. The script does not read or process log content.

For examples 04–06, identity or host policy can change the permission-test lines; the expected alternatives are described with each example. A script can successfully report that a file test was false and still exit with status 0: a negative test result is the demonstration, not a setup failure. Setup failures print `ERROR` on standard error and exit 1, which triggers cleanup. Cleanup reports permission-restoration and `rm` failures on standard error; a cleanup failure changes a previously successful status to 1, but preserves an earlier nonzero script status.

## 10. Required live classroom demonstrations

Keep all required demonstrations to **15 minutes**:

| Time | Demonstration | Suggested script and student activity |
|---|---|---|
| 4 minutes | `-e`, `-f`, and `-d` | Run examples 01–03. Before each result, predict whether a file, directory, and missing path meet the test. |
| 4 minutes | `-r`, `-w`, and `-x` | Run examples 04–06 as a regular user. Identify which credentials are being tested and distinguish file execution from directory search. |
| 3 minutes | `-s`, `-L`, and broken links | Run examples 07–08. Predict why the broken link fails `-e` but passes `-L` and `-h`. |
| 4 minutes | Combined and negated tests | Run examples 09–10. Predict the result of AND and `!` before execution. |

### Required independent study

Run examples 11–12 and complete the full [`backup_preflight_check.sh` exercise](exercises/README.md). Practice quoting a path with spaces and explain why each validation is reported independently.

### Optional independent practice

Explore the optional operators in section 5, compare `test`, `[ ]`, and `[[ ]]` with fictional paths, and consider how an access-control list or root identity can affect permission results. Do not test against production resources.

## 11. Common mistakes

| Mistake | Why it happens | Better approach |
|---|---|---|
| Using `-e` as proof that a path is a configuration file | `-e` checks existence, not object type or content. | Combine `-e` with `-f` and other required checks. |
| Using `-f` to reject all symbolic links | `-f` follows a link to a regular file. | If policy rejects links, test `! -L` as a separate condition. |
| Assuming a broken link is absent | `-e` follows the target and returns false. | Test `-L` before classifying a path as missing. |
| Treating `-s` as a regular-file test | Nonzero size does not establish object type. | Use `-f && -s` when requiring a nonempty regular file. |
| Forgetting quotes around a path variable in `test` or `[ ]` | Word splitting and wildcard expansion can change the test arguments. | Quote consistently: `[[ -f "$path" ]]` or `[ -f "$path" ]`. |
| Checking `-x` on a directory as “can run it” | Directory execute permission means search/traversal. | Explain object type when interpreting `-x`. |
| Assuming a permission test predicts the later operation | Permissions or the object can change; other controls can deny access. | Perform the operation safely and check its actual status. |
| Assuming `-r`/`-w` results are identical as root | Root credentials and host controls can change access-test results. | Test as the intended account in an isolated environment. |
| Writing `[[-f "$path"]]` or `[ -f"$path" ]` | Conditional tokens require correct spacing. | Write `[[ -f "$path" ]]` or `[ -f "$path" ]`. |
| Expecting `[ ]` and `[[ ]]` to be interchangeable in `sh` | `[[ ]]` is Bash syntax. | Use the shebang's Bash interpreter, or portable `test` / `[ ]` syntax. |

## 12. Troubleshooting

| Symptom | Likely cause | Actionable diagnostic steps |
|---|---|---|
| A path with spaces reports missing | The unquoted expansion split into multiple words. | Print the quoted variable with `printf '<%s>\n' "$path"` and quote it in the test. |
| `-e` is false while a link exists | The symbolic link target is missing or inaccessible through a parent path. | Compare `[[ -L "$path" ]]` and `[[ -e "$path" ]]`; inspect only the controlled fixture's target. |
| `-f` is true for a symlink | `-f` follows the link and its target is regular. | Add an explicit `! -L` test if local policy requires direct regular files. |
| `-r` or `-w` differs between users | Access depends on current credentials, ACLs, mode bits, mount, and policy. | Confirm which account runs the script and repeat only with an authorized test account and temporary fixture. |
| A permission check succeeds but a write fails | State changed, parent directory access differs, storage is full, or another control denied it. | Check the actual command's exit status and report its error; do not rely on the earlier check alone. |
| A directory passes `-x` but cannot be listed | Search and read permissions have different meanings. | Explain that `-x` permits name traversal; `-r` is relevant to listing names. |
| An empty file passes `-f` but fails `-s` | It is a regular file with zero bytes. | This is expected; require both `-f` and `-s` when content is required. |
| `[[ ... ]]` fails under `sh` | `[[ ]]` is Bash-specific. | Run with `bash script.sh` and retain the Bash shebang. |
| Temporary fixture setup fails | `mktemp -d` could not create a directory, or a later setup command failed. | Check the setup branch and error message; do not proceed with an unset temporary path. |

## 13. Student exercise

### Required independent practice: `backup_preflight_check.sh`

Create `03-exercises/session-01/backup_preflight_check.sh` using the requirements, hints, 30-case validation matrix, troubleshooting guide, reflection questions, and Git workflow in [`exercises/README.md`](exercises/README.md). Report all 13 file checks independently, report trailing-slash policy failures, and determine whether the fictional backup is ready. The script must **never perform an actual backup**. The brief defines final-component link and path-format policies and does not provide a complete solution or finished student script. Twenty-seven matrix cases are required student tests; three privileged-user cases are optional instructor-led demonstrations.

## 14. Validation instructions

From the repository root, check every example individually:

```bash
for script in 01-lessons/bash/08-file-test-operators/examples/*.sh
do
    printf '\n%s\n' "$script"
    bash -n "$script" || break
    shellcheck "$script" || break
done
```

Each file is a separate Bash program, so it must be parsed and linted individually; a clean result for one script says nothing about another. `bash -n PATH` parses without running the script. `shellcheck PATH` reports likely Bash mistakes. The loop prints the current filename and stops at the first failure; inspect the diagnostic and rerun that file's failing command directly. Then run each example with `bash PATH` and check its positive and negative output and temporary-fixture cleanup. Run the exercise's 30-case matrix on the Linux lab: complete the 27 required student cases and leave cases 21, 23, and 25 to an optional instructor-led demonstration. Record observed outcomes rather than assuming them. macOS may not provide Linux-specific device nodes or identical permission behavior.

## 15. Acceptance criteria

- [ ] All 20 sections in this lesson are present.
- [ ] Each required operator `-e`, `-f`, `-d`, `-r`, `-w`, `-x`, `-s`, `-L`, and `-h` is individually explained with positive and negative outcomes.
- [ ] Broken symbolic-link behavior is correctly distinguished for `-e`, `-L`, and `-h`.
- [ ] Absolute/relative paths, object types, permissions, root differences, and spaces are explained.
- [ ] `test`, `[ ]`, and `[[ ]]`, plus `&&`, `||`, and `!`, are explained.
- [ ] All 12 safe example scripts check temporary-directory creation and every fixture-creation command.
- [ ] Each script defines a cleanup function that captures the prior status, guards an empty path, disables its EXIT trap, restores permissions where needed, and reports restoration/removal errors.
- [ ] Cleanup preserves an earlier nonzero status, returns 1 for cleanup failure after normal execution, and returns 0 when both execution and cleanup succeed.
- [ ] Cleanup is registered immediately after temporary-directory creation succeeds and is restricted to that script's temporary directory.
- [ ] All 12 scripts pass individual Bash syntax and ShellCheck validation and produce the documented results.
- [ ] The exercise brief has 13 independent file checks, trailing-slash path policy, and 30 matrix cases: 27 required student tests and three optional instructor-led privileged-user demonstrations.
- [ ] This lesson has 22 knowledge-check questions and seven Copilot learning prompts.
- [ ] The exercise has 13 reflection questions and seven Copilot learning prompts.
- [ ] The Git checkpoint preserves the personal workstation → personal fork → Linux lab workflow.
- [ ] The connection to `poofuser.sh` explains both the value and limits of file tests.

## 16. Knowledge check

Answer without running a command first; then use a temporary fixture to verify your reasoning.

1. What does `-e` test, and what does it not establish?
2. How does an absolute path differ from a relative path?
3. Does `-f` return true for a directory?
4. What is the difference between an empty file and a missing path?
5. Which operator checks whether a path resolves to a directory?
6. What does `-s` mean, and why should it often be combined with `-f`?
7. Which user does `-r` evaluate?
8. What does directory execute permission mean?
9. Why might `-w` produce a different result under root?
10. Why is a successful `-w` test not a guarantee that a later write succeeds?
11. What happens when `-e` tests a broken symbolic link?
12. Which two operators identify the symbolic link itself?
13. Why can a symlink to a regular file pass `-f`?
14. Why must a path variable be quoted?
15. What is the difference between `test`, `[ ]`, and `[[ ]]`?
16. In `[[ -f "$file" && -r "$file" ]]`, what does `&&` require?
17. How does `! -e "$path"` differ from `-e "$path"`?
18. What will `-x` mean when the tested path is a directory?
19. Why does file existence alone not prove a file is suitable for processing?
20. When might an administrator use `-L` to enforce a path policy?
21. What do `-nt`, `-ot`, and `-ef` compare?
22. Which operators test block devices, character devices, named pipes, and sockets?

## 17. Copilot learning prompts

These prompts support reasoning and troubleshooting. Do not ask Copilot to write the complete exercise solution.

1. “Quiz me on `-e`, `-f`, and `-d` using fictional configuration and backup paths. Ask me to predict each result before explaining.”
2. “Explain why a broken symbolic link can pass `-L` but fail `-e`, then give me a different example to reason through.”
3. “Review my explanation of file and directory permissions. Ask me what directory execute permission means.”
4. “Give me a path containing spaces and ask me to identify how unquoted expansion changes the test.”
5. “Help me design positive and negative tests for a preflight check without writing the script.”
6. “Look at my own validation matrix and ask questions that help me find missing path types or permission cases.”
7. “Explain the limits of `-r` and `-w` checks, especially when the process runs as root.”

## 18. Git checkpoint

Use the approved **Personal workstation → Personal GitHub fork → Linux lab** workflow. This is a submission checkpoint, not a standalone Git course. Use your assigned student branch and never push to the instructor repository.

### Personal workstation: verify branch and personal fork

```bash
git branch --show-current
git remote -v
git status --short
```

`git branch --show-current` prints the checked-out local branch. `git remote -v` prints fetch and push URLs; confirm `origin` is your personal fork. `git status --short` lists changed files. Stop if branch verification fails, the branch is wrong, `origin` is not your fork, or unexpected changes are present.

### Selectively stage and review

When submitting the student exercise, stage only its required path:

```bash
git add -- 03-exercises/session-01/backup_preflight_check.sh
git diff --cached --name-only
git diff --cached --stat
git diff --cached --check
git diff --cached -- 03-exercises/session-01/backup_preflight_check.sh
```

`git add -- PATH` stages the named path; `--` ends option parsing. `git diff --cached --name-only` lists every staged filename. Stop if any unrelated path appears. `git diff --cached --stat` summarizes the staged change. `git diff --cached --check` checks staged whitespace. `git diff --cached -- PATH` displays the staged script for review. Do not stage the lesson or other work as part of the student's exercise submission.

### Commit, push, and verify on GitHub

```bash
git commit -m "Add backup preflight check exercise"
git push -u origin STUDENT_BRANCH
git fetch origin
```

`git commit -m "message"` records the staged change. `git push -u origin STUDENT_BRANCH` pushes the branch to the personal fork and sets upstream tracking. `git fetch origin` downloads remote references without changing the checked-out files. On GitHub, open the personal fork, select `STUDENT_BRANCH`, and verify the submitted exercise commit and filename.

### Linux lab: verify remote and worktree

```bash
git remote -v
git status --porcelain
git fetch origin
```

`git status --porcelain` produces concise machine-readable worktree status; no output means clean. Stop if remote verification fails, `origin` is not the personal fork, the worktree is not clean, or `git fetch origin` fails. Fetch before selecting a branch so `origin/STUDENT_BRANCH` is current.

If the student branch **does not exist locally**, use this procedure:

```bash
git switch --track origin/STUDENT_BRANCH
git branch --show-current
git status --porcelain
git pull --ff-only origin STUDENT_BRANCH
git log -1 --oneline
```

If the student branch **already exists locally**, use this procedure instead:

```bash
git switch STUDENT_BRANCH
git branch --show-current
git status --porcelain
git pull --ff-only origin STUDENT_BRANCH
git log -1 --oneline
```

Do not run both branch-switch procedures. `git switch --track` creates a local branch tracking the fetched remote branch; `git switch` selects the local branch already present. The required `git pull --ff-only origin STUDENT_BRANCH` updates the current branch only when Git can fast-forward it; it refuses to create a merge commit for divergent history. Stop if this pull fails; do not merge or reset as a workaround. Resolve the cause with the instructor, then reverify the branch and clean worktree before retrying. `git log -1 --oneline` shows the latest commit for verification.

Finally, on the Linux lab run `bash -n` and ShellCheck against the exercise script, then run and record every matrix case in the exercise brief. Do not claim Linux validation until it has actually been performed.

## 19. Connection to `poofuser.sh`

The final `poofuser.sh` project can use file tests to check whether an employee home directory exists and is a directory, whether an archive destination exists and is writable, whether a backup archive exists, whether required files are readable, and whether an archive is nonempty. It must define and enforce a clear symbolic-link policy and distinguish missing paths from broken links.

File tests alone do **not** establish archive integrity, prove that an archive contains the intended files, or authorize account deletion. The final project must verify the archive successfully before modifying or deleting an account, preserve dry-run behavior, protect system/service accounts, require explicit destructive options, and check actual command results. This lesson does not implement `poofuser.sh`.

## 20. Lesson summary

- Use the operator that matches the question: existence, object type, access, size, or link identity.
- Combine tests when a task requires more than one property, such as a readable, nonempty regular file.
- Quote path expansions, particularly when paths may contain spaces.
- Understand that access checks describe the current process and can become stale.
- Check symbolic links explicitly when policy requires it; broken links pass `-L`/`-h` but fail `-e`.
- Keep all practice data isolated and remove only the temporary directory created by the example.
- A preflight makes errors clearer; it is not a substitute for validating the real operation.
