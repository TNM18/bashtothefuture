#!/usr/bin/env bash
# Compare three Bash declaration forms; name() is the portable form.

print_with_parentheses() {
    printf '%s\n' 'Called a function declared with name().'
}

function print_with_keyword {
    printf '%s\n' 'Called a function declared with the function keyword.'
}

function print_with_keyword_and_parentheses() {
    printf '%s\n' 'Called a function declared with function name().'
}

if print_with_parentheses &&
    print_with_keyword &&
    print_with_keyword_and_parentheses; then
    exit 0
fi

printf '%s\n' 'ERROR: A declaration-style demonstration failed.' >&2
exit 1
