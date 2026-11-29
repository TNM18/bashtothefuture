#!/usr/bin/env bash

# Report when a fictional onboarding request has no username.
requested_username=''

if [[ -z "$requested_username" ]]; then
    printf '%s\n' 'Username is required for the onboarding request.'
else
    printf '%s\n' 'A username value was supplied.'
fi
