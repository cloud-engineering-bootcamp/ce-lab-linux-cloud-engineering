# Lab Solution: Linux for Cloud Engineering

**Student Name:** Faramarz Karamizadeh  
**Date:** 12.07.2026  
**Lab Completion Time:** ___________ minutes

---

## Part 1: Advanced Text Processing with awk

### Task 1: Server Log Analysis

**1. Extract unique IP addresses:**
```bash
# Command:
cd cloud-labs/logs
awk '{print $1}' server-access.log | sort| uniq 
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
awk '{count[$1]++} END {for (ip in count) print ip, count[ip]}' server-access.log
# Result (top 3):
192.168.1.100 3
192.168.1.101 2
192.168.1.102 2
192.168.1.103 1
192.168.1.104 1
192.168.1.105 1
```

**3. Calculate average response size:**
```bash
# Command:
awk '{sum += $9; count++} END {print "Average response size:", sum/count}' server-access.log
# Result:
Average response size: 1150.1
```

**4. List all 4xx and 5xx errors:**
```bash
# Command:
awk '$9 >= 400 {print $1, $7, $9}' server-access.log
# Result:
192.168.1.100 HTTP/1.1" 1234
192.168.1.101 HTTP/1.1" 567
192.168.1.100 HTTP/1.1" 2345
192.168.1.101 HTTP/1.1" 1567
192.168.1.104 HTTP/1.1" 4532
192.168.1.100 HTTP/1.1" 987
```

**Screenshot 1: awk analysis results**
![awk results](screenshots/01-awk-analysis.png)

---

## Part 2: Text Transformation with sed

### Task 2: Configuration Management

**1. Create dev configuration:**
```bash
# Commands:
cat > ~/cloud-labs/config.txt << 'EOF'
server_name=production-web-01
port=8080
max_connections=100
timeout=30
enable_ssl=false
log_level=INFO
backup_enabled=true
backup_path=/var/backups
EOF

# Verification (first 3 lines of new config):
server_name=production-web-01
port=8080
max_connections=100
```

**2. Enable SSL:**
```bash
# Command:
sed -i 's/enable_ssl=false/enable_ssl=true/' config-dev.txt
# Result:
server_name=dev-web-01
port=3000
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
sed -i 's/INFO/ERROR/' config-dev.txt
# Result:
server_name=dev-web-01
port=3000
max_connections=100
timeout=30
enable_ssl=true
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
tail -n +2 ~/cloud-labs/instances.csv | grep -i "running" | cut -d',' -f1-2
# Result:
i-0a1b2c3d4e5,t2.micro
i-2c3d4e5f6g7,t3.medium
i-3d4e5f6g7h8,m5.large
i-4e5f6g7h8i9,t2.micro
```

**2. Calculate total hourly cost of running instances:**
```bash
# Command:
tail -n +2 ~/cloud-labs/instances.csv | grep -i "running" | cut -d',' -f5 | awk '{sum += $1} END {print "Total Hourly Cost: $" sum}'
# Result: $0.1608 /hour
```

**Screenshot 3: cut operations**
![cut results](screenshots/03-cut-extraction.png)

---

## Part 4: JSON Processing with jq

### Task 4: AWS Instance JSON Analysis

**1. List all instance IDs and names:**
```bash
# Command:
jq '.Reservations[].Instances[] | "\(.InstanceId) - \((.Tags[] | select(.Key=="Name") | .Value))"' ~/cloud-labs/ec2-instances.json
# Result:
"i-0a1b2c3d4e5 - web-server-01"
"i-1b2c3d4e5f6 - app-server-01"
"i-2c3d4e5f6g7 - db-server-01"
```

**2. Find all running instances:**
```bash
# Command:
jq '.Reservations[].Instances[] | select(.State.Name == "running") | "\(.InstanceId) - \((.Tags[] | select(.Key=="Name") | .Value))"' ~/cloud-labs/ec2-instances.json
# Result:
"i-0a1b2c3d4e5 - web-server-01"
"i-2c3d4e5f6g7 - db-server-01"
```

**3. Count instances per environment:**
```bash
# Command:
jq '.Reservations[].Instances[].Tags[] | select(.Key=="Environment") | .Value' ~/cloud-labs/ec2-instances.json | sort | uniq -c
# Result:
Production: 2
Staging: 1
```

