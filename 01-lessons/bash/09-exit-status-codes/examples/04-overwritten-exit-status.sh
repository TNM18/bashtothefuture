#!/usr/bin/env bash
# Show how a later successful command replaces the status stored in $?.

false
printf '%s\n' 'This reporting command succeeds after false.'
captured_status=$?
printf 'Status captured after printf: %s\n' "$captured_status"
exit 0
