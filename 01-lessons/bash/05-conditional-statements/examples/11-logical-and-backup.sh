#!/usr/bin/env bash

# Report a backup only when both simulated verification checks pass.
archive_available='yes'
checksum_verified='yes'

if [[ "$archive_available" == 'yes' && "$checksum_verified" == 'yes' ]]; then
    printf '%s\n' 'Both simulated backup checks passed.'
else
    printf '%s\n' 'A simulated backup check failed.'
fi
