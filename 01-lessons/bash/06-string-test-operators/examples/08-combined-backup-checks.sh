#!/usr/bin/env bash

# Validate fictional backup settings without running a backup or writing files.
backup_destination='/srv/backups'
backup_label='nightly-config'
backup_mode='incremental'

if [[ -n "$backup_destination" &&
    -n "$backup_label" &&
    ( "$backup_mode" == 'full' || "$backup_mode" == 'incremental' ) ]]; then
    printf '%s\n' 'Backup configuration values are complete and the mode is recognized.'
else
    printf '%s\n' 'Backup configuration is missing a value or has an unsupported mode.'
fi
