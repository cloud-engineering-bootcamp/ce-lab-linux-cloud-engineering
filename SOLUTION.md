# Lab Solution: Linux for Cloud Engineering

**Student Name:** Mos  
**Date:** 23.04.2026  
**Lab Completion Time:** 160 minutes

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
cess.log
# Result:
Average: 1150.1
```

**4. List all 4xx and 5xx errors:**
```bash
# Command:
awk '$8 == 200 || $8 == 500  {print $0}' ~/cloud-labs/logs/server-access.log
# Result:
192.168.1.100 - - [14/Jan/2026:08:00:15] "GET /api/users HTTP/1.1" 200 1234
192.168.1.101 - - [14/Jan/2026:08:00:22] "POST /api/login HTTP/1.1" 200 567
192.168.1.100 - - [14/Jan/2026:08:01:05] "GET /api/cart HTTP/1.1" 200 2345
192.168.1.103 - - [14/Jan/2026:08:01:23] "POST /api/orders HTTP/1.1" 500 123
192.168.1.101 - - [14/Jan/2026:08:02:11] "GET /api/users HTTP/1.1" 200 1567
192.168.1.104 - - [14/Jan/2026:08:02:45] "GET /api/products HTTP/1.1" 200 4532
192.168.1.105 - - [14/Jan/2026:08:03:34] "GET /health HTTP/1.1" 200 12
192.168.1.100 - - [14/Jan/2026:08:04:22] "POST /api/checkout HTTP/1.1" 200 987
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
head -3 cloud-labs/config.txt

server_name=production-web-01
port=8080
max_connections=100
```

**2. Enable SSL:**
```bash
# Command:
sed -i 's/false/true/' ~/cloud-labs/config.txt
# Result:
enable_ssl=true
```

**3. Change log level to ERROR:**
```bash
# Command:
sed -i 's/INFO/ERROR/' ~/cloud-labs/config.txt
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
awk -F',' '$4 == "running" {sum += $5} END {print "Total hourly cost: $" sum}' ~/cloud-l
abs/instances.csv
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
jq '.Reservations[].Instances[] | {id: .InstanceId, name: .Tags[] | select(.Key == "Name") | .Value}' ~/cloud-labs/ec2-instances.json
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
jq '.Reservations[].Instances[] | {id: .InstanceId, is_running: (.State.Name == "running")}' ~/cloud-labs/ec2-instances.json

# Result:
{
  "id": "i-0a1b2c3d4e5",
  "is_running": true
}
{
  "id": "i-1b2c3d4e5f6",
  "is_running": false
}
{
  "id": "i-2c3d4e5f6g7",
  "is_running": true
}
```

**3. Count instances per environment:**
```bash
# Command:
jq '.Reservations[].Instances[]  | .Tags[] | select(.Key == "Environment") | .Value' ~/c
loud-labs/ec2-instances.json | sort | uniq -c


# Result:
Production: 2
Staging: 1
```

**4. Production instance IDs only:**
```bash
# Command:
jq '.Reservations[].Instances[] | select(.Tags[] | select(.Key == "Environment" and .Val
ue == "production")) | .InstanceId' ~/cloud-labs/ec2-instances.json
# Result:
"i-0a1b2c3d4e5"
"i-2c3d4e5f6g7"
```

**Screenshot 4: jq JSON processing**
![jq results](screenshots/04-jq-processing.png)

---

## Part 5: EC2 Status Check Script

### Task 5: Script Enhancement

**Enhanced script location:** ~/cloud-labs/scripts/check-instances-enhanced.sh

**New features added:**
- [X] Command-line argument for filename
- [X] Error handling for empty file
- [ ] Cost summary calculation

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
 Report Generated: Thu Apr 23 15:14:28 UTC 2026
=========================================
```

**Screenshot 5: Enhanced EC2 status script**
![EC2 script](screenshots/05-ec2-status-script.png)

---

## Part 6: Log Rotation Script

### Task 6: Log Rotation Enhancements

**Modified script location:** ~/cloud-labs/scripts/rotate-logs-enhanced.sh

**Enhancements made:**
- [x] Days to keep as argument
- [x] Email notification simulation
- [x] Rotation summary report

