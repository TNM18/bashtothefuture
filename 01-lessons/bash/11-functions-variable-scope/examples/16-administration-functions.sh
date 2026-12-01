#!/usr/bin/env bash
# Report fictional maintenance context and safely resolve command names.

print_report_header() {
    printf '%s\n' 'Fictional application maintenance report'
}

validate_report_label() {
    if [[ "$#" -ne 1 || -z "$1" ]]; then
        printf '%s\n' 'ERROR: report label must be one nonempty value.' >&2 || return $?
        return 2
    fi

    local report_label=$1
    printf 'Report label accepted: %s\n' "$report_label" || return $?
}

check_command_available() {
    if [[ "$#" -ne 1 || -z "$1" ]]; then
        return 2
    fi

    local command_name=$1
    command -v -- "$command_name" >/dev/null 2>&1
}

report_check_result() {
    local check_name=$1
    local check_status=$2
    if [[ "$check_status" -eq 0 ]]; then
        printf '%s: PASS\n' "$check_name"
    else
        printf '%s: FAIL (status %s)\n' "$check_name" "$check_status"
    fi
}

if ! print_report_header; then
    printf '%s\n' 'ERROR: Could not print the report header.' >&2
    exit 1
fi

if validate_report_label 'quarterly application review'; then
    label_status=0
else
    label_status=$?
fi
report_check_result 'Report label' "$label_status" || exit $?

if check_command_available 'bash'; then
    command_status=0
else
    command_status=$?
fi
report_check_result 'Bash command resolution' "$command_status" || exit $?

if check_command_available '-p' ||
    check_command_available '-v' ||
    check_command_available '-V' ||
    check_command_available '--' ||
    check_command_available '-grep'; then
    printf '%s\n' 'ERROR: A literal hyphen-prefixed name unexpectedly resolved.' >&2
    exit 1
fi
printf '%s\n' 'Literal command names safely rejected: -p -v -V -- -grep' || exit $?

if [[ "$label_status" -eq 0 && "$command_status" -eq 0 ]]; then
    exit 0
fi

printf '%s\n' 'ERROR: A read-only report prerequisite failed.' >&2
exit 1
