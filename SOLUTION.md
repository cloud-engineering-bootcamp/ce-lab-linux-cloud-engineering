# Lab Solution: Linux for Cloud Engineering

**Student Name:** France  
**Date:** 23 April 2026
**Lab Completion Time:** ___________ minutes

---

## Part 1: Advanced Text Processing with awk

### Task 1: Server Log Analysis

**1. Extract unique IP addresses:**
```bash
# Command:
awk '{print $1}' ~/cloud-labs/logs/server-access.log

# Result:
192.168.1.100
192.168.1.101
192.168.1.102
192.168.1.100
192.168.1.103
192.168.1.101
192.168.1.104
192.168.1.102
192.168.1.105
192.168.1.100
```

**2. Count requests per IP:**
```bash
# Command:
awk '{print $1}' ~/cloud-labs/logs/server-access.log | sort | uniq -c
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
awk '{sum += $9; count++} END {print "Average:", sum/count}' ~/cloud-labs/logs/server-access.log
# Result:
Average: 1150.1
```

**4. List all 4xx and 5xx errors:**
```bash
# Command:
awk '$8 >= 400 && $8 < 600 {print $0}' ~/cloud-labs/logs/server-access.log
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
sed -e 's/production/dev/' \
    -e 's/8080/3000/' \
    -e 's/enable_ssl=false/enable_ssl=true/' \
    -e 's/log_level=INFO/log_level=ERROR/' \
    ~/cloud-labs/config.txt > ~/cloud-labs/config-dev.txt

# Verification (first 3 lines of new config):
server_name=dev-web-01
port=3000
max_connections=100
```

**2. Enable SSL:**
```bash
# Command:
sed 's/enable_ssl=false/enable_ssl=true/' ~/cloud-labs/config.txt
# Result:
server_name=production-web-01
port=8080
max_connections=100
timeout=30
enable_ssl=true
log_level=DEBUG
backup_enabled=true
backup_path=/var/backups
```

**3. Change log level to ERROR:**
```bash
# Command:
sed  -e 's/log_level=DEBUG/log_level=ERROR/'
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
grep running ~/cloud-labs/instances.csv | cut -d',' -f1,2
# Result:
i-0a1b2c3d4e5,t2.micro
i-2c3d4e5f6g7,t3.medium
i-3d4e5f6g7h8,m5.large
i-4e5f6g7h8i9,t2.micro
```

**2. Calculate total hourly cost of running instances:**
```bash
# Command:
grep running ~/cloud-labs/instances.csv | cut -d',' -f5 | awk '{sum += $1} END {print sum}'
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
jq '.Reservations[].Instances[] | select(.State.Name=="running")' ~/cloud-labs/ec2-instances.json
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
jq -r '
.Reservations[].Instances[]
| (.Tags[] | select(.Key=="Environment") | .Value)
' ~/cloud-labs/ec2-instances.json | sort | uniq -c
# Result:
Production: 2
Staging: 1
```

**4. Production instance IDs only:**
```bash
# Command:
jq '.Reservations[].Instances[] | select(.State.Name == "running") | select(.Tags[] | select(.Key == "Environment" and .Value == "production")) | .InstanceId' ~/cloud-labs/ec2-instances.json
# Result:
"i-0a1b2c3d4e5"
"i-2c3d4e5f6g7"
```

**Screenshot 4: jq JSON processing**
![jq results](screenshots/04-jq-processing.png)

---

## Part 5: EC2 Status Check Script

### Task 5: Script Enhancement

**Enhanced script location:** /cloud-labs/scripts/check-instances.sh

**New features added:**
- [x] Command-line argument for filename
- [x] Error handling for empty file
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

No cost data available

=========================================
 Report Generated: Thu Apr 23 16:34:06 CEST 2026
========================================
```

**Screenshot 5: Enhanced EC2 status script**
![EC2 script](screenshots/05-ec2-status-script.png)

---

## Part 6: Log Rotation Script

### Task 6: Log Rotation Enhancements

**Modified script location:** ~/cloud-labs/scripts
./rotate-logs.sh

**Enhancements made:**
- [x] Days to keep as argument
- [x] Email notification simulation
- [x] Rotation summary report

**Script execution:**
```bash
# Command:
cd ~/cloud-labs/scripts
./rotate-logs.sh
# Output:
Starting log rotation...
Log directory: /Users/francesmacbook/cloud-labs/logs
Archive directory: /Users/francesmacbook/cloud-labs/logs/archive
Keeping logs newer than 3 days


