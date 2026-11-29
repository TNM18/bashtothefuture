#!/usr/bin/env bash
# Distinguish a regular configuration file from a directory.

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

configuration_file="$practice_dir/application.conf"
backup_directory="$practice_dir/backup"
if ! printf '%s\n' 'retention_days=7' > "$configuration_file"; then
    printf '%s\n' 'ERROR: Could not create the fictional configuration fixture.' >&2
    exit 1
fi
if ! mkdir -p "$backup_directory"; then
    printf '%s\n' 'ERROR: Could not create the fictional backup directory.' >&2
    exit 1
fi

if [[ -f "$configuration_file" ]]; then
    printf '%s\n' 'Configuration is a regular file.'
else
    printf '%s\n' 'Configuration is not a regular file.'
fi

if [[ -f "$backup_directory" ]]; then
    printf '%s\n' 'Unexpected: backup path is a regular file.'
else
    printf '%s\n' 'Backup directory correctly fails the regular-file test.'
fi
