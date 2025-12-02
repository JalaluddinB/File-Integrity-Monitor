#!/bin/bash

# Define the file to monitor and the log file
MONITORED_FILE="/etc/passwd"
HASH_FILE="/var/log/passwd_hash.log"
LOG_FILE="/var/log/integrity.log"

# Function to compute the SHA256 hash
compute_hash() {
  sudo sha256sum "$1" | awk '{ print $1 }'
}

# Check if the hash file exists, if not create it
if [ ! -f "$HASH_FILE" ]; then
   compute_hash "$MONITORED_FILE" > "$HASH_FILE"
   echo "$(date): Initial hash stored for $MONITORED_FILE" | sudo tee -a "$LOG_FILE" > /dev/null
#exit 0
fi

sudo chmod 664 "$HASH_FILE" "$LOG_FILE"

# Read the stored hash
STORED_HASH=$(cat "$HASH_FILE")
CURRENT_HASH=$(compute_hash "$MONITORED_FILE")

# Compare hashes
if [ "$STORED_HASH" != "$CURRENT_HASH" ]; then
    echo "$(date): Change detected in $MONITORED_FILE" | sudo tee -a "$LOG_FILE" > /dev/null
    echo "Alert: Change detected in $MONITORED_FILE" | mail -s "File Integrity Alert" JalaluddinB@genstudents.org
    # Update the hash file with the new hash
    echo "$CURRENT_HASH" | sudo tee "$HASH_FILE" > /dev/null
else
  echo "$(date): No changes detected in $MONITORED_FILE" | sudo tee -a "$LOG_FILE" > /dev/null
fi