Log rotation complete.

Archived logs:
total 0
```

**Screenshot 6: Log rotation script output**
![Log rotation](screenshots/06-log-rotation.png)

---

## Part 7: CloudWatch Logs Analysis

### Task 7: Analysis Script

**Script name:** cloudwatch-app.log

**Script content:**
```bash
#!/bin/bash
# CloudWatch Log Analyzer

cat > ~/cloud-labs/logs/cloudwatch-app.log << 'EOF'
2026-01-14T08:00:00.123Z INFO [RequestHandler] Request received: GET /api/users
2026-01-14T08:00:00.145Z DEBUG [Database] Query executed in 15ms
2026-01-14T08:00:00.150Z INFO [RequestHandler] Response sent: 200 OK (27ms)
2026-01-14T08:00:05.234Z INFO [RequestHandler] Request received: POST /api/login
2026-01-14T08:00:05.267Z WARN [Auth] Failed login attempt for user: admin
2026-01-14T08:00:05.270Z INFO [RequestHandler] Response sent: 401 Unauthorized (36ms)
2026-01-14T08:00:10.456Z INFO [RequestHandler] Request received: GET /api/products
2026-01-14T08:00:10.489Z DEBUG [Database] Query executed in 28ms
2026-01-14T08:00:10.495Z INFO [RequestHandler] Response sent: 200 OK (39ms)
2026-01-14T08:00:15.678Z ERROR [Database] Connection timeout after 5000ms
2026-01-14T08:00:15.680Z ERROR [RequestHandler] Request failed: Database unavailable
2026-01-14T08:00:15.682Z INFO [RequestHandler] Response sent: 500 Internal Server Error (5004ms)
2026-01-14T08:00:20.789Z INFO [HealthCheck] Health check passed
2026-01-14T08:00:30.890Z INFO [RequestHandler] Request received: GET /api/cart
2026-01-14T08:00:30.923Z DEBUG [Database] Query executed in 31ms
2026-01-14T08:00:30.930Z INFO [RequestHandler] Response sent: 200 OK (40ms)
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
2026-01-14T08:00:00.145Z DEBUG [Database] Query executed in 15ms
2026-01-14T08:00:10.489Z DEBUG [Database] Query executed in 28ms
2026-01-14T08:00:30.923Z DEBUG [Database] Query executed in 31ms
```

**3. All errors with timestamps:**
```
2026-01-14T08:00:15.678Z ERROR [Database] Connection timeout after 5000ms
2026-01-14T08:00:15.680Z ERROR [RequestHandler] Request failed: Database unavailable
```

**4. Summary report:**
```
========== Summary ==========
Total log entries:       16
Errors: 2
Warnings: 1
francesmacbook@MacBookAir scripts % 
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
EC2              $385.75
S3               $138.60
RDS              $269.25
Lambda           $27.80
CloudFront       $22.40
```

**2. Cost trend:**
```
Date         Total Cost    Change
2026-01-01 : $260.55        
2026-01-02 : $281.60        $21.05
2026-01-03 : $301.65        $20.05
```

**3. Services exceeding threshold (>$100):**
```
EC2        : $385.75
RDS        : $269.25
S3         : $138.60
```

**4. Recommendations:**
```
Optimize EC2 usage (largest cost driver, investigate idle or oversized instances)
Review RDS usage and consider scaling down or using reserved instances
Monitor S3 storage and lifecycle policies to reduce storage costs
```

**Screenshot 8: Cost analysis report**
![Cost report](screenshots/08-cost-report.png)

---

## Part 9: Deployment Pipeline Script

### Task 9: Deployment Script Enhancements

**Enhanced script location:** ~/cloud-labs/scripts
./cost-report.sh

**New features:**
- [x] Rollback capability
- [x] Notifications (simulated)
- [x] Post-deployment smoke tests
- [x] Production approval workflow

**Test deployment output:**
```bash
# Command:
./deploy.sh staging v1.2.3

