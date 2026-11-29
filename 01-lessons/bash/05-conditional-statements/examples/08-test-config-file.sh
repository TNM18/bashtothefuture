#!/usr/bin/env bash

# Check whether a standard host configuration file exists; do not read or edit it.
config_file='/etc/hosts'

if test -f "$config_file"; then
    printf 'Configuration file exists: %s\n' "$config_file"
else
    printf 'Configuration file is missing: %s\n' "$config_file"
fi
