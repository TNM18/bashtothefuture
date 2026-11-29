#!/usr/bin/env bash

# Estimate remaining fictional onboarding requests for review.
pending_requests=4
reviewed_requests=1
remaining_requests=$((pending_requests - reviewed_requests))

printf 'Pending requests: %s\n' "$pending_requests"
printf 'Reviewed requests: %s\n' "$reviewed_requests"
printf 'Requests still to review: %s\n' "$remaining_requests"
