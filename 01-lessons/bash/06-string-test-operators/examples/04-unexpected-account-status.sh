#!/usr/bin/env bash

# Report an unexpected fictional requested account status.
requested_status='pending'
expected_status='active'

if [[ "$requested_status" != "$expected_status" ]]; then
    printf 'Unexpected account status: %s\n' "$requested_status"
else
    printf '%s\n' 'The requested account status matches this example.'
fi
