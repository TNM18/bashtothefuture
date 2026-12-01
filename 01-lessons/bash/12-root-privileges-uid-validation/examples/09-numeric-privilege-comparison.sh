#!/usr/bin/env bash
# Compare numeric test and arithmetic forms of an effective UID check.

if [[ "$EUID" -eq 0 ]]; then
    equality_result='root'
else
    equality_result='non-root'
fi

if [[ "$EUID" -ne 0 ]]; then
    inequality_result='non-root'
else
    inequality_result='root'
fi

if (( EUID != 0 )); then
    arithmetic_result='non-root'
else
    arithmetic_result='root'
fi

printf 'Double-bracket numeric equality (-eq 0): %s\n' "$equality_result" || exit $?
printf 'Double-bracket numeric inequality (-ne 0): %s\n' "$inequality_result" || exit $?
printf '(( EUID != 0 )) result: %s\n' "$arithmetic_result" || exit $?
