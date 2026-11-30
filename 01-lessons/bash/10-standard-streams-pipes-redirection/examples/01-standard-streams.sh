#!/usr/bin/env bash
# Demonstrate the separate stdout and stderr streams.

printf 'FD 1: fictional operational result\n'
printf 'FD 2: fictional operational warning\n' >&2
exit 0
