#!/usr/bin/env bash
# Demonstrate readonly Bash identity variables only in isolated child shells.

if ! command -v -- bash >/dev/null 2>&1; then
    printf '%s\n' 'ERROR: bash is not available in PATH for the child demonstrations.' >&2 || exit $?
    exit 1
fi

parent_uid=$UID
parent_euid=$EUID
printf 'Current Bash UID/EUID: %s/%s\n' "$UID" "$EUID" || exit $?

verify_readonly_assignment() {
    local variable_name=$1
    local assignment
    local diagnostic
    local child_status

    case "$variable_name" in
        UID) assignment='UID=12345' ;;
        EUID) assignment='EUID=12345' ;;
        *)
            printf 'ERROR: Unsupported identity variable: %s.\n' \
                "$variable_name" >&2 || return $?
            return 2
            ;;
    esac

    if diagnostic=$(LC_ALL=C bash -c "$assignment" 2>&1); then
        child_status=0
    else
        child_status=$?
    fi

    if [[ "$child_status" -ne 1 || "$diagnostic" != *"$variable_name: readonly variable"* ]]; then
        printf 'ERROR: Expected a status-1 readonly diagnostic for %s; got status %s and <%s>.\n' \
            "$variable_name" "$child_status" "$diagnostic" >&2 || return $?
        return 1
    fi

    printf 'Isolated child rejected %s assignment (status %s; readonly diagnostic confirmed).\n' \
        "$variable_name" "$child_status" || return $?
}

verify_readonly_assignment UID || exit $?
verify_readonly_assignment EUID || exit $?

if [[ "$UID" != "$parent_uid" || "$EUID" != "$parent_euid" ]]; then
    printf '%s\n' 'ERROR: Parent Bash identity changed during child demonstrations.' >&2 || exit $?
    exit 1
fi
printf '%s\n' 'Parent Bash UID and EUID remain unchanged.' || exit $?
