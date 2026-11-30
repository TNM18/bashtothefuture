#!/usr/bin/env bash
# Demonstrate ordinary pipes, |&, matching counts, grouping, and truncation.

practice_dir=''
original_practice_dir=''
# ShellCheck does not resolve this indirect EXIT-trap invocation.
# shellcheck disable=SC2329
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

fictional_records='WARN disk threshold
INFO backup complete
WARN disk threshold
ERROR login denied
WARN disk threshold'
grep_error_file="$practice_dir/grep-error.txt"
distinct_count_file="$practice_dir/distinct-count.txt"

matches_expected_no_match() {
    local -a statuses=( "$@" )
    if [[ "${statuses[0]}" -ne 0 || "${statuses[1]}" -ne 1 ]]; then
        return 1
    fi
}

emit_stream_records() {
    printf 'stdout record\n' || return $?
    printf 'stderr record\n' >&2 || return $?
}

printf 'Ordinary pipe: '
emit_stream_records | grep -F 'stderr record' >/dev/null
statuses=( "${PIPESTATUS[@]}" )
if ! matches_expected_no_match "${statuses[@]}"; then
    printf 'ERROR: ordinary pipe expected component statuses 0 and 1; observed %s\n' "${statuses[*]}" >&2
    exit 1
fi
printf 'expected no-match succeeded (component statuses %s).\n' "${statuses[*]}" || exit $?

printf 'Unexpected-match validation: '
printf 'stderr record\n' | grep -F 'stderr record' >/dev/null
match_statuses=( "${PIPESTATUS[@]}" )
if ! matches_expected_no_match "${match_statuses[@]}"; then
    printf 'unexpected match correctly rejected (component statuses %s).\n' "${match_statuses[*]}" || exit $?
else
    printf '%s\n' 'ERROR: unexpected match was accepted.' >&2
    exit 1
fi

if grep -q '[' <<< "$fictional_records" 2> "$grep_error_file"; then
    grep_error_status=0
else
    grep_error_status=$?
fi
if [[ "$grep_error_status" -ne 2 ]]; then
    printf 'ERROR: expected grep execution status 2; observed %s.\n' "$grep_error_status" >&2
    exit 1
fi
if grep_error=$(cat -- "$grep_error_file"); then
    :
else
    status=$?
    printf 'ERROR: could not read captured grep diagnostic.\n' >&2
    exit "$status"
fi
if [[ -z "$grep_error" ]]; then
    printf '%s\n' 'ERROR: grep returned an execution error without a diagnostic.' >&2
    exit 1
fi
printf 'Grep execution error correctly rejected (status %s).\n' "$grep_error_status" || exit $?

printf 'Pipe with |&: '
emit_stream_records |& grep -F 'stderr record'
statuses=( "${PIPESTATUS[@]}" )
if [[ "${statuses[0]}" -ne 0 || "${statuses[1]}" -ne 0 ]]; then
    printf 'ERROR: |& pipeline failed: %s\n' "${statuses[*]}" >&2
    exit 1
fi

printf 'Grouped matching records with sort and uniq -c:\n' || exit $?
printf '%s\n' "$fictional_records" | grep -F 'WARN' | sort | uniq -c
statuses=( "${PIPESTATUS[@]}" )
if [[ "${statuses[0]}" -ne 0 || "${statuses[1]}" -ne 0 ||
      "${statuses[2]}" -ne 0 || "${statuses[3]}" -ne 0 ]]; then
    printf 'ERROR: grouped-record pipeline failed: %s\n' "${statuses[*]}" >&2
    exit 1
fi

printf 'Total matching records from grep -c:\n' || exit $?
if total_matches=$(grep -c -F 'WARN' <<< "$fictional_records"); then
    :
else
    status=$?
    printf 'ERROR: grep -c failed with status %s.\n' "$status" >&2
    exit "$status"
fi
if [[ "$total_matches" -ne 3 ]]; then
    printf 'ERROR: expected three matching records; observed %s.\n' "$total_matches" >&2
    exit 1
fi
printf '%s\n' "$total_matches" || exit $?

printf 'Distinct grouped record count from uniq and wc -l:\n' || exit $?
printf '%s\n' "$fictional_records" |
    grep -F 'WARN' |
    sort |
    uniq |
    wc -l > "$distinct_count_file"
statuses=( "${PIPESTATUS[@]}" )
if [[ "${statuses[0]}" -ne 0 || "${statuses[1]}" -ne 0 ||
      "${statuses[2]}" -ne 0 || "${statuses[3]}" -ne 0 ||
      "${statuses[4]}" -ne 0 ]]; then
    printf 'ERROR: distinct-count pipeline failed: %s\n' "${statuses[*]}" >&2
    exit 1
fi
if read -r distinct_count < "$distinct_count_file"; then
    :
else
    status=$?
    printf 'ERROR: could not read the distinct-count fixture.\n' >&2
    exit "$status"
fi
if [[ "$distinct_count" -ne 1 ]]; then
    printf 'ERROR: expected one distinct grouped record; observed %s.\n' "$distinct_count" >&2
    exit 1
fi
printf '%s\n' "$distinct_count" || exit $?

printf 'First two matching records from head -n 2:\n' || exit $?
printf '%s\n' "$fictional_records" | grep -F 'WARN' | head -n 2
statuses=( "${PIPESTATUS[@]}" )
if [[ "${statuses[0]}" -ne 0 || "${statuses[1]}" -ne 0 || "${statuses[2]}" -ne 0 ]]; then
    printf 'ERROR: head pipeline failed: %s\n' "${statuses[*]}" >&2
    exit 1
fi

printf 'Last two matching records from tail -n 2:\n' || exit $?
printf '%s\n' "$fictional_records" | grep -F 'WARN' | tail -n 2
statuses=( "${PIPESTATUS[@]}" )
if [[ "${statuses[0]}" -ne 0 || "${statuses[1]}" -ne 0 || "${statuses[2]}" -ne 0 ]]; then
    printf 'ERROR: tail pipeline failed: %s\n' "${statuses[*]}" >&2
    exit 1
fi

exit 0
