#!/usr/bin/env bash
# Verify separate, overwrite, and append redirection for both output streams.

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

stdout_file="$practice_dir/stdout.txt"
stderr_file="$practice_dir/stderr.txt"
combined_file="$practice_dir/combined.txt"

emit_streams() {
    printf 'separate stdout message\n' || return $?
    printf 'separate stderr message\n' >&2 || return $?
}

if emit_streams > "$stdout_file" 2> "$stderr_file"; then
    :
else
    status=$?
    printf '%s\n' 'ERROR: separate stream redirection failed.' >&2
    exit "$status"
fi
if stdout_content=$(cat -- "$stdout_file"); then
    :
else
    status=$?
    printf 'ERROR: could not read %s\n' "$stdout_file" >&2
    exit "$status"
fi
if stderr_content=$(cat -- "$stderr_file"); then
    :
else
    status=$?
    printf 'ERROR: could not read %s\n' "$stderr_file" >&2
    exit "$status"
fi
if [[ "$stdout_content" != 'separate stdout message' ||
      "$stderr_content" != 'separate stderr message' ]]; then
    printf '%s\n' 'ERROR: separate stream redirection produced unexpected content.' >&2
    exit 1
fi

if emit_streams > "$combined_file" 2>&1; then
    :
else
    status=$?
    printf '%s\n' 'ERROR: > FILE 2>&1 redirection failed.' >&2
    exit "$status"
fi
if combined_content=$(cat -- "$combined_file"); then
    :
else
    status=$?
    printf 'ERROR: could not read %s after > FILE 2>&1\n' "$combined_file" >&2
    exit "$status"
fi
expected_combined=$'separate stdout message\nseparate stderr message'
if [[ "$combined_content" != "$expected_combined" ]]; then
    printf '%s\n' 'ERROR: > FILE 2>&1 produced unexpected content.' >&2
    exit 1
fi

if emit_streams &> "$combined_file"; then
    :
else
    status=$?
    printf '%s\n' 'ERROR: &> FILE redirection failed.' >&2
    exit "$status"
fi
if combined_content=$(cat -- "$combined_file"); then
    :
else
    status=$?
    printf 'ERROR: could not read %s after &> FILE\n' "$combined_file" >&2
    exit "$status"
fi
if [[ "$combined_content" != "$expected_combined" ]]; then
    printf '%s\n' 'ERROR: &> FILE did not overwrite with expected content.' >&2
    exit 1
fi

if emit_streams &>> "$combined_file"; then
    :
else
    status=$?
    printf '%s\n' 'ERROR: &>> FILE redirection failed.' >&2
    exit "$status"
fi
if combined_content=$(cat -- "$combined_file"); then
    :
else
    status=$?
    printf 'ERROR: could not read %s after &>> FILE\n' "$combined_file" >&2
    exit "$status"
fi
expected_appended=$'separate stdout message\nseparate stderr message\nseparate stdout message\nseparate stderr message'
if [[ "$combined_content" != "$expected_appended" ]]; then
    printf '%s\n' 'ERROR: &>> FILE did not append expected content.' >&2
    exit 1
fi

printf 'Separate stdout: %s\n' "$stdout_content" || exit $?
printf 'Separate stderr: %s\n' "$stderr_content" || exit $?
printf 'Combined with > FILE 2>&1:\n%s\n' "$expected_combined" || exit $?
printf 'Combined after &> FILE then &>> FILE:\n%s\n' "$combined_content" || exit $?
