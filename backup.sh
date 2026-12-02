#!/bin/bash

# Get the current date

DATE=$(date +%y%m%d)

#Set the archive file name

FILE="archive_$DATE.tar.gz"

#Set the configuration and the destination file location

CONFIG_FILE=/archives/files_to_backup
DEST="/archives/$FILE"

#Main script

if [[ -f "$CONFIG_FILE" ]]; then
    echo "config file found"

else
    echo "$CONFIG_FILE was not found" >&2
    echo "Backup cannot be completed at this time. Please add a config file to the config location: $CONFIG_FILE" >&2
    exit 1

fi

FILE_LIST=()

while IFS= read -r FILE_NAME || [[ -n "$FILE_NAME" ]]; do
    [[ -z "$FILE_NAME" ]] && continue

    if [[ -f "$FILE_NAME" || -d "$FILE_NAME" ]]; then
        FILE_LIST+=("$FILE_NAME")
    else
        echo "$FILE_NAME does not exist; backup will not include it" >&2
    fi
done < "$CONFIG_FILE"

if ((${#FILE_LIST[@]} == 0)); then
    echo "No valid files or directories were found in $CONFIG_FILE" >&2
    exit 1
fi

if ! tar -czf "$DEST" -- "${FILE_LIST[@]}"; then
    echo "Backup failed; archive was not created successfully" >&2
    exit 1
fi

echo "Archive is complete"
echo "Archive is located at $DEST"