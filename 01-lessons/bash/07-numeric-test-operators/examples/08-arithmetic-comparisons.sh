#!/usr/bin/env bash
# Demonstrate all six arithmetic comparison operators in (( )).

left_value=80
right_value=80
greater_value=81
smaller_value=79

printf 'left=%s right=%s greater=%s\n' "$left_value" "$right_value" "$greater_value"

if (( left_value == right_value)); then
    printf '%s\n' '==: left and right are equal.'
else
    printf '%s\n' '==: left and right are not equal.'
fi

if (( left_value != greater_value)); then
    printf '%s\n' '!=: left and greater value are not equal.'
else
    printf '%s\n' '!=: left and greater value are equal.'
fi

if (( greater_value > left_value)); then
    printf '%s\n' '> : greater value is greater than left.'
else
    printf '%s\n' '> : greater value is not greater than left.'
fi

if (( left_value < greater_value)); then
    printf '%s\n' '< : left is less than greater value.'
else
    printf '%s\n' '< : left is not less than greater value.'
fi

if (( left_value >= right_value)); then
    printf '%s\n' '>=: left is greater than or equal to right.'
else
    printf '%s\n' '>=: left is less than right.'
fi

if (( left_value <= right_value)); then
    printf '%s\n' '<=: left is less than or equal to right.'
else
    printf '%s\n' '<=: left is greater than right.'
fi

if (( left_value == greater_value)); then
    printf '%s\n' '== false branch: left is equal to greater value.'
else
    printf '%s\n' '== false branch: left is not equal to greater value.'
fi

if (( left_value != right_value)); then
    printf '%s\n' '!= false branch: left and right are not equal.'
else
    printf '%s\n' '!= false branch: left and right are equal.'
fi

if (( smaller_value > left_value)); then
    printf '%s\n' '> false branch: smaller value is greater than left.'
else
    printf '%s\n' '> false branch: smaller value is not greater than left.'
fi

if (( greater_value < left_value)); then
    printf '%s\n' '< false branch: greater value is less than left.'
else
    printf '%s\n' '< false branch: greater value is not less than left.'
fi

if (( smaller_value >= left_value)); then
    printf '%s\n' '>= false branch: smaller value is greater than or equal to left.'
else
    printf '%s\n' '>= false branch: smaller value is less than left.'
fi

if (( greater_value <= left_value)); then
    printf '%s\n' '<= false branch: greater value is less than or equal to left.'
else
    printf '%s\n' '<= false branch: greater value is greater than left.'
fi
