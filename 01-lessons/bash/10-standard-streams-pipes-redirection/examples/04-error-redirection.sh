#!/usr/bin/env bash
# Demonstrate redirecting fictional stderr to a temporary file.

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
error_file="$practice_dir/errors.txt"

emit_warning() {
    printf 'fictional operational warning\n' >&2 || return $?
}

if ! emit_warning 2> "$error_file"; then
    printf 'ERROR: could not capture stderr in %s\n' "$error_file" >&2
    exit 1
fi
emit_second_warning() {
    printf 'fictional operational second diagnostic\n' >&2 || return $?
}

if ! emit_second_warning 2>> "$error_file"; then
    printf '%s\n' 'ERROR: could not append stderr.' >&2
    exit 1
fi
if ! captured_errors=$(cat -- "$error_file"); then
    printf 'ERROR: could not read captured stderr: %s\n' "$error_file" >&2
    exit 1
fi
expected_errors=$'fictional operational warning\nfictional operational second diagnostic'
if [[ "$captured_errors" != "$expected_errors" ]]; then
    printf 'ERROR: captured stderr mismatch.\nObserved: <%s>\n' "$captured_errors" >&2
    exit 1
fi
printf 'Captured stderr contents:\n%s\n' "$captured_errors" || exit $?
printf 'Normal stdout remains separate.\n' || exit $?
