#!/usr/bin/env bash
# Demonstrate append-style stdout redirection.

practice_dir=''
original_practice_dir=''
cleanup() {
    local original_status=$?
    local cleanup_status=0
    trap - EXIT
    if [[ -z "$original_practice_dir" ]]; then
        printf '%s\n' 'ERROR: recorded temporary directory path is empty; refusing cleanup.' >&2
        cleanup_status=1
    elif [[ "$practice_dir" != "$original_practice_dir" ]]; then
        printf 'ERROR: temporary directory path changed; refusing cleanup: %s -> %s\n' "$original_practice_dir" "$practice_dir" >&2
        cleanup_status=1
    elif [[ ! -d "$original_practice_dir" ]]; then
        printf 'ERROR: temporary practice directory is missing: %s\n' "$practice_dir" >&2
        cleanup_status=1
    elif ! rm -rf -- "$original_practice_dir"; then
        printf 'ERROR: could not remove temporary practice directory: %s\n' "$practice_dir" >&2
        cleanup_status=1
    fi
    [[ "$original_status" -ne 0 ]] && exit "$original_status"
    [[ "$cleanup_status" -ne 0 ]] && exit 1
    exit 0
}
if ! practice_dir=$(mktemp -d) || [[ -z "$practice_dir" || ! -d "$practice_dir" ]]; then
    printf '%s\n' 'ERROR: temporary directory creation failed.' >&2
    exit 1
fi
original_practice_dir="$practice_dir"
trap cleanup EXIT
audit_file="$practice_dir/audit.txt"

if ! printf 'audit=login\n' > "$audit_file"; then
    printf 'ERROR: could not create temporary audit output.\n' >&2
    exit 1
fi
if ! printf 'audit=logout\n' 1>> "$audit_file"; then
    printf 'ERROR: could not append temporary audit output.\n' >&2
    exit 1
fi
if ! audit_contents=$(cat -- "$audit_file"); then
    printf 'ERROR: could not read temporary audit output.\n' >&2
    exit 1
fi
if [[ "$audit_contents" != $'audit=login\naudit=logout' ]]; then
    printf '%s\n' 'ERROR: audit records were not in the expected order.' >&2
    exit 1
fi
if ! printf '%s\n' "$audit_contents"; then
    exit 1
fi