**4. Production instance IDs only:**
```bash
# Command:
jq '.Reservations[].Instances[] | select(.Tags[] | select(.Key=="Environment" and .Value=="production")) | .InstanceId' ~/cloud-labs/ec2-instances.json
# Result:
"i-0a1b2c3d4e5"
"i-2c3d4e5f6g7"
```

**Screenshot 4: jq JSON processing**
![jq results](screenshots/04-jq-processing.png)

---

## Part 5: EC2 Status Check Script

### Task 5: Script Enhancement

**Enhanced script location:** ~/cloud-labs/scripts/check-instances-v2.sh

**New features added:**
- [❎ ] Command-line argument for filename
- [❎ ] Error handling for empty file
- [❎ ] Cost summary calculation

**Script execution output:**
```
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
 Report Generated: Sun Jul 12 10:21:15 UTC 2026
=========================================
```

**Screenshot 5: Enhanced EC2 status script**
![EC2 script](screenshots/05-ec2-status-script.png)

---

## Part 6: Log Rotation Script

### Task 6: Log Rotation Enhancements

**Modified script location:** ~/cloud-labs/scripts/rotate-logs-v2.sh

**Enhancements made:**
- [❎ ] Days to keep as argument
- [❎ ] Email notification simulation
- [❎ ] Rotation summary report

**Script execution:**
```bash
# Command:
~/cloud-labs/scripts/rotate-logs-v2.sh
# Output:
=========================================
 Starting Log Rotation
=========================================
Log directory: /home/ubuntu/cloud-labs/logs
Archive directory: /home/ubuntu/cloud-labs/logs/archive
Keeping logs newer than 7 days
-----------------------------------------

=========================================
 LOG ROTATION SUMMARY REPORT
=========================================
Date: Sun Jul 12 10:32:17 UTC 2026
Target Directory: /home/ubuntu/cloud-labs/logs
Days Threshold: 7 days

Successfully Archived: 0 file(s)
Failed Actions:        0 file(s)
Total Space Cleared:   0 Bytes
=========================================

Sending email notification to admin...
-----------------------------------------
To: admin@cloud-labs.local
Subject: [Alert] Log Rotation Report - 2026-07-12
Body:

=========================================
 LOG ROTATION SUMMARY REPORT
=========================================
Date: Sun Jul 12 10:32:17 UTC 2026
Target Directory: /home/ubuntu/cloud-labs/logs
Days Threshold: 7 days

Successfully Archived: 0 file(s)
Failed Actions:        0 file(s)
Total Space Cleared:   0 Bytes
=========================================
-----------------------------------------
✓ Email simulation complete.

Log rotation complete.
```

**Screenshot 6: Log rotation script output**
![Log rotation](screenshots/06-log-rotation.png)

---

## Part 7: CloudWatch Logs Analysis

### Task 7: Analysis Script

