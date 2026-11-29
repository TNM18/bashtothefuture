#!/usr/bin/env bash
# Compare write access for fictional backup destination directories.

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

backup_directory="$practice_dir/backup-output"
no_write_directory="$practice_dir/no-write"
missing_directory="$practice_dir/not-created"
restricted_directory="$no_write_directory"

if ! mkdir -p "$backup_directory" "$no_write_directory"; then
    printf '%s\n' 'ERROR: Could not create the fictional destination directories.' >&2
    exit 1
fi
if ! chmod 700 "$backup_directory"; then
    printf '%s\n' 'ERROR: Could not set the writable destination to mode 700.' >&2
    exit 1
fi
if ! chmod 500 "$no_write_directory"; then
    printf '%s\n' 'ERROR: Could not remove write permission from the temporary directory.' >&2
    exit 1
fi

if [[ -w "$backup_directory" ]]; then
    printf '%s\n' 'Existing backup directory: writable by this process.'
else
    printf '%s\n' 'Existing backup directory: not writable by this process.'
fi

if [[ -w "$no_write_directory" ]]; then
    printf '%s\n' 'Mode 500 directory: writable by this process.'
else
    printf '%s\n' 'Mode 500 directory: not writable by this process.'
fi

if [[ -x "$no_write_directory" ]]; then
    printf '%s\n' 'Mode 500 directory: searchable by this process.'
else
    printf '%s\n' 'Mode 500 directory: not searchable by this process.'
fi

if [[ -w "$missing_directory" ]]; then
    printf '%s\n' 'Unexpected: missing directory is writable.'
else
    printf '%s\n' 'Missing directory: not writable by this process.'
fi
