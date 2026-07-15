# Lab Solution: Linux for Cloud Engineering

**Student Name:** Hafiz Abdul Quddus
**Date:** 14-07-2026
**Lab Completion Time:** 150 minutes

---

## Part 1: Advanced Text Processing with awk

### Task 1: Server Log Analysis

**1. Extract unique IP addresses:**

```bash
# Command:
hqxxxxs@xx:~/Ironhack/LM1_08/ce-lab-linux-cloud-engineering$ awk '{print $1}' cloud-labs/logs/server-access.log|sort | uniq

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
hqxxx@xx:~/Ironhack/LM1_08/ce-lab-linux-cloud-engineering$ awk '{print $1}' cloud-labs/logs/server-access.log|sort | uniq -c
   
# Result (top 3):
 	  3 192.168.1.100
      2 192.168.1.101
      2 192.168.1.102
      1 192.168.1.103
      1 192.168.1.104
      1 192.168.1.105
```

**3. Calculate average response size:**

```bash
# Command:
hquddus@es037-nb:awk '{sum += $9; count++} END {print "Average:", sum/ count}' cloud-labs/logs/server-access.log

# Result:
Average: 1150.1
```

**4. List all 4xx and 5xx errors:**

```bash
# Command:
hqxxx@xx:~/Ironhack/LM1_08/ce-lab-linux-cloud-engineering$ awk '$8 ~ /^[45][0-9][0-9]$/' cloud-labs/logs/server-access.log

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
hqxxxx@xx:~/Ironhack/LM1_08/ce-lab-linux-cloud-engineering$ cat > cloud-labs/config.txt << 'EOF'
server_name=dev-web-01
port=3000
max_connections=100
timeout=30
enable_ssl=false
log_level=INFO
backup_enabled=true
backup_path=/var/backups
EOF
hqxxx@xx:~/Ironhack/LM1_08/ce-lab-linux-cloud-engineering$ head -n 3 cloud-labs/config.txt

# Verification (first 3 lines of new config):
server_name=dev-web-01
port=3000
max_connections=100
```

**2. Enable SSL:**

```bash
# Command:
hqxxxx@xx:~/Ironhack/LM1_08/ce-lab-linux-cloud-engineering$ sed -i 's/enable_ssl=false/enable_ssl=true/' cloud-labs/config.txt
hqxxx@xx:~/Ironhack/LM1_08/ce-lab-linux-cloud-engineering$ cat -n cloud-labs/config.txt

# Result:
     1  server_name=dev-web-01
     2  port=3000
     3  max_connections=100
     4  timeout=30
     5  enable_ssl=true
     6  log_level=INFO
     7  backup_enabled=true
     8  backup_path=/var/backups
```

**3. Change log level to ERROR:**

```bash
# Command:
hquddus@es037-nb:~/Ironhack/LM1_08/ce-lab-linux-cloud-engineering$ sed -i 's/log_level=INFO/log_level=ERROR/' cloud-labs/config.txt
hquddus@es037-nb:~/Ironhack/LM1_08/ce-lab-linux-cloud-engineering$ cat cloud-labs/config.txt

# Result:
server_name=dev-web-01
port=3000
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
hqxxxx@xxx:~/Ironhack/LM1_08/ce-lab-linux-cloud-engineering$ cat > cloud-labs/instances.csv << 'EOF'
instance_id,instance_type,region,state,cost_per_hour
i-0a1b2c3d4e5,t2.micro,us-east-1,running,0.0116
i-1b2c3d4e5f6,t3.small,us-west-2,stopped,0.0208
i-2c3d4e5f6g7,t3.medium,eu-west-1,running,0.0416
i-3d4e5f6g7h8,m5.large,us-east-1,running,0.096
i-4e5f6g7h8i9,t2.micro,ap-south-1,running,0.0116
i-5f6g7h8i9j0,t3.xlarge,us-west-2,stopped,0.1664
EOF

hqxxx@xx:~/Ironhack/LM1_08/ce-lab-linux-cloud-engineering$ cat -n cloud-labs/instances.csv

# Result:
     1  instance_id,instance_type,region,state,cost_per_hour
     2  i-0a1b2c3d4e5,t2.micro,us-east-1,running,0.0116
     3  i-1b2c3d4e5f6,t3.small,us-west-2,stopped,0.0208
     4  i-2c3d4e5f6g7,t3.medium,eu-west-1,running,0.0416
     5  i-3d4e5f6g7h8,m5.large,us-east-1,running,0.096
     6  i-4e5f6g7h8i9,t2.micro,ap-south-1,running,0.0116
     7  i-5f6g7h8i9j0,t3.xlarge,us-west-2,stopped,0.1664
```