**Script execution:**
```bash
# Command:
./rotate-logs-enhanced.sh 0

# Output:
Starting log rotation...
Log directory: /home/ec2-user/cloud-labs/logs
Archive directory: /home/ec2-user/cloud-labs/logs/archive
Keeping logs newer than 0 days

Archiving: old-app.log -> old-app-20260423-152518.log.gz
  ✓ Archived successfully
Archiving: old-error.log -> old-error-20260423-152518.log.gz
  ✓ Archived successfully
Archiving: old-access.log -> old-access-20260423-152518.log.gz
  ✓ Archived successfully

Log rotation complete.

================================
       ROTATION SUMMARY         
================================
Date:           Thu Apr 23 15:25:18 UTC 2026
Days kept:      0
Archived:       0
Failed:         0
Archive size:   12K
================================

--- EMAIL NOTIFICATION (simulated) ---
To: admin@example.com
Subject: Log Rotation Complete - 2026-04-23
Body: Log rotation finished. Archived: 0, Failed: 0
--------------------------------------

Archived logs:
total 12K
-rw-r--r--. 1 ec2-user ec2-user 35 Apr 23 15:25 old-access-20260423-152518.log.gz
-rw-r--r--. 1 ec2-user ec2-user 32 Apr 23 15:25 old-app-20260423-152518.log.gz
-rw-r--r--. 1 ec2-user ec2-user 34 Apr 23 15:25 old-error-20260423-152518.log.gz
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
LOG_FILE="$HOME/cloud-labs/logs/cloudwatch-app.log"

echo "1. Log entries by level:"
grep -oP '(INFO|DEBUG|WARN|ERROR)' "$LOG_FILE" | sort | uniq -c | sort -rn
echo ""

echo "2. Slow requests (>100ms):"
grep -oP '\d+ms' "$LOG_FILE" | grep -v '^[0-9][0-9]ms' | grep -v '^[0-9]ms' | while read ms; do
    val=${ms%ms}
    if [ "$val" -gt 100 ]; then
        grep "$ms" "$LOG_FILE"
    fi
done
echo ""

echo "3. All errors with timestamps:"
grep "ERROR" "$LOG_FILE" | awk '{print $1, $2, $3, $4, $5}'
echo ""

echo "SUMMARY REPORT"
total=$(wc -l < "$LOG_FILE")
errors=$(grep -c "ERROR" "$LOG_FILE")
warns=$(grep -c "WARN" "$LOG_FILE")
infos=$(grep -c "INFO" "$LOG_FILE")
debugs=$(grep -c "DEBUG" "$LOG_FILE")
echo "Total log entries : $total"
echo "INFO              : $infos"
echo "DEBUG             : $debugs"
echo "WARN              : $warns"
echo "ERROR             : $errors"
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
2026-01-14T08:00:15.678Z ERROR [Database] Connection timeout after 5000ms
2026-01-14T08:00:15.682Z INFO [RequestHandler] Response sent: 500 Internal Server Error (5004ms)
```

**3. All errors with timestamps:**
```
2026-01-14T08:00:15.678Z ERROR [Database] Connection timeout
2026-01-14T08:00:15.680Z ERROR [RequestHandler] Request failed:

**4. Summary report:**
```
Total log entries : 16
INFO              : 10
DEBUG             : 3
WARN              : 1
ERROR             : 2
```

**Screenshot 7: CloudWatch analysis script**
![CloudWatch analysis](screenshots/07-cloudwatch-analysis.png)

---

## Part 8: Cost Analysis Script

### Task 8: Cost Reporting

**Script name:** cost-analyzer.sh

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
Date         Total Cost    Change
2026-01-01     $260.55
2026-01-02     $281.60
2026-01-03     $301.65
```

**3. Services exceeding threshold (>$100):**
```
EC2              $385.75
RDS              $269.25
S3               $138.60
```

**4. Recommendations:**
```
_____________________________________________________________
_____________________________________________________________
_____________________________________________________________
```

**Screenshot 8: Cost analysis report**
![Cost report](screenshots/08-cost-report.png)

---

## Part 9: Deployment Pipeline Script

### Task 9: Deployment Script Enhancements

**Enhanced script location:** ~/cloud-labs/scripts/deploy-enhanced.sh

**New features:**
- [ ] Rollback capability
- [x] Notifications (simulated)
- [x] Post-deployment smoke tests
- [x] Production approval workflow

**Test deployment output:**
```bash
# Command:
./deploy-enahnced.sh staging v1.2.3

# Output (first 10 lines):
./deploy.sh staging v1.2.3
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

**All scripts location:** ___________________________

**Script inventory:**
1. _______________________________________________
2. _______________________________________________
3. _______________________________________________
4. _______________________________________________
5. _______________________________________________

---

## Reflection Questions

### 1. When would you use awk vs sed vs cut for text processing?

**Your answer:**
```
cut can I would use when I need quick column extraction from delimited data.
I would use sed when I need to replace content of occurences.
And awk when I need more advanced logic like filtering, counting or  calculations.
```

### 2. Why is jq essential for cloud engineering with AWS CLI?

**Your answer:**
```
AWS CLI commands usually return JSON, and jq makes that data easy to filter, format, and automate.
```

### 3. What are the benefits of shell scripts over manual commands?

**Your answer:**
```
Shell scripts save time by automating repetitive tasks and keeping the
steps consistent every time they run.
```

### 4. How does log rotation prevent disk space issues?

**Your answer:**
```
Log rotation prevents disk space problems by archiving and deleting old log files before they grow too large
```

### 5. Describe a real deployment pipeline you'd build for a cloud application.

**Your answer:**
```
I would build a pipeline that starts with a code push to GitHub, then runs
linting, tests, and security checks in CI. If those pass, it would build a
versioned artifact or container image and deploy automatically to staging and then prod.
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
| awk text processing | 1/5 | 3/5 | +2 |
| sed transformations | 1/5 | 2/5 | +1 |
| jq JSON processing | 1/5 | 2/5 | +1 |
| Shell scripting | 2/5 | 3/5 | +1 |
| Log analysis | 3/5 | 4/5 | +1 |
| Automation mindset | 3/5 | 4/5 | +1 |
| Cloud operations | 2/5 | 4/5 | +2 |

---

## Real-World Applications

**How will you apply these skills in your cloud engineering work?**

1. I will use awk, sed, and cut to inspect logs, clean outputs, and extract useful columns.
2. I will use jq to process AWS CLI JSON output faster when checking instance states, tags and costs.
3. I will write shell scripts to automate repeated operational tasks like status backups, log rotation.
4. I will apply these skills during troubleshooting to find errors and analyze system behavior.
5. I will use automation to reduce manual mistakes, and save engineering time.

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
