#!/usr/bin/env bash
# Demonstrate that a function-local variable does not replace caller state.

request_owner='operations team'

print_request_owner() {
    local request_owner='platform team'
    printf 'Inside function, local owner is: %s\n' "$request_owner" || return $?
}

printf 'Before function call, caller owner is: %s\n' "$request_owner" || exit $?
if print_request_owner; then
    printf 'After function call, caller owner is: %s\n' "$request_owner" || exit $?
else
    printf '%s\n' 'ERROR: Could not print the local owner.' >&2
    exit 1
fi

exit 0
