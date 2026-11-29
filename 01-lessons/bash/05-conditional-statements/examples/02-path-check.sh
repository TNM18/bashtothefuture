#!/usr/bin/env bash

# Check only the current directory and this script file; change nothing.
if [[ -d . ]]; then
    printf '%s\n' 'The current directory is available.'
fi

if [[ -f "$0" ]]; then
    printf '%s\n' 'This script file exists.'
fi
