#!/bin/bash

# CloudWatch Log Analysis Script

LOG_FILE="cloud-labs/logs/cloudwatch-app.log"

echo "========================================="
echo " CloudWatch Log Analysis Report"
echo "========================================="
echo ""

# Check if log file exists
if [ ! -f "$LOG_FILE" ]; then
    echo "Error: Log file not found: $LOG_FILE"
    exit 1
fi

# --------------------------------------------------
# 1. List all ERROR logs with timestamps
# --------------------------------------------------
echo "ERROR Logs with Timestamps"
echo "--------------------------"
grep "ERROR" "$LOG_FILE"

echo ""

# --------------------------------------------------
# 2. Count log levels
# --------------------------------------------------
echo "Log Level Summary"
echo "-----------------"
grep -oE '(INFO|DEBUG|WARN|ERROR)' "$LOG_FILE" | sort | uniq -c

echo ""

# --------------------------------------------------
# 3. Find slow requests (>100ms)
# --------------------------------------------------
echo "Slow Requests (>100ms)"
echo "----------------------"
awk -F'[()]' '$(NF-1) ~ /ms/ && $(NF-1)+0 > 100 {print $0}' "$LOG_FILE"

echo ""

# --------------------------------------------------
# 4. Summary Report
# --------------------------------------------------
TOTAL=$(wc -l < "$LOG_FILE")
INFO_COUNT=$(grep -c "INFO" "$LOG_FILE")
DEBUG_COUNT=$(grep -c "DEBUG" "$LOG_FILE")
WARN_COUNT=$(grep -c "WARN" "$LOG_FILE")
ERROR_COUNT=$(grep -c "ERROR" "$LOG_FILE")
SLOW_COUNT=$(awk -F'[()]' '$(NF-1) ~ /ms/ && $(NF-1)+0 > 100 {count++} END {print count+0}' "$LOG_FILE")

echo "========================================="
echo "Summary Report"
echo "========================================="
echo "Total Log Entries : $TOTAL"
echo "INFO Logs         : $INFO_COUNT"
echo "DEBUG Logs        : $DEBUG_COUNT"
echo "WARN Logs         : $WARN_COUNT"
echo "ERROR Logs        : $ERROR_COUNT"
echo "Slow Requests     : $SLOW_COUNT"
echo "========================================="
