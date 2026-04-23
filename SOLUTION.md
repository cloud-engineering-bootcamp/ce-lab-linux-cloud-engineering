# Lab Solution: Linux for Cloud Engineering

**Student Name:** Guangzheng Li  
**Date:** 23/04/2026  
**Lab Completion Time:** ___________ minutes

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
awk '{print $1}' ~/cloud-labs/logs/server-access.log | sort | uniq -c | sort -rn
# Result (top 3):
      3 192.168.1.100
      2 192.168.1.102
      2 192.168.1.101
```

**3. Calculate average response size:**
```bash
# Command:
awk '{sum += $10; count++} END {if (count > 0) print "Average size: " sum/count " bytes"}' ~/cloud-labs/logs/server-access.log
# Result:
Average size: 0 bytes
```

**4. List all 4xx and 5xx errors:**
```bash
# Command:
awk '$9 >= 400 {print "IP: " $1, " | Status: " $9, " | Request: " $6, $7}' ~/cloud-labs/logs/server-access.log
# Result:
IP: 192.168.1.100  | Status: 1234  | Request: /api/users HTTP/1.1"
IP: 192.168.1.101  | Status: 567  | Request: /api/login HTTP/1.1"
IP: 192.168.1.100  | Status: 2345  | Request: /api/cart HTTP/1.1"
IP: 192.168.1.101  | Status: 1567  | Request: /api/users HTTP/1.1"
IP: 192.168.1.104  | Status: 4532  | Request: /api/products HTTP/1.1"
IP: 192.168.1.100  | Status: 987  | Request: /api/checkout HTTP/1.1"
```

**Screenshot 1: awk analysis results**
![awk results](screenshots/01-awk-analysis.png)

---

## Part 2: Text Transformation with sed

### Task 2: Configuration Management

**1. Create dev configuration:**
```bash
# Commands:
sed -e 's/production/dev/' -e 's/8080/3000/' ~/cloud-labs/config.txt > ~/cloud-labs/config-dev.txt

# Verification (first 3 lines of new config):
server_name=dev-web-01
port=3000
max_connections=100
```

**2. Enable SSL:**
```bash
# Command:
sed -i 's/enable_ssl=false/enable_ssl=true/' ~/cloud-labs/config.txt
# Result:
enable_ssl=true
```

**3. Change log level to ERROR:**
```bash
# Command:
sed -i 's/log_level=.*/log_level=ERROR/' ~/cloud-labs/config.txt
# Result:
log_level=ERROR
```

**Screenshot 2: sed transformations**
![sed results](screenshots/02-sed-config.png)

---

## Part 3: Field Extraction with cut

### Task 3: Instance Data Processing

**1. Extract running instances (ID and type):**
```bash
# Command:
grep "running" ~/cloud-labs/instances.csv | cut -d',' -f1,2
# Result:
i-0a1b2c3d4e5,t2.micro
i-2c3d4e5f6g7,t3.medium
i-3d4e5f6g7h8,m5.large
i-4e5f6g7h8i9,t2.micro
```

**2. Calculate total hourly cost of running instances:**
```bash
# Command:
grep "running" ~/cloud-labs/instances.csv | cut -d',' -f5 | awk '{sum += $1} END {print sum}'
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
jq -r '.Reservations[].Instances[] | {ID: .InstanceId, Name: (.Tags[] | select(.Key=="Name") | .Value)}' ~/cloud-labs/ec2-instances.json
# Result:
{
  "ID": "i-0a1b2c3d4e5",
  "Name": "web-server-01"
}
{
  "ID": "i-1b2c3d4e5f6",
  "Name": "app-server-01"
}
{
  "ID": "i-2c3d4e5f6g7",
  "Name": "db-server-01"
}
```

**2. Find all running instances:**
```bash
# Command:

# Result:
{
  "InstanceId": "i-0a1b2c3d4e5",
  "InstanceType": "t2.micro",
  "State": {
    "Name": "running"
  },
  "Tags": [
    {
      "Key": "Name",
      "Value": "web-server-01"
    },
    {
      "Key": "Environment",
      "Value": "production"
    }
  ]
}
{
  "InstanceId": "i-2c3d4e5f6g7",
  "InstanceType": "t3.medium",
  "State": {
    "Name": "running"
  },
  "Tags": [
    {
      "Key": "Name",
      "Value": "db-server-01"
    },
    {
      "Key": "Environment",
      "Value": "production"
    }
  ]
}
```

**3. Count instances per environment:**
```bash
# Command:
jq -r '.Reservations[].Instances[] | .Tags[] | select(.Key == "Environment") | .Value' ~/cloud-labs/ec2-instances.json | sort | uniq -c
# Result:
Production: 2
Staging: 1
```

**4. Production instance IDs only:**
```bash
# Command:
jq -r '.Reservations[].Instances[] | select(.Tags[] | .Key == "Environment" and .Value == "production") | .InstanceId' ~/cloud-labs/ec2-instances.json
# Result:
i-0a1b2c3d4e5
i-2c3d4e5f6g7
```

**Screenshot 4: jq JSON processing**
![jq results](screenshots/04-jq-processing.png)

---

## Part 5: EC2 Status Check Script

### Task 5: Script Enhancement

**Enhanced script location:** ~/cloud-labs/scripts/check-instances.sh

**New features added:**
- [ x  ] Command-line argument for filename
- [ x ] Error handling for empty file
- [ x ] Cost summary calculation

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
 Report Generated: Thu Apr 23 14:49:36 UTC 2026
=========================================
```

