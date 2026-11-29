#!/usr/bin/env bash
# Demonstrate the inclusive disk threshold with -ge.

disk_usage=85
warning_threshold=85

printf 'Simulated disk usage: %s%%\n' "$disk_usage"

if [[ "$disk_usage" -ge "$warning_threshold" ]]; then
    printf '%s\n' 'Disk warning: utilization is at or above 85%.'
else
    printf '%s\n' 'Disk utilization is below 85%.'
fi
