#!/usr/bin/env bash
# Show default status, pipefail's rightmost failure, and direct disabling.

set +o pipefail
(exit 3) | (exit 7) | true
captured=( "$?" "${PIPESTATUS[@]}" )
printf 'With pipefail disabled: overall expected 0, observed %s; components expected 3 7 0, observed %s\n' \
    "${captured[0]}" "${captured[*]:1}" || exit $?
if [[ "${captured[0]}" -ne 0 ||
      "${captured[1]}" -ne 3 ||
      "${captured[2]}" -ne 7 ||
      "${captured[3]}" -ne 0 ]]; then
    exit 1
fi

set -o pipefail
(exit 3) | (exit 7) | true
captured=( "$?" "${PIPESTATUS[@]}" )
printf 'With pipefail enabled: overall expected 7, observed %s; components expected 3 7 0, observed %s\n' \
    "${captured[0]}" "${captured[*]:1}" || exit $?
if [[ "${captured[0]}" -ne 7 ||
      "${captured[1]}" -ne 3 ||
      "${captured[2]}" -ne 7 ||
      "${captured[3]}" -ne 0 ]]; then
    exit 1
fi
printf '%s\n' 'The script continues after observing status 7 because pipefail does not enable errexit.' || exit $?

set +o pipefail
(exit 3) | (exit 7) | true
captured=( "$?" "${PIPESTATUS[@]}" )
printf 'After disabling pipefail: overall expected 0, observed %s; components expected 3 7 0, observed %s\n' \
    "${captured[0]}" "${captured[*]:1}" || exit $?
if [[ "${captured[0]}" -ne 0 ||
      "${captured[1]}" -ne 3 ||
      "${captured[2]}" -ne 7 ||
      "${captured[3]}" -ne 0 ]]; then
    exit 1
fi
