# ShellCheck Setup and Use

## Introduction and learning objectives

ShellCheck is a static analyzer for shell scripts. Install or verify the CLI on your personal computer and use it to identify common Bash errors before testing on Linux.

## Why this matters

Shell syntax can behave differently from what a beginner expects. ShellCheck catches many quoting, portability, and logic hazards; it does not prove a script is correct or safe.

## Prerequisites

Use the [macOS](../macos/bash-installation.md) or [Windows](../windows/bash-installation.md) installation guide. ShellCheck should also be installed on the Linux lab if approved by its administrator.

## Installation or configuration checklist

- [ ] Install the CLI using the appropriate platform guide/package manager.
- [ ] Reopen the terminal after installation.
- [ ] Verify `shellcheck --version`.
- [ ] Run it against the existing workshop example file.

## Step-by-step instructions

From the repository root, analyze the existing environment-check example:

```sh
shellcheck 00-getting-started/common/my_environment.sh
```

`shellcheck` invokes the analyzer; the path names an existing workshop file. With no reported diagnostics, the file passed the checks enabled by that version. A diagnostic includes a code such as `SC####`, a line number, and an explanation.

For an explicit Bash dialect, use:

```sh
shellcheck --shell=bash 00-getting-started/common/my_environment.sh
```

`--shell=bash` selects Bash syntax/semantics instead of guessing from the file. ShellCheck analyzes but does not execute it. Review findings; students learn to test their own scripts during the Bash lessons.

## Detailed command explanations

ShellCheck is a CLI program, separate from VS Code extensions. VS Code's integrated terminal runs the same CLI if it is on that terminal's PATH. `--severity=STYLE` changes the minimum diagnostic severity shown; beginners should initially use the default so warnings are not hidden.

## Practical scenarios and expected output

Run `shellcheck 00-getting-started/common/my_environment.sh`. Diagnostics may vary by ShellCheck version; a successful clean run generally prints no warnings and exits with status 0. Findings should be reviewed, not blindly suppressed.

## Verification procedures

```sh
shellcheck --version
command -v shellcheck
shellcheck --shell=bash 00-getting-started/common/my_environment.sh
```

`--version` reports the installed version; `command -v` prints the executable location; the final command analyzes the script. On Windows, use Git Bash for this Bash-oriented example.

## Common errors

- `command not found`: installation or PATH not refreshed; reopen the correct terminal.
- `SC####` about CRLF or unexpected characters: convert the script to LF.
- A file passes ShellCheck but later fails at runtime: static analysis is not a runtime test. Runtime testing is introduced during the Bash lessons.

## Troubleshooting

Confirm the file is a Bash script and use `--shell=bash`. Do not suppress a warning just to get a clean report; if suppression is justified, document why next to the directive and discuss with the instructor. See platform installation and [environment validation](environment-validation.md).

## Acceptance criteria

- [ ] ShellCheck CLI is available in the chosen development environment.
- [ ] You can explain a finding rather than merely silencing it.
- [ ] You know ShellCheck does not execute the script.

## Knowledge check

1. What does ShellCheck analyze?
2. Does a clean report guarantee the script is secure?
3. What should you do when a CRLF warning appears?

## Suggested Copilot learning prompts

- “Explain ShellCheck diagnostic SC#### in beginner-friendly language and give a minimal safe example.”
- “Review this Bash script for portability; do not suppress diagnostics or change files.”
