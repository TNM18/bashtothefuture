#!/usr/bin/env bash
# Compare readability for fictional application logs with different modes.

practice_dir=''
restricted_directory=''

cleanup() {
    local original_status=$?
    local cleanup_status=0

    trap - EXIT

    if [[ -z "$practice_dir" ]]; then
        printf '%s\n' 'ERROR: Temporary directory path is empty; refusing cleanup.' >&2
        cleanup_status=1
    else
        if [[ -n "$restricted_directory" && -d "$restricted_directory" ]]; then
            if ! chmod u+rwx "$restricted_directory"; then
                printf 'ERROR: Could not restore permissions on temporary directory: %s\n' "$restricted_directory" >&2
                cleanup_status=1
            fi
        fi
        if ! rm -rf -- "$practice_dir"; then
            printf 'ERROR: Could not remove temporary practice directory: %s\n' "$practice_dir" >&2
            cleanup_status=1
        fi
    fi

    if [[ "$original_status" -ne 0 ]]; then
        exit "$original_status"
    fi
    if [[ "$cleanup_status" -ne 0 ]]; then
        exit 1
    fi
    exit 0
}

if ! practice_dir=$(mktemp -d) || [[ -z "$practice_dir" ]]; then
    printf '%s\n' 'ERROR: Could not create a temporary practice directory.' >&2
    exit 1
fi
trap cleanup EXIT

readable_log="$practice_dir/app-readable.log"
restricted_log="$practice_dir/app-restricted.log"
missing_log="$practice_dir/missing.log"
if ! printf '%s\n' 'fictional service started' > "$readable_log"; then
    printf '%s\n' 'ERROR: Could not create the readable log fixture.' >&2
    exit 1
fi
if ! printf '%s\n' 'fictional restricted event' > "$restricted_log"; then
    printf '%s\n' 'ERROR: Could not create the restricted log fixture.' >&2
    exit 1
fi
if ! chmod 600 "$readable_log" "$restricted_log"; then
    printf '%s\n' 'ERROR: Could not set the log fixtures to mode 600.' >&2
    exit 1
fi

if [[ -r "$readable_log" ]]; then
    printf '%s\n' 'Existing readable log: readable by this process.'
else
    printf '%s\n' 'Existing readable log: not readable by this process.'
fi

if [[ -r "$restricted_log" ]]; then
    printf '%s\n' 'Mode 600 log: readable by this process.'
else
    printf '%s\n' 'Mode 600 log: not readable by this process.'
fi

if ! chmod 000 "$restricted_log"; then
    printf '%s\n' 'ERROR: Could not remove permissions from the temporary log fixture.' >&2
    exit 1
fi
if [[ -r "$restricted_log" ]]; then
    printf '%s\n' 'Mode 000 log: readable by this process.'
else
    printf '%s\n' 'Mode 000 log: not readable by this process.'
fi

if [[ -r "$missing_log" ]]; then
    printf '%s\n' 'Unexpected: missing log is readable.'
else
    printf '%s\n' 'Missing log: not readable by this process.'
fi
