#!/usr/bin/env bash
# Compare quoted "$@" and "$*" with arguments containing spaces.

show_argument_expansions() {
    printf 'Quoted "$@" keeps each argument separate:' || return $?
    printf ' <%s>' "$@" || return $?
    printf '\n' || return $?
    printf 'Quoted "$*" joins the arguments into one value: <%s>\n' "$*" || return $?
}

if show_argument_expansions 'api gateway' 'west region' 'window 42'; then
    exit 0
fi

printf '%s\n' 'ERROR: Could not display function arguments.' >&2
exit 1
