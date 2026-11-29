# Lesson 04: Variables, Quoting, and User Input

**Session:** 1 — Bash and Git Fundamentals
**Required classroom exercise:** Create [`employee_details.sh`](exercises/README.md)
**Suggested live classroom focus:** 20 minutes; complete interactive testing as required independent study.
**Environment:** Run Bash examples in the assigned Linux lab; Git Bash can be used for initial practice. On Windows, use Git Bash for Bash syntax; PowerShell is a different shell.

## 1. Introduction

Variables give scripts names for values that may be reused or may change. Quoting controls how Bash interprets those values, and `read` accepts input from a person. These skills are central to safe scripts because filenames, names, and other values may contain spaces or shell-special characters.

## 2. Learning objectives

By the end of this lesson, you can:

- Assign and reference shell variables using `$NAME` and `${NAME}`.
- Explain the difference between shell variables and exported environment variables.
- Use `export`, `unset`, and `readonly` appropriately.
- Explain empty and unset variables.
- Use single and double quotes intentionally.
- Describe word splitting and filename expansion, and why unquoted expansions can be unsafe.
- Read fictional input with `read -r` and `read -r -p`.
- Use basic arithmetic expansion with `$((expression))`.
- Avoid common assignment and quoting mistakes.

## 3. Why this matters to a Linux System Administrator

Administrative scripts often handle usernames, filenames, directory paths, and employee-provided values. A value with a space can be split into multiple arguments if it is expanded without quotes. A wildcard character can expand into filenames. Quoting variable expansions helps preserve the intended value as one argument and avoids accidental targeting of unrelated files.

Input also needs care. Reading a value does not make it valid or authorized. This lesson uses fictional, harmless values and focuses on capturing and displaying them safely. Validation is introduced in later lessons.

## 4. Real-world scenario

An operations team needs a small report for a fictional employee onboarding request. The script collects a display name and team label, then prints them for review. Names may contain spaces, so the script must preserve them accurately. Do not collect passwords, Social Security numbers, real employee details, or other sensitive information.

This exercise does not create Linux accounts, assign groups, or change configuration.

## 5. Detailed technical explanation

### Assignment and variable names

Assignment uses `NAME=value` with **no spaces** around `=`:

```bash
team_name='Platform Operations'
```

`team_name` is the variable name and the right side is its value. Bash stores the characters as a shell variable. The single quotes ensure the space is included literally in the value. Variable names are case-sensitive: `team_name` and `TEAM_NAME` are different names.

For ordinary Bash variables, no separate declaration statement is required: assigning with `NAME=value` creates the variable if needed or updates it if it already exists. The `declare` built-in can inspect or set variable attributes; this lesson uses `declare -p` to display a variable's current declaration.

These are not assignments:

```bash
team_name = 'Platform Operations'
team_name= 'Platform Operations'
```

In `team_name = 'Platform Operations'`, the spaces mean Bash does not recognize an assignment. It tries to run a command named `team_name`, passing `=` and `Platform Operations` as arguments.

In `team_name= 'Platform Operations'`, Bash recognizes `team_name=` as an empty assignment placed before a command. It then tries to execute a command named `Platform Operations`, with an empty `team_name` in that command's environment. Since that command normally does not exist, Bash reports `command not found`. Bash assignment syntax attaches the value directly to the name; spaces change how the words are parsed.

Use names made from letters, digits, and underscores, beginning with a letter or underscore. For example, `employee_name`, `_review_count`, and `team2` are valid; `2team`, `team-name`, and `team name` are not valid variable names. Lower snake case is a readable convention for ordinary script variables.

### Referencing variables

`$VARIABLE` substitutes a variable's value. `${VARIABLE}` uses braces to clearly mark where the variable name ends:

```bash
course='Bash'
printf '%s\n' "$course"
printf '%s\n' "${course} scripting"
```

Both forms reference `course`. Braces are particularly useful when adjacent characters might otherwise look like part of the variable name. Curly braces do not create a new variable.

