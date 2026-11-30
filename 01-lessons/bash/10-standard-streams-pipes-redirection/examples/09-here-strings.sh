#!/usr/bin/env bash
# Demonstrate here-string newline behavior and grep result statuses.

service_setting='maintenance_window=approved'

if grep -q 'maintenance_window=approved' <<< "$service_setting"; then
    success_status=0
else
    success_status=$?
fi
printf 'Successful match status: %s\n' "$success_status" || exit $?
if [[ "$success_status" -ne 0 ]]; then
    printf '%s\n' 'ERROR: expected grep to find the setting.' >&2
    exit 1
fi

if grep -q 'maintenance_window=pending' <<< "$service_setting"; then
    no_match_status=0
else
    no_match_status=$?
fi
printf 'No-match status: %s (1 means no match)\n' "$no_match_status" || exit $?
if [[ "$no_match_status" -ne 1 ]]; then
    printf '%s\n' 'ERROR: expected grep status 1 for no match.' >&2
    exit 1
fi

if grep_error=$(grep -q 'setting' /dev/null/not-a-directory 2>&1); then
    execution_status=0
else
    execution_status=$?
fi
if [[ "$execution_status" -ne 2 || -z "$grep_error" ]]; then
    printf 'ERROR: expected a grep execution error (status 2), observed %s.\n' "$execution_status" >&2
    exit 1
fi
printf 'Execution error status: %s (distinct from no-match status 1)\n' "$execution_status" || exit $?

if newline_count=$(wc -l <<< "$service_setting"); then
    newline_count=${newline_count//[[:space:]]/}
else
    status=$?
    printf 'ERROR: wc -l failed with status %s.\n' "$status" >&2
    exit "$status"
fi
if [[ "$newline_count" -ne 1 ]]; then
    printf 'ERROR: expected the here-string to contain one newline; observed %s.\n' "$newline_count" >&2
    exit 1
fi
printf 'Here-string newline count from wc -l: %s\n' "$newline_count" || exit $?
printf 'Here-string text: <%s>\n' "$service_setting" || exit $?
