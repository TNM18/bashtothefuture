#!/usr/bin/env bash
# Capture a command's exit status immediately for an administrative report.

false
command_status=$?
printf 'The fictional check returned status %s.\n' "$command_status"
exit 0
