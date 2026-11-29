#!/usr/bin/env bash

# Report whether a simulated backup passed verification.
backup_verified='yes'

if [[ "$backup_verified" == 'yes' ]]; then
    printf '%s\n' 'The simulated backup passed verification.'
fi
