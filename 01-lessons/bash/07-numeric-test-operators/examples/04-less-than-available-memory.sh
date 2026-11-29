#!/usr/bin/env bash
# Demonstrate the exclusive low-memory boundary with -lt.

available_memory_mb=511
required_memory_mb=512

printf 'Available memory: %s MB\n' "$available_memory_mb"

if [[ "$available_memory_mb" -lt "$required_memory_mb" ]]; then
    printf '%s\n' 'Available memory is below 512 MB.'
else
    printf '%s\n' 'Available memory is at least 512 MB.'
fi