Quote expansions such as `"$employee_name"` so the value remains one argument, even if it contains spaces. Quoting also prevents wildcard characters in the value from being treated as filename patterns.

An unset variable has no assigned value. An empty variable has been assigned a zero-character value. Under ordinary Bash expansion, both appear empty when printed, but they are different states:

```bash
unset employee_name
declare -p employee_name

employee_name=''
declare -p employee_name
```

`unset` removes the named variable in the current shell. `declare -p` is a Bash built-in; `-p` prints the variable declaration and value. For the first command, Bash reports that the name is not set; for the second it displays an empty assignment such as `declare -- employee_name=""`. A missing variable can also produce a diagnostic from some commands. Later lessons introduce tests for checking input before using it. This lesson does not enable `set -u`, which changes how Bash treats unset-variable expansions.

### Shell variables and environment variables

A shell variable belongs to the current shell process. A child process does not automatically inherit every shell variable. `export NAME` marks a variable to be included in the environment passed to child processes.

```bash
unset workshop_name
workshop_name='Bash to the Future'
export lab_region='training'
printenv lab_region
```

`unset workshop_name` starts with that name absent from the current shell. `workshop_name` is then a shell variable only. `lab_region` is both a shell variable and an exported environment variable, so child commands can receive it. `printenv` prints environment variables; its argument here is the variable name, not a `$` expansion. Expected output is `training`. `printenv workshop_name` prints nothing because `workshop_name` was not exported. Environment variables are useful for settings shared with child commands, but they are not secure storage for passwords or tokens.

#### Demonstrate inheritance by a child Bash process

Run these commands in order:

```bash
unset workshop_name
workshop_name='Bash to the Future'

bash -c 'printf "<%s>\n" "$workshop_name"'

export workshop_name

bash -c 'printf "<%s>\n" "$workshop_name"'
```

`bash -c 'COMMAND'` starts a child Bash process and asks it to run the command string that follows `-c`. The single quotes keep the command string literal while the parent Bash passes it to the child; therefore, `"$workshop_name"` is expanded by the child Bash, not by the parent shell.

Before `export`, `workshop_name` exists only in the parent shell, so the child does not inherit it. The first command prints:

```text
<>
```

`export workshop_name` marks the existing value to be included in the environment of subsequently started child processes. The second child inherits the value and prints:

```text
<Bash to the Future>
```

The child process is separate from the parent shell. Exporting affects inheritance by child processes; it does not make variables global to unrelated shells or programs that were already running.

### Removing and protecting variables

- `unset NAME` removes the named variable from the current shell. It does not erase historical copies or guarantee secure data removal.
- `readonly NAME=value` assigns a value and prevents later reassignment or removal in the current shell. Attempts to change or unset it fail. Use this only when the script truly should not change that value.

Do not treat `unset` as secure deletion. Do not put credentials in scripts or environment variables.

### Single quotes and double quotes

- **Single quotes** preserve enclosed text literally. Variables and command substitutions are not expanded inside them.
- **Double quotes** allow variable and command substitutions, while keeping the result together as one argument.

```bash
name='Example Analyst'
printf 'Literal: %s\n' '$name'
printf 'Value: %s\n' "$name"
```

The first line prints `$name` literally; the second prints `Example Analyst`.

### Word splitting and filename expansion

When an unquoted variable expansion is used as a command argument, Bash can split the result at spaces and then expand wildcard patterns such as `*` against matching filenames. This behavior is called word splitting and filename expansion (also called globbing).

For example, if `display_name` contains `Example Analyst`, then an unquoted `$display_name` may become two arguments, `Example` and `Analyst`. If the value contains `*`, it may be replaced by matching names in the current directory. Quoted expansion `"$display_name"` preserves it as a single argument and keeps `*` literal.

The unquoted form can therefore cause two related changes: **word splitting** divides a value at whitespace, and **filename expansion** replaces wildcard patterns such as `*` with matching names. A quoted expansion prevents both effects. Single quotes preserve the literal characters between them; double quotes allow `$name` or `$(command)` to expand while preserving the result as one argument.

