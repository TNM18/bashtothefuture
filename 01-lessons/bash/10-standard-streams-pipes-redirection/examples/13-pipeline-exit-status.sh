#!/usr/bin/env bash
# Demonstrate default pipeline status and immediately capture each result.

set +o pipefail

false | true
captured=( "$?" "${PIPESTATUS[@]}" )
printf 'false | true: overall expected 0, observed %s; components expected 1 0, observed %s\n' \
    "${captured[0]}" "${captured[*]:1}" || exit $?
if [[ "${captured[0]}" -ne 0 || "${captured[1]}" -ne 1 || "${captured[2]}" -ne 0 ]]; then
    exit 1
fi

true | false
captured=( "$?" "${PIPESTATUS[@]}" )
printf 'true | false: overall expected 1, observed %s; components expected 0 1, observed %s\n' \
    "${captured[0]}" "${captured[*]:1}" || exit $?
if [[ "${captured[0]}" -ne 1 || "${captured[1]}" -ne 0 || "${captured[2]}" -ne 1 ]]; then
    exit 1
fi

printf 'success\n' | grep -F 'success'
captured=( "$?" "${PIPESTATUS[@]}" )
printf 'Successful match pipeline: overall expected 0, observed %s; components expected 0 0, observed %s\n' \
    "${captured[0]}" "${captured[*]:1}" || exit $?
if [[ "${captured[0]}" -ne 0 || "${captured[1]}" -ne 0 || "${captured[2]}" -ne 0 ]]; then
    exit 1
fi

printf 'Example script final status: expected 0 after all checks.\n' || exit $?
exit 0