**Script name:** ~/cloud-labs/scripts/analyze-cloudwatch.sh
**Script content:**
```bash

#!/bin/bash
# CloudWatch Log Analyzer
# Author: Cloud Engineering Bootcamp
# Date: 2026-07-12

set -e  # Exit on error

LOG_FILE="$HOME/cloud-labs/logs/cloudwatch-app.log"
# 2. Threshold for slow requests in milliseconds (Default: 100ms)
SLOW_THRESHOLD="${1:-100}"

# Check if file exists
if [ ! -f "$LOG_FILE" ]; then
    echo "Error: Log file not found at $LOG_FILE"
    exit 1
fi

echo "========================================="
echo "  CLOUDWATCH LOG ANALYSIS REPORT"
echo "========================================="
echo "Log File: $LOG_FILE"
echo "Slow Request Threshold: ${SLOW_THRESHOLD}ms"
echo "-----------------------------------------"

# 1. Counts log entries by level
echo "Log Level Distribution:"
echo "-----------------------"
awk '{print $2}' "$LOG_FILE" | sort | uniq -c | awk '{printf "  • %-5s : %s lines\n", $2, $1}'
echo ""

# 2. Finds requests slower than threshold
echo "Slow Requests (> ${SLOW_THRESHOLD}ms):"
echo "-----------------------------------------"
# Matches lines containing "Response sent", extracts the ms value using sed, and compares it
SLOW_COUNT=0
awk '/Response sent:/ {print $0}' "$LOG_FILE" | while read -r line; do
    # Extract the response time inside parentheses (e.g., "5004ms" -> "5004")
    ms_value=$(echo "$line" | grep -oP '\(\d+ms\)' | tr -d '(ms)')
    
    if [ -n "$ms_value" ] && [ "$ms_value" -gt "$SLOW_THRESHOLD" ]; then
        timestamp=$(echo "$line" | awk '{print $1}')
        endpoint=$(echo "$line" | grep -oP '(GET|POST|PUT|DELETE) [^ ]+') || endpoint="Unknown Endpoint"
        echo -e "  ⚠️  [${timestamp}] ${endpoint} took ${ms_value}ms"
        SLOW_COUNT=$((SLOW_COUNT + 1))
    fi
done
echo ""

# 3. Lists all errors with timestamps
echo "Error Log Entries:"
echo "------------------"
ERROR_COUNT=0
while read -r line; do
    timestamp=$(echo "$line" | awk '{print $1}')
    component=$(echo "$line" | awk '{print $3}')
    message=$(echo "$line" | cut -d']' -f2-)
    echo "  ❌ [${timestamp}] ${component}:${message}"
    ERROR_COUNT=$((ERROR_COUNT + 1))
done < <(grep "ERROR" "$LOG_FILE")

if [ "$ERROR_COUNT" -eq 0 ]; then
    echo "  ✓ No errors found."
fi
echo ""

# 4. Generates a summary report
TOTAL_ENTRIES=$(wc -l < "$LOG_FILE" | tr -d ' ')
echo "========================================="
echo "             SUMMARY METRICS"
echo "========================================="
echo "Total Log Lines Processed : $TOTAL_ENTRIES"
echo "Total Errors Detected     : $ERROR_COUNT"
echo "Total Slow Requests       : $(grep -c "⚠️" <<< $(awk '/Response sent:/ {print $0}' "$LOG_FILE" | while read -r l; do m=$(echo "$l" | grep -oP '\(\d+ms\)' | tr -d '(ms)'); [ -n "$m" ] && [ "$m" -gt "$SLOW_THRESHOLD" ] && echo "⚠️"; done) || echo 0)"
echo "Analysis Completed At     : $(date)"
echo "========================================="
EOF








```

**Execution results:**

**1. Log entries by level:**
```
-----------------------------------------
Log Level Distribution:
-----------------------
  • DEBUG : 3 lines
  • ERROR : 2 lines
  • INFO  : 10 lines
  • WARN  : 1 lines
```

**2. Slow requests (>100ms):**
```
Slow Requests (> 100ms):
-----------------------------------------
  ⚠️  [2026-01-14T08:00:15.682Z] Unknown Endpoint took 5004ms

```

**3. All errors with timestamps:**
```
Error Log Entries:
------------------
  ❌ [2026-01-14T08:00:15.678Z] [Database]: Connection timeout after 5000ms
  ❌ [2026-01-14T08:00:15.680Z] [RequestHandler]: Request failed: Database unavailable

```

**4. Summary report:**
```
=========================================
             SUMMARY METRICS
=========================================
Total Log Lines Processed : 16
Total Errors Detected     : 2
Total Slow Requests       : 1
Analysis Completed At     : Sun Jul 12 10:41:10 UTC 2026
=========================================
```

**Screenshot 7: CloudWatch analysis script**
![CloudWatch analysis](screenshots/07-cloudwatch-analysis.png)

---

## Part 8: Cost Analysis Script

### Task 8: Cost Reporting

**Script name:** ~/cloud-labs/scripts/cost-report.sh

**1. Total cost by service:**
```
Service          Total Cost
_______________________________
EC2              $385.75
S3               $138.60
RDS              $269.25
Lambda           $27.80
CloudFront       $22.40
```

**2. Cost trend:**
```
Date         | Service      | Cost       | Status/Alert
  -------------------------------------------------------
  2026-01-01   | EC2          | $125.50    | ⚠️  EXCEEDS BUDGET
  2026-01-01   | RDS          | $89.75     | OK        
  2026-01-01   | S3           | $45.30     | OK        
  2026-01-02   | EC2          | $132.25    | ⚠️  EXCEEDS BUDGET
  2026-01-02   | Lambda       | $12.50     | OK        
  2026-01-02   | RDS          | $89.75     | OK        
  2026-01-02   | S3           | $47.10     | OK        
  2026-01-03   | CloudFront   | $22.40     | OK        
  2026-01-03   | EC2          | $128.00    | ⚠️  EXCEEDS BUDGET
  2026-01-03   | Lambda       | $15.30     | OK        
  2026-01-03   | RDS          | $89.75     | OK        
  2026-01-03   | S3           | $46.20     | OK            

```

