#!/usr/bin/env bash
# Return a documented privilege status and let the caller decide what to do.

require_effective_root() {
    if (( EUID == 0 )); then
        return 0
    fi

    if ! printf '%s\n' 'ERROR: this operation requires effective UID 0.' >&2; then
        return 1
    fi
    return 77
}

if require_effective_root; then
    observed_status=0
else
    observed_status=$?
fi

if [[ "$observed_status" -ne 0 && "$observed_status" -ne 77 ]]; then
    printf 'ERROR: Privilege validator failed unexpectedly with status %s.\n' \
        "$observed_status" >&2 || exit $?
    exit "$observed_status"
fi

printf 'Caller received privilege-check status %s.\n' "$observed_status" || exit $?
printf '%s\n' 'No privileged operation was performed.' || exit $?
