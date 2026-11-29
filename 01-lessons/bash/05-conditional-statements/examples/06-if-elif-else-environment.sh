#!/usr/bin/env bash

# Select a status message for a simulated application environment.
application_environment='staging'

if [[ "$application_environment" == 'production' ]]; then
    printf '%s\n' 'Production environment selected.'
elif [[ "$application_environment" == 'staging' ]]; then
    printf '%s\n' 'Staging environment selected.'
else
    printf 'Unrecognized environment: %s\n' "$application_environment"
fi
