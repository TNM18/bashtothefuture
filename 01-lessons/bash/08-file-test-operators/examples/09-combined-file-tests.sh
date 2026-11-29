#!/usr/bin/env bash
# Demonstrate AND and OR checks for fictional application configuration.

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

application_configuration="$practice_dir/application.conf"
logging_configuration="$practice_dir/logging.conf"
regional_override="$practice_dir/region-east.conf"
missing_override="$practice_dir/region-default.conf"
if ! printf '%s\n' 'service=inventory' > "$application_configuration"; then
    printf '%s\n' 'ERROR: Could not create the application configuration fixture.' >&2
    exit 1
fi
if ! printf '%s\n' 'log_level=info' > "$logging_configuration"; then
    printf '%s\n' 'ERROR: Could not create the logging configuration fixture.' >&2
    exit 1
fi
if ! printf '%s\n' 'region=east' > "$regional_override"; then
    printf '%s\n' 'ERROR: Could not create the regional override fixture.' >&2
    exit 1
fi

if [[ -f "$application_configuration" && -r "$logging_configuration" ]]; then
    printf '%s\n' 'AND passed: application and logging configurations are ready.'
else
    printf '%s\n' 'AND failed: at least one required configuration is unavailable.'
fi

if [[ -f "$application_configuration" && -r "$missing_override" ]]; then
    printf '%s\n' 'Unexpected: AND passed with a missing required file.'
else
    printf '%s\n' 'AND failed as expected: a required configuration is missing.'
fi

if [[ -r "$regional_override" || -r "$missing_override" ]]; then
    printf '%s\n' 'OR passed: a regional override is available.'
else
    printf '%s\n' 'OR failed: no regional override is available.'
fi

if [[ -r "$missing_override" || -r "$practice_dir/also-missing.conf" ]]; then
    printf '%s\n' 'Unexpected: OR passed without either override.'
else
    printf '%s\n' 'OR failed as expected: neither override is available.'
fi
