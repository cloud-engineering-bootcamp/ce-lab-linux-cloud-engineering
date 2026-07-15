#!/bin/bash
# Enhanced Log Rotation Script

LOG_DIR="$HOME/cloud-labs/logs"
ARCHIVE_DIR="$HOME/cloud-labs/logs/archive"

# Accept days as argument (default: 7)
DAYS_TO_KEEP=${1:-7}

# Create archive directory if it doesn't exist
mkdir -p "$ARCHIVE_DIR"

ARCHIVED_COUNT=0
FAILED_COUNT=0

echo "====================================="
echo "Starting Log Rotation"
echo "====================================="
echo "Log directory: $LOG_DIR"
echo "Archive directory: $ARCHIVE_DIR"
echo "Keeping logs newer than $DAYS_TO_KEEP days"
echo ""

# Find and archive old logs
find "$LOG_DIR" -maxdepth 1 -name "*.log" -type f -mtime +$DAYS_TO_KEEP | while read -r logfile; do
    filename=$(basename "$logfile")
    timestamp=$(date +"%Y%m%d-%H%M%S")
    archive_name="${filename%.log}-${timestamp}.log.gz"

    echo "Archiving: $filename -> $archive_name"

    gzip -c "$logfile" > "$ARCHIVE_DIR/$archive_name"

    if [ $? -eq 0 ]; then
        rm "$logfile"
        echo "  ✓ Archived successfully"
        ((ARCHIVED_COUNT++))
    else
        echo "  ✗ Archive failed"
        ((FAILED_COUNT++))
    fi
done

echo ""
echo "====================================="
echo "Log Rotation Complete"
echo "====================================="

# Simulate email notification
echo ""
echo "Sending email notification..."
echo "To: admin@example.com"
echo "Subject: Log Rotation Completed"
echo "Body: Log rotation completed successfully. Archived $ARCHIVED_COUNT file(s), Failed $FAILED_COUNT file(s)."

# Generate summary report
echo ""
echo "Rotation Summary"
echo "----------------"
echo "Days kept          : $DAYS_TO_KEEP"
echo "Archived files     : $ARCHIVED_COUNT"
echo "Failed archives    : $FAILED_COUNT"
echo "Archive directory  : $ARCHIVE_DIR"

echo ""
echo "Archive contents:"
ls -lh "$ARCHIVE_DIR"

echo ""
echo "Total archive size:"
du -sh "$ARCHIVE_DIR"