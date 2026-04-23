# Lab Solution: Linux for Cloud Engineering

**Student Name:** Eric Rodrigues Borba  
**Date:** 23/04/2026  
**Lab Completion Time:** ___________ minutes

---

## Part 1: Advanced Text Processing with awk

### Task 1: Server Log Analysis

**1. Extract unique IP addresses:**
```bash
# Command:
(base) ericborba@Erics-Air lab12 % awk '{print $1}' ~/cloud-labs/logs/server-access.log | sort | uniq
# Result:
192.168.1.100
192.168.1.101
192.168.1.102
192.168.1.103
192.168.1.104
192.168.1.105
```

**2. Count requests per IP:**
```bash
# Command:
(base) ericborba@Erics-Air lab12 % awk '{print $1}' ~/cloud-labs/logs/server-access.log | sort | uniq -c | sort -rn | head -3
# Result (top 3):
 3 192.168.1.100
   2 192.168.1.102
   2 192.168.1.101

```

**3. Calculate average response size:**
```bash
# Command:
(base) ericborba@Erics-Air lab12 % awk '{sum += $9; count++} END {print "Average:", sum/count}' ~/cloud-labs/logs/server-access.log

# Result:
Average: 1150.1
```

**4. List all 4xx and 5xx errors:**
```bash
# Command:
(base) ericborba@Erics-Air lab12 % awk '$8 >= 400 {print $1, $8, $6}' ~/cloud-labs/logs/server-access.log
# Result:
192.168.1.102 404 /api/products
192.168.1.103 500 /api/orders
192.168.1.102 403 /api/cart/123
```

**Screenshot 1: awk analysis results**
![awk results](screenshots/01-awk-analysis.png)

---

## Part 2: Text Transformation with sed

### Task 2: Configuration Management

**1. Create dev configuration:**
```bash
# Commands:
(base) ericborba@Erics-Air lab12 % sed -e 's/production/dev/' -e 's/8080/3000/' ~/cloud-labs/config.txt | head -3
*could be sed -i.bak if the goal is changing the file
# Verification (first 3 lines of new config):
server_name=dev-web-01
port=3000
max_connections=100
```

**2. Enable SSL:**
```bash
# Command:
sed -e 's/enable_ssl=false/enable_ssl=true/' ~/cloud-labs/config.txt
*could be sed -i.bak if the goal is changing the file
# Result:
server_name=production-web-01
port=8080
max_connections=100
timeout=30
enable_ssl=true
log_level=INFO
backup_enabled=true
backup_path=/var/backups
```

**3. Change log level to ERROR:**
```bash
# Command:
sed -e 's/log_level=INFO/log_level=ERROR/' ~/cloud-labs/config.txt

*could be sed -i.bak if the goal is changing the file
# Result:
server_name=production-web-01
port=8080
max_connections=100
timeout=30
enable_ssl=false
log_level=ERROR
backup_enabled=true
backup_path=/var/backups

```

**Screenshot 2: sed transformations**
![sed results](screenshots/02-sed-config.png)

---

## Part 3: Field Extraction with cut

### Task 3: Instance Data Processing

**1. Extract running instances (ID and type):**
```bash
# Command:
cut -d',' -f1,2 ~/cloud-labs/instances.csv
# Result:
instance_id,instance_type
i-0a1b2c3d4e5,t2.micro
i-1b2c3d4e5f6,t3.small
i-2c3d4e5f6g7,t3.medium
i-3d4e5f6g7h8,m5.large
i-4e5f6g7h8i9,t2.micro
i-5f6g7h8i9j0,t3.xlarge
```

**2. Calculate total hourly cost of running instances:**
```bash
# Command: 
awk -F',' '$4 == "running" {sum += $5} END {print "Total hourly cost: $" sum}' ~/cloud-labs/instances.csv

# Result: $0.1608/hour
```

**Screenshot 3: cut operations**
![cut results](screenshots/03-cut-extraction.png)

---

## Part 4: JSON Processing with jq

### Task 4: AWS Instance JSON Analysis

**1. List all instance IDs and names:**
```bash
# Command:
(base) ericborba@Erics-Air lab12 % jq '.Reservations[].Instances[] | {id: .InstanceId, name: (.Tags[] | select(.Key == "Name") | .Value)}' ~/cloud-labs/ec2-instances.json

# Result:
{
  "id": "i-0a1b2c3d4e5",
  "name": "web-server-01"
}
{
  "id": "i-1b2c3d4e5f6",
  "name": "app-server-01"
}
{
  "id": "i-2c3d4e5f6g7",
  "name": "db-server-01"
}

```

