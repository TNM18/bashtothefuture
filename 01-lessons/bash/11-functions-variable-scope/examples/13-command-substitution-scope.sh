#!/usr/bin/env bash
# Show that command substitution runs in a subshell environment.

request_status='not started'

set_request_status() {
    request_status=$1
    printf 'Function reports status: %s\n' "$request_status" || return $?
}

if set_request_status 'direct call'; then
    printf 'Caller after direct call: %s\n' "$request_status" || exit $?
else
    printf '%s\n' 'ERROR: Direct function call failed.' >&2
    exit 1
fi

request_status='waiting for captured call'
if captured_message=$(set_request_status 'inside command substitution'); then
    printf 'Captured function stdout: <%s>\n' "$captured_message" || exit $?
    printf 'Caller after command substitution: %s\n' "$request_status" || exit $?
else
    function_status=$?
    printf 'ERROR: Captured function failed with status %s.\n' "$function_status" >&2
    exit "$function_status"
fi

exit 0
