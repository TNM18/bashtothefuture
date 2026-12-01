#!/usr/bin/env bash
# Compare local declaration status with a separately checked command.

demonstrate_combined_declaration() {
    local declaration_status
    # This intentional example shows local's success masking false's status.
    # shellcheck disable=SC2155
    local combined_value=$(false)
    declaration_status=$?
    printf 'Combined local assignment: value <%s>, observed status %s.\n' \
        "$combined_value" "$declaration_status" || return $?
    if [[ "$declaration_status" -ne 0 ]]; then
        printf 'ERROR: Expected combined declaration status 0; observed %s.\n' \
            "$declaration_status" >&2
        return 1
    fi
}

demonstrate_separate_assignment() {
    local separate_value
    local command_status
    separate_value=$(false)
    command_status=$?
    printf 'Separate command substitution: value <%s>, observed status %s.\n' \
        "$separate_value" "$command_status" || return $?
    if [[ "$command_status" -ne 1 ]]; then
        printf 'ERROR: Expected separate assignment status 1; observed %s.\n' \
            "$command_status" >&2
        return 1
    fi
}

if demonstrate_combined_declaration; then
    if demonstrate_separate_assignment; then
        exit 0
    else
        separate_status=$?
    fi
else
    combined_status=$?
fi

if [[ -n "${combined_status-}" ]]; then
    exit "$combined_status"
fi
exit "$separate_status"
