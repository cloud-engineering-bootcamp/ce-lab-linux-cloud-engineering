# Lab Solution: Linux for Cloud Engineering

**Student Name:** ___________________________  
**Date:** ___________________________  
**Lab Completion Time:** ___________ minutes

---

## Part 1: Advanced Text Processing with awk

### Task 1: Server Log Analysis

**1. Extract unique IP addresses:**
```bash
# Command:
awk '{print $1 " -> " $9}' ~/cloud-labs/logs/server-access.log
# Result:
192.168.1.100 -> 1234
192.168.1.101 -> 567
192.168.1.102 -> 89
192.168.1.100 -> 2345
192.168.1.103 -> 123
192.168.1.101 -> 1567
192.168.1.104 -> 4532
192.168.1.102 -> 45
192.168.1.105 -> 12
192.168.1.100 -> 987

**2. Count requests per IP:**
```bash
# Command:
awk '{print $1}' ~/cloud-labs/logs/server-access.log | sort | uniq -c
# Result (top 3):
 3 192.168.1.100
      2 192.168.1.101
      2 192.168.1.102

**3. Calculate average response size:**
```bash
# Command:
      awk '{sum += $10; count++} END {print "Average:", sum/count}' ~/cloud-labs/logs/server-access.log
# Result:
0
```

**4. List all 4xx and 5xx errors:**
```bash
# Command:
awk '$9 ~ /^[45][0-9][0-9]$/ {print $1}' ~/cloud-labs/logs/server-access.log | sort | uniq -c

# Result:
1 192.168.1.101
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
sed -i.bak 's/ssl=false/ssl=true/' ~/cloud-labs/config-dev.txt
# Result:
enable_ssl=true
```

**3. Change log level to ERROR:**
```bash
# Command:
sed -i.bak 's/INFO/ERROR/' ~/cloud-labs/config-dev.tx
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
tail -n +2 ~/cloud-labs/instances.csv | grep running | cut -d',' -f1,2
# Result:
i-0a1b2c3d4e5,t2.micro
i-2c3d4e5f6g7,t3.medium
i-3d4e5f6g7h8,m5.large
i-4e5f6g7h8i9,t2.micro
```

**2. Calculate total hourly cost of running instances:**
```bash
# Command:
tail -n +2 ~/cloud-labs/instances.csv | grep running | cut -d',' -f5 | awk '{sum += $1} END {print sum}'

# Result: $____0.1608_________ /hour
```

**Screenshot 3: cut operations**
![cut results](screenshots/03-cut-extraction.png)

---

## Part 4: JSON Processing with jq

### Task 4: AWS Instance JSON Analysis

**1. List all instance IDs and names:**
```bash
# Command:
jq '.Reservations[].Instances[] | {id: .InstanceId, name: (.Tags[] | select(.Key=="Name") | .Value)}' ~/cloud-labs/ec2-instances.json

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
jq '.Reservations[].Instances[] | select(.State.Name=="running") | .InstanceId' ~/cloud-labs/ec2-instances.json

# Result:
"i-0a1b2c3d4e5"
"i-2c3d4e5f6g7"
```

**3. Count instances per environment:**
```bash
# Command:
jq '[.Reservations[].Instances[] 
    | .Tags[] 
    | select(.Key=="Environment") 
    | .Value] 
    | group_by(.) 
    | map({environment: .[0], count: length})' ~/cloud-labs/ec2-instances.json

# Result:
Production: __2___
Staging: __1___
```

**4. Production instance IDs only:**
```bash
# Command:
jq '.Reservations[].Instances[] 
    | select(.Tags[] | select(.Key=="Environment" and .Value=="production")) 
    | .InstanceId' ~/cloud-labs/ec2-instances.json

# Result:
"i-0a1b2c3d4e5"
"i-2c3d4e5f6g7"
```

**Screenshot 4: jq JSON processing**
![jq results](screenshots/04-jq-processing.png)

---

## Part 5: EC2 Status Check Script

### Task 5: Script Enhancement

**Enhanced script location:** ~/cloud-labs/scripts/check-instances.sh


**New features added:**
- [ ] Command-line argument for filename
- [ ] Error handling for empty file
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
 Report Generated: Wed Feb 11 13:05:36 UTC 2026
=========================================
```

**Screenshot 5: Enhanced EC2 status script**
![EC2 script](screenshots/05-ec2-status-script.png)

---

## Part 6: Log Rotation Script

### Task 6: Log Rotation Enhancements

**Modified script location:** _~/cloud-labs/scripts/rotate-logs.sh


**Enhancements made:**
- [ ] Days to keep as argument
- [ ] Email notification simulation
- [ ] Rotation summary report

**Script execution:**
```bash
# Command:
~/cloud-labs/scripts/rotate-logs.sh 7
# Output:

[ec2-user@ip-172-31-28-173 ~]$ ~/cloud-labs/scripts/rotate-logs.sh 7
Starting log rotation...
Log directory: /home/ec2-user/cloud-labs/logs
Archive directory: /home/ec2-user/cloud-labs/logs/archive
Keeping logs newer than 7 days


Log rotation complete.

Archived logs:
total 0

**Screenshot 6: Log rotation script output**
![Log rotation](screenshots/06-log-rotation.png)

---

## Part 7: CloudWatch Logs Analysis

### Task 7: Analysis Script

**Script name:** ___________________________

**Script content:**
```bash
#!/bin/bash
# CloudWatch Log Analyzer







```

**Execution results:**

