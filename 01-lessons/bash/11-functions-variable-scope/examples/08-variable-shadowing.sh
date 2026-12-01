#!/usr/bin/env bash
# Show a local variable shadowing a global variable with the same name.

report_state='approved for review'

show_temporary_state() {
    local report_state='temporary review copy'
    printf 'Inside function, shadowing local value: %s\n' "$report_state" || return $?
}

printf 'Global value before function: %s\n' "$report_state" || exit $?
if show_temporary_state; then
    printf 'Global value after function: %s\n' "$report_state" || exit $?
else
    printf '%s\n' 'ERROR: Could not display the shadowing example.' >&2
    exit 1
fi

exit 0
