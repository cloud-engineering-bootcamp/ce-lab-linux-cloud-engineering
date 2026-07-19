# Lab Solution: Linux for Cloud Engineering

**Student Name:** Julio Cesar Aldana Almanza  
**Date:** 07/19/2026  
**Lab Completion Time:** 90 minutes

---

## Part 1: Advanced Text Processing with awk

### Task 1: Server Log Analysis

**1. Extract unique IP addresses:**
```bash
# Command:
awk '{print $1}' ~/cloud-labs/logs/server-access.log | sort | uniq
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
awk '{print $1}' ~/cloud-labs/logs/server-access.log | sort | uniq -c
# Result (top 3):
	  3 192.168.1.100
      2 192.168.1.101
      2 192.168.1.102
```

**3. Calculate average response size:**
```bash
# Command:
awk '{sum += $9; count++} END {print "Average:", sum/count}' ~/cloud-labs/logs/server-access.log
# Result:
Average: 1150.1
```

**4. List all 4xx and 5xx errors:**
```bash
# Command:
awk '$8 ~ /^4/ || $8 ~ /^5/ {print}' ~/cloud-labs/logs/server-access.log
# Result:
192.168.1.102 - - [14/Jan/2026:08:00:35] "GET /api/products HTTP/1.1" 404 89
192.168.1.103 - - [14/Jan/2026:08:01:23] "POST /api/orders HTTP/1.1" 500 123
192.168.1.102 - - [14/Jan/2026:08:03:12] "DELETE /api/cart/123 HTTP/1.1" 403 45
```

**Screenshot 1: awk analysis results**
![awk results](screenshots/01-awk-analysis.png)

---

## Part 2: Text Transformation with sed

### Task 2: Configuration Management

**1. Create dev configuration:**
```bash
# Commands:
sed 's/production/dev/' ~/cloud-labs/config.txt
sed 's/8080/3000/' ~/cloud-labs/config.txt

# Verification (first 3 lines of new config):
server_name=production-web-01
port=3000
max_connections=100
```

**2. Enable SSL:**
```bash
# Command:
sed '5s/false/true/' ~/cloud-labs/config.txt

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
sed '6s/INFO/ERROR/' ~/cloud-labs/config.txt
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
grep ",running," ~/cloud-labs/instances.csv | cut -d',' -f1,4
# Result:
i-0a1b2c3d4e5,running
i-2c3d4e5f6g7,running
i-3d4e5f6g7h8,running
i-4e5f6g7h8i9,running
```

**2. Calculate total hourly cost of running instances:**
```bash
# Command:
grep ",running," ~/cloud-labs/instances.csv | cut -d',' -f5 | awk '{sum += $1} END {print sum}'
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
jq '.Reservations[].Instances[] | {id: .InstanceId, name:  .Tags[] | select(.Key == "Name") | .Value }' ~/cloud-labs/ec2-instances.json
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
jq '.Reservations[].Instances[] | select(.State.Name == "running") ' ~/cloud-labs/ec2-instances.json | jq '.InstanceId'
# Result:
"i-0a1b2c3d4e5"
"i-2c3d4e5f6g7"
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
jq '.Reservations[].Instances[] | select(.Tags[] | select(.Key == "Environment" and .Value == "production")) | .InstanceId' ~/cloud-labs/ec2-instances.json
# Result:
"i-0a1b2c3d4e5"
"i-2c3d4e5f6g7"
```

**Screenshot 4: jq JSON processing**
![jq results](screenshots/04-jq-processing.png)

---

## Part 5: EC2 Status Check Script

### Task 5: Script Enhancement

**Enhanced script location:** ___________________________

**New features added:**
- [x] Command-line argument for filename
- [x] Error handling for empty file
- [x] Cost summary calculation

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

Cost Summary:
------------------
Cost data not available

=========================================
 Report Generated: Sun Jul 19 14:42:24 CEST 2026
