#!/usr/bin/env bash
# Validate a fictional application port within a numeric range.

application_port="${SIMULATED_PORT-}"

printf 'Simulated application port: %s\n' "$application_port"

if [[ -z "$application_port" ]]; then
    printf '%s\n' 'Invalid: the port is unset or explicitly empty.'
elif [[ "$application_port" =~ ^(0|[1-9][0-9]{0,8})$ ]]; then
    if [[ "$application_port" -ge 1024 && "$application_port" -le 65535 ]]; then
        printf '%s\n' 'The port is within the accepted range.'
    elif [[ "$application_port" -lt 1024 || "$application_port" -gt 65535 ]]; then
        printf '%s\n' 'The port is outside the range 1024 through 65535.'
    fi
else
    printf '%s\n' 'The port is not a canonical nonnegative integer.'
fi
