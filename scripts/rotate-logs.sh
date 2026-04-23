#!/bin/bash
# Log Rotation Script
# Rotates logs older than 7 days

LOG_DIR="$HOME/cloud-labs/logs"
ARCHIVE_DIR="$HOME/cloud-labs/logs/archive"
DAYS_TO_KEEP=7

# Create archive directory if doesn't exist
mkdir -p "$ARCHIVE_DIR"

echo "Starting log rotation..."
echo "Log directory: $LOG_DIR"
echo "Archive directory: $ARCHIVE_DIR"
echo "Keeping logs newer than $DAYS_TO_KEEP days"
echo ""

# Find and move old logs
find "$LOG_DIR" -maxdepth 1 -name "*.log" -type f -mtime +$DAYS_TO_KEEP | while read -r logfile; do
    filename=$(basename "$logfile")
    timestamp=$(date +"%Y%m%d-%H%M%S")
    archive_name="${filename%.log}-${timestamp}.log.gz"
    
    echo "Archiving: $filename -> $archive_name"
    
    # Compress and move
    gzip -c "$logfile" > "$ARCHIVE_DIR/$archive_name"
    
    # Remove original if compression successful
    if [ $? -eq 0 ]; then
        rm "$logfile"
        echo "  ✓ Archived successfully"
    else
        echo "  ✗ Archive failed"
    fi
done

echo ""
echo "Log rotation complete."

# Show archive contents
echo ""
echo "Archived logs:"
ls -lh "$ARCHIVE_DIR"