**2. Find all running instances:**
```bash
# Command:
(base) ericborba@Erics-Air lab12 % jq '.Reservations[].Instances[] | select(.State.Name == "running") | .InstanceId' ~/cloud-labs/ec2-instances.json
# Result:
"i-0a1b2c3d4e5"
"i-2c3d4e5f6g7"
```

**3. Count instances per environment:**
```bash
# Command:
(base) ericborba@Erics-Air lab12 % jq '[.Reservations[].Instances[] | (.Tags[] | select(.Key == "Environment") | .Value)] | group_by(.) | map({environment: .[0], count: length})' ~/cloud-labs/ec2-instances.json
# Result:
Production: 2
Staging: 1
```

**4. Production instance IDs only:**
```bash
# Command:
(base) ericborba@Erics-Air lab12 % jq '.Reservations[].Instances[] | select(.Tags[] | select(.Key == "Environment" and .Value == "production")) | .InstanceId' ~/cloud-labs/ec2-instances.json
# Result:
"i-0a1b2c3d4e5"
"i-2c3d4e5f6g7"
```

**Screenshot 4: jq JSON processing**
![jq results](screenshots/04-jq-processing.png)

---

## Part 5: EC2 Status Check Script

### Task 5: Script Enhancement

**Enhanced script location:** 

INSTANCES_FILE="${1:-$HOME/cloud-labs/ec2-instances.json}"

if [ ! -s "$INSTANCES_FILE" ]; then
    echo -e "${RED}Error: File is empty: $INSTANCES_FILE${NC}"
    exit 1
fi


if [ -f "$HOME/cloud-labs/instances.csv" ]; then
    echo "Cost Summary:"
    echo "------------------"
    awk -F',' '$4 == "running" {sum += $5} END {print "  Total hourly cost: $" sum}' "$HOME/cloud-labs/instances.csv"
    echo ""
fi
**New features added:**
- [x] Command-line argument for filename
- [x] Error handling for empty file
- [x] Cost summary calculation

**Script execution output:**
```
(base) ericborba@Erics-Air lab12 % ~/cloud-labs/scripts/check-instances.sh
=========================================
 EC2 Instance Status Report
=========================================

Total Instances: 3
Running: 2
Stopped: 1

Running Instances:
------------------
  • i-0a1b2c3d4e5 - t2.micro - web-server-01
  • i-2c3d4e5f6g7 - t3.medium - db-server-01

Stopped Instances:
------------------
  • i-1b2c3d4e5f6 - t3.small - app-server-01

=========================================
 Report Generated: Thu Apr 23 16:50:49 CEST 2026
```

**Screenshot 5: Enhanced EC2 status script**
![EC2 script](screenshots/05-ec2-status-script.png)

---

## Part 6: Log Rotation Script

### Task 6: Log Rotation Enhancements

**Modified script location:** 

DAYS_TO_KEEP="${1:-7}"


echo ""
echo "Sending notification..."
echo -e "To: admin@company.com\nSubject: Log Rotation Complete\nBody: Log rotation finished at $(date). Files archived to $ARCHIVE_DIR."
echo "Notification sent."

REPORT="$HOME/cloud-labs/logs/rotation-report-$(date +"%Y%m%d").txt"
echo "=========================================" > "$REPORT"
echo " Log Rotation Report - $(date)" >> "$REPORT"
echo "=========================================" >> "$REPORT"
echo "Days kept: $DAYS_TO_KEEP" >> "$REPORT"
echo "Archive directory: $ARCHIVE_DIR" >> "$REPORT"
echo "Archived files:" >> "$REPORT"
ls -lh "$ARCHIVE_DIR" >> "$REPORT"
echo ""
echo "Report saved to: $REPORT"

**Enhancements made:**
- [x] Days to keep as argument
- [x] Email notification simulation
- [x] Rotation summary report

**Script execution:**
```bash
# Command:
(base) ericborba@Erics-Air lab12 % ~/cloud-labs/scripts/rotate-logs.sh  
# Output:
Starting log rotation...
Log directory: /Users/ericborba/cloud-labs/logs
Archive directory: /Users/ericborba/cloud-labs/logs/archive
Keeping logs newer than 7 days


Log rotation complete.

Archived logs:
total 0

```

**Screenshot 6: Log rotation script output**
![Log rotation](screenshots/06-log-rotation.png)

---

## Part 7: CloudWatch Logs Analysis

### Task 7: Analysis Script

**Script name:** analyze-cloudwatch.sh

**Script content:**
```bash
cat > ~/cloud-labs/scripts/analyze-cloudwatch.sh << 'EOF'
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
EOF

chmod +x ~/cloud-labs/scripts/analyze-cloudwatch.sh

```

**Execution results:**

