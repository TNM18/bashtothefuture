#!/usr/bin/env bash
# Demonstrate stdout/stderr redirection order.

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
        printf 'ERROR: temporary practice directory is missing: %s\n' "$original_practice_dir" >&2
        cleanup_status=1
    elif ! rm -rf -- "$original_practice_dir"; then
        printf 'ERROR: could not remove temporary practice directory: %s\n' "$original_practice_dir" >&2
        cleanup_status=1
    fi
    if [[ "$original_status" -ne 0 ]]; then
        exit "$original_status"
    fi
    if [[ "$cleanup_status" -ne 0 ]]; then
        exit 1
    fi
    exit 0
}
if ! practice_dir=$(mktemp -d) || [[ -z "$practice_dir" || ! -d "$practice_dir" ]]; then
    printf '%s\n' 'ERROR: temporary directory creation failed.' >&2
    exit 1
fi
original_practice_dir="$practice_dir"
trap cleanup EXIT

first_file="$practice_dir/first.txt"
second_file="$practice_dir/second.txt"

emit() {
    printf 'normal result\n' || return $?
    printf 'diagnostic result\n' >&2 || return $?
}

if emit > "$first_file" 2>&1; then
    :
else
    status=$?
    printf 'ERROR: > FILE 2>&1 emission failed.\n' >&2
    exit "$status"
fi
if ! first_content=$(cat -- "$first_file"); then
    printf 'ERROR: could not read first redirection result.\n' >&2
    exit 1
fi
if [[ "$first_content" != $'normal result\ndiagnostic result' ]]; then
    printf '%s\n' 'ERROR: COMMAND > FILE 2>&1 produced unexpected content.' >&2
    exit 1
fi

# SC2069 is intentional here: stderr keeps the original stdout destination.
# shellcheck disable=SC2069
if emit 2>&1 > "$second_file"; then
    :
else
    status=$?
    printf 'ERROR: 2>&1 > FILE emission failed.\n' >&2
    exit "$status"
fi
if ! second_content=$(cat -- "$second_file"); then
    printf 'ERROR: could not read second redirection result.\n' >&2
    exit 1
fi
if [[ "$second_content" != 'normal result' ]]; then
    printf '%s\n' 'ERROR: second stdout file produced unexpected content.' >&2
    exit 1
fi

printf 'COMMAND > FILE 2>&1 file:\n%s\n' "$first_content" || exit $?
printf 'COMMAND 2>&1 > FILE stdout file:\n%s\n' "$second_content" || exit $?
printf 'Second-form diagnostic was written to the original stdout destination.\n' || exit $?
