#!/usr/bin/env bash
# Demonstrate the inclusive storage capacity check with -le.

requested_storage_gb=700
available_storage_gb=700

printf 'Requested: %s GB; available: %s GB\n' "$requested_storage_gb" "$available_storage_gb"

if [[ "$requested_storage_gb" -le "$available_storage_gb" ]]; then
    printf '%s\n' 'The fictional storage request fits capacity.'
else
    printf '%s\n' 'The fictional storage request exceeds capacity.'
fi
