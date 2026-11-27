#!/usr/bin/env bash

# Demonstrate formatted output and command substitution. This is read-only.
printf '%s\n' \
    'A small system-information example' \
    '-----------------------------------'
printf 'The host name is: %s\n' "$(hostname)"
printf 'The current directory is: %s\n' "$(pwd)"
# Intentional literal: this line demonstrates single-quote behavior.
# shellcheck disable=SC2016
printf '%s\n' 'This literal text is not expanded: $SHELL'
