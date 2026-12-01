#!/usr/bin/env bash
# Validate fictional profile data and propagate validation and output failures.

report_validation_failure() {
    printf 'ERROR: %s\n' "$1" >&2
}

reject_profile() {
    local diagnostic_status
    local rejection_status=$2

    if report_validation_failure "$1"; then
        return "$rejection_status"
    else
        diagnostic_status=$?
        return "$diagnostic_status"
    fi
}

validate_profile() {
    if [[ "$#" -ne 1 ]]; then
        reject_profile 'expected exactly one profile name.' 2
        return "$?"
    fi

    local profile_name=$1
    if [[ -z "$profile_name" ]]; then
        reject_profile 'profile name must not be empty.' 2
        return "$?"
    fi

    if [[ "$profile_name" == 'staging' ||
          "$profile_name" == 'production-review' ]]; then
        printf 'Profile accepted for review: %s\n' "$profile_name" || return $?
        return 0
    fi

    reject_profile "unrecognized fictional profile: $profile_name" 1
    return "$?"
}

run_profile_preflight() {
    local validation_status

    if validate_profile "$@"; then
        printf '%s\n' 'Fictional profile preflight passed.' || return $?
    else
        validation_status=$?
        return "$validation_status"
    fi
}

verify_profile_case() {
    local case_name=$1
    local expected_status=$2
    local observed_status
    shift 2

    if run_profile_preflight "$@"; then
        observed_status=0
    else
        observed_status=$?
    fi

    if [[ "$observed_status" -ne "$expected_status" ]]; then
        printf 'ERROR: %s expected status %s; observed %s.\n' \
            "$case_name" "$expected_status" "$observed_status" >&2
        return 1
    fi

    printf 'Profile test %s: expected %s, observed %s.\n' \
        "$case_name" "$expected_status" "$observed_status"
}

verify_profile_case 'valid-staging' 0 'staging' || exit $?
verify_profile_case 'valid-production-review' 0 'production-review' || exit $?
verify_profile_case 'unknown-profile' 1 'unlisted-profile' || exit $?
verify_profile_case 'empty-profile' 2 '' || exit $?
verify_profile_case 'missing-argument' 2 || exit $?
verify_profile_case 'additional-argument' 2 'staging' 'extra-value' || exit $?
exit 0