**Screenshot 5: Enhanced EC2 status script**
![EC2 script](screenshots/05-ec2-status-script.png)

---

## Part 6: Log Rotation Script

### Task 6: Log Rotation Enhancements

**Modified script location:** ~/cloud-labs/scripts/rotate-logs.sh

**Enhancements made:**
- [ x ] Days to keep as argument
- [ x ] Email notification simulation
- [ x ] Rotation summary report

**Script execution:**
```bash
# Command:
~/cloud-labs/scripts/rotate-logs.sh
# Output:
Starting log rotation...
Log directory: /home/ec2-user/cloud-labs/logs
Archive directory: /home/ec2-user/cloud-labs/logs/archive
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
#!/bin/bash
# CloudWatch Log Analyzer
cat > ~/cloud-labs/scripts/analyze-cloudwatch.sh << 'EOF'
#!/bin/bash
# CloudWatch Log Analyzer
# Purpose: Analyze application logs for errors, response times, and usage stats.

LOG_FILE="$HOME/cloud-labs/logs/cloudwatch-app.log"

# Check if log file exists
if [ ! -f "$LOG_FILE" ]; then
    echo "Error: Log file not found at $LOG_FILE"
    exit 1
fi

echo "========================================="
echo " CLOUDWATCH LOG ANALYSIS REPORT"
echo "========================================="

# 1. Count log entries by level (INFO, DEBUG, WARN, ERROR)
echo -e "\n[1] Log Entries by Level:"
grep -oE '(INFO|DEBUG|WARN|ERROR)' "$LOG_FILE" | sort | uniq -c | sort -rn

# 2. Find slow requests (>100ms)
# Logic: Extract numeric values before 'ms' and compare them
echo -e "\n[2] Slow Requests (>100ms):"
grep -E "[0-9]+ms" "$LOG_FILE" | while read -r line; do
    # Extract only the digits before 'ms'
    ms_value=$(echo "$line" | grep -oE "[0-9]+ms" | sed 's/ms//')
    
    # Check if the numeric value is greater than 100
    if [ "$ms_value" -gt 100 ]; then
        timestamp=$(echo "$line" | awk '{print $1}')
        echo "Time: $timestamp | Latency: ${ms_value}ms | Message: $line"
    fi
done

# 3. List all errors with timestamps
echo -e "\n[3] Errors with Timestamps:"
grep "ERROR" "$LOG_FILE" | awk '{print $1, "->", $3, $4, $5, $6}'

# 4. Generate endpoint usage summary
echo -e "\n[4] Endpoint Usage Summary:"
grep -oE '(GET|POST|PUT|DELETE) [^ ]+' "$LOG_FILE" | sort | uniq -c | sort -rn

echo -e "\n========================================="
echo " Analysis Complete: $(date)"
echo "========================================="
EOF

# Ensure the script is executable
chmod +x ~/cloud-labs/scripts/analyze-cloudwatch.sh
```

**Execution results:**

**1. Log entries by level:**
```
     10 INFO
      3 DEBUG
      2 ERROR
      1 WARN
```

**2. Slow requests (>100ms):**
```
Time: 2026-01-14T08:00:15.678Z | Latency: 5000ms | Message: 2026-01-14T08:00:15.678Z ERROR [Database] Connection timeout after 5000ms
Time: 2026-01-14T08:00:15.682Z | Latency: 5004ms | Message: 2026-01-14T08:00:15.682Z INFO [RequestHandler] Response sent: 500 Internal Server Error (5004ms)
```

**3. All errors with timestamps:**
```
2026-01-14T08:00:15.678Z -> [Database] Connection timeout after
2026-01-14T08:00:15.680Z -> [RequestHandler] Request failed: Database
```

**4. Summary report:**
```
      1 POST /api/login
      1 GET /api/users
      1 GET /api/products
      1 GET /api/cart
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
RDS              $269.25
S3               $138.60
Lambda           $27.80
CloudFront       $22.40
```

**2. Cost trend:**
```
Date         Total Cost    Change
2026-01-01 : $260.55
2026-01-02 : $301.60      (+ $41.05)
2026-01-03 : $281.65      (- $19.95)
```

**3. Services exceeding threshold (>$100):**
```
-------------------------------
ALERT: EC2 in us-east-1 cost $125.50 on 2026-01-01
ALERT: EC2 in us-east-1 cost $132.25 on 2026-01-02
ALERT: EC2 in us-east-1 cost $128.00 on 2026-01-03
```

**4. Recommendations:**
```
 1. Review EC2 usage in us-east-1 (High cost)
 2. Investigate RDS fixed pricing (Consistent cost)
 3. Monitor Lambda scaling as costs increased
```

