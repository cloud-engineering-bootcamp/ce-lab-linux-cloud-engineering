#!/bin/bash
# AWS Cost Report Generator

COSTS_FILE="${1:-$HOME/cloud-labs/costs.csv}"
THRESHOLD="${2:-100}"
REPORT="$HOME/cloud-labs/cost-report-$(date +"%Y%m%d").txt"

if [ ! -f "$COSTS_FILE" ]; then
    echo "Error: File not found: $COSTS_FILE"
    exit 1
fi

echo "========================================="
echo " AWS Cost Report"
echo " Generated: $(date)"
echo "========================================="
echo ""

# 1. Total cost by service
echo "Total Cost by Service:"
echo "----------------------"
tail -n +2 "$COSTS_FILE" | awk -F',' '{sum[$1] += $3} END {for (s in sum) print s, "$"sum[s]}' | sort -k2 -rn
echo ""

# 2. Cost trend analysis (daily totals)
echo "Daily Cost Trend:"
echo "-----------------"
tail -n +2 "$COSTS_FILE" | awk -F',' '{sum[$4] += $3} END {for (d in sum) print d, "$"sum[d]}' | sort
echo ""

# 3. Alerts for services exceeding threshold
echo "Cost Alerts (threshold: \$$THRESHOLD):"
echo "----------------------------------------"
tail -n +2 "$COSTS_FILE" | awk -F',' -v t="$THRESHOLD" '{sum[$1] += $3} END {for (s in sum) if (sum[s] > t) print "ALERT:", s, "total cost $"sum[s], "exceeds threshold"}' | sort
echo ""

# 4. Formatted report with recommendations
{
echo "========================================="
echo " AWS Cost Summary Report - $(date)"
echo "========================================="
echo ""
echo "TOTAL SPEND:"
tail -n +2 "$COSTS_FILE" | awk -F',' '{sum += $3} END {print "  Grand Total: $"sum}'
echo ""
echo "COST BY SERVICE:"
tail -n +2 "$COSTS_FILE" | awk -F',' '{sum[$1] += $3} END {for (s in sum) print "  "s": $"sum[s]}' | sort
echo ""
echo "COST BY REGION:"
tail -n +2 "$COSTS_FILE" | awk -F',' '{sum[$2] += $3} END {for (r in sum) print "  "r": $"sum[r]}' | sort
echo ""
echo "RECOMMENDATIONS:"
tail -n +2 "$COSTS_FILE" | awk -F',' -v t="$THRESHOLD" '{sum[$1] += $3} END {
    for (s in sum) {
        if (s == "EC2" && sum[s] > t) print "  - Consider Reserved Instances for EC2 to reduce costs"
        if (s == "RDS" && sum[s] > t) print "  - Review RDS instance size, consider Aurora Serverless"
        if (s == "S3") print "  - Enable S3 Intelligent Tiering to optimize storage costs"
    }
}'
} > "$REPORT"

cat "$REPORT"
echo ""
echo "Report saved to: $REPORT"
