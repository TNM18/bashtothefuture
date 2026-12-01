#!/usr/bin/env bash
# Compare return and exit in child Bash processes, never the interactive shell.

if bash -c '
    finish_check() {
        printf "%s\n" "The function is returning to its caller." || return $?
        return 3
    }

    finish_check
    function_status=$?
    printf "Observed function return status: %s.\n" "$function_status" || exit $?
    if [[ "$function_status" -ne 3 ]]; then
        printf "%s\n" "ERROR: Expected function status 3." >&2
        exit 1
    fi
    printf "%s\n" "The child Bash process continues after return." || exit $?
    exit 0
'; then
    return_child_status=0
else
    return_child_status=$?
fi
printf 'Child process exit status after return: %s.\n' "$return_child_status" || exit $?

if bash -c '
    printf "%s\n" "The child Bash process is about to exit." || exit $?
    exit 4
    printf "%s\n" "This line is not reached."
'; then
    exit_child_status=0
else
    exit_child_status=$?
fi
printf 'Child process exit status after exit 4: %s.\n' "$exit_child_status" || exit $?

if [[ "$return_child_status" -eq 0 && "$exit_child_status" -eq 4 ]]; then
    exit 0
fi

printf '%s\n' 'ERROR: Child-process status demonstration was unexpected.' >&2
exit 1
