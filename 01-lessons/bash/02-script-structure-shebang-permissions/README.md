# Lesson 02: Script Structure, Shebang, and Permissions

**Session:** 1 — Bash and Git Fundamentals
**Required classroom exercise:** Create [`script_setup.sh`](exercises/README.md)
**Suggested live classroom focus:** 15 minutes; complete the exercise validation as required independent study.
**Platform:** Use the assigned RHEL-compatible Linux lab for permission demonstrations. macOS and Git Bash can illustrate script invocation, but Windows ACLs are not Linux permissions. On Windows, use Git Bash for Bash commands; PowerShell is a different shell.

## 1. Introduction

A Bash script is a text file that contains commands for Bash to interpret. Its first line can select an interpreter, and the file's permissions control which users can read, change, or execute it. Understanding both is essential before sharing or running administrative automation.

## 2. Learning objectives

By the end of this lesson, you can:

- Describe a readable Bash script's basic structure and choose a clear filename.
- Explain the difference between absolute and relative paths.
- Explain `#!/bin/bash` and `#!/usr/bin/env bash`, including their interpreter-selection tradeoffs.
- Read owner, group, and other permission bits in `ls -l` output.
- Explain symbolic and numeric permissions and calculate common modes.
- Set owner execute permission with `chmod u+x` and set a deliberate mode with `chmod`.
- Explain Git modes `100644` and `100755` and demonstrate staging an executable-bit change.
- Run a script through Bash and directly, and diagnose common execution errors.
- Validate a script with `bash -n` and ShellCheck.

## 3. Why this matters to a Linux System Administrator

Administrative scripts can contain operational logic or sensitive internal details. Permissions determine who can read or alter that logic and who can run it. A script writable by every user could be changed by an untrusted account and later run by an administrator. A missing execute bit can prevent direct execution even when the script is readable.

The shebang matters because the system must know which interpreter should process a script when it is launched directly. A script that works with one Bash may not work with another version, so interpreter selection should be intentional.

## 4. Real-world scenario

An administrator maintains a read-only diagnostic script for a small operations group. The administrator wants the owner to edit and run it, group members to read and run it, and other accounts to have no access. The team also needs a predictable way to invoke the script on RHEL-compatible hosts.

For demonstrations, use disposable files in a student-owned practice directory. Do not change permissions on system files, shared course files, or another user's files. Do not use `sudo` for this exercise.

## 5. Detailed technical explanation

### A readable script structure

A small script often has:

1. A shebang as the first line when direct execution is intended.
2. A short comment describing purpose and safety.
3. Commands in the order they should run.
4. Blank lines where they help readers distinguish sections.

Choose descriptive names such as `system_report.sh`; `.sh` is a naming convention that helps people recognize a shell script. Bash does not require that extension. Avoid spaces in script filenames because they make command entry and quoting more error-prone.

### Paths: absolute and relative

An **absolute path** starts at the filesystem root `/`, for example `/home/student/scripts/check_status.sh`. It identifies the same location regardless of the current directory.

A **relative path** is interpreted from the current working directory. `scripts/check_status.sh` means a `scripts` directory beneath the current directory. `./check_status.sh` means the file named `check_status.sh` in the current directory. The `.` component means “this directory.”

The shell does not normally search the current directory automatically when you type a command name. `./script.sh` explicitly identifies a file in the current directory. This avoids accidentally running a file merely because it shares a common command name.

### Shebangs and interpreter selection

The two common forms are:

```bash
#!/bin/bash
#!/usr/bin/env bash
```

`#!` is the shebang marker. With `#!/bin/bash`, the operating system starts Bash at that exact path. This is predictable on systems where Bash is installed there, including typical RHEL-compatible Linux hosts, but it does not select a different Bash installed elsewhere.

With `#!/usr/bin/env bash`, the operating system starts `/usr/bin/env`, which searches the process's `PATH` for a program named `bash`, then starts the first matching one. This is useful when the Bash installation path varies, such as between some macOS installations. It also means the selected interpreter depends on PATH. If Bash is missing from PATH, direct execution fails.

