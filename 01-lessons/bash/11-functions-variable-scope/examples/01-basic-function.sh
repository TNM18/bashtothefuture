#!/usr/bin/env bash
# Define and call a function that prints a fictional maintenance message.

print_maintenance_message() {
    printf '%s\n' 'The fictional maintenance window is ready for review.'
}

if print_maintenance_message; then
    printf '%s\n' 'Function call completed successfully.' || exit $?
else
    printf '%s\n' 'ERROR: Could not print the maintenance message.' >&2
    exit 1
fi

exit 0
