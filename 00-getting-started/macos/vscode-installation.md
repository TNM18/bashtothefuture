# Visual Studio Code on macOS

## Introduction and learning objectives

Install Visual Studio Code, open workshop folders, use its integrated terminal, and enable the `code` command in macOS Terminal.

## Why this matters

VS Code provides an editor for course files and an integrated terminal. The shell terminal is still distinct from the Linux lab; scripts must be tested remotely.

## Prerequisites

macOS with internet access and permission to install applications. Homebrew is optional; the official VS Code download is available from `https://code.visualstudio.com/`.

## Installation or configuration checklist

- [ ] Download the macOS build appropriate for Intel or Apple silicon, or install with Homebrew.
- [ ] Open VS Code once and complete initial prompts.
- [ ] Install the `code` command in PATH.
- [ ] Verify desktop and terminal launch.

## Step-by-step instructions

Download and install from the official VS Code site. Alternatively, in macOS Terminal:

```sh
brew install --cask visual-studio-code
```

`brew install` asks Homebrew to install a package; `--cask` selects a macOS application package; `visual-studio-code` is the package name. Launch VS Code, open the Command Palette with `Cmd+Shift+P`, search for **Shell Command: Install 'code' command in PATH**, and select it. Restart Terminal.

In Terminal, enter:

```sh
code --version
code .
```

`code --version` prints the CLI version. `code .` opens the current directory (`.` means current directory) as a VS Code workspace. In VS Code, **Terminal → New Terminal** opens an integrated terminal.

## Detailed command explanations

The `code` command is installed into a PATH location by the VS Code command palette. `--version` requests version information; `.` is a path argument. To open a specific folder, provide its path, e.g. `code ~/work/bashtothefuture`.

## Practical scenarios and expected output

From the workshop repository root, `code .` opens its files in the Explorer. The integrated terminal prompt may use zsh by default; Bash can be selected in the terminal profile menu when needed.

## Verification procedures

Confirm the application launches, `code --version` prints version information, and `code .` opens the current folder. Run `command -v code` to show the executable path.

## Common errors

- `zsh: command not found: code`: run the shell command installation action and reopen Terminal.
- Cask unavailable: use the official download page or update Homebrew's metadata.
- Wrong CPU build: download the Intel or Apple silicon edition suitable for the Mac.

## Troubleshooting

Check `echo "$PATH"` and `command -v code` in a newly opened Terminal. Avoid manually deleting application or PATH files. If managed by an organization, ask the administrator about app installation permissions.

## Acceptance criteria

- [ ] VS Code opens normally.
- [ ] `code --version` works in macOS Terminal.
- [ ] `code .` opens the current directory.

## Knowledge check

1. What does the dot in `code .` represent?
2. How is the VS Code integrated terminal opened?
3. Does opening a local folder connect it to Linux automatically?

## Suggested Copilot learning prompts

- “Explain how the `code` shell command differs from opening VS Code from the Dock.”
- “Show me how to verify the current VS Code terminal shell without changing my system.”
