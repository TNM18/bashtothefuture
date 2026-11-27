# Student Exercise: `script_setup.sh`

**Type:** Required classroom exercise for Lesson 02
**Submission path:** `03-exercises/session-01/script_setup.sh`
**Environment:** Assigned RHEL-compatible Linux lab
**Safety:** Use only a practice file in your own repository. Do not use `sudo` or alter system/shared files.

## Real-world scenario

You are preparing a small, read-only status script for a support group. The owner should be able to maintain it, and the approved group should be able to read and execute it without changing its contents. You must demonstrate both interpreter-based and direct execution and explain who can access the file.

## Requirements

Create `script_setup.sh` at the exact submission path. It must:

1. Start with a Bash shebang and include a brief purpose comment.
2. Print a short, harmless status message.
3. Run successfully as `bash 03-exercises/session-01/script_setup.sh`.
4. Have a deliberate permission mode that you can explain. Choose either a private owner-only mode or an approved owner/group mode; do not grant more access than needed.
5. Run successfully by direct invocation after you set its execute permission.
6. Include no account, file, or system configuration changes.
7. Pass `bash -n` and ShellCheck.

Do not copy a complete example; decide the message, comments, and appropriate access mode yourself.

## Create the directory and file

From the root of your own authorized repository, inspect your location with `pwd`. `pwd` prints the current working directory and takes no argument here.

If needed, create the destination directory:

```bash
mkdir -p 03-exercises/session-01
```

`mkdir` creates directories; `-p` creates missing parent directories and tolerates an already existing target; the final argument is the relative path. This changes only your own repository working tree. Create the script with your editor.

## Step-by-step guidance

1. Decide who should be able to read and execute your practice script.
2. Write the shebang, a purpose comment, and one harmless output command.
3. First invoke it with Bash from the repository root.
4. Inspect the current mode with `ls -l 03-exercises/session-01/script_setup.sh`.
5. Select an appropriate owner-only or owner/group mode. Explain every permission class.
6. Add owner execute with symbolic mode if that matches your plan, or set a numeric mode.
7. Inspect the result, then invoke the script directly from the repository root.
8. Validate syntax and run ShellCheck.

### Permission practice commands

Use the lesson's permission table before choosing. For example, `chmod u+x PATH` adds owner execute permission; `chmod 700 PATH` sets owner read/write/execute and no group/other access; `chmod 750 PATH` gives the owner full access, group read/execute, and others none. `PATH` is a placeholder for your practice script path. These commands change the named file's permissions: never substitute a system or shared file path.

`ls -l PATH` lists the file's mode and ownership. `-l` requests a long listing; `PATH` is the item to inspect.

## Hints

- A shebang must be the first line for direct execution.
- `bash path/to/file` explicitly starts Bash and does not require the script's execute bit.
- `./path/to/file` directly asks the operating system to execute the file; the execute bit and shebang matter.
- The digits in an octal mode are owner, group, others. Each digit sums read=4, write=2, execute=1.
- If direct execution fails, diagnose the exact cause; do not use `chmod 777`.
- The [Lesson 02 explanation](../README.md) defines these modes and troubleshooting steps.

## Expected result

Your output should be a short status message of your own choosing, once from each invocation method. `ls -l` should show the deliberate permission mode. Exact ownership and timestamps depend on your lab account.

## Validation

From the repository root:

```bash
bash -n 03-exercises/session-01/script_setup.sh
shellcheck 03-exercises/session-01/script_setup.sh
bash 03-exercises/session-01/script_setup.sh
./03-exercises/session-01/script_setup.sh
ls -l 03-exercises/session-01/script_setup.sh
```

`bash -n` parses the named file without executing it. `shellcheck` analyzes it. The first run command starts Bash with the script path as input. The direct invocation uses the relative path beginning with `./`. `ls -l` shows permissions and ownership; `-l` means long format. These tests are safe only if your script contains harmless commands that you have reviewed.

## Troubleshooting

- **`Permission denied` on direct execution:** Inspect the mode with `ls -l`; add only the needed execute permission to your practice file.
- **Direct invocation says `bad interpreter`:** Check the shebang path and save the script with LF line endings.
- **Bash invocation works but direct execution fails:** Bash invocation bypasses shebang selection; check the shebang and execute bit separately.
- **The file cannot be found:** Confirm the repository root with `pwd`, then inspect the expected directory.
- **ShellCheck warns about a line:** Read the message and revise the code; do not suppress a diagnostic merely to make validation pass.

## Acceptance criteria

- [ ] The exercise exists at `03-exercises/session-01/script_setup.sh`.
- [ ] Shebang and purpose comment are present.
- [ ] Bash-based and direct execution both work.
- [ ] The selected permission mode is least-privilege and explained.
- [ ] Syntax validation and ShellCheck pass.
- [ ] No system, shared, or other user's files were changed.
- [ ] I can explain each command, option, argument, and permission digit used.

## Reflection questions

1. Why did the two invocation methods require different conditions?
2. Who can read, write, and execute the mode you selected?
3. Why is executable permission alone not enough for direct execution?
4. Why is `chmod 777` a poor general fix?

## Git submission instructions

Work only in your own authorized repository or assigned branch. Never push directly to the instructor's repository without explicit authorization. Run `git remote -v` to list remote names and both fetch and push URLs; `-v` means verbose. A remote is a named connection to another repository. Confirm that the push URL belongs to your authorized destination before pushing.

```bash
git status --short
git diff -- 03-exercises/session-01/script_setup.sh
git add -- 03-exercises/session-01/script_setup.sh
git diff --cached --check
git diff --cached -- 03-exercises/session-01/script_setup.sh
git commit -m "Add script setup exercise"
git push -u origin YOUR_BRANCH
```

- `git status --short` shows a compact summary of changed files.
- `git diff -- PATH` reviews unstaged changes; `--` separates options from the file path. A new untracked file will not appear yet, so inspect it in your editor too.
- `git add -- PATH` stages only the specified file; `--` ends option parsing.
- `git diff --cached --check` checks staged changes for whitespace errors. `git diff --cached -- PATH` reviews the staged file.
- `git commit -m "..."` saves the staged snapshot locally; `-m` supplies a descriptive message.
- `git push -u origin YOUR_BRANCH` uploads the named branch to remote `origin`; `-u` records its upstream. Replace `YOUR_BRANCH` with your authorized branch. Do not push if the remote is not yours or otherwise authorized.

## Git checkpoint, Copilot prompts, and project connection

After staging, confirm that only this exercise is staged. Optional Copilot prompts:

1. “Ask me to decode my chosen permission mode without giving the answer first.”
2. “Explain the difference between Bash invocation and direct execution.”
3. “Review my shebang choice for the Linux lab and identify assumptions.”
4. “Give me a safe diagnostic sequence for a bad-interpreter error.”
5. “Check whether my permission choice grants more access than my scenario requires.”

This exercise introduces the safe file structure and access decisions needed for `poofuser.sh`; the final project will need additional validation and destructive-operation safeguards.
