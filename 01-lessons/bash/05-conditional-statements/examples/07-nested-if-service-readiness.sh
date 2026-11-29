#!/usr/bin/env bash

# Report service readiness from simulated states; contact no real service.
service_active='yes'
health_check_passed='no'

if [[ "$service_active" == 'yes' ]]; then
    if [[ "$health_check_passed" == 'yes' ]]; then
        printf '%s\n' 'The simulated service is ready.'
    else
        printf '%s\n' 'The simulated service is active but not ready.'
    fi
else
    printf '%s\n' 'The simulated service is not active.'
fi
