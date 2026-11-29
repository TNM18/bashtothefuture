#!/usr/bin/env bash
# Compare a simulated exit status using the -ne numeric operator.

simulated_status=1
success_status=0

printf 'Simulated exit status: %s\n' "$simulated_status"

if [[ "$simulated_status" -ne "$success_status" ]]; then
    printf '%s\n' 'The simulated command failed or returned a nonzero status.'
else
    printf '%s\n' 'The simulated command succeeded with status 0.'
fi
