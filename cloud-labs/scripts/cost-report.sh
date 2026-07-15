#!/bin/bash

# AWS Cost Analysis Report Script

COST_FILE="cloud-labs/costs.csv"
THRESHOLD=100

echo "================================="
echo " AWS Cost Analysis Report"
echo "================================="
echo ""

# Check cost file
if [ ! -f "$COST_FILE" ]; then
    echo "Error: Cost file not found: $COST_FILE"
    exit 1
fi


# 1. Total cost by service
echo "1. Total Cost by Service"
echo "------------------------"

tail -n +2 "$COST_FILE" | \
awk -F',' '{sum[$1]+=$3} END {
for(service in sum)
print service, "$"sum[service]
}' | sort -k2 -rn


echo ""


# 2. Daily cost trend analysis
echo "2. Daily Cost Trend"
echo "-------------------"

tail -n +2 "$COST_FILE" | \
awk -F',' '{sum[$4]+=$3} END {
for(date in sum)
print date, "$"sum[date]
}' | sort


echo ""


# 3. Cost threshold alerts
echo "3. Cost Alerts"
echo "--------------"

tail -n +2 "$COST_FILE" | \
awk -F',' -v limit=$THRESHOLD '
{
    cost[$1]+=$3
}
END {
    for(service in cost)
        if(cost[service] > limit)
            print "ALERT:", service, "cost is $"cost[service]
}'


echo ""


# 4. Recommendations
echo "4. Recommendations"
echo "------------------"

echo "- Monitor high-cost AWS services."
echo "- Optimize unused EC2 resources."
echo "- Review storage and database costs."
echo "- Use AWS cost alerts and budgets."


echo ""
echo "================================="
echo "Report Generated: $(date)"
echo "================================="