**1. Log entries by level:**
```
Log Entries by Level:
---------------------
  10 INFO
   3 DEBUG
   2 ERROR
   1 WARN
```

**2. Slow requests (>100ms):**
```
Slow Requests (>100ms):
---------------------
2026-01-14T08:00:00.145Z DEBUG [Database] Query executed in 15ms
2026-01-14T08:00:10.489Z DEBUG [Database] Query executed in 28ms
2026-01-14T08:00:15.678Z ERROR [Database] Connection timeout after 5000ms
2026-01-14T08:00:15.682Z INFO [RequestHandler] Response sent: 500 Internal Server Error (5004ms)
2026-01-14T08:00:30.923Z DEBUG [Database] Query executed in 31ms
```

**3. All errors with timestamps:**
```
Errors with Timestamps:
---------------------
2026-01-14T08:00:15.678Z 2026-01-14T08:00:15.678Z ERROR [Database]
2026-01-14T08:00:15.680Z 2026-01-14T08:00:15.680Z ERROR [RequestHandler]
```

**4. Summary report:**
```
Summary report saved to: /Users/ericborba/cloud-labs/logs/cloudwatch-report-20260423.txt

```

**Screenshot 7: CloudWatch analysis script**
![CloudWatch analysis](screenshots/07-cloudwatch-analysis.png)

---

## Part 8: Cost Analysis Script

### Task 8: Cost Reporting

**Script name:** cost-report.sh

**1. Total cost by service:**
```
Service          Total Cost
_______________________________
EC2              $385.75
S3               $138.6
RDS              $269.25
Lambda           $27.8
CloudFront       $22.4
```

**2. Cost trend:**
```
Daily Cost Trend:
-----------------
2026-01-01 $260.55
2026-01-02 $281.6
2026-01-03 $301.65
```

**3. Services exceeding threshold (>$100):**
```
Cost Alerts (threshold: $100):
----------------------------------------
ALERT: EC2 total cost $385.75 exceeds threshold
ALERT: RDS total cost $269.25 exceeds threshold
ALERT: S3 total cost $138.6 exceeds threshold
```

**4. Recommendations:**
```
- Enable S3 Intelligent Tiering to optimize storage costs
- Consider Reserved Instances for EC2 to reduce costs
- Review RDS instance size, consider Aurora Serverless
```

**Screenshot 8: Cost analysis report**
![Cost report](screenshots/08-cost-report.png)

---

## Part 9: Deployment Pipeline Script

### Task 9: Deployment Script Enhancements

**Enhanced script location:** ~/cloud-labs/scripts/deploy.sh

**New features:**
- [x] Rollback capability
- [x] Notifications (simulated)
- [x] Post-deployment smoke tests
- [x] Production approval workflow

**Test deployment output:**
```bash
# Command:
~/cloud-labs/scripts/deploy.sh staging v1.2.3 --rollback

~/cloud-labs/scripts/deploy.sh staging v1.2.3

~/cloud-labs/scripts/deploy.sh dev v1.2.3

~/cloud-labs/scripts/deploy.sh production v1.2.3

# Output (first 10 lines):
[2026-04-23 17:20:51] =========================================
[2026-04-23 17:20:51]  Deployment Started
[2026-04-23 17:20:52] =========================================
[2026-04-23 17:20:52] Environment : staging
[2026-04-23 17:20:52] Version     : v1.2.3
[2026-04-23 17:20:52] 
[2026-04-23 17:20:52] 
[2026-04-23 17:20:52] Sending notifications...
---------- SLACK NOTIFICATION ----------
Channel: #deployments
Message: [STARTED] Deployment of v1.2.3 to staging at Thu Apr 23 17:20:52 CEST 2026
```

**Rollback test:**
```bash
# Command:
~/cloud-labs/scripts/deploy.sh staging v1.2.3 --rollback
# Output:
[2026-04-23 17:22:30] =========================================
[2026-04-23 17:22:30]  Initiating Rollback for staging
[2026-04-23 17:22:30] =========================================
[2026-04-23 17:22:30] Rolling back to version: v1.2.3
[2026-04-23 17:22:31] Rollback completed successfully for staging -> v1.2.3
[2026-04-23 17:22:31] 
[2026-04-23 17:22:31] Sending notifications...
---------- SLACK NOTIFICATION ----------
Channel: #deployments
Message: [ROLLBACK COMPLETE] Deployment of v1.2.3 to staging at Thu Apr 23 17:22:31 CEST 2026
----------------------------------------
---------- EMAIL NOTIFICATION ----------
To: devops@company.com
Subject: Deployment ROLLBACK COMPLETE - staging v1.2.3
Body: The deployment of v1.2.3 to staging has ROLLBACK COMPLETE at Thu Apr 23 17:22:31 CEST 2026.
----------------------------------------
[2026-04-23 17:22:31] Notifications sent.

```

