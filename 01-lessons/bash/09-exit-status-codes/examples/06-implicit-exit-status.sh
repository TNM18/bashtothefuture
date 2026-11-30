#!/usr/bin/env bash
# Demonstrate that a script can inherit its final command's status.

printf '%s\n' 'A child Bash process will finish with status 7.'
bash -c 'exit 7'
