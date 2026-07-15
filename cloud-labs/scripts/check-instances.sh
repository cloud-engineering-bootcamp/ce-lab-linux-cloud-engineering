#!/bin/bash
# EC2 Instance Status Checker
# Author: Cloud Engineering Bootcamp
# Date: 2026-01-14

set -e  # Exit on error

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# File to process
INSTANCES_FILE="$HOME/cloud-labs/ec2-instances.json"

echo "========================================="
echo " EC2 Instance Status Report"
echo "========================================="
echo ""

# Check if file exists
if [ ! -f "$INSTANCES_FILE" ]; then
    echo -e "${RED}Error: File not found: $INSTANCES_FILE${NC}"
    exit 1
fi

# Check if jq is installed
if ! command -v jq &> /dev/null; then
    echo -e "${RED}Error: jq is not installed${NC}"
    exit 1
fi

# Count total instances
TOTAL=$(jq '[.Reservations[].Instances[]] | length' "$INSTANCES_FILE")
echo "Total Instances: $TOTAL"

# Count by state
RUNNING=$(jq '[.Reservations[].Instances[] | select(.State.Name == "running")] | length' "$INSTANCES_FILE")
STOPPED=$(jq '[.Reservations[].Instances[] | select(.State.Name == "stopped")] | length' "$INSTANCES_FILE")

echo -e "${GREEN}Running: $RUNNING${NC}"
echo -e "${RED}Stopped: $STOPPED${NC}"
echo ""

# List running instances
echo "Running Instances:"
echo "------------------"
jq -r '.Reservations[].Instances[] | select(.State.Name == "running") | "  • \(.InstanceId) - \(.InstanceType) - \((.Tags[] | select(.Key == "Name") | .Value) // "N/A")"' "$INSTANCES_FILE"

echo ""

# List stopped instances
echo "Stopped Instances:"
echo "------------------"
jq -r '.Reservations[].Instances[] | select(.State.Name == "stopped") | "  • \(.InstanceId) - \(.InstanceType) - \((.Tags[] | select(.Key == "Name") | .Value) // "N/A")"' "$INSTANCES_FILE"

echo ""
echo "========================================="
echo " Report Generated: $(date)"
echo "========================================="

# Quddus' Code 

echo ""
echo "Cost Summary"
echo "------------"

COST_FILE="$HOME/cloud-labs/instances.csv"

if [ -f "$COST_FILE" ]; then
    TOTAL_COST=$(tail -n +2 "$COST_FILE" | awk -F',' '{sum += $5} END {printf "%.4f", sum}')
    echo "Total Hourly Cost: \$${TOTAL_COST}"
else
    echo "Cost file not found: $COST_FILE"
fi