**2. Calculate total hourly cost of running instances:**

```bash
# Command:
hxxxx@exx:~/Ironhack/LM1_08/ce-lab-linux-cloud-engineering$ cut -d',' -f5 cloud-labs/instances.csv | tail -n +2 | awk '{sum += $1} END {print "Total hourly cost:", sum}'


# Result: $_____________ /hour
Total hourly cost: 0.348
```

**Screenshot 3: cut operations**
![cut results](screenshots/03-cut-extraction.png)

---

## Part 4: JSON Processing with jq

### Task 4: AWS Instance JSON Analysis

**1. List all instance IDs and names:**

```bash
# Command:
hqxxxx@xx:~/Ironhack/LM1_08/ce-lab-linux-cloud-engineering$ cat > cloud-labs/ec2-instances.json << 'EOF'
{
  "Reservations": [
    {
      "Instances": [
        {
          "InstanceId": "i-0a1b2c3d4e5",
          "InstanceType": "t2.micro",
          "State": {"Name": "running"},
          "Tags": [{"Key": "Name", "Value": "web-server-01"}, {"Key": "Environment", "Value": "production"}]
        }
      ]
EOF } ] } "Tags": [{"Key": "Name", "Value": "db-server-01"}, {"Key": "Environment", "Value": "production"}]
hquddus@es037-nb:~/Ironhack/LM1_08/ce-lab-linux-cloud-engineering$ jq -r '.Reservations[].Instances[] | "\(.InstanceId) \(.Tags[] | select(.Key=="Name") | .Value)"' cloud-labs/ec2-instances.json
i-0a1b2c3d4e5 web-server-01
i-1b2c3d4e5f6 app-server-01
i-2c3d4e5f6g7 db-server-01
hquddus@es037-nb:~/Ironhack/LM1_08/ce-lab-linux-cloud-engineering$ .....
...
EOF
hqxxx@xx:~/Ironhack/LM1_08/ce-lab-linux-cloud-engineering$ jq -r '.Reservations[].Instances[] | "\(.InstanceId) \(.Tags[] | select(.Key=="Name") | .Value)"' cloud-labs/ec2-instances.json

# Result:
i-0a1b2c3d4e5 web-server-01
i-1b2c3d4e5f6 app-server-01
i-2c3d4e5f6g7 db-server-01
```

**2. Find all running instances:**

```bash
# Command:
hqxxx@xx:~/Ironhack/LM1_08/ce-lab-linux-cloud-engineering$ jq -r '.Reservations[].Instances[] | select(.State.Name=="running") | .InstanceId' cloud-labs/ec2-instances.json

# Result:
i-0a1b2c3d4e5
i-2c3d4e5f6g7
```

**3. Count instances per environment:**

```bash
# Command:
jq -r '.Reservations[].Instances[].Tags[] | select(.Key=="Environment") | .Value' cloud-labs/ec2-instances.json | sort | uniq -c
# Result:
Production: 2
Staging: 1
```

**4. Production instance IDs only:**

```bash
# Command:
jq -r '.Reservations[].Instances[]
| select(.Tags[] | select(.Key=="Environment" and .Value=="production"))
| .InstanceId' cloud-labs/ec2-instances.json
# Result:
i-0a1b2c3d4e5
i-2c3d4e5f6g7
```

**Screenshot 4: jq JSON processing**
![jq results](screenshots/04-jq-processing.png)

---

## Part 5: EC2 Status Check Script

