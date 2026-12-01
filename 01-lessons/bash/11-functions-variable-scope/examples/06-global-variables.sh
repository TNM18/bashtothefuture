#!/usr/bin/env bash
# Demonstrate a function reading and intentionally updating global state.

maintenance_status='scheduled'

update_maintenance_status() {
    maintenance_status='under review'
    printf 'Inside function, global status is: %s\n' "$maintenance_status" || return $?
}

printf 'Before function call, global status is: %s\n' "$maintenance_status" || exit $?
if update_maintenance_status; then
    printf 'After function call, global status is: %s\n' "$maintenance_status" || exit $?
else
    printf '%s\n' 'ERROR: Could not update the global status.' >&2
    exit 1
fi

exit 0
