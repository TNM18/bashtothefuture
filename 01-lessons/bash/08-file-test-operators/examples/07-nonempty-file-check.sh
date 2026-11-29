#!/usr/bin/env bash
# Distinguish an empty configuration from a nonempty one.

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

populated_configuration="$practice_dir/service.conf"
empty_configuration="$practice_dir/empty.conf"
if ! printf '%s\n' 'service_mode=maintenance' > "$populated_configuration"; then
    printf '%s\n' 'ERROR: Could not create the populated configuration fixture.' >&2
    exit 1
fi
if ! touch "$empty_configuration"; then
    printf '%s\n' 'ERROR: Could not create the empty configuration fixture.' >&2
    exit 1
fi

if [[ -s "$populated_configuration" ]]; then
    printf '%s\n' 'Nonempty configuration detected.'
else
    printf '%s\n' 'Configuration is empty or missing.'
fi

if [[ -s "$empty_configuration" ]]; then
    printf '%s\n' 'Unexpected: empty configuration has content.'
else
    printf '%s\n' 'Zero-byte configuration correctly fails the size test.'
fi