### Command substitution

Command substitution `$(command)` runs the command inside the parentheses and replaces the whole expression with that command's standard output. Bash removes newline characters at the end of that output. Quote a substitution when passing the result as one argument:

```bash
current_user=$(whoami)
printf 'Current account: %s\n' "$current_user"
```

`whoami` prints the account name for the current process. The output depends on the Linux account, for example `student`. The quotes around `"$current_user"` preserve the result as one argument. This is a reminder of [Lesson 01's command substitution explanation](../01-introduction-to-bash-scripting/README.md#command-substitution-command); refer there for the general shell syntax.

### Reading input

`read` is a Bash built-in that reads from standard input and assigns input to one or more variable names. A terminal Enter key ends the line. The final argument is a variable name without `$`.

- `read display_name` reads a line, but backslashes can be treated specially and leading/trailing whitespace is subject to the default `IFS` rules.
- `read -r display_name` uses `-r` (“raw”) so backslashes are read literally.
- `read -p 'Prompt: ' display_name` uses `-p` to display the prompt before input when input is from a terminal. The value is not read raw unless `-r` is also present.
- `read -r -p 'Prompt: ' display_name` displays a prompt and preserves backslashes.
- `IFS= read -r display_name` temporarily sets `IFS` to an empty value for this `read`. `IFS` is Bash's **Internal Field Separator**, which affects word splitting and how `read` handles boundary whitespace; emptying it here preserves leading and trailing whitespace as part of the line. To combine that with a prompt, use `IFS= read -r -p 'Prompt: ' display_name`.

Without `IFS=`, `read` treats leading and trailing Internal Field Separator whitespace (such as spaces and tabs) specially. Without `-r`, backslashes can escape characters or line breaks. Use `IFS= read -r` when the entire line, including outer spaces and backslashes, must be preserved. In a script that only displays the value, quote it: `"$display_name"`.

When `read` reaches end-of-file (EOF) before a line is read, it returns a nonzero status and does not receive another line. In a terminal, EOF can be sent with Ctrl-D on an empty input line; in a file or pipe, EOF occurs when there is no more input. If the last input has characters but no terminating newline, `read` can assign those characters and still report EOF. Checking the return status is important in later scripts; for this lesson, predict whether a line was received and why EOF is different from pressing Enter on an empty line.

Use only fictional practice values. Do not prompt for secrets or regulated personal information. A script should not assume that entered data is correct; later lessons cover tests and validation.

### Basic arithmetic expansion

`$((expression))` asks Bash to evaluate an arithmetic expression and substitutes its numeric result:

```bash
pending_requests=4
reviewed_requests=1
remaining_requests=$((pending_requests - reviewed_requests))
printf 'Requests still to review: %s\n' "$remaining_requests"
```

`$((...))` is arithmetic expansion; the contents are an integer expression. `-` subtracts the number of reviewed requests from the pending count. Expected output is `Requests still to review: 3`. Arithmetic expansion handles integers, not decimal or financial calculations; division of integers discards any fractional remainder. The assignment still has no spaces around `=`.

## 6. Syntax breakdown

```bash
employee_name='Example Analyst'
printf 'Employee: %s\n' "$employee_name"
```

- `employee_name=...` assigns a value; there are no spaces around `=`.
- Single quotes preserve the space and all enclosed text literally.
- `printf` is the command.
- `'Employee: %s\n'` is the single-quoted format string.
- `%s` is replaced by the next argument as a string.
- `\n` prints a newline as interpreted by `printf`.
- `"$employee_name"` expands the variable and passes its value as one argument.

Expected output:

```text
Employee: Example Analyst
```

For input:

```bash
read -r -p 'Fictional display name: ' employee_name
```

- `read` reads a line.
- `-r` keeps backslashes literal rather than treating them as escapes.
- `-p` introduces the prompt string that follows it.
- `'Fictional display name: '` is the prompt.
- `employee_name` is the destination variable name; do not prefix it with `$` when assigning with `read`.

To preserve leading/trailing whitespace and backslashes as well:

```bash
IFS= read -r -p 'Fictional display name: ' employee_name
```

`IFS=` temporarily sets Bash's input-field separator to an empty value for this command; `read` then keeps the line's boundary whitespace. `-r` keeps backslashes literal. `-p` displays the prompt when reading from a terminal. The variable name remains the final argument.

The following assignment examples contrast shell-only and exported values:

```bash
unset workshop_name
workshop_name='Bash to the Future'
export lab_region='training'
printenv lab_region
```

Expected output: `training`. `export` makes `lab_region` available to child processes; `printenv` prints the named environment variable. The `workshop_name` shell variable is not exported.

## 7. Command, option, argument, and operator explanations

| Syntax | Meaning and practical effect |
|---|---|
| `NAME=value` | Bash assignment. `=` assigns the value; spaces around it are not allowed in this form. |
| Variable name | Use letters, digits, and underscores, beginning with a letter or underscore. Names are case-sensitive. |
| `$NAME` | Expands the value of `NAME`; quote it as `"$NAME"` for a single argument. |
| `${NAME}` | Same value expansion with explicit variable-name boundaries. |
| `export NAME` | Marks an existing variable for inheritance by child processes. `NAME` is the variable-name argument. It can also be assigned in the same command, such as `export name=value`. |
| `printenv NAME` | Prints the environment variable named by `NAME`; it does not print an ordinary unexported shell variable. |
| `unset NAME` | Removes the named variable from the current shell. It is not secure erasure. |
| `readonly NAME=value` | Assigns and protects the variable against later reassignment or removal in that shell. |
| `declare -p NAME` | Bash built-in; `-p` prints the declaration/value of a shell variable for inspection. |
| `read` | Reads input and assigns it to one or more variable names. |
| `read -r` | `-r` disables backslash escape processing during input. |
| `read -p 'Prompt: ' NAME` | `-p` supplies a prompt shown when input is from a terminal; `NAME` receives the line. |
| `read -r -p 'Prompt: ' NAME` | Combines literal backslash handling and a terminal prompt. |
| `IFS= read -r NAME` | Temporarily empties Bash's Internal Field Separator for this read, preserving leading/trailing whitespace; `-r` preserves backslashes. |
| `$(command)` | Runs `command` and substitutes its standard output. Trailing newline characters are removed by Bash. |
| `$((...))` | Arithmetic expansion; parentheses delimit an integer expression. |
| `-` | Subtracts integer values in arithmetic context. |
| `bash -c 'COMMAND'` | Starts a child Bash process; `-c` tells it to execute the following command-string argument. The single quotes preserve the command string for the child shell. |
| `'text'` | Single quotes preserve the enclosed characters literally. |
| `"text $NAME"` | Double quotes allow expansion but preserve the resulting argument boundaries. |
| `bash PATH` | Starts Bash and asks it to read the script at `PATH`; `PATH` is the script filename or path argument, not the shell's `PATH` variable. |
| `Ctrl-D` | Sends end-of-file from an interactive terminal when pressed at an empty input line; it is a keyboard action, not Bash syntax. |

`printf` formatting (`%s`, `\n`, and the format-string argument) was explained in [Lesson 01](../01-introduction-to-bash-scripting/README.md#printf-format-strings-s-and-n); this lesson uses it to show variable values. Example 1 contains `# shellcheck disable=SC2016` immediately above a line that intentionally prints a variable-looking string literally. This narrowly suppresses ShellCheck's informational SC2016 suggestion for that one line; the single quotes are deliberate teaching content, not an accidental missed expansion. Do not copy suppressions without understanding the diagnostic.

## 8. Practical examples

The three example scripts teach separate techniques. They do not collect and print all fields required by `employee_details.sh`.

### Example 1: quoting and variable boundaries

Run `bash 01-lessons/bash/04-variables-quoting-user-input/examples/01-quoting-values.sh`.

Expected output:

```text
Literal text: $team_name
Team value: Platform Operations
Course label: Bash Scripting
```

### Example 2: one fictional input value

Run `bash 01-lessons/bash/04-variables-quoting-user-input/examples/02-read-display-name.sh`, then enter `Example Analyst`.

Expected interaction:

```text
Fictional display name: Example Analyst
Received one display-name value: Example Analyst
```

### Example 3: integer arithmetic

Run `bash 01-lessons/bash/04-variables-quoting-user-input/examples/03-count-items.sh`.

Expected output:

```text
Pending requests: 4
Reviewed requests: 1
Requests still to review: 3
```

## 9. Expected output

The three examples have distinct outputs: the quoting example prints literal `$team_name`, then the value `Platform Operations`, then `Bash Scripting`; the input example echoes one fictional display name exactly as entered, including leading/trailing whitespace and backslashes; and the arithmetic example reports `4` pending requests, `1` reviewed request, and `3` remaining. Input content depends on what the student enters. These outputs do not form the complete three-field exercise report.

## 10. Required live classroom demonstrations

### Demonstration A: quotes change interpretation

In Bash, set a harmless fictional value and compare single-quoted literal output with a double-quoted variable expansion. Predict the output before running it:

```bash
team_name='Platform Operations'
printf 'Literal: %s\n' '$team_name'
printf 'Value: %s\n' "$team_name"
printf 'Team code: %s\n' "${team_name}_oncall"
```

Expected output is literal `$team_name`, then `Platform Operations`, then `Platform Operations_oncall`. The assignment has no spaces around `=`; single quotes preserve literal text; double quotes allow expansion; braces mark where the variable name ends. `printf` formatting is reviewed in [Lesson 01](../01-introduction-to-bash-scripting/README.md#printf-format-strings-s-and-n).

### Demonstration B: spaces in values

Use a value such as `Example Analyst`. First show the correctly quoted use in a formatted output command. For a controlled demonstration of unquoted word splitting, run the following in a terminal:

```bash
display_name='Example Analyst'
printf '<%s>\n' "$display_name"
printf '<%s>\n' $display_name
```

The first command passes one argument containing a space and prints `<Example Analyst>`. The second intentionally expands without quotes and passes two arguments, so `printf` prints `<Example>` and `<Analyst>` on separate lines. `printf` reuses its format for additional arguments. The unquoted command is intentionally unsafe style and belongs only in this harmless demonstration. Do not carry it into administrative scripts.

For filename expansion, work only in a practice directory you own. Create two harmless files named `note-a.txt` and `note-b.txt` in the practice directory, then set `pattern='note-*.txt'`. Compare `printf '<%s>\n' "$pattern"` with `printf '<%s>\n' $pattern`. The quoted version prints `<note-*.txt>` literally; the unquoted version can print `<note-a.txt>` and `<note-b.txt>` because Bash expands `*` to matching filenames. Do not perform this demonstration in a directory containing sensitive files.

### Demonstration C: input and backslashes

Run Example 2 and enter `  Example Analyst\Ops  ` (two leading and trailing spaces). The output preserves those spaces and the backslash because the example uses `IFS= read -r`; `-p` displays the prompt on a terminal. To compare the input forms, enter the same sample once for each command in a disposable interactive Bash session:

```bash
read display_name
read -r display_name
read -p 'Display name: ' display_name
read -r -p 'Display name: ' display_name
IFS= read -r display_name
```

After each line, inspect the value with `printf '<%s>\n' "$display_name"`. The plain `read` may treat backslashes specially and trims boundary IFS whitespace; `-r` preserves backslashes; `-p` adds a prompt only when reading from a terminal; and the final form also preserves boundary whitespace. Press Enter on an empty line to read an empty value. Press Ctrl-D on an empty line to send EOF; no new line is received and `read` returns nonzero. Do not confuse an empty line with EOF.

### Demonstration D: exported variable concept

Run:

```bash
workshop_name='Bash to the Future'
export lab_region='training'
printenv lab_region
printenv workshop_name
```

Expected: `printenv lab_region` prints `training`; `printenv workshop_name` prints no value because that shell variable was not exported. `export` makes the named variable available to child commands; `printenv` prints a named environment variable. Its argument is the bare name, with no `$`. Do not use this mechanism for credentials.

### Demonstration E: empty, unset, and read-only variables

In a disposable Bash session, run:

```bash
unset employee_name
declare -p employee_name
employee_name=''
declare -p employee_name
readonly report_label='Training report'
printf '%s\n' "$report_label"
```

For the unset variable, `declare -p` reports no declaration; for the empty variable, it prints a declaration with `=""`. `readonly` assigns and protects `report_label`; its value prints as `Training report`. If you try to assign a different value or unset it afterward, Bash reports that it is read-only. `declare -p` is used here as a Bash inspection command, and `-p` requests its declaration output. Do not reuse the disposable shell for work that depends on these names.

### Demonstration F: arithmetic expansion

Run Example 3 and predict the number of unreviewed onboarding requests before reading the output. `$((pending_requests - reviewed_requests))` evaluates integer subtraction; the result is 3. Arithmetic expansion is for integer counts, not currency or decimal calculations.

### Required independent study

Complete the exercise and run the interactive tests with fictional values containing spaces and a backslash. Review the report for intact values and confirm no sensitive data is present.

### Optional independent learning

Explore another harmless arithmetic expression or compare how an exported value is visible to a child process. Do not store credentials in shell or environment variables.

## 11. Common mistakes

- Adding spaces around `=` in an assignment.
- Writing `$employee_name` as the destination argument to `read` instead of `employee_name`.
- Using single quotes when intending variable expansion.
- Leaving variable expansions unquoted in command arguments.
- Assuming empty and unset variables are the same state just because both can expand to empty text.
- Assuming `read` validates the entered value.
- Forgetting `-r` when backslashes should remain literal.
- Forgetting `IFS=` when leading or trailing whitespace is part of the value.
- Assuming `read -p` displays its prompt when standard input is redirected.
- Treating EOF (no more input) as the same thing as pressing Enter on a blank line.
- Expecting `printenv` to show a shell variable that was not exported.
- Attempting to change or remove a `readonly` variable in the same shell.
- Using variable names with confusing punctuation or accidental spaces.
- Using arithmetic expansion for decimal or financial calculations.
- Storing secrets in shell variables or exported environments.

## 12. Troubleshooting

| Symptom | Likely explanation | Safe next step |
|---|---|---|
| `command not found` after a variable assignment | Spaces around `=` caused Bash to treat the name as a command. | Use `name=value` with no surrounding spaces. |
| Output drops or splits part of a name | The expansion was unquoted or the format string did not match its arguments. | Quote the value expansion and review the `printf` format. |
| Output shows `$name` literally | The expansion was inside single quotes. | Use double quotes around the variable expansion when a value is intended. |
| Backslash disappears or changes input | `read` was used without `-r`. | Use `read -r`; test only with fictional input. |
| Leading/trailing spaces disappear | `read` used its default `IFS` whitespace handling. | Use `IFS= read -r` when those spaces are data that must be preserved. |
| Prompt is missing in a piped test | `read -p` only displays its prompt when input is from a terminal. | Test interactively for prompt appearance; a pipe can still test captured input. |
| Blank input and EOF seem identical | Pressing Enter supplies an empty line; EOF means no more input and makes `read` return nonzero. | Repeat the test once with Enter and once with Ctrl-D at an empty prompt. |
| Prompt appears but no value is captured | The input variable may have been written with `$` or misspelled. | Use the plain variable name as the final `read` argument and check spelling. |
| Value is unexpectedly blank | It may be unset, intentionally empty, or assigned in another shell. | Check where assignment occurs; remember child processes do not inherit unexported shell variables. |
| Wildcard value turns into filenames | The variable was expanded without quotes and filename expansion occurred. | Quote the expansion and repeat tests only in a disposable practice directory. |

## 13. Student exercise

Complete [Student Exercise: `employee_details.sh`](exercises/README.md). It collects fictional employee details and displays a formatted report. It must not collect passwords, Social Security numbers, or sensitive real personal information.

## 14. Validation instructions

From the repository root, run Bash's syntax-only check and ShellCheck on every example:

```bash
bash -n 01-lessons/bash/04-variables-quoting-user-input/examples/01-quoting-values.sh
bash -n 01-lessons/bash/04-variables-quoting-user-input/examples/02-read-display-name.sh
bash -n 01-lessons/bash/04-variables-quoting-user-input/examples/03-count-items.sh
shellcheck 01-lessons/bash/04-variables-quoting-user-input/examples/01-quoting-values.sh
shellcheck 01-lessons/bash/04-variables-quoting-user-input/examples/02-read-display-name.sh
shellcheck 01-lessons/bash/04-variables-quoting-user-input/examples/03-count-items.sh
```

`bash -n` uses `-n` for syntax checking only; it does not run the script. ShellCheck analyzes likely issues and takes a script path as its argument; it also does not execute the script. The `bash PATH` invocation used to run a script starts Bash and reads the file at `PATH`. See [the exercise guide](exercises/README.md) for the student file checks.

Test Example 2 interactively with a fictional name containing spaces, a literal backslash, and leading/trailing spaces. Press Enter at an empty prompt to test an empty line. At a separate prompt, press Ctrl-D on an empty line to test EOF. The example does not check `read`'s return status, so at EOF it prints an empty received value; later lessons cover how scripts react to command failure. Also use a pipe to test captured values:

```bash
printf '%s\n' '  Example Analyst\Ops  ' | bash 01-lessons/bash/04-variables-quoting-user-input/examples/02-read-display-name.sh
printf '\n' | bash 01-lessons/bash/04-variables-quoting-user-input/examples/02-read-display-name.sh
printf '' | bash 01-lessons/bash/04-variables-quoting-user-input/examples/02-read-display-name.sh
```

In the first command, `printf` sends a line containing spaces and a backslash; the second sends an empty line; the third sends no input (EOF). The pipe character `|` connects the left command's standard output to the right command's standard input. `read -p` does not display a prompt when its input is from a pipe. These commands do not make system changes.

## 15. Acceptance criteria

- [ ] Variables are assigned without spaces around `=`.
- [ ] The exercise reads fictional values and displays a labeled report.
- [ ] Values with spaces, including leading/trailing spaces, remain intact.
- [ ] `IFS= read -r` is used when whitespace and backslashes must be preserved.
- [ ] Empty input is understood and tested; EOF is distinguished from an empty line.
- [ ] Variable expansions used as arguments are quoted appropriately.
- [ ] The exercise passes `bash -n` and ShellCheck.
- [ ] No credential or sensitive real personal information is collected.
- [ ] The student can explain shell-variable and environment-variable differences.

## 16. Knowledge check

1. What is wrong with `team = Support`?
2. When are `$NAME` and `${NAME}` equivalent?
3. Why are braces useful around a variable name?
4. What does `export` change about a variable?
5. What does `unset` do, and what does it not guarantee?
6. How do single quotes differ from double quotes?
7. What can happen when a variable containing spaces is expanded unquoted?
8. What does `read -r` do?
9. Why should a `read` destination name not have `$` in front of it?
10. What does `$((count + 1))` calculate?

## 17. Copilot learning prompts

1. “Explain what these quoted and unquoted expansions would pass as arguments; ask me to predict first.”
2. “Review my variable assignments for spaces around equals signs and explain any issue.”
3. “Quiz me on shell variables versus exported environment variables.”
4. “Suggest harmless test inputs with spaces and backslashes for my script, but do not write the exercise.”
5. “Review my input collection for privacy risks and quoting errors without generating a complete solution.”

## 18. Git checkpoint

The development path is **personal computer → personal GitHub fork → Linux lab server**. Develop the exercise in VS Code on your personal computer, push only to your personal fork, then retrieve and validate it on Linux. This workflow is practiced during lessons, not during onboarding; see [repository setup](../../../00-getting-started/common/repository-setup.md) for the configured remotes.

On your personal computer, verify the branch, remotes, and working-tree/staging state:

```bash
git branch --show-current
git remote -v
git status --short
git diff --cached --stat
```

`git branch --show-current` uses `--show-current` to print the checked-out branch name; it must print `main`. `git remote -v` lists remote names and URLs; confirm `origin` points to your personal fork. `git status --short` uses `--short` for a compact display of staged, unstaged, and untracked changes. In `git diff --cached --stat`, `--cached` limits the comparison to staged changes and `--stat` summarizes changed files and line counts; no output means nothing is staged. If you are not on `main`, `origin` is wrong, or unrelated changes are staged, stop and ask the instructor rather than proceeding.

After confirming the pre-checks, stage only the exercise and inspect the staged file list and summary:

```bash
git add -- 03-exercises/session-01/employee_details.sh
git diff --cached --name-only
git diff --cached --stat
git diff --cached --check
git diff --cached -- 03-exercises/session-01/employee_details.sh
git commit -m "Add employee details exercise"
git push -u origin main
```

`git add -- PATH` stages the named file; `--` marks the end of options. `git diff --cached --name-only` lists the staged paths. Before committing, confirm that its only entry is `03-exercises/session-01/employee_details.sh`; `git diff --cached --stat` summarizes the staged changes. `git diff --cached --check` checks the staged patch for whitespace errors, and `git diff --cached -- PATH` displays the staged exercise. `git commit -m "..."` creates a local snapshot with the message supplied after `-m`. `git push -u origin main` sends the `main` branch to `origin`; `-u` records the upstream tracking branch. If the branch is not `main` or any unrelated file is staged, stop before committing and ask the instructor. Never push to the instructor repository.

On the Linux lab, verify the current branch and working-tree state before retrieving anything:

```bash
git branch --show-current
git status --short
git diff --cached --stat
```

Confirm the branch is `main` and the working tree is clean, with no staged or uncommitted changes. If the branch is incorrect or any unexpected change is shown, stop and ask the instructor; do not pull over it. Only after these checks pass, retrieve from your personal fork and validate:

```bash
git pull --ff-only origin main
bash -n 03-exercises/session-01/employee_details.sh
shellcheck 03-exercises/session-01/employee_details.sh
bash 03-exercises/session-01/employee_details.sh
```

`git pull --ff-only origin main` retrieves from the `main` branch on `origin` and updates the current branch only if Git can move it forward without creating a merge commit; `--ff-only` prevents an automatic merge if histories diverged. Resolve syntax errors before running the script and review ShellCheck findings. A push only moves the file to GitHub; it does not prove that the script passed Linux testing. If a test fails, correct the file locally and repeat the commit, push, pull, and validation cycle. Do not discard Linux work or use force pushes to bypass errors.

## 19. Connection to `poofuser.sh`

The capstone will receive usernames and options and use paths and account data. Quoting and clear variable handling help prevent spaces or wildcard characters from changing how a value is interpreted. Command substitution and arithmetic can help capture command output and calculate counts. Input collection is only the first step; later lessons add validation, privilege checks, and safe account-operation design.

## 20. Lesson summary

- Assign values with no spaces around `=`.
- Use `$NAME` or `${NAME}` to expand a variable.
- Quote expansions to preserve spaces and prevent accidental globbing.
- Use single quotes for literal text and double quotes when expansion is needed.
- An empty variable exists but contains no characters; an unset variable has no current value.
- `export` shares variables with child processes; `printenv` displays exported values; `unset` removes a variable; `readonly` prevents reassignment.
- Use `read -r` for literal backslashes and `IFS= read -r` to preserve leading/trailing whitespace. EOF is not the same as an empty line.
- `$((...))` evaluates integer arithmetic; keep exercise data fictional and do not use arithmetic for financial values.
