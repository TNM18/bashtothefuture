#!/usr/bin/env bash

# Demonstrate literal text, quoted variable expansion, and braces.
team_name='Platform Operations'
course='Bash'

# Intentional literal: demonstrate that single quotes prevent expansion.
# shellcheck disable=SC2016
printf 'Literal text: %s\n' '$team_name'
printf 'Team value: %s\n' "$team_name"
printf 'Course label: %s\n' "${course} Scripting"