=========================================
```

**Screenshot 5: Enhanced EC2 status script**
![EC2 script](screenshots/05-ec2-status-script.png)

---

## Part 6: Log Rotation Script

### Task 6: Log Rotation Enhancements

**Modified script location:** ~/cloud-labs/scripts/

**Enhancements made:**
- [x] Days to keep as argument
- [x] Email notification simulation
- [x] Rotation summary report

**Script execution:**
```bash
# Command:
 ~/cloud-labs/scripts/rotate-logs.sh 10 jcaldana97@gmail.com

# Output:
Starting log rotation...
Log directory: /root/cloud-labs/logs
Archive directory: /root/cloud-labs/logs/archive
Keeping logs newer than 10 days


Sending e-mail notification to jcaldana97@gmail.com...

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
#!/bin/bash
# CloudWatch Log Analyzer
# Author: Julio Aldana
# Date: 2026-07-19

set -e  # Exit on error

THRESHOLD=100

# File to process
LOG_FILE="$HOME/cloud-labs/logs/cloudwatch-app.log"

echo "========================================="
echo " Log Entries by Level"
echo "========================================="
echo ""
grep -oE '(INFO|DEBUG|WARN|ERROR)' $LOG_FILE | sort | uniq -c
echo ""

echo "========================================="
echo " Requests lower than threshold"
echo "========================================="
echo ""
awk -F'[()]' '$(NF-1) ~ /ms/ && $(NF-1)+0 > $THRESHOLD {print $0}' $LOG_FILE
echo ""

echo "========================================="
echo " ERROR List"
echo "========================================="
echo ""
grep ERROR $LOG_FILE
echo ""

echo "========================================="
echo " Summary Report"
echo "========================================="
echo ""
# Generate summary values
TOTAL_ENTRIES=$(wc -l < "$LOG_FILE")
INFO_COUNT=$(grep -c "INFO" "$LOG_FILE" || true)
DEBUG_COUNT=$(grep -c "DEBUG" "$LOG_FILE" || true)
WARN_COUNT=$(grep -c "WARN" "$LOG_FILE" || true)
ERROR_COUNT=$(grep -c "ERROR" "$LOG_FILE" || true)

SLOW_REQUESTS=$(awk -F'[()]' '$(NF-1) ~ /ms/ && $(NF-1)+0 > $THRESHOLD {count++} END {print count+0}' "$LOG_FILE")

echo "Log File: $LOG_FILE"
echo "Analysis Time: $(date)"
echo ""
echo "Total Log Entries: $TOTAL_ENTRIES"
echo ""
echo "Log Levels:"
echo "  INFO:  $INFO_COUNT"
echo "  DEBUG: $DEBUG_COUNT"
echo "  WARN:  $WARN_COUNT"
echo "  ERROR: $ERROR_COUNT"
echo ""
echo "Slow Requests (> ${THRESHOLD}ms): $SLOW_REQUESTS"
echo ""

if [ "$ERROR_COUNT" -gt 0 ]; then
    echo -e "${RED}Status: Errors detected${NC}"
else
    echo -e "${GREEN}Status: No errors detected${NC}"
fi
EOF



```

**Execution results:**

**1. Log entries by level:**
```
      3 DEBUG
      2 ERROR
     10 INFO
      1 WARN
```

**2. Slow requests (>100ms):**
```
2026-01-14T08:00:00.150Z INFO [RequestHandler] Response sent: 200 OK (27ms)
2026-01-14T08:00:05.270Z INFO [RequestHandler] Response sent: 401 Unauthorized (36ms)
2026-01-14T08:00:10.495Z INFO [RequestHandler] Response sent: 200 OK (39ms)
2026-01-14T08:00:15.682Z INFO [RequestHandler] Response sent: 500 Internal Server Error (5004ms)
2026-01-14T08:00:30.930Z INFO [RequestHandler] Response sent: 200 OK (40ms)
```

**3. All errors with timestamps:**
```
2026-01-14T08:00:15.678Z ERROR [Database] Connection timeout after 5000ms
2026-01-14T08:00:15.680Z ERROR [RequestHandler] Request failed: Database unavailable
```

**4. Summary report:**
```
Log File: /root/cloud-labs/logs/cloudwatch-app.log
Analysis Time: Sun Jul 19 15:20:18 CEST 2026

Total Log Entries: 16

