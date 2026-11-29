#!/usr/bin/env bash

# Check whether a fictional account request supplied a username value.
requested_username='jrivera'

if [ -n "$requested_username" ]; then
    printf '%s\n' 'A username value was supplied for review.'
else
    printf '%s\n' 'A username is missing from the request.'
fi