**3. Services exceeding threshold (>$100):**
```
  2026-01-01   | EC2          | $125.50    | ⚠️  EXCEEDS BUDGET
  2026-01-02   | EC2          | $132.25    | ⚠️  EXCEEDS BUDGET
  2026-01-03   | EC2          | $128.00    | ⚠️  EXCEEDS BUDGET   
```

**4. Recommendations:**
```
Automated Analysis:
  • Budget Violations: Found 3 instance(s) where costs crossed $100.
  • Top Spender      : Big ticket items are driven by the 'EC2' service.

 Actionable Cost-Saving Recommendations:
  1. [EC2 Optimization]: Your highest cost is EC2. Review 'Compute Optimizer' to right-size
     underutilized instances, and consider AWS Savings Plans or Reserved Instances (RIs).
  2. [RDS Cost Control]: RDS costs are flat daily ($89.75). Check if these are Multi-AZ
     production databases or Dev/Test environments that can be stopped outside working hours.
  3. [S3 Lifecycle Policies]: S3 costs are growing slightly daily. Enable S3 Lifecycle rules
     to automatically transition old assets to Intelligent-Tiering or Glacier Flexible Retrieval.
  4. [Serverless Tuning]: Lambda functions are active. Optimize memory allocations using
     AWS Lambda Power Tuning to minimize execution duration (GB-seconds) and lower costs.
```

**Screenshot 8: Cost analysis report**
![Cost report](screenshots/08-cost-report.png)

---

## Part 9: Deployment Pipeline Script

### Task 9: Deployment Script Enhancements

**Enhanced script location:** ~/cloud-labs/scripts/deploy-v2.sh
**New features:**
- [❎ ] Rollback capability
- [❎ ] Notifications (simulated)
- [❎ ] Post-deployment smoke tests
- [❎ ] Production approval workflow

**Test deployment output:**
```bash
# Command:
cd ~cloud-labs/scripts/
./deploy-v2.sh staging v1.2.3

# Output (first 10 lines):
[2026-07-12 11:57:23] =========================================
[2026-07-12 11:57:23]  Deployment Started
[2026-07-12 11:57:23] =========================================
[2026-07-12 11:57:23] Environment: staging
[2026-07-12 11:57:23] Version: v1.2.3
[2026-07-12 11:57:23] 
[2026-07-12 11:57:23] Running pre-deployment checks...
[2026-07-12 11:57:23] Available disk space: 3.9G
[2026-07-12 11:57:23] Application is not running
[2026-07-12 11:57:23] Pre-deployment checks passed
[2026-07-12 11:57:23] Creating backup for staging environment...
[2026-07-12 11:57:23] Backup created at: /home/ubuntu/cloud-labs/backups/staging-20260712-115723
[2026-07-12 11:57:23] Deploying version v1.2.3 to staging...
[2026-07-12 11:57:23]   • Pulling code from repository...
[2026-07-12 11:57:24]   • Installing dependencies...
[2026-07-12 11:57:25]   • Running database migrations...
[2026-07-12 11:57:26]   • Restarting application...
```

**Rollback test:**
```bash
# Command:
~/cloud-labs/scripts/deploy.sh dev fail
# Output:
[2026-07-12 11:59:33] =========================================
[2026-07-12 11:59:34]  Deployment Started
[2026-07-12 11:59:34] =========================================
[2026-07-12 11:59:34] Environment: dev
[2026-07-12 11:59:34] Version: fail
[2026-07-12 11:59:34] 
[2026-07-12 11:59:34] Running pre-deployment checks...
[2026-07-12 11:59:34] Available disk space: 3.9G
[2026-07-12 11:59:34] Application is not running
[2026-07-12 11:59:34] Pre-deployment checks passed
[2026-07-12 11:59:34] Creating backup for dev environment...
[2026-07-12 11:59:34] Backup created at: /home/ubuntu/cloud-labs/backups/dev-20260712-115934
[2026-07-12 11:59:34] Deploying version fail to dev...
[2026-07-12 11:59:34]   • Pulling code from repository...
[2026-07-12 11:59:35]   • Installing dependencies...
[2026-07-12 11:59:36]   • Running database migrations...
[2026-07-12 11:59:37]   • Restarting application...
[2026-07-12 11:59:38] Deployment completed successfully
[2026-07-12 11:59:38] Running health check...
[2026-07-12 11:59:40] Health check passed ✓
[2026-07-12 11:59:40] 
[2026-07-12 11:59:40] =========================================
[2026-07-12 11:59:40]  Deployment Successful!
[2026-07-12 11:59:40] =========================================
```