Log Levels:
  INFO:  10
  DEBUG: 3
  WARN:  1
  ERROR: 2

Slow Requests (> 100ms): 5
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
Date         Total Cost     Change
2026-01-01   260.55			NA
2026-01-02   281.6			Lambda services added
2026-01-03   301.65			CloudFront
```

**3. Services exceeding threshold (>$100):**
```
EC2 us-east-1 125.50 2026-01-01
EC2 us-east-1 132.25 2026-01-02
EC2 us-east-1 128.00 2026-01-03
```

**4. Recommendations:**
```
- Review services exceeding $100 and check for cost optimization opportunities.
```

**Screenshot 8: Cost analysis report**
![Cost report](screenshots/08-cost-report.png)

---

## Part 9: Deployment Pipeline Script

### Task 9: Deployment Script Enhancements

**Enhanced script location:** ~/cloud-labs/scripts/

**New features:**
- [ ] Rollback capability
- [ ] Notifications (simulated)
- [ ] Post-deployment smoke tests
- [ ] Production approval workflow

**Test deployment output:**
```bash
# Command:
./deploy.sh staging v1.2.3

# Output (first 10 lines):
_____________________________________________________________
_____________________________________________________________
_____________________________________________________________
_____________________________________________________________
_____________________________________________________________
_____________________________________________________________
_____________________________________________________________
_____________________________________________________________
_____________________________________________________________
_____________________________________________________________
```

**Rollback test:**
```bash
# Command:

# Output:
_____________________________________________________________
_____________________________________________________________
_____________________________________________________________
```

**Screenshot 9: Deployment script execution**
![Deployment](screenshots/09-deployment-script.png)

---

## Code Repository

**All scripts location:** ~/cloud-labs/scripts/

**Script inventory:**
1. analyze-cloudwatch.sh
2. check-instances-sh
3. cost-report.sh
4. rotate-logs.sh
5. deploy.sh

---

## Reflection Questions

### 1. When would you use awk vs sed vs cut for text processing?

**Your answer:**
```
awk is useful for printing certain columns in a log file and filter them depending on their value. 
sed can be useful for temporary modification of files, strongly useful for config files 
cut is a great tool for extracting specific data from a log file. 
```

### 2. Why is jq essential for cloud engineering with AWS CLI?

**Your answer:**
```
It is an amazing tool for json file management, which is one of the most common formats in AWS
```

### 3. What are the benefits of shell scripts over manual commands?

**Your answer:**
```
With shell scripts you can deploy a complete task out of plenty of commands, 
and run the script as much as needed, automating the analysis of scripts, logs, and other files.
```

### 4. How does log rotation prevent disk space issues?

**Your answer:**
```
It archives the old logs so they can be deleted if they become irrelevant, freeing memory of the disk
```

### 5. Describe a real deployment pipeline you'd build for a cloud application.

**Your answer:**
```
Running a web server by starting the instances, run monitoring services and handle the creation of logs. 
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
| EC2 Status Check | 3/5 | 2/5 | 4/5 | 2/5 |
| Log Rotation | 4/5 | 2/5 | 3/5 | 3/5 |
| CloudWatch Analyzer | 5/5 | 5/5 | 5/5 | 2/5 |
| Cost Report | 5/5 | 2/5 | 3/5 | 4/5 |
| Deployment Pipeline | 2/5 | 2/5 | 3/5 | 3/5 |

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
| awk text processing | 1/5 | 4/5 | +3 |
| sed transformations | 1/5 | 3/5 | +2 |
| jq JSON processing | 1/5 | 5/5 | +4 |
| Shell scripting | 1/5 | 4/5 | +3 |
| Log analysis | 1/5 | 3/5 | +2 |
| Automation mindset | 1/5 | 3/5 | +2 |
| Cloud operations | 1/5 | 2/5 | +2 |

---

## Real-World Applications

**How will you apply these skills in your cloud engineering work?**

1. Creation of scripts for log rotation and reports
2. Creation of scripts for cost analysis 
3. Creation of scripts for deployment pipelines
4. Creation of scripts for automation of processes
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

**Submission Date:** 07/19/2026
