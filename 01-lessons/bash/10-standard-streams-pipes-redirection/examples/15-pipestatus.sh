#!/usr/bin/env bash
# Capture overall and component statuses, then demonstrate array expansions.

set +o pipefail
(exit 3) | (exit 7) | true
captured_statuses=( "$?" "${PIPESTATUS[@]}" )
overall_status="${captured_statuses[0]}"
component_statuses=( "${captured_statuses[@]:1}" )

printf 'Overall status at index 0: expected 0, observed %s\n' "$overall_status" || exit $?
printf 'Components from array slice [@]:1: expected 3 7 0, observed %s\n' \
    "${component_statuses[*]}" || exit $?
if [[ "$overall_status" -ne 0 ||
      "${component_statuses[0]}" -ne 3 ||
      "${component_statuses[1]}" -ne 7 ||
      "${component_statuses[2]}" -ne 0 ]]; then
    exit 1
fi

printf 'Quoted [@] keeps captured elements separate:' || exit $?
printf ' <%s>' "${captured_statuses[@]}" || exit $?
printf '\n' || exit $?
original_ifs=$IFS
IFS=':,'
joined_statuses="${captured_statuses[*]}"
IFS=$original_ifs
printf 'Quoted [*] joins elements with the first IFS character: <%s>\n' \
    "$joined_statuses" || exit $?

set -o pipefail
(exit 3) | (exit 7) | true
captured_statuses=( "$?" "${PIPESTATUS[@]}" )
if [[ "${captured_statuses[0]}" -ne 7 ||
      "${captured_statuses[1]}" -ne 3 ||
      "${captured_statuses[2]}" -ne 7 ||
      "${captured_statuses[3]}" -ne 0 ]]; then
    printf 'ERROR: captured status array was unexpected: %s\n' "${captured_statuses[*]}" >&2
    exit 1
fi
printf 'Pipefail capture: expected overall 7 and components 3 7 0, observed %s\n' \
    "${captured_statuses[*]}" || exit $?

set +o pipefail
false | true
immediate_statuses=( "${PIPESTATUS[@]}" )
printf 'Immediately captured component statuses: expected 1 0, observed %s\n' \
    "${immediate_statuses[*]}" || exit $?
overwritten_statuses=( "${PIPESTATUS[@]}" )
printf 'PIPESTATUS after the preceding printf: expected 0, observed %s\n' \
    "${overwritten_statuses[*]}" || exit $?
if [[ "${immediate_statuses[0]}" -ne 1 ||
      "${immediate_statuses[1]}" -ne 0 ||
      "${overwritten_statuses[0]}" -ne 0 ]]; then
    exit 1
fi