### Task 5: Script Enhancement

**Enhanced script location:**  cloud-labs/scripts/check-instances.sh

**New features added:**

- [X] Command-line argument for filename
- [X] Error handling for empty file
- [ ] Cost summary calculation

**Script execution output:**

```
hqxxxx@xx:~/Ironhack/LM1_08/ce-lab-linux-cloud-engineering$ cloud-labs/scripts/check-instances.sh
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
 Report Generated: Wed Jul 15 07:10:11 CEST 2026
=========================================
hquddus@es037-nb:~/Ironhack/LM1_08/ce-lab-linux-cloud-engineering$
```

**Screenshot 5: Enhanced EC2 status script**
![EC2 script](screenshots/05-ec2-status-script.png)

---

## Part 6: Log Rotation Script

### Task 6: Log Rotation Enhancements

**Modified script location:** cloud-labs/scripts/rotate-logs.sh

**Enhancements made:**

- [X] Days to keep as argument
- [X] Email notification simulation
- [X] Rotation summary report

**Script execution:**

```bash
# Command:
hqxxx@xx:~/Ironhack/LM1_08/ce-lab-linux-cloud-engineering$ cloud-labs/scripts/rotate-logs.sh

# Output:
=====================================
Starting Log Rotation
=====================================
Log directory: /home/hquddus/cloud-labs/logs
Archive directory: /home/hquddus/cloud-labs/logs/archive
Keeping logs newer than 7 days


=====================================
Log Rotation Complete
=====================================

Sending email notification...
To: admin@example.com
Subject: Log Rotation Completed
Body: Log rotation completed successfully. Archived 0 file(s), Failed 0 file(s).

Rotation Summary
----------------
Days kept          : 7
Archived files     : 0
Failed archives    : 0
Archive directory  : /home/hquddus/cloud-labs/logs/archive

Archive contents:
total 0

Total archive size:
4.0K    /home/hquddus/cloud-labs/logs/archive
```

**Screenshot 6: Log rotation script output**
![Log rotation](screenshots/06-log-rotation.png)

---

## Part 7: CloudWatch Logs Analysis

### Task 7: Analysis Script

**Script name:** cloud-labs/scripts/analyze-cloudwatch.sh

**Script content:**

```bash
#!/bin/bash
# CloudWatch Log Analyzer


hqxxxx@xx:~/Ironhack/LM1_08/ce-lab-linux-cloud-engineering$ cat > cloud-labs/scripts/analyze-cloudwatch.sh << 'EOF'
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
EOF
```

**Execution results:**

**1. Log entries by level:**

```
Log Level Summary
-----------------
      3 DEBUG
      2 ERROR
      7 INFO
      1 WARN
```

**2. Slow requests (>100ms):**

```
Slow Requests (>100ms)
----------------------
2026-01-14T08:00:15.682Z INFO [RequestHandler] Response sent: 500 Internal Server Error (5004ms)
```

**3. All errors with timestamps:**

```
ERROR Logs with Timestamps
--------------------------
2026-01-14T08:00:15.678Z ERROR [Database] Connection timeout after 5000ms
2026-01-14T08:00:15.680Z ERROR [RequestHandler] Request failed: Database unavailable
```

**4. Summary report:**

```
=========================================
Summary Report
=========================================
Total Log Entries : 16
INFO Logs         : 7
DEBUG Logs        : 3
WARN Logs         : 1
ERROR Logs        : 2
Slow Requests     : 1
=========================================
```

**Screenshot 7: CloudWatch analysis script (analyze-cloudwatch.sh)**
![CloudWatch analysis](screenshots/07-cloudwatch-analysis.png)

---

## Part 8: Cost Analysis Script

### Task 8: Cost Reporting

**Script name:**  cost-report.sh

**1. Total cost bcloy service:**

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
Date        Total Cost    Change

