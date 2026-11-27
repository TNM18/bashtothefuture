#!/usr/bin/env bash

# Show how this invocation names the script and resolves Bash through PATH.
printf 'Script name as invoked: %s\n' "$0"
printf 'PATH-based Bash: %s\n' "$(command -v bash)"