**Screenshot 9: Deployment script execution**
![Deployment](screenshots/09-deployment-script.png)

---

## Code Repository

**All scripts location:** /scripts

**Script inventory:**
1. scripts/analyze-cloudwatch.sh
2. scripts/cost-report.sh
3. scripts/rotate-logs.sh
4. scripts/check-instances.sh
5. scripts/deploy.sh

---

## Reflection Questions

### 1. When would you use awk vs sed vs cut for text processing?

**Your answer:**
```
- Use awk for logic, conditions, and field based processing with calculations
- Use sed for simple text substitutions and transformations in files
- Use cut for quick extraction of specific fields from structured text like CSV
```

### 2. Why is jq essential for cloud engineering with AWS CLI?

**Your answer:**
```
It lets you parse and transform AWS CLI JSON output cleanly, pulling only what you need without messy scripting. It is extremely powerful for querying, filtering, and reshaping data, almost like using SQL on JSON responses.
```

### 3. What are the benefits of shell scripts over manual commands?

**Your answer:**
```
They let you automate many operations at once in a repeatable, scheduled, and consistent way.
This saves time, reduces human error, and makes complex workflows easy to run with a single command.
```

### 4. How does log rotation prevent disk space issues?

**Your answer:**
```
It limits log file size by rotating, compressing, or deleting old logs before they grow too large.
This keeps disk usage under control and prevents systems from running out of space.
```

### 5. Describe a real deployment pipeline you'd build for a cloud application.

**Your answer:**
```
I would build a CI CD pipeline that tests code, versions models, and deploys both app and AI agents with automated validation. It would include model version control, monitoring, and rollback so updates stay reliable and traceable
```

---

## Advanced Challenges Completed

- [ ] Created multi-stage deployment pipeline
- [ ] Implemented automated rollback
- [ ] Added comprehensive error handling
- [ ] Built monitoring dashboard script
- [ ] Integrated with cloud APIs

**Notes on advanced work:**
```
_____________________________________________________________
_____________________________________________________________
_____________________________________________________________
```

---

## Script Quality Assessment

**For each major script, evaluate:**

| Script | Functionality | Error Handling | Documentation | Code Quality |
|--------|--------------|----------------|---------------|--------------|
| EC2 Status Check | ___/5 | ___/5 | ___/5 | ___/5 |
| Log Rotation | ___/5 | ___/5 | ___/5 | ___/5 |
| CloudWatch Analyzer | ___/5 | ___/5 | ___/5 | ___/5 |
| Cost Report | ___/5 | ___/5 | ___/5 | ___/5 |
| Deployment Pipeline | ___/5 | ___/5 | ___/5 | ___/5 |

---

## Troubleshooting Log

**Issues encountered:**

| Issue | Script/Tool | Solution | Time |
|-------|------------|----------|------|
|       |            |          |      |
|       |            |          |      |
|       |            |          |      |

---

## Self-Assessment

**Rate your mastery (1-5):**

| Skill | Before Lab | After Lab | Growth |
|-------|-----------|-----------|--------|
| awk text processing | 1/5 | 3/5 | +___ |
| sed transformations | 1/5 | 3/5 | +___ |
| jq JSON processing | 1/5 | 3/5 | +___ |
| Shell scripting | 1/5 | 3/5 | +___ |
| Log analysis | 1/5 | 4/5 | +___ |
| Automation mindset | 2/5 | 4/5 | +___ |
| Cloud operations | 2/5 | 4/5 | +___ |

---

## Real-World Applications

**How will you apply these skills in your cloud engineering work?**

1. I will apply log analysis and monitoring skills to improve reliability of AI systems
2. I will automate data pipelines and cloud operations using shell scripts and tools like awk, sed, and jq, building on my experience creating AI driven ETL workflows at AutoCycle.
3. I will optimize cloud costs and infrastructure using scripting and analysis
4. I will integrate automation and observability into AI platforms, making systems more robust, reproducible, and easier to maintain in real world environments.

---

## Instructor Verification

**Instructor Name:** ___________________________

**Date Reviewed:** ___________________________

**All scripts tested:** ☐ Yes ☐ No

**Code quality:** ☐ Excellent ☐ Good ☐ Needs Improvement

**Comments:**
```
_____________________________________________________________
_____________________________________________________________
_____________________________________________________________
```

**Grade/Status:** ___________________________

---

**Lab Status:** ☐ Complete ☐ Needs Revision

**Total Time Spent:** ________ minutes

**Submission Date:** ___________________________