2026-01-01 	$260.55
2026-01-02 	$281.6
2026-01-03 	$301.65
```

**3. Services exceeding threshold (>$100):**

```
ALERT: EC2 cost is $385.75
ALERT: RDS cost is $269.25
ALERT: S3 cost is $138.6
```

**4. Recommendations:**

```
- Monitor high-cost AWS services.
- Optimize unused EC2 resources.
- Review storage and database costs.
- Use AWS cost alerts and budgets.
```

**Screenshot 8: Cost analysis report**
![Cost report](screenshots/08-cost-report.png)

---

## Part 9: Deployment Pipeline Script

### Task 9: Deployment Script Enhancements

**Enhanced script location:**  cloud-labs/scripts/deploy.sh

**New features:**

- [X] Rollback capability
- [X] Notifications (simulated)
- [X] Post-deployment smoke tests
- [X] Production approval workflow

**Test deployment output:**

```bash
# Command:
./deploy.sh staging v1.2.3

# Output (first 10 lines):
[2026-07-15 10:41:08] =================================
[2026-07-15 10:41:08]  Deployment Started
[2026-07-15 10:41:08] =================================
[2026-07-15 10:41:08] Running pre-deployment checks...
[2026-07-15 10:41:08] Available disk space: 850G
[2026-07-15 10:41:08] Checking application status...
[2026-07-15 10:41:08] Pre-deployment checks completed
[2026-07-15 10:41:08] Creating backup...
[2026-07-15 10:41:08] Backup created: cloud-labs/backups/staging-20260715-104108
[2026-07-15 10:41:08] Deploying version v1.2.3 to staging
[2026-07-15 10:41:08] Pulling application code...
.....
[2026-07-15 10:41:14] Smoke tests passed ✓
Notification:
Deployment successful: staging v1.2.3
....
[2026-07-15 10:41:14] Log file: cloud-labs/logs/deploy-20260715-104108.log
```

**Rollback test:**

```bash
# Command:
hqxxx@xxx:~/Ironhack/LM1_08/ce-lab-linux-cloud-engineering$ nano cloud-labs/scripts/deploy.sh

# Added: return 1
hqxxx@xx:~/Ironhack/LM1_08/ce-lab-linux-cloud-engineering$ cloud-labs/scripts/deploy.sh staging v1.2.3
# Output:

