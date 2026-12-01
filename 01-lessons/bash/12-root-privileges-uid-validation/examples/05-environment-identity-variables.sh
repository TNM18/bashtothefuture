#!/usr/bin/env bash
# Compare manipulated environment labels with isolated children’s real EUID.

expected_euid=$EUID

run_identity_case() {
    local case_name=$1
    shift
    local child_identity
    local child_user
    local child_logname
    local child_euid

    # shellcheck disable=SC2016
    if child_identity=$(env "$@" bash -c \
        'printf "%s|%s|%s\n" "${USER-<unset>}" "${LOGNAME-<unset>}" "$EUID" || exit $?'); then
        :
    else
        local command_status=$?
        printf 'ERROR: Could not inspect child identity case: %s.\n' \
            "$case_name" >&2 || return $?
        return "$command_status"
    fi

    IFS='|' read -r child_user child_logname child_euid <<<"$child_identity"
    if [[ "$child_euid" != "$expected_euid" ]]; then
        printf 'ERROR: Child EUID %s differs from expected EUID %s.\n' \
            "$child_euid" "$expected_euid" >&2 || return $?
        return 1
    fi

    printf 'Case %s: USER=%s LOGNAME=%s child EUID=%s (matches expected EUID)\n' \
        "$case_name" "$child_user" "$child_logname" "$child_euid" || return $?
}

run_identity_case 'USER=root only' -u LOGNAME USER=root || exit $?
run_identity_case 'LOGNAME=root only' -u USER LOGNAME=root || exit $?
run_identity_case 'both labels root' USER=root LOGNAME=root || exit $?
run_identity_case 'conflicting labels' USER=operator LOGNAME=root || exit $?
run_identity_case 'empty labels' USER= LOGNAME= || exit $?
run_identity_case 'unset labels' -u USER -u LOGNAME || exit $?

printf '%s\n' 'Environment labels do not change the child Bash EUID.' || exit $?