The shebang only selects the interpreter for direct execution such as `./script.sh`. When you run `bash script.sh`, you have explicitly selected Bash; the shebang is treated as a comment by that Bash process. See the [Lesson 01 Bash and interpreter notes](../01-introduction-to-bash-scripting/README.md#shebang).

### PATH and command resolution

`PATH` is an environment variable containing an ordered list of directories. When a shell is asked to run a command by name, it checks shell aliases, functions, and built-ins as applicable, and searches PATH for external executables. `command -v bash` asks the current shell how it resolves the name `bash`. It does not report every Bash installation or prove which interpreter a shebang will select.

`/usr/bin/env bash` performs a PATH-based lookup while processing the shebang. This is related to, but not identical to, typing `bash script.sh` in an interactive shell, where aliases or functions may also affect command invocation.

### Ownership and permission positions

Linux associates a file with an owner user and an owning group. The permission display from `ls -l` has a file-type character followed by three groups of permission letters:

```text
-rwxr-xr--
```

- The first `-` means the item is a regular file. A directory is shown with `d`.
- `rwx` applies to the owner: read, write, execute.
- `r-x` applies to members of the file's group: read and execute, but not write.
- `r--` applies to everyone else: read only.

For a regular file, read allows viewing its contents, write allows changing them, and execute allows launching it as a program (provided its interpreter and other requirements are available). For a directory, read lists names, write changes directory entries, and execute/search permits traversing or accessing entries. Directory permissions therefore have different practical implications from file permissions.

The “others” category means users who are neither the owner nor members of the owning group. It is not a synonym for a particular account.

### Symbolic permissions

`chmod u+x script.sh` uses symbolic notation:

- `chmod` changes permission bits for a file.
- `u` selects the owner user; `g` selects the group; `o` selects others; `a` selects all three classes.
- `+` adds permissions; `-` removes them; `=` sets the selected class to exactly the listed permissions.
- `x` is execute permission.
- `script.sh` is the target path.

Thus `u+x` adds execute for the owner without changing other permission bits. It does not make the file executable for the group or others unless their bits already allow execution.

### Numeric permissions

Each digit describes one class in order: owner, group, others. Permission values are added:

| Permission | Value |
|---|---:|
| Read (`r`) | 4 |
| Write (`w`) | 2 |
| Execute (`x`) | 1 |
| No permission | 0 |

Examples:

| Mode | Owner | Group | Others | Typical interpretation |
|---|---|---|---|---|
| `700` | `rwx` (4+2+1) | `---` | `---` | Private script for its owner |
| `750` | `rwx` | `r-x` (4+1) | `---` | Owner and group can run; group cannot edit |
| `754` | `rwx` | `r-x` | `r--` (4) | Others may read but not run |
| `755` | `rwx` | `r-x` | `r-x` | Any local user may read and run, but not edit |

Choose a mode based on the script's audience and contents. These examples are not universal policy; follow your organization's access rules.

`chmod 777 script.sh` gives read, write, and execute to owner, group, and others. It is generally inappropriate for administrative scripts because any local user can alter the file; a later privileged execution could run those altered commands. Give only the access needed.

### Running through Bash versus direct execution

```bash
bash script.sh
./script.sh
```

`bash script.sh` starts Bash and passes `script.sh` as its input file. The file needs to be readable by the current user, but it does not need its execute bit set. `./script.sh` asks the operating system to execute that path; the file needs execute permission and a valid interpreter line. These methods differ in how the interpreter is selected.

### Git and Executable Permissions

Git records a limited file mode for regular files. In the Git index, mode `100644` means a regular non-executable file; `100755` means a regular executable file. The leading `100` identifies a regular file in Git's mode notation, and the final digit pattern distinguishes whether the executable bit is set.

Git tracks the executable bit as a yes/no property. It does **not** preserve the full Linux permission mode, ownership, or group membership. For example, a local mode of `750` and a local mode of `755` both have an executable bit set, so Git represents either as `100755`. The owner/group/other read and write permissions are set by the checkout filesystem, umask, Git configuration, and local policy; they are not fully stored in the repository. Therefore, a clone cannot be relied on to restore an exact `750` mode.

The `bash script.sh` versus `./script.sh` distinction still applies: the first asks Bash to read the file and does not require the file's executable bit; the second asks the operating system to execute the path and requires the executable bit, traversal permission on parent directories, an available interpreter, and a filesystem that permits execution.

#### Practical demonstration

Run this demonstration only with a **tracked, harmless practice file** named `script.sh` in your own authorized repository. Do not use a course file, system file, or another person's file. Begin from the repository root and check `git status --short` first so existing work is not accidentally staged. The expected before-state is that Git records this file as `100644` and that no unrelated changes are staged.

```bash
chmod +x script.sh
git diff --summary
git add script.sh
git ls-files --stage -- script.sh
git diff --cached --summary
```

Command explanations and expected results:

1. **`chmod +x script.sh`**
   - `chmod` changes the file's local permission bits.
   - `+x` adds execute permission; when the class is omitted, standard Linux `chmod` applies it to owner, group, and others, subject to the process umask. `+` means add and `x` means execute. It does not set a complete permission mode.
   - `script.sh` is the path to the tracked practice file, relative to the current directory.
   - Expected result: normally no output on success. On a file starting at `644`, a long listing often shows an executable mode such as `-rwxr-xr-x`, but exact local bits may depend on the starting mode and host. Git will record only that it is executable, not the full mode.

2. **`git diff --summary`**
   - `git diff` compares the working tree with the index (staging area).
   - `--summary` asks Git to show a concise summary of changes such as file-mode changes, instead of a full content diff.
   - No path argument is supplied, so Git checks the repository's tracked changes.
   - With a tracked file previously recorded as `100644` and a filesystem/Git configuration that notices the executable-bit change, expected output is similar to `mode change 100644 => 100755 script.sh`. If no change appears, see the troubleshooting notes below; do not assume the command changed the permission.

3. **`git add script.sh`**
   - `git add` updates the index with the current content and tracked mode of the named file.
   - `script.sh` is the path argument relative to the current directory.
   - Expected result: normally no output. This stages the change; it does not create a commit or push anything. Confirm the path first so you do not stage unrelated work.

4. **`git ls-files --stage -- script.sh`**
   - `git ls-files` lists paths known to the index.
   - `--stage` displays the staged mode, object identifier, merge stage, and path.
   - `--` separates options from the path argument, and `script.sh` limits output to this file.
   - Expected output has the form `100755 <object-id> 0	script.sh`. The object identifier varies; `0` is the normal stage number outside a merge conflict. The leading mode should now be `100755`.

5. **`git diff --cached --summary`**
   - `git diff` normally compares the working tree with the index; `--cached` instead compares the index with the current commit (`HEAD`).
   - `--summary` gives a concise summary of the staged change.
   - No path is supplied, so all staged changes are summarized. Inspect `git status --short` and ensure only your practice file is staged.
   - For the expected mode-only change, output is similar to `mode change 100644 => 100755 script.sh`. Git may also show content changes if the file content changed; this exercise is intended to change only the mode.

If Git or the filesystem does not support detecting executable-bit changes, the output can differ. The demonstration is read-only except for changing the practice file's mode and staging it in the local index. It does not commit or push the change.

### Line endings and permissions are different issues

Linux scripts conventionally use LF line endings. A Windows CRLF ending can leave a carriage return in the shebang path, producing a “bad interpreter” or “no such file” message. Changing permissions will not fix line endings. In VS Code, choose `LF` in the status bar and save the file. Lesson 01 also describes this in its [troubleshooting table](../01-introduction-to-bash-scripting/README.md#troubleshooting).

## 6. Syntax breakdown

This minimal structure is illustrative, not the exercise solution:

```bash
#!/usr/bin/env bash

# Describe what this safe demonstration does.
printf '%s\n' 'Script started.'
```

- `#!/usr/bin/env bash` selects the Bash found through PATH for direct execution.
- A blank line separates the interpreter declaration from script content.
- `#` begins a shell comment outside quotes; Bash ignores the rest of that line.
- `printf` prints text according to a format string.
- `'%s\n'` is a single-quoted format string: `%s` inserts a string argument and `\n` prints a newline.
- `'Script started.'` is the literal string argument.

Comments should explain purpose or safety, not restate an obvious command. Detailed `printf`, quote, comment, and shebang syntax is introduced in [Lesson 01](../01-introduction-to-bash-scripting/README.md#bash-syntax-used-in-this-lesson).

## 7. Command and option explanations

### `ls -l script.sh`

- `ls` lists file information.
- `-l` requests a long listing, which includes permissions, ownership, size, and modification time.
- `script.sh` is the file path to inspect.
- Example output: `-rwxr-x--- 1 student operations 84 Nov 27 10:00 script.sh`.
- Common mistake: reading the leading file-type character as a permission; the nine following positions are the user/group/other permissions.

### `chmod u+x script.sh`

See the symbolic-permission breakdown above. This command **changes** the permission bits for the named file; inspect the path before running it. It adds owner execute permission only. Verify with `ls -l script.sh`.

### `chmod 750 script.sh`, `chmod 700 script.sh`, `chmod 754 script.sh`, and `chmod 755 script.sh`

`chmod` changes mode bits. The numeric argument sets owner, group, and other permissions as shown in the table; the final argument is the target path. These commands replace the existing permission mode for the target file. Run them only against your practice file, not a system or shared file.

### `bash -n script.sh`

- `bash` starts Bash.
- `-n` asks Bash to read commands and check syntax without executing them.
- `script.sh` is the file being checked.
- No output and status zero normally indicate no syntax error was found. This does not prove runtime behavior is correct.

### `shellcheck script.sh`

`shellcheck` analyzes shell scripts for likely mistakes. The file path is its input. It does not execute the script. It may report style or portability concerns as well as likely bugs; read the diagnostic rather than suppressing it without reason.

## 8. Practical examples

The scripts in `examples/` are non-destructive and are not solutions to `script_setup.sh`.

### Example 1: script anatomy

Run `bash 01-lessons/bash/02-script-structure-shebang-permissions/examples/01-script-anatomy.sh`.

Expected output:

```text
This demonstration runs under Bash.
```

### Example 2: path and interpreter clues

Run `bash 01-lessons/bash/02-script-structure-shebang-permissions/examples/02-path-and-interpreter.sh`.

Expected output varies, for example:

```text
Script name as invoked: 01-lessons/bash/02-script-structure-shebang-permissions/examples/02-path-and-interpreter.sh
PATH-based Bash: /usr/bin/bash
```

The first value depends on how you invoked the script. `$0` is a Bash special parameter containing the script name or path as invoked; the resolved Bash path is platform-dependent.

### Example 3: inspect permissions

Run `bash 01-lessons/bash/02-script-structure-shebang-permissions/examples/03-permission-inspection.sh`.

Expected output includes the script's file mode and ownership. Exact mode depends on how the repository was checked out and the host's umask. This reads the example file and changes nothing.

## 9. Expected output

The script-anatomy example prints one fixed line. The path example prints its invocation path and a PATH-resolved Bash location. The permission-inspection example prints a long listing whose mode and ownership depend on checkout and host settings. In the classroom permission demonstration, `ls -l` displays a leading file-type character followed by owner, group, and other permission letters.

## 10. Required live classroom demonstrations

### Required live classroom demonstration

Use a temporary student-owned practice directory. From a terminal, create and enter one with `mkdir -p ~/bash-permission-practice` and `cd ~/bash-permission-practice`. `mkdir` creates directories; `-p` creates missing parent directories and does not complain if the target already exists; `~` expands to the current user's home directory. `cd` changes the shell's working directory; its argument is the target path. These commands modify only the student's home directory.

Create a harmless practice file in an editor named `practice.sh`. Before changing permissions, inspect it with `ls -l practice.sh`. Apply each mode to this practice file, inspecting with `ls -l practice.sh` after each change. Predict which users can read, edit, and execute before checking.

Demonstrate both:

```bash
bash practice.sh
./practice.sh
```

For direct execution to work, the file must have an execute bit and valid shebang. Do not demonstrate by changing a real administrative script. The practice directory can be retained for later exercises; delete only files you personally created and no longer need.

#### Git executable-bit demonstration

If students have a tracked, harmless practice file in their own authorized repository, follow the [Git and Executable Permissions demonstration](#git-and-executable-permissions). Use a file recorded as `100644`, verify the worktree and staging area first, then predict the mode output before running the commands. This changes only the practice file's mode and local Git index; do not commit or push as part of this demonstration.

### Required independent study

Complete the exercise validation and record the selected permission mode and its intended audience. Be prepared to explain why the mode is sufficient without granting unnecessary access.

### Optional independent study

Compare how `bash practice.sh` and `./practice.sh` behave after changing the practice file's owner execute bit. Optionally compare `#!/bin/bash` with `#!/usr/bin/env bash` on the Linux lab and macOS, recording which interpreter is selected. Do not change system Bash installations.

## 11. Common mistakes

- **Wrong shebang path:** `#!/bin/bash` fails if Bash is not installed at that exact path.
- **Expecting `bash script.sh` to test the shebang:** that command explicitly invokes Bash and does not use the shebang for interpreter selection.
- **Forgetting `./`:** a script in the current directory is not normally found by typing only its filename.
- **Confusing execute permission with read permission:** `bash script.sh` needs readable content; direct execution also needs execute permission.
- **Using `chmod 777` to “fix” every permission problem:** it grants excessive access and may create a security risk.
- **Misreading numeric modes:** the digits are owner, group, others, and each digit sums read=4, write=2, execute=1.
- **Changing a directory's mode as if it were a regular file:** directory execute means traversal/search, not “run the directory.”
- **Treating CRLF as a permission problem:** line endings and permission bits are separate properties.

## 12. Troubleshooting

| Symptom | Likely cause | Safe diagnostic |
|---|---|---|
| `Permission denied` with `./practice.sh` | Execution was denied; missing file execute permission, missing directory traversal permission, a `noexec` mount, or an access-control policy may be responsible. | Check the distinct causes below. Do not respond by making the file or directories world-writable. |
| Missing execute permission | The file's mode lacks `x` for the user attempting direct execution. | Inspect with `ls -l practice.sh`; for your own practice file only, add the needed bit with `chmod u+x practice.sh`. `u` selects the owner and `+x` adds owner execute permission. |
| Missing directory traversal permission | One of the parent directories in the path does not grant the user execute/search permission. | Ask an authorized administrator to review each directory's access. Directory `x` means traversal/search; do not broaden permissions on shared paths yourself. |
| `bash: practice.sh: No such file or directory` | The current directory is not where the file is, or the path is wrong. | Run `pwd` to print the current directory and `ls -l` to list its contents. |
| `bad interpreter` or `No such file or directory` with direct execution | The shebang path may not exist, or CRLF added a carriage return. | Check the first line in the editor, confirm Bash path, save as LF, then retry. |
| Script runs with `bash script.sh` but not `./script.sh` | The shebang or execute bit is wrong. | Inspect the first line and `ls -l`; remember that invoking Bash directly bypasses shebang selection. |
| Group member cannot run the script | Group execute bit may be missing, the user's group membership may not be effective, or a directory in the path may block traversal. | Inspect file and directory permissions with the administrator; do not broaden access to `777`. |
| `Permission denied` persists although the file and parent directories appear accessible | An ACL, security policy, or other access-control rule may deny execution. | Ask the administrator to review the applicable access policy. Do not disable SELinux or other controls. |
| Direct execution fails on a `noexec` filesystem | A `noexec` mount option prevents executing files from that mounted filesystem even if the file mode has `x`. | Ask the administrator whether the location is intentionally mounted `noexec` and where approved scripts should be stored. Do not remount it or use interpreter invocation to bypass the site's execution policy. |
| A clone's script does not appear executable | Git records the executable bit, but checkout behavior and filesystem support/configuration can affect the local mode. Git does not preserve exact modes such as `750`. | Check the repository's staged mode with `git ls-files --stage -- path` and inspect the local mode with `ls -l`. Follow the repository's platform guidance; do not assume a clone restored group ownership or exact permission digits. |
| `git diff --summary` shows no mode change after `chmod +x` | The file may be untracked, the executable bit may already be set, or Git's `core.filemode` configuration/filesystem may not detect mode changes. | Confirm it is tracked and inspect `git ls-files --stage -- path`. Ask the repository administrator about Git/filesystem configuration; do not change shared settings without approval. |
| macOS and Linux select different Bash versions | The `env` shebang follows PATH, while `#!/bin/bash` uses a fixed path. | Compare `command -v bash` and interpreter versions in each environment; use the assigned Linux lab as the Linux validation target. |

## 13. Student exercise

Complete the required [Student Exercise: `script_setup.sh`](exercises/README.md). Create it at `03-exercises/session-01/script_setup.sh` in your own authorized repository or assigned branch. The exercise requires students to set deliberate permissions and demonstrate both Bash-based and direct invocation. It does not ask you to modify a real account or system file.

## 14. Validation instructions

From the repository root, validate each example:

```bash
bash -n 01-lessons/bash/02-script-structure-shebang-permissions/examples/01-script-anatomy.sh
shellcheck 01-lessons/bash/02-script-structure-shebang-permissions/examples/01-script-anatomy.sh
```

Repeat for the other example paths. In `bash -n`, `-n` means syntax-only; in `shellcheck`, the path identifies the analyzed file. Then run each example with `bash path/to/example.sh`. For the exercise, follow the dedicated validation steps in `exercises/README.md`.

## 15. Acceptance criteria

- [ ] I can explain a shebang and the difference between fixed-path and PATH-based interpreter selection.
- [ ] I can explain owner, group, and other permissions.
- [ ] I can calculate and explain modes `700`, `750`, `754`, and `755`.
- [ ] I can explain why `777` is generally unsuitable for administrative scripts.
- [ ] I can explain what Git modes `100644` and `100755` represent and why Git does not preserve a mode such as `750`.
- [ ] I can inspect an executable-bit change in both the working tree and Git index without committing or pushing it.
- [ ] I can run a script through Bash and directly from a safe practice file.
- [ ] My `script_setup.sh` passes syntax checking and has a deliberate permission mode.
- [ ] I have not changed system files, system configuration, or another user's files.

## 16. Knowledge check

1. What is the shebang used for?
2. When does `#!/usr/bin/env bash` use PATH?
3. What is one difference between `bash script.sh` and `./script.sh`?
4. What do the nine permission characters after the file type represent?
5. What does the owner digit `7` mean?
6. Decode mode `750`.
7. Why is `chmod 777` a security concern?
8. What does `chmod u+x` change?
9. Why might a script show `Permission denied` when invoked with `./` but run with `bash`?
10. Why will changing execute permission not fix a CRLF shebang issue?
11. What is the difference between Git modes `100644` and `100755`, and what permission information does Git not preserve?
12. Why might a repository clone not restore an exact Linux mode such as `750`, even when Git recorded the file as executable?

## 17. Copilot learning prompts

1. “Quiz me on Linux owner, group, and other permission bits using modes 700, 750, 754, and 755. Ask me to calculate before explaining.”
2. “Explain the interpreter-selection difference between `#!/bin/bash`, `#!/usr/bin/env bash`, and `bash script.sh`.”
3. “Given this `ls -l` line, ask me who can read, edit, and execute before you explain it: [paste a harmless practice-file line].”
4. “Describe safe diagnostic steps for a `Permission denied` error without recommending broad permissions or sudo.”
5. “Review my own script's shebang and permission plan. Point out risks but do not write my exercise for me.”

## 18. Git checkpoint

After completing the exercise, use the authorized-repository workflow documented in [the exercise guide](exercises/README.md). Review `git status --short`, stage only `03-exercises/session-01/script_setup.sh`, inspect the staged diff, commit with a descriptive message, and push only to your authorized remote and branch. `--short` requests compact status; `git add -- path` stages the named path; `git diff --cached -- path` reviews staged content; `git commit -m "..."` creates a local commit; and `git push -u remote branch` uploads that branch and records its upstream. Never push to the instructor's repository without explicit authorization.

## 19. Connection to `poofuser.sh`

The final offboarding script must have a clear interpreter declaration, be reviewable, and be protected from unauthorized edits. Permission choices should reflect who is authorized to maintain and execute it. The capstone's destructive operations also require careful testing in an assigned isolated lab; permissions are not a substitute for input checks or safe logic.

## 20. Lesson summary

- Script files are text interpreted by Bash; `.sh` is a helpful naming convention, not a requirement.
- A shebang controls interpreter selection during direct execution.
- `bash script.sh` and `./script.sh` invoke scripts differently.
- Linux permissions have owner, group, and other classes; numeric digits combine read=4, write=2, execute=1.
- Grant only the access needed. Do not use broad permissions as a shortcut.
- Validate syntax and inspect actual permissions before running scripts.
