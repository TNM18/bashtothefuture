#!/usr/bin/env bash

# Compare configured shell information with the running Bash process.
# This script reads process and command information but changes nothing.
printf '%s\n' \
    'Shell and command lookup example' \
    '--------------------------------'
printf 'Configured shell value: %s\n' "$SHELL"
printf 'Bash version in this script: %s\n' "$BASH_VERSION"
printf 'Process selected by the current shell:\n'
ps -p "$$"
printf 'Bash command resolution: %s\n' "$(command -v bash)"
