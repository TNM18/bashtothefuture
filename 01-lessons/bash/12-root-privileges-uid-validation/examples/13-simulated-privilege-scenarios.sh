#!/usr/bin/env bash
# Validate fictional canonical UIDs without changing or authorizing credentials.

maximum_uid='4294967294'
invalid_uid_message='ERROR: simulated UID must be canonical decimal in range 0..4294967294.'
invalid_arguments_message='ERROR: expected exactly one simulated UID argument.'

describe_simulated_uid() {
    if [[ "$#" -ne 1 ]]; then
        printf '%s\n' "$invalid_arguments_message" >&2 || return $?
        return 2
    fi

    local simulated_uid=$1
    if [[ "$simulated_uid" == '0' ]]; then
        printf 'Simulated UID %s: root-level identity value only\n' "$simulated_uid"
        return $?
    fi

    if [[ ! "$simulated_uid" =~ ^[123456789][0123456789]*$ ]]; then
        printf '%s\n' "$invalid_uid_message" >&2 || return $?
        return 2
    fi

    if [[ "${#simulated_uid}" -gt "${#maximum_uid}" ]]; then
        printf '%s\n' "$invalid_uid_message" >&2 || return $?
        return 2
    fi
    # Equal-length canonical decimal strings sort by numeric value in the C locale.
    # shellcheck disable=SC2071
    if [[ "${#simulated_uid}" -eq "${#maximum_uid}" ]] &&
        (export LC_ALL=C; [[ "$simulated_uid" > "$maximum_uid" ]]); then
        printf '%s\n' "$invalid_uid_message" >&2 || return $?
        return 2
    fi

    printf 'Simulated UID %s: non-root identity value only\n' "$simulated_uid"
}

assert_simulated_uid_case() {
    local expected_status=$1
    local case_name=$2
    local expected_output=$3
    shift 3

    local captured_output
    local observed_status
    if captured_output=$(describe_simulated_uid "$@" 2>&1); then
        observed_status=0
    else
        observed_status=$?
    fi

    if [[ "$observed_status" -ne "$expected_status" || "$captured_output" != "$expected_output" ]]; then
        printf 'ERROR: Case "%s" expected status %s and output <%s>; observed status %s and output <%s>.\n' \
            "$case_name" "$expected_status" "$expected_output" \
            "$observed_status" "$captured_output" >&2 || return $?
        return 1
    fi

    printf 'PASS: %s (status %s)\n' "$case_name" "$observed_status" || return $?
}

for accepted_uid in 0 1 1000 65534 4294967294; do
    if [[ "$accepted_uid" == '0' ]]; then
        expected_description="Simulated UID $accepted_uid: root-level identity value only"
    else
        expected_description="Simulated UID $accepted_uid: non-root identity value only"
    fi
    assert_simulated_uid_case 0 "accepted UID $accepted_uid" \
        "$expected_description" "$accepted_uid" || exit $?
done

assert_simulated_uid_case 2 'empty value' "$invalid_uid_message" '' || exit $?
assert_simulated_uid_case 2 'missing argument' "$invalid_arguments_message" || exit $?
assert_simulated_uid_case 2 'additional argument' "$invalid_arguments_message" 1 extra || exit $?
assert_simulated_uid_case 2 'negative value' "$invalid_uid_message" -1 || exit $?
assert_simulated_uid_case 2 'explicit positive sign' "$invalid_uid_message" +1 || exit $?
assert_simulated_uid_case 2 'leading zero 00' "$invalid_uid_message" 00 || exit $?
assert_simulated_uid_case 2 'leading zero 000' "$invalid_uid_message" 000 || exit $?
assert_simulated_uid_case 2 'leading zero 08' "$invalid_uid_message" 08 || exit $?
assert_simulated_uid_case 2 'leading zero 09' "$invalid_uid_message" 09 || exit $?
assert_simulated_uid_case 2 'leading zero 010' "$invalid_uid_message" 010 || exit $?
assert_simulated_uid_case 2 'alphabetic value' "$invalid_uid_message" abc || exit $?
assert_simulated_uid_case 2 'decimal point' "$invalid_uid_message" 1.5 || exit $?
assert_simulated_uid_case 2 'embedded space' "$invalid_uid_message" '1 0' || exit $?
assert_simulated_uid_case 2 'surrounding spaces' "$invalid_uid_message" ' 1 ' || exit $?
# shellcheck disable=SC2016
assert_simulated_uid_case 2 'arithmetic-looking expression' "$invalid_uid_message" '$((1+1))' || exit $?
# shellcheck disable=SC2016
assert_simulated_uid_case 2 'command-substitution-looking expression' \
    "$invalid_uid_message" '$(id -u)' || exit $?
assert_simulated_uid_case 2 'reserved sentinel UID' "$invalid_uid_message" 4294967295 || exit $?
assert_simulated_uid_case 2 'above supported range' "$invalid_uid_message" 4294967296 || exit $?
assert_simulated_uid_case 2 'integer-overflow-sized value' \
    "$invalid_uid_message" 18446744073709551616 || exit $?

long_digits=1
for ((index = 0; index < 256; index++)); do
    long_digits+="0"
done
assert_simulated_uid_case 2 'extremely long digit string' \
    "$invalid_uid_message" "$long_digits" || exit $?

printf '%s\n' 'All simulated UID assertions passed; values are fictional data, not process credentials.' || exit $?
