#!/usr/bin/env bash
# Compare a fictional user ID using the -eq numeric operator.

fictional_uid=1000
expected_uid=1000

printf 'Fictional UID: %s\n' "$fictional_uid"

if [[ "$fictional_uid" -eq "$expected_uid" ]]; then
    printf '%s\n' 'UID matches the fictional employee account.'
else
    printf '%s\n' 'UID does not match the fictional employee account.'
fi
