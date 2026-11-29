#!/usr/bin/env bash
# Demonstrate inclusive and exclusive threshold boundaries.

threshold=80

for value in 79 80 81; do
    printf 'Value: %s; ' "$value"

    if [[ "$value" -ge "$threshold" ]]; then
        inclusive='warning'
    else
        inclusive='no warning'
    fi

    if [[ "$value" -gt "$threshold" ]]; then
        exclusive='warning'
    else
        exclusive='no warning'
    fi

    printf '%s\n' "inclusive (-ge)=$inclusive; exclusive (-gt)=$exclusive"
done
