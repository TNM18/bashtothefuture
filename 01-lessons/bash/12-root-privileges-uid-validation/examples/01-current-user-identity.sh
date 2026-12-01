#!/usr/bin/env bash
# Display the current process's effective account identity.

if current_user=$(whoami); then
    :
else
    command_status=$?
    printf '%s\n' 'ERROR: Could not identify the effective account name.' >&2 || exit $?
    exit "$command_status"
fi

if identity_details=$(id); then
    :
else
    command_status=$?
    printf '%s\n' 'ERROR: Could not read the current process identity.' >&2 || exit $?
    exit "$command_status"
fi

if effective_user=$(id -un); then
    :
else
    command_status=$?
    printf '%s\n' 'ERROR: Could not resolve the effective user name.' >&2 || exit $?
    exit "$command_status"
fi

printf 'whoami (effective account name): %s\n' "$current_user" || exit $?
printf 'id (current process identity): %s\n' "$identity_details" || exit $?
printf 'id -un (effective account name): %s\n' "$effective_user" || exit $?
