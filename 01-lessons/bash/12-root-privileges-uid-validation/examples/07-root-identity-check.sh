#!/usr/bin/env bash
# Identify whether this Bash process has effective UID zero.

printf 'Effective UID: %s\n' "$EUID" || exit $?
if [[ "$EUID" -eq 0 ]]; then
    printf '%s\n' 'Root-level effective identity detected: yes' || exit $?
else
    printf '%s\n' 'Root-level effective identity detected: no' || exit $?
fi
