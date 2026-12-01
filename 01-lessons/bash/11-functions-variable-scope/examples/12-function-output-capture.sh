#!/usr/bin/env bash
# Capture function data from stdout while leaving diagnostics on stderr.

build_readiness_summary() {
    printf '%s\n' 'Fictional maintenance prerequisites: 2 checked.' || return $?
    printf '%s\n' 'Demonstration diagnostic: report was built.' >&2 || return $?
    return 0
}

if captured_summary=$(build_readiness_summary); then
    printf 'Captured function output: <%s>\n' "$captured_summary" || exit $?
else
    function_status=$?
    printf 'ERROR: Summary function failed with status %s.\n' \
        "$function_status" >&2
    exit "$function_status"
fi

printf '%s\n' 'The diagnostic remained on stderr, outside the captured value.' || exit $?
exit 0
