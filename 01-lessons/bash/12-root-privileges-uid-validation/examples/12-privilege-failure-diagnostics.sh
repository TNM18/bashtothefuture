#!/usr/bin/env bash
# Keep a privilege diagnostic on stderr and propagate its status from the script.

require_effective_root() {
    if (( EUID == 0 )); then
        return 0
    fi

    printf '%s\n' 'ERROR: effective UID 0 is required.' >&2 || return $?
    return 77
}

if require_effective_root; then
    observed_status=0
else
    observed_status=$?
fi

printf 'Caller captured privilege status %s.\n' "$observed_status" || exit $?
exit "$observed_status"
