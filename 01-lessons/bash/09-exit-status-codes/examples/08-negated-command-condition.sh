#!/usr/bin/env bash
# Demonstrate a negated condition and the status it exposes inside the branch.

if ! false; then
    negated_status=$?
    printf '%s\n' 'The negated condition entered the then branch.'
    printf 'Status captured after ! false: %s (the negated result).\n' "$negated_status"
else
    printf '%s\n' 'The negated condition did not enter the then branch.'
fi

exit 0
