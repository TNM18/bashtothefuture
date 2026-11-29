#!/usr/bin/env bash

# Distinguish unset, empty, and whitespace-only fictional request values.
set -u

unset unset_note
empty_note=''
whitespace_note='   '
populated_note='Backup review requested'

if [[ -v unset_note ]]; then
    printf '%s\n' 'unset_note is set.'
else
    printf '%s\n' 'unset_note is unset.'
fi
printf 'unset_note with safe expansion: <%s>\n' "${unset_note-}"
if [[ -z "${unset_note-}" ]]; then
    printf '%s\n' 'unset_note value has zero length.'
fi

if [[ -v empty_note ]]; then
    printf '%s\n' 'empty_note is set.'
fi
if [[ -z "$empty_note" ]]; then
    printf 'empty_note has zero length: <%s>\n' "$empty_note"
fi

if [[ -v whitespace_note ]]; then
    printf '%s\n' 'whitespace_note is set.'
fi
if [[ -n "$whitespace_note" ]]; then
    printf 'whitespace_note has nonzero length: <%s>\n' "$whitespace_note"
fi

if [[ -v populated_note ]]; then
    printf '%s\n' 'populated_note is set.'
fi
if [[ -n "$populated_note" ]]; then
    printf 'populated_note has nonzero length: <%s>\n' "$populated_note"
fi