[2026-07-15 10:56:39] =================================
[2026-07-15 10:56:39]  Deployment Started
[2026-07-15 10:56:39] =================================
[2026-07-15 10:56:39] Running pre-deployment checks...
[2026-07-15 10:56:39] Available disk space: 850G
[2026-07-15 10:56:39] Checking application status...
[2026-07-15 10:56:39] Pre-deployment checks completed
[2026-07-15 10:56:39] Creating backup...
[2026-07-15 10:56:39] Backup created: cloud-labs/backups/staging-20260715-105639
[2026-07-15 10:56:39] Deploying version v1.2.3 to staging
[2026-07-15 10:56:39] Pulling application code...
[2026-07-15 10:56:40] Installing dependencies...
[2026-07-15 10:56:41] Running database migrations...
[2026-07-15 10:56:42] Restarting application...
[2026-07-15 10:56:43] Starting rollback...
[2026-07-15 10:56:45] Restoring previous backup...
[2026-07-15 10:56:45] Restarting previous application version...
[2026-07-15 10:56:45] Rollback completed successfully
Notification:
Rollback completed successfully
Sending Slack/email notification (simulated)...
[ERROR] Deployment failed
Notification:
Deployment failed: Deployment failed
Sending Slack/email notification (simulated)...
hquddus@es037-nb:~/Ironhack/LM1_08/ce-lab-linux-cloud-engineering$
```

**Screenshot 9: Deployment script execution**
![Deployment](screenshots/09-deployment-script.png)

---

## Code Repository

**All scripts location:** hqxxxx@xx~/Ironhack/LM1_08/ce-lab-linux-cloud-engineering$ cloud-labs/scripts/

**Script inventory:**

1. check-instances.sh
2. analyze-cloudwatch.sh
3. cost-report.sh
4. deploy.sh
5. rotate-logs.sh

---

## Reflection Questions

### 1. When would you use awk vs sed vs cut for text processing?

**Your answer:**

```
In text processing, "cut" extracts specific columns from a file, "sed" searches, replaces, inserts, or deletes text, while 
"awk" filters, analyzes, and calculates data.
```

### 2. Why is jq essential for cloud engineering with AWS CLI?

**Your answer:**

```
AWS CLI outputs JSON. jq parses, filters, and extracts required data, making cloud automation easier.
```

### 3. What are the benefits of shell scripts over manual commands?

**Your answer:**

```
Shell scripts automate repetitive tasks, save time, reduce errors, and improve consistency.
```

### 4. How does log rotation prevent disk space issues?

**Your answer:**

```
Log rotation archives, compresses, and removes old logs, preventing them from filling up disk space.
```

### 5. Describe a real deployment pipeline you'd build for a cloud application.

**Your answer:**

```
Push code to GitHub → Run tests → Build Docker image → Deploy to AWS → Verify deployment → Monitor with CloudWatch.
```

---

## Advanced Challenges Completed

- [X] Created multi-stage deployment pipeline
- [X] Implemented automated rollback
- [X] Added comprehensive error handling
- [ ] Built monitoring dashboard script
- [ ] Integrated with clcost-report.soud APIs

**Notes on advanced work:**

```
_______________________________1. Shell Scripting
Automates repetitive tasks.
Uses variables, loops, conditions, and arguments.
Reduces errors and saves time.
2. Text Processing
cut: Extract columns from files.
sed: Modify text/configuration files.
awk: Filter, analyze, and calculate data.
3. JSON Processing (jq)
Parses AWS CLI JSON output.
Extracts resources, IDs, tags, and states.
4. Log Management
Finds errors and slow requests.
Helps monitor application performance.
5. Log Rotation
Archives and compresses old logs.
Prevents disk space problems.
6. Cloud Automation
Automates EC2 checks, cost reports, and monitoring.
7. CI/CD Pipeline
Code → Test → Build → Deploy → Monitor.
8. Best Practices
Validate inputs.
Handle errors.
Write reusable scripts.
Automate tasks.
```

---

## Script Quality Assessment

**For each major script, evaluate:**

| Script              | Functionality | Error Handling | Documentation | Code Quality |
| ------------------- | ------------- | -------------- | ------------- | ------------ |
| EC2 Status Check    | 4/5           | 3/5            | 4/5           | 3/5          |
| Log Rotation        | 4/5           | 3/5            | 3/5           | 3/5          |
| CloudWatch Analyzer | 2/5           | 2/5            | 2/5           | 3/5          |
| Cost Report         | 3/5           | 3/5            | 3/5           | 2/5          |
| Deployment Pipeline | 2/5           | 2/5            | 3/5           | _3_/5      |

---


## Troubleshooting Log

**Issues encountered:**

| Issue                      | Script/Tool | Solution                          | Time   |
| -------------------------- | ----------- | --------------------------------- | ------ |
| awk returned wrong average | awk         | Fixed column number               | 10 min |
| sed SSL update failed      | sed         | Corrected config value and syntax | 10 min |
| Script permission denied   | Bash        | Used`chmod +x`                  | 5 min  |

---

## Self-Assessment

**Rate your mastery (1-5):**

| Skill               | Before Lab | After Lab | Growth |
| ------------------- | ---------- | --------- | ------ |
| awk text processing | 0/5        | 3/5       | +3     |
| sed transformations | 0/5        | 3/5       | +3     |
| jq JSON processing  | 0/5        | 3/5       | +3     |
| Shell scripting     | 2/5        | 3/5       | +1     |
| Log analysis        | 0/5        | 2/5       | +2     |
| Automation mindset  | 2/5        | 3/5       | +1     |
| Cloud operations    | 0/5        | 1/5       | +1     |

---

## Real-World Applications

**How will you apply these skills in your cloud engineering work?**

1. Automating cloud operations, manage AWS resources, analyze logs, monitor costs, create deployment pipelines,.
2. Troubleshooting issues faster.
3. Shell scripting, jq, awk, and CI/CD tools will help improve reliability, security, and efficiency of cloud application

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
