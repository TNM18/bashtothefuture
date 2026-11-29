#!/usr/bin/env bash

# Report a simulated maintenance-window state; perform no maintenance.
window_open='yes'

if [[ "$window_open" == 'yes' ]]; then
    printf '%s\n' 'The simulated maintenance window is open.'
else
    printf '%s\n' 'The simulated maintenance window is closed.'
fi
