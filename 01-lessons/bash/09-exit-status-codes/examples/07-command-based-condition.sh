#!/usr/bin/env bash
# Use a command's status directly as an if condition.

if true; then
    printf '%s\n' 'Condition succeeded: true returned status 0.'
else
    printf '%s\n' 'Condition failed: true returned a nonzero status.'
fi

exit 0
