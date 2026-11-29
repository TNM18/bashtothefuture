#!/usr/bin/env bash
# Check fictional application-log review prerequisites without reading the log.

practice_dir=''
restricted_directory=''

cleanup() {
    local original_status=$?
    local cleanup_status=0

    trap - EXIT

    if [[ -z "$practice_dir" ]]; then
        printf '%s\n' 'ERROR: Temporary directory path is empty; refusing cleanup.' >&2
        cleanup_status=1
    else
        if [[ -n "$restricted_directory" && -d "$restricted_directory" ]]; then
            if ! chmod u+rwx "$restricted_directory"; then
                printf 'ERROR: Could not restore permissions on temporary directory: %s\n' "$restricted_directory" >&2
                cleanup_status=1
            fi
        fi
        if ! rm -rf -- "$practice_dir"; then
            printf 'ERROR: Could not remove temporary practice directory: %s\n' "$practice_dir" >&2
            cleanup_status=1
        fi
    fi

    if [[ "$original_status" -ne 0 ]]; then
        exit "$original_status"
    fi
    if [[ "$cleanup_status" -ne 0 ]]; then
        exit 1
    fi
    exit 0
}

if ! practice_dir=$(mktemp -d) || [[ -z "$practice_dir" ]]; then
    printf '%s\n' 'ERROR: Could not create a temporary practice directory.' >&2
    exit 1
fi
trap cleanup EXIT

log_directory="$practice_dir/var/application"
application_log="$log_directory/application.log"
maintenance_marker="$practice_dir/maintenance.marker"
if ! mkdir -p "$log_directory"; then
    printf '%s\n' 'ERROR: Could not create the fictional application-log directory.' >&2
    exit 1
fi
if ! printf '%s\n' 'fictional log entry for demonstration only' > "$application_log"; then
    printf '%s\n' 'ERROR: Could not create the fictional application log.' >&2
    exit 1
fi
if ! chmod 600 "$application_log"; then
    printf '%s\n' 'ERROR: Could not set the fictional log to mode 600.' >&2
    exit 1
fi
if ! printf '%s\n' 'fictional maintenance marker' > "$maintenance_marker"; then
    printf '%s\n' 'ERROR: Could not create the fictional maintenance marker.' >&2
    exit 1
fi

ready=true

if [[ -d "$log_directory" ]]; then
    printf '%s\n' 'PASS: application log path is a directory.'
else
    printf '%s\n' 'FAIL: application log path is not a directory.'
    ready=false
fi

if [[ -f "$application_log" ]]; then
    printf '%s\n' 'PASS: application log is a regular file.'
else
    printf '%s\n' 'FAIL: application log is not a regular file.'
    ready=false
fi

if [[ -r "$application_log" ]]; then
    printf '%s\n' 'PASS: application log is readable by this process.'
else
    printf '%s\n' 'FAIL: application log is not readable by this process.'
    ready=false
fi

if [[ ! -L "$maintenance_marker" ]]; then
    printf '%s\n' 'PASS: maintenance marker is not a symbolic link.'
else
    printf '%s\n' 'FAIL: maintenance marker is a symbolic link.'
    ready=false
fi

if [[ "$ready" == true ]]; then
    printf '%s\n' 'Log review prerequisites: READY. No log was read or processed.'
else
    printf '%s\n' 'Log review prerequisites: NOT READY. No log was read or processed.'
fi
