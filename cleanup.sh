#!/bin/bash

# -----------------------------
# CONFIGURATION
# -----------------------------
LOG_DIR="/var/log/myapp"
BACKUP_SERVER="user@backup-server"
BACKUP_DIR="/backup/logs"
TEMP_ARCHIVE="/tmp/logs_backup_$(date +%F).tar.gz"

EMAIL="your-email@example.com"
SUBJECT_SUCCESS="Log Backup SUCCESS"
SUBJECT_FAILURE="Log Backup FAILURE"

# -----------------------------
# FUNCTION: Send Email
# -----------------------------
send_email() {
    SUBJECT=$1
    BODY=$2

    echo "$BODY" | mailx -s "$SUBJECT" "$EMAIL"
}

# -----------------------------
# STEP 1: Find logs older than 7 days
# -----------------------------
OLD_LOGS=$(find "$LOG_DIR" -type f -name "*.log" -mtime +7)

if [ -z "$OLD_LOGS" ]; then
    send_email "$SUBJECT_SUCCESS" "No logs older than 7 days found."
    exit 0
fi

# -----------------------------
# STEP 2: Compress logs
# -----------------------------
tar -czf "$TEMP_ARCHIVE" $OLD_LOGS

if [ $? -ne 0 ]; then
    send_email "$SUBJECT_FAILURE" "Compression failed"
    exit 1
fi

# -----------------------------
# STEP 3: Transfer to backup server
# -----------------------------
scp "$TEMP_ARCHIVE" "$BACKUP_SERVER:$BACKUP_DIR"

if [ $? -ne 0 ]; then
    send_email "$SUBJECT_FAILURE" "File transfer failed"
    exit 1
fi

# -----------------------------
# STEP 4: Delete logs
# -----------------------------
find "$LOG_DIR" -type f -name "*.log" -mtime +7 -delete

# -----------------------------
# STEP 5: Cleanup temp archive
# -----------------------------
rm -f "$TEMP_ARCHIVE"

# -----------------------------
# SUCCESS EMAIL
# -----------------------------
send_email "$SUBJECT_SUCCESS" "Logs successfully backed up and cleaned."

exit 0
