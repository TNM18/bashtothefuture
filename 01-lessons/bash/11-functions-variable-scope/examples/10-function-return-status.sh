#!/usr/bin/env bash
# Demonstrate explicit and implicit function return statuses.

explicit_success() {
    return 0
}

explicit_failure() {
    return 7
}

implicit_success() {
    true
}

implicit_failure() {
    false
}

explicit_success
explicit_success_status=$?
explicit_failure
explicit_failure_status=$?
implicit_success
implicit_success_status=$?
implicit_failure
implicit_failure_status=$?

printf 'Explicit return 0: observed status %s.\n' "$explicit_success_status" || exit $?
printf 'Explicit return 7: observed status %s.\n' "$explicit_failure_status" || exit $?
printf 'Implicit return after true: observed status %s.\n' "$implicit_success_status" || exit $?
printf 'Implicit return after false: observed status %s.\n' "$implicit_failure_status" || exit $?

if [[ "$explicit_success_status" -eq 0 &&
      "$explicit_failure_status" -eq 7 &&
      "$implicit_success_status" -eq 0 &&
      "$implicit_failure_status" -eq 1 ]]; then
    exit 0
fi

printf '%s\n' 'ERROR: A function returned an unexpected status.' >&2
exit 1
