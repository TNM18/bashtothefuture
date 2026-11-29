#!/usr/bin/env bash

# Read one fictional line while preserving whitespace and backslashes.
# This example changes no system data.
IFS= read -r -p 'Fictional display name: ' display_name
printf 'Received one display-name value: %s\n' "$display_name"
