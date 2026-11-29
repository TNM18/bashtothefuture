#!/usr/bin/env bash

# Demonstrate command-list short-circuiting with harmless built-ins.
printf '%s\n' 'AND list:'
true && printf '%s\n' 'This message runs after success.'
false && printf '%s\n' 'This message is skipped after failure.'

printf '%s\n' 'OR list:'
false || printf '%s\n' 'This message runs after failure.'
true || printf '%s\n' 'This message is skipped after success.'
