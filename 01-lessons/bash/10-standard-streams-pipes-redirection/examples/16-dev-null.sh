#!/usr/bin/env bash
# Demonstrate selective and complete stream discard without hiding statuses.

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

stderr_file="$practice_dir/preserved-stderr.txt"
stdout_file="$practice_dir/preserved-stdout.txt"

emit_stdout_discard_demo() {
    printf 'discarded stdout only message\n' || return $?
    printf 'preservable stderr diagnostic\n' >&2 || return $?
}

if emit_stdout_discard_demo > /dev/null 2> "$stderr_file"; then
    :
else
    status=$?
    printf 'ERROR: stdout-discard demonstration failed with status %s.\n' "$status" >&2
    exit "$status"
fi
if preserved_stderr=$(cat -- "$stderr_file"); then
    :
else
    status=$?
    printf 'ERROR: could not read preserved stderr fixture: %s\n' "$stderr_file" >&2
    exit "$status"
fi
if [[ "$preserved_stderr" != 'preservable stderr diagnostic' ]]; then
    printf '%s\n' 'ERROR: stdout discard did not preserve the expected stderr.' >&2
    exit 1
fi
printf 'Verified stdout was discarded; stderr follows:\n' || exit $?
printf '%s\n' "$preserved_stderr" >&2 || exit $?

emit_stderr_discard_demo() {
    printf 'preserved stdout message\n' || return $?
    printf 'discarded stderr only message\n' >&2 || return $?
}
if emit_stderr_discard_demo 2> /dev/null > "$stdout_file"; then
    :
else
    status=$?
    printf 'ERROR: stderr-discard demonstration failed with status %s.\n' "$status" >&2
    exit "$status"
fi
if preserved_stdout=$(cat -- "$stdout_file"); then
    :
else
    status=$?
    printf 'ERROR: could not read preserved stdout fixture: %s\n' "$stdout_file" >&2
    exit "$status"
fi
if [[ "$preserved_stdout" != 'preserved stdout message' ]]; then
    printf '%s\n' 'ERROR: stderr discard did not preserve the expected stdout.' >&2
    exit 1
fi
printf 'Verified stderr was discarded; stdout follows:\n%s\n' "$preserved_stdout" || exit $?

emit_both_discard_demo() {
    printf 'discarded both-stream stdout message\n' || return $?
    printf 'discarded both-stream stderr message\n' >&2 || return $?
}
if emit_both_discard_demo &> /dev/null; then
    :
else
    status=$?
    printf 'ERROR: both-stream discard failed with status %s.\n' "$status" >&2
    exit "$status"
fi

emit_nonzero() {
    printf 'discarded failing-command stdout message\n' || return $?
    printf 'discarded failing-command stderr message\n' >&2 || return $?
    return 7
}
emit_nonzero &> /dev/null
nonzero_status=$?
if [[ "$nonzero_status" -ne 7 ]]; then
    printf 'ERROR: discarding output changed the intentional status 7 to %s.\n' "$nonzero_status" >&2
    exit 1
fi
printf 'Discarding both streams kept the failing command status %s.\n' "$nonzero_status" || exit $?
printf 'All /dev/null demonstrations completed.\n' || exit $?
