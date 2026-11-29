#!/usr/bin/env bash
# Safely validate fictional integer input before numeric comparison.

numeric_input="${NUMERIC_INPUT-}"

printf 'Numeric input: <%s>\n' "$numeric_input"

if [[ ! -v NUMERIC_INPUT ]]; then
    printf '%s\n' 'Invalid: NUMERIC_INPUT is unset.'
elif [[ -z "$numeric_input" ]]; then
    printf '%s\n' 'Invalid: NUMERIC_INPUT is explicitly empty.'
elif [[ ${#numeric_input} -gt 9 ]]; then
    printf '%s\n' 'Invalid: integer length exceeds nine digits.'
elif [[ "$numeric_input" =~ ^(0|[1-9][0-9]{0,8})$ ]]; then
    if [[ "$numeric_input" -ge 80 ]]; then
        printf '%s\n' 'Valid integer: at or above the 80 threshold.'
    else
        printf '%s\n' 'Valid integer: below the 80 threshold.'
    fi
else
    printf '%s\n' 'Invalid: enter a canonical nonnegative integer; decimals and signs are not accepted.'
fi