# Output (first 10 lines):

```
[2026-04-24 08:52:23] =========================================
[2026-04-24 08:52:23]  Deployment Started
[2026-04-24 08:52:23] =========================================
[2026-04-24 08:52:23] Environment: staging
[2026-04-24 08:52:23] Version: v1.2.3
[2026-04-24 08:52:23] 
[2026-04-24 08:52:23] Running pre-deployment checks...
[2026-04-24 08:52:23] Available disk space: 20Gi
[2026-04-24 08:52:23] Application is not running
[2026-04-24 08:52:23] Pre-deployment checks passed


**Rollback test:**
```bash
# Command:
./deploy.sh staging v1.2.3
# Output:
[2026-04-24 09:05:25] =========================================
[2026-04-24 09:05:25]  Deployment Started
[2026-04-24 09:05:25] =========================================
[2026-04-24 09:05:25] Environment: staging
[2026-04-24 09:05:25] Version: v1.2.3
[2026-04-24 09:05:25] 
[2026-04-24 09:05:25] Running pre-deployment checks...
[2026-04-24 09:05:25] Available disk space: 20Gi
[2026-04-24 09:05:25] Application is not running
[2026-04-24 09:05:25] Pre-deployment checks passed
[2026-04-24 09:05:25] Creating backup for staging environment...
[2026-04-24 09:05:25] Backup created at: /Users/francesmacbook/cloud-labs/backups/staging-20260424-090525
[2026-04-24 09:05:26] Deploying version v1.2.3 to staging...
[2026-04-24 09:05:26]   • Pulling code from repository...
[2026-04-24 09:05:27]   • Installing dependencies...
[ERROR] Deployment step failed during dependency installation

Sending notification...
To: team@company.com
Message: Deployment failed: Deployment step failed during dependency installation

[2026-04-24 09:05:28] Rolling back deployment in staging...
[2026-04-24 09:05:30] Rollback completed
```

**Screenshot 9: Deployment script execution**
![Deployment](screenshots/09-deployment-script.png)

---

## Code Repository

**All scripts location:** ~/cloud-labs/scripts
./cost-report.sh

**Script inventory:**
1. analyze-cloudwatch.sh   
2. check-instances.sh      
3. cost-report.sh          
4. deploy.sh               
5. empty.json              
6. rotate-logs.sh

---

## Reflection Questions

### 1. When would you use awk vs sed vs cut for text processing?

**Your answer:**
```
For editing text for quick fixes. 
```

### 2. Why is jq essential for cloud engineering with AWS CLI?

**Your answer:**
```
Because of AWS CLI not giving a clean and ready to use output. Jq makes json into something that can be filtered, automated and use in scripts. 
```

### 3. What are the benefits of shell scripts over manual commands?

**Your answer:**
```
It can turn sequence of terminal commands into a repeatable automated process
```

### 4. How does log rotation prevent disk space issues?

**Your answer:**
```
It controls how large and how long the logs grow. 
```

### 5. Describe a real deployment pipeline you'd build for a cloud application.

**Your answer:**
```
I’d build a CI/CD pipeline that triggers on Git commits, runs tests and security checks, builds a container image, and deploys progressively through dev, staging, and production. Production deployments would require approval and use strategies like blue-green or canary releases, with automated health checks, monitoring, and rollback mechanisms to ensure reliability.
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
| EC2 Status Check | _/5 | ___/5 | ___/5 | ___/5 |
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
| awk text processing | 1/5 | 2/5 | +1 |
| sed transformations | 1/5 | 2/5 | +1 |
| jq JSON processing | 2/5 | 2/5 | +0 |
| Shell scripting | 1/5 | 2/5 | +1 |
| Log analysis | 2/5 | 3/5 | +1 |
| Automation mindset | 2/5 | 3/5 | +1 |
| Cloud operations | 1/5 | 2/5 | +1 |

---

## Real-World Applications

**How will you apply these skills in your cloud engineering work?**

I will use these skills to automate tasks instead of doing everything manually. For example, I can write scripts to check cloud resources, analyze logs, and track costs. This helps save time and reduces mistakes. I can also use these skills to build simple deployment processes that make releasing applications safer and more reliable.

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
