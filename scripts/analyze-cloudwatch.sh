#!/bin/bash
# CloudWatch Log Analyzer

LOG_FILE="${1:-$HOME/cloud-labs/logs/cloudwatch-app.log}"
THRESHOLD="${2:-100}"
REPORT="$HOME/cloud-labs/logs/cloudwatch-report-$(date +"%Y%m%d").txt"

# Check file exists
if [ ! -f "$LOG_FILE" ]; then
    echo "Error: File not found: $LOG_FILE"
    exit 1
fi

echo "========================================="
echo " CloudWatch Log Analysis Report"
echo " Generated: $(date)"
echo "========================================="
echo ""

# 1. Count log entries by level
echo "Log Entries by Level:"
echo "---------------------"
grep -oE '(INFO|DEBUG|WARN|ERROR)' "$LOG_FILE" | sort | uniq -c | sort -rn
echo ""

# 2. Find requests slower than threshold
echo "Slow Requests (>${THRESHOLD}ms):"
echo "---------------------"
awk -F'[()]' '$(NF-1) ~ /ms/ && $(NF-1)+0 > '"$THRESHOLD"' {print $0}' "$LOG_FILE"
echo ""

# 3. List all errors with timestamps
echo "Errors with Timestamps:"
echo "---------------------"
grep "ERROR" "$LOG_FILE" | awk '{print $1, $2, $0}' | awk '{print $1, $3, $4, $5}'
echo ""

# 4. Summary report
echo "=========================================" > "$REPORT"
echo " CloudWatch Summary - $(date)" >> "$REPORT"
echo "=========================================" >> "$REPORT"
echo "" >> "$REPORT"
echo "Total log entries: $(wc -l < "$LOG_FILE")" >> "$REPORT"
echo "" >> "$REPORT"
echo "Entries by level:" >> "$REPORT"
grep -oE '(INFO|DEBUG|WARN|ERROR)' "$LOG_FILE" | sort | uniq -c | sort -rn >> "$REPORT"
echo "" >> "$REPORT"
echo "Average response time:" >> "$REPORT"
grep -oE '\([0-9]+ms\)' "$LOG_FILE" | grep -oE '[0-9]+' | awk '{sum+=$1; count++} END {print sum/count, "ms"}' >> "$REPORT"
echo "" >> "$REPORT"
echo "Total errors: $(grep -c 'ERROR' "$LOG_FILE")" >> "$REPORT"

echo "Summary report saved to: $REPORT"
