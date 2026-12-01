#!/usr/bin/env bash
# Display the effective group and the process's complete group list.

if effective_gid=$(id -g); then
    :
else
    command_status=$?
    printf '%s\n' 'ERROR: Could not read the effective GID.' >&2 || exit $?
    exit "$command_status"
fi

if effective_group=$(id -gn); then
    :
else
    command_status=$?
    printf '%s\n' 'ERROR: Could not resolve the effective group name.' >&2 || exit $?
    exit "$command_status"
fi

if process_gids=$(id -G); then
    :
else
    command_status=$?
    printf '%s\n' 'ERROR: Could not read the process group list.' >&2 || exit $?
    exit "$command_status"
fi

if process_group_names=$(id -Gn); then
    :
else
    command_status=$?
    printf '%s\n' 'ERROR: Could not resolve the process group names.' >&2 || exit $?
    exit "$command_status"
fi

printf 'Effective group ID (id -g): %s\n' "$effective_gid" || exit $?
printf 'Effective group name (id -gn): %s\n' "$effective_group" || exit $?
printf 'Process group IDs (id -G): %s\n' "$process_gids" || exit $?
printf 'Process group names (id -Gn): %s\n' "$process_group_names" || exit $?
