#!/usr/bin/env bash

# Check a required directory using the portable test-command spelling.
required_directory='.'

if [ -d "$required_directory" ]; then
    printf 'Required directory is available: %s\n' "$required_directory"
else
    printf 'Required directory is missing: %s\n' "$required_directory"
fi
