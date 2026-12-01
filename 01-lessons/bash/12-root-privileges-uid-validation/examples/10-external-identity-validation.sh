#!/usr/bin/env bash

uid_output_file=''
original_uid_output_file=''

cleanup_uid_output() {
    local original_status=$?
    local cleanup_status=0
    local cleanup_target=$uid_output_file

    trap - EXIT

    if [[ -z "$original_uid_output_file" ||
        "$uid_output_file" != "$original_uid_output_file" ||
        "$cleanup_target" != "$original_uid_output_file" ||
        "$original_uid_output_file" == / ||
        "$original_uid_output_file" == "$PWD" ||
        ! -f "$original_uid_output_file" ||
        -L "$original_uid_output_file" ]]; then
        printf '%s\n' 'ERROR: refusing unsafe UID-output cleanup.' >&2 || cleanup_status=1
        cleanup_status=1
    elif rm -f -- "$cleanup_target"; then
        uid_output_file=''
        original_uid_output_file=''
    else
        printf '%s\n' 'ERROR: could not remove the UID-output temporary file.' >&2 || cleanup_status=1
        cleanup_status=1
    fi

    if [[ "$original_status" -ne 0 ]]; then
        exit "$original_status"
    fi
    if [[ "$cleanup_status" -ne 0 ]]; then
        exit 1
    fi
    exit 0
}

if uid_output_file=$(mktemp); then
    :
else
    temporary_file_status=$?
    if printf '%s\n' 'ERROR: could not create a UID-output temporary file.' >&2; then
        :
    fi
    exit "$temporary_file_status"
fi

original_uid_output_file=$uid_output_file
trap cleanup_uid_output EXIT

if [[ -z "$uid_output_file" || ! -f "$uid_output_file" ||
    -L "$uid_output_file" || "$uid_output_file" == / ||
    "$uid_output_file" == "$PWD" ]]; then
    printf '%s\n' 'ERROR: refusing an unsafe UID-output temporary file.' >&2 || exit $?
    exit 1
fi

if id -u >"$uid_output_file"; then
    :
else
    id_status=$?
    if printf 'ERROR: id -u failed with status %s.\n' "$id_status" >&2; then
        :
    fi
    exit "$id_status"
fi

effective_uid=''
if IFS= read -r -d '' effective_uid <"$uid_output_file"; then
    printf '%s\n' 'ERROR: id -u output contains a NUL byte.' >&2 || exit $?
    exit 2
fi

effective_uid=${effective_uid%$'\n'}
maximum_uid='4294967294'

# The equal-length canonical strings are compared lexically under the C locale.
# shellcheck disable=SC2071
if [[ "$effective_uid" == '0' ]]; then
    printf '%s\n' 'Effective UID: 0' || exit $?
elif [[ ! "$effective_uid" =~ ^[123456789][0123456789]*$ ]] ||
    [[ "${#effective_uid}" -gt "${#maximum_uid}" ]] ||
    { [[ "${#effective_uid}" -eq "${#maximum_uid}" ]] &&
        (export LC_ALL=C; [[ "$effective_uid" > "$maximum_uid" ]]); }; then
    printf '%s\n' 'ERROR: id -u returned malformed or out-of-range UID data.' >&2 || exit $?
    exit 2
else
    printf 'Effective UID: %s\n' "$effective_uid" || exit $?
fi
