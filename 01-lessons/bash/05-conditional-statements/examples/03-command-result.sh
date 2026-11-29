#!/usr/bin/env bash

# Use harmless Bash built-ins to demonstrate status-based branches.
if true; then
    printf '%s\n' 'The simulated prerequisite passed.'
fi

if false; then
    printf '%s\n' 'This message is not selected.'
else
    printf '%s\n' 'The simulated prerequisite did not pass.'
fi
