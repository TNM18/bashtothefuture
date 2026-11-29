#!/usr/bin/env bash

# Check a simulated configuration filename with a Bash pattern.
config_name='backup.conf'

if [[ "$config_name" == *.conf ]]; then
    printf 'Recognized configuration file: %s\n' "$config_name"
else
    printf 'Unexpected configuration filename: %s\n' "$config_name"
fi
