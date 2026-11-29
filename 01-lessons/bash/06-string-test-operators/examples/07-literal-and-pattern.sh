#!/usr/bin/env bash

# Compare a fictional configuration filename literally and by pattern.
config_name='backup-2026.conf'
expected_name='backup.conf'

if [[ "$config_name" == "$expected_name" ]]; then
    printf '%s\n' 'Configuration filename matches exactly.'
else
    printf '%s\n' 'Configuration filename does not match exactly.'
fi

if [[ "$config_name" == *.conf ]]; then
    printf '%s\n' 'Configuration filename matches the .conf pattern with ==.'
else
    printf '%s\n' 'Configuration filename does not match the .conf pattern with ==.'
fi

if [[ "$config_name" = *.conf ]]; then
    printf '%s\n' 'Configuration filename matches the .conf pattern with =.'
else
    printf '%s\n' 'Configuration filename does not match the .conf pattern with =.'
fi

if [[ "$config_name" != *.txt ]]; then
    printf '%s\n' 'Configuration filename does not match the .txt pattern.'
else
    printf '%s\n' 'Configuration filename matches the .txt pattern.'
fi
