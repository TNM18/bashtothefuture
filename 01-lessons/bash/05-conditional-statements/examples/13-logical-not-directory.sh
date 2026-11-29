#!/usr/bin/env bash

# Report a missing required directory without creating it.
required_directory='/path/that/does/not/exist'

if ! [[ -d "$required_directory" ]]; then
    printf 'Required directory is missing: %s\n' "$required_directory"
else
    printf 'Required directory is available: %s\n' "$required_directory"
fi
