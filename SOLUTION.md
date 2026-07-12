# Lab Solution: Linux for Cloud Engineering

**Student Name: Balint Lojt 
**Date: 12/07/2026
**Lab Completion Time:** ___________ minutes

---

## Part 1: Advanced Text Processing with awk

### Task 1: Server Log Analysis

**1. Extract unique IP addresses:**
```bash
# Command:

awk '{print $1}' ~/cloud-labs/logs/server-access.log | sort | uniq

Result:
cess.log | sort | uniq
192.168.1.100
192.168.1.101
192.168.1.102
192.168.1.103
192.168.1.104
192.168.1.105


**2. Count requests per IP:**
```bash
# Command:

 awk '{print $1}' ~/cloud-labs/logs/server-access.log | sort | uniq -c | head -n 3

# Result (top 3):

      3 192.168.1.100
      2 192.168.1.101
      2 192.168.1.102

**3. Calculate average response size:**
```bash
# Command:

 awk '{sum += $10; count++} END {print "Average:", sum/count}' ~/cloud-labs/logs/server-access.log

# Result:

Average: 0

**4. List all 4xx and 5xx errors:**
```bash
# Command:

<img width="1117" height="388" alt="01-awk-analysis" src="https://github.com/user-attachments/assets/b5c4c66c-d369-4496-94bd-3fa8f5072a0d" />

# Result:

192.168.1.101 - - [14/Jan/2026:08:00:22] "POST /api/login HTTP/1.1" 200 567
192.168.1.104 - - [14/Jan/2026:08:02:45] "GET /api/products HTTP/1.1" 200 4532
192.168.1.102 - - [14/Jan/2026:08:03:12] "DELETE /api/cart/123 HTTP/1.1" 403 45

**Screenshot 1: awk analysis results**

<img width="1117" height="388" alt="01-awk-analysis" src="https://github.com/user-attachments/assets/c6c98055-748f-4547-a571-6782482be686" />


---

## Part 2: Text Transformation with sed

### Task 2: Configuration Management

**1. Create dev configuration:**
```bash
# Commands:

sed -e 's/production/dev/' -e 's/8080/3000/' ~/cloud-labs/config.txt > ~/cloud-labs/config-dev.txt

# Verification (first 3 lines of new config):

head -n 3 ~/cloud-labs/config-dev.txt

server_name=dev-web-01
port=3000
max_connections=100

**2. Enable SSL:**
```bash
# Command:

sed -i.bak 's/enable_ssl=false/enable_ssl=true/' ~/cloud-labs/config.txt

# Result:

grep ssl ~/cloud-labs/config.txt
enable_ssl=true


**3. Change log level to ERROR:**
```bash
# Command:

sed -i 's/log_level=INFO/log_level=ERROR/' ~/cloud-labs/config.txt

# Result:

grep log_level ~/cloud-labs/config.txt
log_level=ERROR

**Screenshot 2: sed transformations**

<img width="936" height="694" alt="02-sed-config" src="https://github.com/user-attachments/assets/bc9aae53-3b70-48dc-bf90-c44ae464bc0c" />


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

**2. Calculate total hourly cost of running instances:**
```bash
# Command:

grep "running" ~/cloud-labs/instances.csv | awk -F',' '{sum += $5} END {print "Total: $" sum}'

# Result: $0.1608 /hour
```

**Screenshot 3: cut operations**
<img width="936" height="694" alt="02-sed-config" src="https://github.com/user-attachments/assets/dcc71028-d92e-4a76-a80a-10d123799c90" />




## Part 4: JSON Processing with jq

### Task 4: AWS Instance JSON Analysis

**1. List all instance IDs and names:**
```bash
# Command:

# Result:
_____________________________________________________________
_____________________________________________________________
_____________________________________________________________
```

**2. Find all running instances:**
```bash
# Command:

# Result:
_____________________________________________________________
_____________________________________________________________
```

**3. Count instances per environment:**
```bash
# Command:

# Result:
Production: _____
Staging: _____
```

**4. Production instance IDs only:**
```bash
# Command:

# Result:
_____________________________________________________________
_____________________________________________________________
```

**Screenshot 4: jq JSON processing**
![jq results](screenshots/04-jq-processing.png)

---

## Part 5: EC2 Status Check Script

### Task 5: Script Enhancement

**Enhanced script location:** ___________________________

**New features added:**
- [ ] Command-line argument for filename
- [ ] Error handling for empty file
- [ ] Cost summary calculation

**Script execution output:**
```
_____________________________________________________________
_____________________________________________________________
_____________________________________________________________
_____________________________________________________________
_____________________________________________________________
```

**Screenshot 5: Enhanced EC2 status script**
![EC2 script](screenshots/05-ec2-status-script.png)

---

## Part 6: Log Rotation Script

### Task 6: Log Rotation Enhancements

**Modified script location:** ___________________________

**Enhancements made:**
- [ ] Days to keep as argument
- [ ] Email notification simulation
- [ ] Rotation summary report

**Script execution:**
```bash
# Command:

# Output:
_____________________________________________________________
_____________________________________________________________
_____________________________________________________________
```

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
_____________________________________________________________
_____________________________________________________________
_____________________________________________________________
```

**2. Slow requests (>100ms):**
```
_____________________________________________________________
_____________________________________________________________
```

**3. All errors with timestamps:**
```
_____________________________________________________________
_____________________________________________________________
_____________________________________________________________
```

**4. Summary report:**
```
_____________________________________________________________
_____________________________________________________________
_____________________________________________________________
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
EC2              $_____________
S3               $_____________
RDS              $_____________
Lambda           $_____________
CloudFront       $_____________
```

**2. Cost trend:**
```
Date         Total Cost    Change
_____________________________________________________________
_____________________________________________________________
_____________________________________________________________
```

**3. Services exceeding threshold (>$100):**
```
_____________________________________________________________
_____________________________________________________________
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

**Enhanced script location:** ___________________________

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
