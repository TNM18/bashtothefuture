#!/usr/bin/env bash
# Demonstrate a command that reports success with exit status 0.

printf '%s\n' 'Running the Bash true command.'
true
printf '%s\n' 'The successful command returned; this example exits with status 0.'
exit 0
