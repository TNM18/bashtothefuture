#!/usr/bin/env bash
# Distinguish and verify grep's match, no-match, and search-error outcomes.

practice_dir=''
log_file=''
missing_log_file=''

cleanup() {
    local original_status=$?
    local cleanup_status=0

    trap - EXIT

    if [[ -z "$practice_dir" ]]; then
        printf '%s\n' 'ERROR: Temporary directory path is empty; refusing cleanup.' >&2
        cleanup_status=1
    elif [[ ! -d "$practice_dir" ]]; then
        printf 'ERROR: Temporary practice directory is missing: %s\n' "$practice_dir" >&2
        cleanup_status=1
    elif ! rm -rf -- "$practice_dir"; then
        printf 'ERROR: Could not remove temporary practice directory: %s\n' "$practice_dir" >&2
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

if ! command -v grep >/dev/null 2>&1; then
    printf '%s\n' 'ERROR: Required command grep is unavailable.' >&2
    exit 1
fi

if ! practice_dir=$(mktemp -d) || [[ -z "$practice_dir" ]]; then
    printf '%s\n' 'ERROR: Could not create a nonempty temporary practice directory.' >&2
    exit 1
fi
trap cleanup EXIT

log_file="$practice_dir/fictional-app.log"
missing_log_file="$practice_dir/intentionally-missing.log"
if ! printf '%s\n' 'INFO backup completed' 'WARN disk threshold exceeded' > "$log_file"; then
    printf '%s\n' 'ERROR: Could not create the fictional log fixture.' >&2
    exit 1
fi

grep -q -e 'disk threshold exceeded' -- "$log_file"
match_status=$?
if [[ "$match_status" -eq 0 ]]; then
    printf 'Expected match: observed grep status %s (match found).\n' "$match_status"
elif [[ "$match_status" -eq 1 ]]; then
    printf '%s\n' 'ERROR: Expected a match, but grep returned status 1 (no match).' >&2
    exit 1
else
    printf 'ERROR: Expected a match, but grep returned status %s (search error).\n' "$match_status" >&2
    exit 1
fi

grep -q -e 'service unavailable' -- "$log_file"
no_match_status=$?
if [[ "$no_match_status" -eq 0 ]]; then
    printf '%s\n' 'ERROR: Expected no match, but grep returned status 0 (match found).' >&2
    exit 1
elif [[ "$no_match_status" -eq 1 ]]; then
    printf 'Expected no-match: observed grep status %s.\n' "$no_match_status"
else
    printf 'ERROR: Expected no match, but grep returned status %s (search error).\n' "$no_match_status" >&2
    exit 1
fi

grep -q -e 'disk threshold exceeded' -- "$missing_log_file" 2>/dev/null
error_status=$?
if [[ "$error_status" -gt 1 ]]; then
    printf 'Expected search error: observed grep status %s (> 1).\n' "$error_status"
elif [[ "$error_status" -eq 1 ]]; then
    printf '%s\n' 'ERROR: Expected a search error, but grep returned status 1 (no match).' >&2
    exit 1
else
    printf '%s\n' 'ERROR: Expected a search error, but grep returned status 0 (match found).' >&2
    exit 1
fi

printf '%s\n' 'All three grep demonstrations matched their expected outcomes.'
