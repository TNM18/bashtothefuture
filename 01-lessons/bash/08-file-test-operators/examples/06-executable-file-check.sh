#!/usr/bin/env bash
# Check file execute permission and directory search permission without running files.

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

admin_helper="$practice_dir/check-deployment.sh"
plain_notes="$practice_dir/maintenance-notes.txt"
searchable_directory="$practice_dir/searchable"
no_search_directory="$practice_dir/no-search"
restricted_directory="$no_search_directory"

if ! printf '%s\n' 'fictional placeholder, not a runnable helper' > "$admin_helper"; then
    printf '%s\n' 'ERROR: Could not create the fictional helper fixture.' >&2
    exit 1
fi
if ! printf '%s\n' 'fictional maintenance notes' > "$plain_notes"; then
    printf '%s\n' 'ERROR: Could not create the fictional notes fixture.' >&2
    exit 1
fi
if ! mkdir -p "$searchable_directory" "$no_search_directory"; then
    printf '%s\n' 'ERROR: Could not create the fictional practice directories.' >&2
    exit 1
fi
if ! chmod 700 "$admin_helper"; then
    printf '%s\n' 'ERROR: Could not make the fictional helper executable.' >&2
    exit 1
fi
if ! chmod 600 "$plain_notes"; then
    printf '%s\n' 'ERROR: Could not set the notes fixture to mode 600.' >&2
    exit 1
fi
if ! chmod 700 "$searchable_directory"; then
    printf '%s\n' 'ERROR: Could not set the searchable directory to mode 700.' >&2
    exit 1
fi
if ! chmod 600 "$no_search_directory"; then
    printf '%s\n' 'ERROR: Could not remove search permission from the temporary directory.' >&2
    exit 1
fi

if [[ -x "$admin_helper" ]]; then
    printf '%s\n' 'Mode 700 regular file: executable by this process; file was not run.'
else
    printf '%s\n' 'Mode 700 regular file: not executable by this process.'
fi

if [[ -x "$plain_notes" ]]; then
    printf '%s\n' 'Mode 600 regular file: executable by this process.'
else
    printf '%s\n' 'Mode 600 regular file: not executable by this process.'
fi

if [[ -x "$searchable_directory" ]]; then
    printf '%s\n' 'Searchable directory: searchable by this process.'
else
    printf '%s\n' 'Searchable directory: not searchable by this process.'
fi

if [[ -x "$no_search_directory" ]]; then
    printf '%s\n' 'Mode 600 directory: searchable by this process.'
else
    printf '%s\n' 'Mode 600 directory: not searchable by this process.'
fi
