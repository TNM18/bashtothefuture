#!/usr/bin/env bash

# Decide whether a simulated alert needs human review.
alert_severity='critical'
on_call_requested='no'

if [[ "$alert_severity" == 'critical' || "$on_call_requested" == 'yes' ]]; then
    printf '%s\n' 'Route the simulated alert for human review.'
else
    printf '%s\n' 'No simulated alert escalation is needed.'
fi
