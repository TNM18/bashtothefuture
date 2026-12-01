#!/usr/bin/env bash
# Reuse one report function with fictional maintenance request data.

print_change_summary() {
    if [[ "$#" -ne 3 ]]; then
        printf 'ERROR: %s expected CHANGE_ID SERVICE WINDOW.\n' "${FUNCNAME[0]}" >&2
        return 2
    fi

    local change_id=$1
    local service_name=$2
    local maintenance_window=$3

    printf 'Change %s: review %s during %s.\n' \
        "$change_id" "$service_name" "$maintenance_window"
}

if print_change_summary 'CHG-4102' 'inventory API' '02:00-02:30 UTC' &&
    print_change_summary 'CHG-4103' 'metrics collector' '03:00-03:15 UTC'; then
    exit 0
fi

printf '%s\n' 'ERROR: Could not print a change summary.' >&2
exit 1
