#!/usr/bin/env bash

# Display read-only system information.

printf 'System report\n'
printf -- '-------------\n'
printf 'Date and time: %s\n' "$(date)"
printf 'Hostname: %s\n' "$(hostname)"
printf 'Username: %s\n' "$(id -un)"
printf 'Operating system: %s\n' "$(uname -s)"
printf 'Working directory: %s\n' "$(pwd)"
printf 'Bash version: %s\n' "$BASH_VERSION"

