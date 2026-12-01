#!/usr/bin/env bash
# Demonstrate current permission checks without requiring root.

if [[ -r "$0" ]]; then
    script_readable='yes'
else
    script_readable='no'
fi

if [[ -w . ]]; then
    working_directory_writable='yes'
else
    working_directory_writable='no'
fi

printf 'Current script readable by this process: %s\n' "$script_readable" || exit $?
printf 'Current working directory writable by this process: %s\n' \
    "$working_directory_writable" || exit $?
printf '%s\n' 'No root check was required for these permission tests.' || exit $?
