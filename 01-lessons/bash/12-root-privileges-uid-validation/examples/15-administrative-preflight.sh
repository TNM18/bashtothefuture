#!/usr/bin/env bash
# Check read-only administrative prerequisites without requesting elevation.

preflight_status=0

printf '%s\n' 'Read-only administrative preflight:' || exit $?

if command -v -- id >/dev/null 2>&1; then
    printf '%s\n' 'id command available: PASS' || exit $?
else
    printf '%s\n' 'ERROR: id command is not available in PATH.' >&2 || exit $?
    printf '%s\n' 'id command available: FAIL' || exit $?
    preflight_status=1
fi

if [[ -r /etc/passwd ]]; then
    printf '%s\n' '/etc/passwd readable: PASS' || exit $?
else
    printf '%s\n' 'ERROR: /etc/passwd is not readable by this process.' >&2 || exit $?
    printf '%s\n' '/etc/passwd readable: FAIL' || exit $?
    preflight_status=1
fi

if [[ "$preflight_status" -eq 0 ]]; then
    printf '%s\n' 'No privileged operation was requested.' || exit $?
fi

exit "$preflight_status"
