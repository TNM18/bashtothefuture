#!/usr/bin/env bash

# Report a threshold using simulated disk-utilization values.
disk_usage=82
warning_threshold=80

if [[ "$disk_usage" -ge "$warning_threshold" ]]; then
    printf 'Warning: simulated disk usage is %s%% (threshold: %s%%).\n' \
        "$disk_usage" "$warning_threshold"
else
    printf 'Simulated disk usage is %s%%, below the %s%% threshold.\n' \
        "$disk_usage" "$warning_threshold"
fi
