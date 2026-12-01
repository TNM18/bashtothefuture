#!/usr/bin/env bash
# Compare script and function positional parameters and verify restoration.

print_request_summary() {
    if [[ "$#" -ne 2 ]]; then
        printf 'ERROR: %s expected USERNAME ENVIRONMENT.\n' \
            "${FUNCNAME[0]}" >&2 || return $?
        return 2
    fi

    local requested_user=$1
    local requested_environment=$2
    printf "Function context: \$0=<%s>; \${FUNCNAME[0]}=<%s>; \$#=%s; \$1=<%s>; \$2=<%s>\n" \
        "$0" "${FUNCNAME[0]}" "$#" "$requested_user" "$requested_environment"
}

script_argument_count=$#
script_first_argument=${1-}
if ! printf -v original_serialized_arguments '%q ' "$@"; then
    printf '%s\n' 'ERROR: Could not record the original script arguments.' >&2
    exit 1
fi

printf "Script before call: \$0=<%s>; \$#=%s; args:" "$0" "$script_argument_count" || exit $?
if [[ "$#" -gt 0 ]]; then
    printf ' <%s>' "$@" || exit $?
fi
printf '\n' || exit $?
printf "Script first argument from \${1-}: <%s>\n" "$script_first_argument" || exit $?

if print_request_summary 'mrivera' 'staging'; then
    printf '%s\n' 'Valid function arguments: status 0.' || exit $?
else
    printf '%s\n' 'ERROR: Valid function arguments were rejected.' >&2
    exit 1
fi

if ! printf -v restored_serialized_arguments '%q ' "$@"; then
    printf '%s\n' 'ERROR: Could not inspect the restored script arguments.' >&2
    exit 1
fi

if [[ "$#" -ne "$script_argument_count" ||
      "$restored_serialized_arguments" != "$original_serialized_arguments" ]]; then
    printf '%s\n' 'ERROR: Script positional parameters were not restored.' >&2
    exit 1
fi

printf "Script after call: \$0=<%s>; \$#=%s; args:" "$0" "$#" || exit $?
if [[ "$#" -gt 0 ]]; then
    printf ' <%s>' "$@" || exit $?
fi
printf '\n' || exit $?
printf '%s\n' 'Script positional arguments restored: PASS.' || exit $?

if print_request_summary 'mrivera' >/dev/null 2>&1; then
    printf '%s\n' 'ERROR: Invalid function arguments were accepted.' >&2
    exit 1
else
    validation_status=$?
fi

if [[ "$validation_status" -ne 2 ]]; then
    printf 'ERROR: Expected invalid-argument status 2; observed %s.\n' \
        "$validation_status" >&2
    exit 1
fi
printf 'Invalid function arguments: expected status 2, observed %s.\n' \
    "$validation_status" || exit $?
exit 0
