#!/usr/bin/env bash
# Show how && and || choose whether to run a following command.

true && printf '%s\n' 'AND: the right side ran after status 0.'
false && printf '%s\n' 'AND: this message is skipped.'
false || printf '%s\n' 'OR: the fallback ran after a nonzero status.'
true || printf '%s\n' 'OR: this message is skipped.'

exit 0
