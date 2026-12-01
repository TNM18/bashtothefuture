#!/usr/bin/env bash
# Display Bash's real and effective user identity variables.

printf "Bash real UID (\$UID): %s\n" "$UID" || exit $?
printf "Bash effective UID (\$EUID): %s\n" "$EUID" || exit $?
