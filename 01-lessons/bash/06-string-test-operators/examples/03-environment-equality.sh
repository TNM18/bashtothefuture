#!/usr/bin/env bash

# Select a message using portable test-command string equality.
deployment_environment='staging'

if test "$deployment_environment" = 'staging'; then
    printf '%s\n' 'Staging environment selected.'
else
    printf 'Environment is not staging: %s\n' "$deployment_environment"
fi
