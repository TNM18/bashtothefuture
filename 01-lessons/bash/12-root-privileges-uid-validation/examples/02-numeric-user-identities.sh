#!/usr/bin/env bash
# Compare the real and effective numeric user IDs.

if real_uid=$(id -ru); then
    :
else
    command_status=$?
    printf '%s\n' 'ERROR: Could not read the real UID.' >&2 || exit $?
    exit "$command_status"
fi

if effective_uid=$(id -u); then
    :
else
    command_status=$?
    printf '%s\n' 'ERROR: Could not read the effective UID.' >&2 || exit $?
    exit "$command_status"
fi

if [[ "$real_uid" == "$effective_uid" ]]; then
    ids_match='yes'
else
    ids_match='no'
fi

printf 'Real UID (id -ru): %s\n' "$real_uid" || exit $?
printf 'Effective UID (id -u): %s\n' "$effective_uid" || exit $?
printf 'Real and effective UIDs match: %s\n' "$ids_match" || exit $?
