#!/usr/bin/env bash
# Demonstrate tee overwrite and append with verified report output.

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

report_file="$practice_dir/report.txt"
if ! printf 'OLD fictional report content\n' > "$report_file"; then
    printf 'ERROR: could not create initial fictional report: %s\n' "$report_file" >&2
    exit 1
fi
if old_report=$(cat -- "$report_file"); then
    :
else
    status=$?
    printf 'ERROR: could not read initial fictional report: %s\n' "$report_file" >&2
    exit "$status"
fi
if [[ "$old_report" != 'OLD fictional report content' ]]; then
    printf '%s\n' 'ERROR: initial fictional report content was not created as expected.' >&2
    exit 1
fi

set -o pipefail
printf 'WARN disk\nINFO complete\nWARN disk\n' |
    grep 'WARN' |
    tee "$report_file"
statuses=( "${PIPESTATUS[@]}" )
if [[ "${statuses[0]}" -ne 0 || "${statuses[1]}" -ne 0 || "${statuses[2]}" -ne 0 ]]; then
    printf 'ERROR: tee overwrite pipeline failed: %s\n' "${statuses[*]}" >&2
    exit 1
fi
if report_contents=$(cat -- "$report_file"); then
    :
else
    status=$?
    printf 'ERROR: could not read report after tee overwrite: %s\n' "$report_file" >&2
    exit "$status"
fi
expected=$'WARN disk\nWARN disk'
if [[ "$report_contents" != "$expected" || "$report_contents" == *'OLD fictional report content'* ]]; then
    printf 'ERROR: tee overwrite report mismatch.\n' >&2
    exit 1
fi

printf 'APPENDED WARN\n' |
    tee -a "$report_file"
statuses=( "${PIPESTATUS[@]}" )
if [[ "${statuses[0]}" -ne 0 || "${statuses[1]}" -ne 0 ]]; then
    printf 'ERROR: tee append pipeline failed: %s\n' "${statuses[*]}" >&2
    exit 1
fi
if report_contents=$(cat -- "$report_file"); then
    :
else
    status=$?
    printf 'ERROR: could not read report after tee append: %s\n' "$report_file" >&2
    exit "$status"
fi
expected=$'WARN disk\nWARN disk\nAPPENDED WARN'
if [[ "$report_contents" != "$expected" ]]; then
    printf 'ERROR: tee append report mismatch.\n' >&2
    exit 1
fi
printf 'Verified report contents:\n%s\n' "$report_contents" || exit $?
