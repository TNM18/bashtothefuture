#!/usr/bin/env bash
# Use a negated existence test to identify a missing backup marker.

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

backup_marker="$practice_dir/backup-complete.marker"
existing_marker="$practice_dir/previous-run.marker"
if ! printf '%s\n' 'fictional marker' > "$existing_marker"; then
    printf '%s\n' 'ERROR: Could not create the fictional marker fixture.' >&2
    exit 1
fi

if [[ ! -e "$backup_marker" ]]; then
    printf '%s\n' 'No completion marker exists; a backup is not being claimed.'
else
    printf '%s\n' 'A completion marker exists.'
fi

if [[ ! -e "$existing_marker" ]]; then
    printf '%s\n' 'Unexpected: existing marker was reported missing.'
else
    printf '%s\n' 'Existing marker correctly makes the negated test false.'
fi
