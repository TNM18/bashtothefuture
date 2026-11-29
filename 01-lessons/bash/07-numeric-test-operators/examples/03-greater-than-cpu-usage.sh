#!/usr/bin/env bash
# Demonstrate the exclusive CPU threshold with -gt.

cpu_usage=91
critical_threshold=90

printf 'Simulated CPU usage: %s%%\n' "$cpu_usage"

if [[ "$cpu_usage" -gt "$critical_threshold" ]]; then
    printf '%s\n' 'CPU usage is above 90%; a critical-review warning applies.'
else
    printf '%s\n' 'CPU usage is not above 90%.'
fi
