#!/usr/bin/env bash
# Count fictional log warnings and verify match, no-match, and error statuses.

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

fictional_log="$practice_dir/fictional.log"
missing_log="$practice_dir/missing.log"
grep_error_file="$practice_dir/grep-error.txt"
if ! printf 'WARN disk threshold\nINFO backup complete\nWARN disk threshold\nERROR login denied\nWARN disk threshold\n' > "$fictional_log"; then
    printf 'ERROR: could not create fictional log: %s\n' "$fictional_log" >&2
    exit 1
fi

set -o pipefail
printf 'Warning matches: ' || exit $?
if warning_count=$(grep -c -F 'WARN' "$fictional_log"); then
    :
else
    status=$?
    printf 'ERROR: warning-count grep failed with status %s.\n' "$status" >&2
    exit "$status"
fi
if [[ "$warning_count" -ne 3 ]]; then
    printf 'ERROR: expected three warning records; observed %s.\n' "$warning_count" >&2
    exit 1
fi
printf '%s\n' "$warning_count" || exit $?

printf 'Distinct warning records:\n' || exit $?
grep -F 'WARN' "$fictional_log" | sort | uniq -c
matched_statuses=( "$?" "${PIPESTATUS[@]}" )
if [[ "${matched_statuses[0]}" -ne 0 ||
      "${matched_statuses[1]}" -ne 0 ||
      "${matched_statuses[2]}" -ne 0 ||
      "${matched_statuses[3]}" -ne 0 ]]; then
    printf 'ERROR: warning processing pipeline failed: %s\n' "${matched_statuses[*]}" >&2
    exit 1
fi

printf 'No-match check: ' || exit $?
grep -F 'NOTICE' "$fictional_log" | sort | uniq -c
no_match_statuses=( "$?" "${PIPESTATUS[@]}" )
if [[ "${no_match_statuses[0]}" -ne 1 ||
      "${no_match_statuses[1]}" -ne 1 ||
      "${no_match_statuses[2]}" -ne 0 ||
      "${no_match_statuses[3]}" -ne 0 ]]; then
    printf 'ERROR: no-match pipeline expected statuses 1 1 0 0; observed %s\n' "${no_match_statuses[*]}" >&2
    exit 1
fi
printf 'No match is valid (component statuses %s; pipefail status %s).\n' \
    "${no_match_statuses[*]:1}" "${no_match_statuses[0]}" || exit $?

printf 'Operational-error check: ' || exit $?
grep -F 'WARN' "$missing_log" 2> "$grep_error_file" | sort | uniq -c
error_statuses=( "$?" "${PIPESTATUS[@]}" )
if [[ "${error_statuses[0]}" -ne 2 ||
      "${error_statuses[1]}" -ne 2 ||
      "${error_statuses[2]}" -ne 0 ||
      "${error_statuses[3]}" -ne 0 ]]; then
    printf 'ERROR: missing-log pipeline expected statuses 2 2 0 0; observed %s\n' "${error_statuses[*]}" >&2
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
    printf '%s\n' 'ERROR: grep execution error did not produce a diagnostic.' >&2
    exit 1
fi
printf 'Grep execution error was captured (component statuses %s; pipefail status %s).\n' \
    "${error_statuses[*]:1}" "${error_statuses[0]}" || exit $?
