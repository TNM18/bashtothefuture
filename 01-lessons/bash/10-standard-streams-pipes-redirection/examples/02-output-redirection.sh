#!/usr/bin/env bash
# Demonstrate overwrite-style stdout redirection.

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
        printf 'ERROR: temporary directory path changed from %s to %s; refusing cleanup.\n' "$original_practice_dir" "$practice_dir" >&2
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

output_file="$practice_dir/result.txt"
if ! printf 'fictional original content\n' > "$output_file"; then
    printf 'ERROR: could not create temporary output: %s\n' "$output_file" >&2
    exit 1
fi
if original_content=$(cat -- "$output_file"); then
    :
else
    status=$?
    printf 'ERROR: could not read original temporary output: %s\n' "$output_file" >&2
    exit "$status"
fi
if [[ "$original_content" != 'fictional original content' ]]; then
    printf '%s\n' 'ERROR: original file content was unexpected.' >&2
    exit 1
fi
printf 'Original content:\n%s\n' "$original_content" || exit $?

if ! printf 'replacement content after truncation\n' 1> "$output_file"; then
    printf 'ERROR: could not overwrite temporary output: %s\n' "$output_file" >&2
    exit 1
fi
if old_content=$(cat -- "$output_file"); then
    :
else
    status=$?
    printf 'ERROR: could not read temporary output: %s\n' "$output_file" >&2
    exit "$status"
fi
if [[ "$old_content" != 'replacement content after truncation' ||
      "$old_content" == *'fictional original content'* ]]; then
    printf 'ERROR: old content remains or the new content is incorrect: %s\n' "$output_file" >&2
    exit 1
fi
printf 'Replacement content:\n' || exit $?
if cat -- "$output_file"; then
    :
else
    status=$?
    printf 'ERROR: could not display temporary output: %s\n' "$output_file" >&2
    exit "$status"
fi