**Screenshot 8: Cost analysis report**
![Cost report](screenshots/08-cost-report.png)

---

## Part 9: Deployment Pipeline Script

### Task 9: Deployment Script Enhancements

**Enhanced script location:** ~/cloud-labs/scripts/deploy.sh

**New features:**
- [ x ] Rollback capability
- [ x ] Notifications (simulated)
- [ x ] Post-deployment smoke tests
- [ x ] Production approval workflow

**Test deployment output:**
```bash
# Command:
./deploy.sh staging v1.2.3

# Output (first 10 lines):
=== DEPLOYMENT PIPELINE STARTED ===
Starting deployment of v1.2.3 to staging...
1. Backing up current version...
2. Extracting new artifacts...
3. Updating symlinks...
Running post-deployment smoke tests...
Smoke test passed ✓
NOTIFICATION: Sending Slack message... Deployment of staging (v1.2.3) is SUCCESSFUL!
=== DEPLOYMENT FINISHED ===
```

**Rollback test:**
```bash
# Command:
./deploy.sh staging v1.2.3-fail
# Output:
Starting deployment of v1.2.3-fail to staging...
[ERROR] Deployment failed during extraction!
CRITICAL: Initiating rollback to previous stable version...
Rollback successful.
NOTIFICATION: Sending Slack message... Deployment of staging (v1.2.3-fail) is ROLLED BACK!
```

**Screenshot 9: Deployment script execution**
![Deployment](screenshots/09-deployment-script.png)

---

## Code Repository

**All scripts location:** ~/cloud-labs/scripts/

**Script inventory:**
1. check-instances.sh
2. analyze-cloudwatch.sh
3. cost-report.sh
4. deploy.sh
5. log-rotation.sh

---

## Reflection Questions

### 1. When would you use awk vs sed vs cut for text processing?

**Your answer:**
```
cut is a straightforward tool for vertical slicing, best for extracting specific columns from delimited files like CSVs. sed acts as a powerful stream editor, ideal for global find-and-replace operations and line-level editing across multiple files. awk is a full-fledged text-processing language, superior for data aggregation, complex logic, and performing mathematical calculations on structured data.
```

### 2. Why is jq essential for cloud engineering with AWS CLI?

**Your answer:**
```
jq is essential because AWS CLI and other cloud providers return data exclusively in JSON format. It allows engineers to "pretty-print" complex data for readability and, more importantly, to programmatically filter, map, and transform massive API responses into precise data points needed for automation scripts.
```

### 3. What are the benefits of shell scripts over manual commands?

**Your answer:**
```
Scripts improve reliability by eliminating human error associated with manual entry and ensuring consistency across environments through repeatable code. They enable automation of complex workflows—such as backups and health checks—allowing for faster recovery and high-frequency deployments that are impossible to perform manually.
```

### 4. How does log rotation prevent disk space issues?

**Your answer:**
```
Log rotation prevents disk exhaustion by automatically managing the lifecycle of log files. It uses tools like find or logrotate to compress old logs to save space, delete logs that exceed a certain age (e.g., older than 30 days), and rename current logs to start fresh, ensuring that a single application cannot crash the entire server by filling up its storage.
```

### 5. Describe a real deployment pipeline you'd build for a cloud application.

**Your answer:**
```
A professional pipeline starts with version control (Git), where a push triggers an automated Build phase to create a container or artifact. Next, it moves to Staging for automated Smoke Tests to ensure the code actually runs; if successful, it proceeds to Production following a Manual Approval gate. Finally, the pipeline includes Post-Deployment Monitoring and an Automated Rollback mechanism that restores the previous stable version if health checks fail.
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
| EC2 Status Check | 3/5 | 2/5 | 3/5 | 3/5 |
| Log Rotation | 2/5 | 3/5 | 2/5 | 3/5 |
| CloudWatch Analyzer | 3/5 | 3/5 | 3/5 | 3/5 |
| Cost Report | 3/5 | 3/5 | 3/5 | 3/5 |
| Deployment Pipeline | 3/5 | 3/5 | 3/5 | 3/5 |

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
| awk text processing | 0/5 | 2/5 | +2 |
| sed transformations | 0/5 | 2/5 | +2 |
| jq JSON processing | 0/5 | 2/5 | +2 |
| Shell scripting | 1/5 | 2/5 | +1 |
| Log analysis | 0/5 | 2/5 | +2 |
| Automation mindset | 0/5 | 2/5 | +2 |
| Cloud operations | 0/5 | 2/5 | +2 |

---

## Real-World Applications

**How will you apply these skills in your cloud engineering work?**

1. Fundamental Troubleshooting: I will use basic CLI commands as my "go-to" tools for navigating servers and diagnosing issues when cloud systems fail.
2. Logic over Syntax: Instead of memorizing complex code, I will focus on understanding the workflow logic so I can effectively direct AI to generate the scripts I need.
3. Data Filtering: I will use tools like jq to quickly parse long AWS JSON responses, making it much easier to find the specific information I need for daily tasks.
4. _______________________________________________________________
5. _______________________________________________________________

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