**1. Log entries by level:**
```
 3 DEBUG
      2 ERROR
     10 INFO
      1 WARN

**2. Slow requests (>100ms):**
```
2026-01-14T08:00:00.145Z DEBUG [Database] Query executed in 15ms
2026-01-14T08:00:10.489Z DEBUG [Database] Query executed in 28ms
2026-01-14T08:00:15.678Z ERROR [Database] Connection timeout after 5000ms
2026-01-14T08:00:15.682Z INFO [RequestHandler] Response sent: 500 Internal Server Error (5004ms)
2026-01-14T08:00:30.923Z DEBUG [Database] Query executed in 31ms

**3. All errors with timestamps:**
```
2026-01-14T08:00:10.495Z INFO [RequestHandler] Response sent: 200 OK (39ms)
2026-01-14T08:00:15.678Z ERROR [Database] Connection timeout after 5000ms
2026-01-14T08:00:15.680Z ERROR [RequestHandler] Request failed: Database unavailable
2026-01-14T08:00:15.682Z INFO [RequestHandler] Response sent: 500 Internal Server Error (5004ms)

**4. Summary report:**
```
Summary Report
--------------
Total log entries analyzed: 16
Log levels observed:
- INFO: 10
- DEBUG: 3
- WARN: 1
- ERROR: 2

Two ERROR events were detected related to database connectivity.
One slow request was identified with a response time greater than 5000ms.
Additional log entries containing response times below the threshold were also observed.

```

**Screenshot 7: CloudWatch analysis script**
![CloudWatch analysis](screenshots/07-cloudwatch-analysis.png)

---

## Part 8: Cost Analysis Script

### Task 8: Cost Reporting

**Script name:** ___________________________

**1. Total cost by service:**
```
Service          Total Cost
_______________________________
EC2              $_____385.75________
S3               $______138.6_______
RDS              $_____269.25________
Lambda           $_____27.8________
CloudFront       $______22.4_______
```

**2. Cost trend:**
```
Date         Total Cost    Change
__2026-01-01   $260.55       N/A___________________________________________________________
__2026-01-02   $281.60       +$21.05___________________________________________________________
__2026-01-03   $301.65       +$20.05___________________________________________________________
```

**3. Services exceeding threshold (>$100):**
```
______RDS 269.25
S3 138.6
EC2 385.75_______________________________________________________
_____________________________________________________________
```

**4. Recommendations:**
```
_Review EC2 instance sizes and usage to identify potential cost savings
Evauluate RDS usage and consider reserved instances for predictable workloads
Review S3 storage usage and apply lifecycle policies to reduce long term storage costs_
```

**Screenshot 8: Cost analysis report**
![Cost report](screenshots/08-cost-report.png)

---

## Part 9: Deployment Pipeline Script

### Task 9: Deployment Script Enhancements

**Enhanced script location:** ~/cloud-labs/scripts/deploy.sh staging v1.2.3
_____________________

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
NOTIFICATION] Deployment started for staging version v1.2.3
[2026-02-11 14:37:49] =========================================
[2026-02-11 14:37:49]  Deployment Started
[2026-02-11 14:37:49] =========================================
[2026-02-11 14:37:49] Environment: staging
[2026-02-11 14:37:49] Version: v1.2.3
[2026-02-11 14:37:49]
[2026-02-11 14:37:49] Running pre-deployment checks...
[2026-02-11 14:37:49] Available disk space: 6.4G
[2026-02-11 14:37:49] Application is not running
```

**Rollback test:**
```bash
# Command:
./deploy.sh staging bad-version

# Output:
[ERROR] Deployment failed
[2026-02-11 16:20:42] Rolling back deployment in staging environment...
[2026-02-11 16:20:43] Rollback completed successfully

**Screenshot 9: Deployment script execution**
![Deployment](screenshots/09-deployment-script.png)

---

## Code Repository

**All scripts location:** ________~/cloud-labs/scripts___________________

**Script inventory:**
1. _____analyze cloudwatch__________________________________________
2. _____check-instances.sh__________________________________________
3. ______deploy.sh_________________________________________
4. ______rotate-logs.sh_________________________________________
5. _______________________________________________

---

## Reflection Questions

### 1. When would you use awk vs sed vs cut for text processing?

**Your answer:**
```
_____________________________________________________________
_____________________________________________________________
_____________________________________________________________
_____________________________________________________________
```

### 2. Why is jq essential for cloud engineering with AWS CLI?

**Your answer:**
```
_____________________________________________________________
_____________________________________________________________
_____________________________________________________________
```

### 3. What are the benefits of shell scripts over manual commands?

**Your answer:**
```
_____________________________________________________________
_____________________________________________________________
_____________________________________________________________
_____________________________________________________________
```

### 4. How does log rotation prevent disk space issues?

**Your answer:**
```
_____________________________________________________________
_____________________________________________________________
_____________________________________________________________
```

### 5. Describe a real deployment pipeline you'd build for a cloud application.

**Your answer:**
```
_____________________________________________________________
_____________________________________________________________
_____________________________________________________________
_____________________________________________________________
_____________________________________________________________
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
| awk text processing | ___/5 | ___/5 | +___ |
| sed transformations | ___/5 | ___/5 | +___ |
| jq JSON processing | ___/5 | ___/5 | +___ |
| Shell scripting | ___/5 | ___/5 | +___ |
| Log analysis | ___/5 | ___/5 | +___ |
| Automation mindset | ___/5 | ___/5 | +___ |
| Cloud operations | ___/5 | ___/5 | +___ |

---

## Real-World Applications

**How will you apply these skills in your cloud engineering work?**

1. _______________________________________________________________
2. _______________________________________________________________
3. _______________________________________________________________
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
