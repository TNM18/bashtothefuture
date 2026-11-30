#!/usr/bin/env bash
# Check command resolution before a fictional maintenance workflow.

required_command='grep'
resolved_command=$(command -v "$required_command")
command_status=$?

if [[ "$command_status" -eq 0 ]]; then
    printf 'Available command: %s resolves to %s.\n' "$required_command" "$resolved_command"
else
    printf 'Required command is unavailable: %s.\n' "$required_command"
fi

missing_command='workshop_command_not_installed'
missing_resolution=$(command -v "$missing_command")
missing_status=$?
if [[ "$missing_status" -eq 0 ]]; then
    printf 'Optional demonstration command is installed: %s.\n' "$missing_resolution"
else
    printf 'Optional demonstration command was not found: %s.\n' "$missing_command"
fi

exit 0
