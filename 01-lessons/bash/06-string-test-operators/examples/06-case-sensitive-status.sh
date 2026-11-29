#!/usr/bin/env bash

# Compare a configured status exactly, including capitalization.
configured_status='Active'
expected_status='active'

if [[ "$configured_status" == "$expected_status" ]]; then
    printf '%s\n' 'Status matches the exact expected spelling.'
else
    printf '%s\n' 'Status does not match the exact expected spelling.'
fi
