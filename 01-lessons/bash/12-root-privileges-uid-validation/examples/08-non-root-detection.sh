#!/usr/bin/env bash
# Detect insufficient effective identity and verify the returned status.

detect_insufficient_privilege() {
    if [[ "$EUID" -ne 0 ]]; then
        if ! printf '%s\n' 'ERROR: effective UID 0 is not present.' >&2; then
            return 2
        fi
        return 1
    fi
    return 0
}

if detect_insufficient_privilege; then
    observed_status=0
else
    observed_status=$?
fi

if [[ "$EUID" -ne 0 ]]; then
    expected_status=1
else
    expected_status=0
fi

if [[ "$observed_status" -eq 2 ]]; then
    exit 2
fi

if [[ "$observed_status" -ne "$expected_status" ]]; then
    printf 'ERROR: Expected detector status %s; observed %s.\n' \
        "$expected_status" "$observed_status" >&2
    exit 1
fi

printf 'Insufficient-privilege detector returned status %s as expected.\n' \
    "$observed_status" || exit $?