**Screenshot 9: Deployment script execution**
![Deployment](screenshots/09-deployment-script.png)

---

## Code Repository

**All scripts location:** /home/ubuntu/cloud-labs/scripts

**Script inventory:**
1. rotate-logs.sh
2. analyze-cloudwatch.sh
3. deploy.sh
4. cost-report.sh
5. check-instances.sh

---

## Reflection Questions

### 1. When would you use awk vs sed vs cut for text processing?

**Your answer:**
```
I use cut for simple column splitting on clean delimiters like commas or colons. I choose sed for finding, replacing, or deleting specific text patterns line by line. I rely on awk for advanced data processing, calculations, and handling irregular whitespace gaps perfectly.
```

### 2. Why is jq essential for cloud engineering with AWS CLI?

**Your answer:**
```
I use **`jq`** because the AWS CLI returns massive, nested JSON payloads by default. Without it, filtering out noisy data is incredibly tedious; `jq` allows me to slice through that JSON in a single line to extract exactly what I need.

Furthermore, I rely on it to seamlessly pass data between automation steps—like extracting a specific `InstanceId` from a spin-up command and immediately feeding it into a tagging or deployment script.
```

### 3. What are the benefits of shell scripts over manual commands?

**Your answer:**
```
I rely on shell scripts over manual commands for four critical reasons:

* **Consistency & Safety:** Scripts eliminate human typos and ensure complex sequences (like deployments) execute exactly the same way every time, failing safely if an error occurs.
* **Automation & Time-Saving:** I can pack hours of manual, repetitive work into a single command that runs in seconds or triggers automatically via cron jobs and CI/CD pipelines.
* **Documentation as Code:** A script doubles as living documentation; anyone on my team can read it to understand the exact infrastructure steps required without guessing.
* **Auditing:** Scripts seamlessly pipe their entire execution history into centralized log files, making it easy to track down exactly what happened if something goes wrong.
```

### 4. How does log rotation prevent disk space issues?

**Your answer:**
```
I use log rotation to prevent active applications from quietly eating up the server's entire storage. Without it, a single log file will grow indefinitely until the disk hits 100% capacity, crashing the system.

Here is how I use log rotation to keep disk space under control:

Size & Time Triggers: I configure rotation to automatically cut off a log file once it hits a specific size limit (e.g., 50MB) or a time interval (e.g., daily or weekly).

Compression: I have the tool instantly compress older, rotated logs into .gz files, which typically reduces their size by 80% to 90% and saves massive amounts of space.

Retention Limits: I set a strict retention count (e.g., "keep only the last 7 files"). Once a new log is created, the oldest one is automatically deleted, keeping total log storage completely predictable.

Zero Downtime: It handles creating a fresh, empty log file and signals the application to write to the new file without requiring me to restart the service.
```

### 5. Describe a real deployment pipeline you'd build for a cloud application.

**Your answer:**
```
In a real-world enterprise setup—especially for a high-availability microservice—I avoid single-server Bash scripts and build a fully automated, multi-stage GitOps pipeline using GitHub Actions, AWS (EKS/ECS), and ArgoCD.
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
| awk text processing | 0/5 | 4/5 | +4 |
| sed transformations | 0/5 | 4/5 | +4 |
| jq JSON processing | 0/5 | 4/5 | +4 |
| Shell scripting | 2/5 | 4/5 | +2 |
| Log analysis | 1/5 |4/5 | +3 |
| Automation mindset | 2/5 | 5/5 | +3 |
| Cloud operations | 0/5 | 4/5 | +4 |

---

## Real-World Applications

**How will you apply these skills in your cloud engineering work?**

1. Automating CI/CD Pipelines
2. Implementing Self-Healing & Automated Rollbacks
3. Gating Deployments with Smoke Tests
4. Accelerating Troubleshooting & Log Parsing
5. Optimizing Storage & Infrastructure Stability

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
