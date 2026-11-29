#!/usr/bin/env bash
# Compare working and broken fictional links using -e, -L, and -h.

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

configuration_file="$practice_dir/live.conf"
working_link="$practice_dir/current.conf"
broken_link="$practice_dir/retired.conf"
if ! printf '%s\n' 'mode=maintenance' > "$configuration_file"; then
    printf '%s\n' 'ERROR: Could not create the fictional configuration fixture.' >&2
    exit 1
fi

if ! ln -s "$configuration_file" "$working_link"; then
    printf '%s\n' 'ERROR: Could not create the temporary working link.' >&2
    exit 1
fi
if ! ln -s "$practice_dir/not-present.conf" "$broken_link"; then
    printf '%s\n' 'ERROR: Could not create the temporary broken link.' >&2
    exit 1
fi

if [[ -e "$working_link" && -L "$working_link" && -h "$working_link" ]]; then
    printf '%s\n' 'Working symbolic link: -e=true, -L=true, -h=true.'
else
    printf '%s\n' 'Working symbolic link tests differ from expectations.'
fi

if [[ ! -e "$broken_link" && -L "$broken_link" && -h "$broken_link" ]]; then
    printf '%s\n' 'Broken symbolic link: -e=false, -L=true, -h=true.'
else
    printf '%s\n' 'Broken symbolic link tests differ from expectations.'
fi
