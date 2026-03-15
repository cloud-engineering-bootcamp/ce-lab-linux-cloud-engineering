# Lab Solution: Linux for Cloud Engineering

**Student Name:** Rizwan
**Date:** 15.03.2026
**Lab Completion Time:** 100 minutes

---
# Scenario 6: Environment Configuration
**Date:** 2026-03-15  **Instance:** 100.53.186.131

---

## What Was Configured

### 1. Temporary Variable (session only)
```bash
export MY_VAR="bootcamp-week2"
echo $MY_VAR   # → bootcamp-week2
```
- Lives only in the current shell session
- Disappears when you log out
- `export` makes it available to child processes (subshells, scripts)

---

### 2. App Config File (`~/.app_config`)
```bash
cat > ~/.app_config << 'EOF'
export APP_ENV="production"
export APP_PORT="8080"
export APP_LOG_LEVEL="info"
export DB_HOST="localhost"
export DB_PORT="5432"
export BOOTCAMP_NAME="week2-ec2"
export INSTANCE_IP="100.53.186.131"
EOF
```
Sourced in `.bashrc` with: `. ~/.app_config`

> Separating app config from `.bashrc` is best practice — keeps concerns separate and lets you `source` it in scripts independently.

---

### 3. `.bashrc` Additions

```bash
# Source app config
if [ -f ~/.app_config ]; then
    . ~/.app_config
fi

# Aliases
alias ll='ls -lah'              # Long list, hidden files, human sizes
alias la='ls -lah'
alias ..='cd ..'
alias ...='cd ../..'
alias ports='ss -tuln'          # Show open ports
alias myip='curl -s ifconfig.me'       # Show public IP
alias logs='sudo journalctl -f'        # Follow system logs
alias nginx-log='sudo tail -f /var/log/nginx/access.log'
alias nginx-err='sudo tail -f /var/log/nginx/error.log'
alias nginx-reload='sudo nginx -t && sudo systemctl reload nginx'
alias reload='source ~/.bashrc && echo "~/.bashrc reloaded"'

# PATH extension
export PATH=$PATH:$HOME/scripts

# Persistent variables
export MY_VAR="bootcamp-week2"
export EDITOR="nano"

# Better history
export HISTSIZE=10000
export HISTFILESIZE=20000
export HISTTIMEFORMAT="%F %T "   # Timestamps in history
```

Apply changes without logging out:
```bash
source ~/.bashrc    # or shorthand: . ~/.bashrc
```

---

### 4. Custom Scripts Directory + Script

```bash
mkdir -p ~/scripts
# ~/scripts is now in PATH — scripts run from anywhere
```

**`~/scripts/sysinfo.sh`** output:
```
=============================
 System Info: ip-172-31-21-229.ec2.internal
=============================
Date    : Sun Mar 15 14:00:55 UTC 2026
Uptime  : up 14 minutes
CPU Load: 0.08 0.09 0.03
Memory  : 206Mi/916Mi used
Disk    : 1.7G/8.0G (21%) used
IP Priv : 172.31.21.229
IP Pub  : 100.53.186.131
=============================
```

Run from anywhere: `sysinfo.sh` (no path needed — it's in `$PATH`)

---

## Verification

```bash
$ alias | grep -E 'll=|ports=|myip='
alias ll='ls -lah'
alias myip='curl -s ifconfig.me'
alias ports='ss -tuln'

$ echo $PATH
/home/ec2-user/.local/bin:/home/ec2-user/bin:/usr/local/bin:/usr/bin:
/usr/local/sbin:/usr/sbin:/home/ec2-user/scripts   ← added

$ echo $APP_ENV $APP_PORT $MY_VAR
production 8080 bootcamp-week2
```

---

## How `env`, `export`, `source` Work

| Concept | Command | Explanation |
|---------|---------|-------------|
| View all vars | `env` | Prints every exported environment variable |
| View one var | `echo $PATH` | `$VAR` expands the variable's value |
| Set (current shell only) | `MY_VAR=value` | Sets var, not exported to children |
| Set + export to children | `export MY_VAR=value` | Subshells/scripts can see it |
| Persist across sessions | `echo 'export X=y' >> ~/.bashrc` | Appended to startup file, loads on login |
| Apply file immediately | `source ~/.bashrc` or `. ~/.bashrc` | Runs the file in the **current** shell (not a subshell) |

### Why `source` matters
```bash
./script.sh          # Runs in a subshell — env changes don't affect parent
source script.sh     # Runs in current shell — env changes persist
```

### Variable Scoping
```bash
MY_VAR="hello"       # Only this shell
export MY_VAR        # Now available to child processes
bash -c 'echo $MY_VAR'   # → hello (child can see it)
unset MY_VAR         # Remove from environment
```

---

## Files Modified

| File | Purpose |
|------|---------|
| `~/.bashrc` | Runs on every interactive bash session — aliases, exports, PATH |
| `~/.app_config` | App-specific env vars, sourced by `.bashrc` |
| `~/scripts/sysinfo.sh` | Custom system info script (executable, in PATH) |

---

# Scenario 5: Resource Management Report
**Date:** 2026-03-15  **Instance:** 100.53.186.131 (Amazon Linux 2023)

---

## System Load

```bash
$ uptime
13:58:13 up 11 min,  0 users,  load average: 0.06, 0.08, 0.02
```

| Metric | Value | Interpretation |
|--------|-------|----------------|
| Uptime | 11 min | Recently rebooted |
| Load avg (1m) | 0.06 | Near idle |
| Load avg (5m) | 0.08 | Near idle |
| Load avg (15m) | 0.02 | Near idle |

> Load average represents queued CPU work. On a 2-vCPU system, values below **2.0** are healthy. This instance is essentially idle.

---

## CPU Usage

```bash
$ top -bn1 | head -5
```
```
Tasks: 109 total,   1 running, 108 sleeping,   0 zombie
%Cpu(s):  0.0 us,  3.1 sy,  0.0 ni, 96.9 id,  0.0 wa
```

| Metric | Value | Meaning |
|--------|-------|---------|
| `us` (user) | 0.0% | Application code CPU |
| `sy` (system) | 3.1% | Kernel/OS overhead |
| `id` (idle) | 96.9% | CPU available |
| `wa` (iowait) | 0.0% | No disk bottleneck |

---

## Memory Usage

```bash
$ free -h
```
```
               total    used    free   buff/cache   available
Mem:           916Mi   183Mi   377Mi        355Mi       596Mi
Swap:             0B      0B      0B
```

| Category | Value | Notes |
|----------|-------|-------|
| Total RAM | 916 MiB | ~1 GB instance |
| Used | 183 MiB (20%) | Very low |
| Buff/Cache | 355 MiB | OS file cache — reclaimed if needed |
| Available | 596 MiB | Effectively free |
| Swap | 0 B | None configured — risk if RAM fills up |

> **Recommendation:** Add a swap file as safety net (no performance cost when unused):
> ```bash
> sudo fallocate -l 1G /swapfile
> sudo chmod 600 /swapfile
> sudo mkswap /swapfile
> sudo swapon /swapfile
> ```

---

## Top Processes by Memory

```bash
$ ps aux --sort=-%mem | head -15
```

| Process | PID | %MEM | RSS | Notes |
|---------|-----|------|-----|-------|
| amazon-ssm-agent | 1569 | 2.0% | 18.8 MB | AWS Systems Manager |
| systemd (init) | 1 | 1.8% | 17.8 MB | PID 1 — system init |
| systemd-journald | 829 | 1.6% | 15.7 MB | Log collection daemon |
| systemd-resolved | 1263 | 1.6% | 15.0 MB | DNS resolver |
| systemd-udevd | 1239 | 1.2% | 11.6 MB | Device manager |
| sshd | 1573 | 1.0% | 10.2 MB | SSH server |
| nginx | — | 0.9% | ~8 MB | Web server (2 workers) |

> **Largest consumer:** `amazon-ssm-agent` at 18.8 MB RSS. All values are normal for a fresh instance.

---

## Top Processes by CPU

```bash
$ ps aux --sort=-%cpu | head -10
```

| Process | %CPU | Notes |
|---------|------|-------|
| systemd (user session) | 7.0% | Transient — spawned by our SSH session |
| sshd | 0.5% | Handling current connection |
| systemd (PID 1) | 0.2% | Init — minimal |
| All others | 0.0% | Idle |

> CPU is 96.9% idle. No runaway processes detected.

---

## Disk Usage

```bash
$ df -h
```

| Filesystem | Size | Used | Avail | Use% | Mount |
|------------|------|------|-------|------|-------|
| /dev/nvme0n1p1 | 8.0G | **1.7G** | 6.4G | **21%** | / |
| /dev/nvme0n1p128 | 10M | 1.3M | 8.7M | 13% | /boot/efi |

### Disk Usage by Directory (`/var`)

```bash
$ sudo du -h --max-depth=1 /var/ | sort -h
```

| Dir | Size | Notes |
|-----|------|-------|
| `/var/cache` | 128 MB | DNF package cache (largest) |
| `/var/lib` | 36 MB | RPM database, service state |
| `/var/log` | 17 MB | System logs |
| `/var/log/journal` | 16 MB | systemd journal (biggest log) |
| `/var/log/cloud-init.log` | 148 KB | Boot provisioning log |

---

## Large Files Found

```bash
$ sudo find / -type f -size +10M 2>/dev/null | xargs ls -lh | sort -k5 -rh
```

| File | Size | Notes |
|------|------|-------|
| `/usr/lib/locale/locale-archive` | **214 MB** | Language locale data (system package) |
| `/var/cache/dnf/amazonlinux-filenames.solvx` | 50 MB | DNF package index cache |
| `/var/cache/dnf/repodata/filelists.xml.gz` | 49 MB | DNF repo metadata |
| `/usr/bin/ssm-agent-worker` | 27 MB | SSM binary |
| `/usr/bin/ssm-document-worker` | 25 MB | SSM binary |
| `/boot/initramfs-*.img` | 20 MB | Boot ramdisk image |
| `/usr/lib/python3.9/awscli/ac.index` | 18 MB | AWS CLI autocomplete index |

> **None of these should be deleted** — all are system/AWS components.

---

## Cleanup Performed

### DNF Cache (Amazon Linux equivalent of `apt clean`)

```bash
$ sudo du -sh /var/cache/dnf/   →  127M
$ sudo dnf clean all             →  17 files removed
$ sudo dnf autoremove -y         →  Nothing to remove
```

| Command | Ubuntu Equivalent | Result |
|---------|-------------------|--------|
| `sudo dnf clean all` | `sudo apt clean` | Removed 127 MB of cached packages |
| `sudo dnf autoremove -y` | `sudo apt autoremove` | No orphaned packages |

> **Space saved: ~127 MB** (DNF cache cleared)

---

## Zombie Processes

```bash
$ ps aux | awk '$8 == "Z"'
```
**Result: 0 zombie processes** — clean process table.

> A zombie process is one that has finished but whose parent hasn't read its exit status yet. Harmless in small numbers, but many zombies indicate a bug in a parent process.

---

## Network Connections

```bash
$ ss -s
Total: 140
TCP: 5 (estab 1, closed 0, orphaned 0, timewait 0)
```

| Type | Count | Notes |
|------|-------|-------|
| Total sockets | 140 | Normal for this service count |
| TCP established | 1 | Our SSH session |
| TCP timewait | 0 | No recent closed connections lingering |

---

## Optimization Recommendations

| Priority | Issue | Action |
|----------|-------|--------|
| **High** | No swap configured | Add 1GB swapfile — prevents OOM kills if RAM fills |
| Medium | Journal logs growing (16 MB) | Set size limit: `sudo journalctl --vacuum-size=100M` |
| Low | SSM agent failing (no IAM role) | Attach IAM role or disable SSM if unused |
| Low | Locale archive is 214 MB | Can trim unused locales: `sudo localectl set-locale LANG=en_US.UTF-8` |

---

## Commands Quick Reference

```bash
# Real-time process monitor (interactive)
top                              # Built-in, always available
htop                             # Nicer UI — install with: sudo dnf install htop -y

# Snapshot views
ps aux --sort=-%mem | head -10   # Top memory consumers
ps aux --sort=-%cpu | head -10   # Top CPU consumers

# Disk
df -h                            # Filesystem free space
du -sh /var/log/*                # Size of each log file
du -h --max-depth=1 /var/ | sort -h  # Dir sizes, smallest→largest

# Find large files
sudo find / -type f -size +100M -not -path '/proc/*' 2>/dev/null

# Cleanup (Amazon Linux)
sudo dnf clean all               # Clear package cache
sudo dnf autoremove -y           # Remove orphaned packages

# System load
uptime                           # Load averages (1, 5, 15 min)
```

---

# Scenario 4: Web Server Setup
**Date:** 2026-03-15
**URL:** http://100.53.186.131
**Status:** Live (HTTP 200)

---

## Steps Performed

### 1. Update Packages
```bash
sudo dnf update -y          # Amazon Linux uses dnf, NOT apt
```
> `dnf` = Dandified YUM — the package manager for RHEL/Amazon Linux. Equivalent to `apt` on Ubuntu.

### 2. Install Nginx
```bash
sudo dnf install nginx -y
```
Installed: `nginx-1.28.2` + `nginx-core`, `nginx-filesystem`, `nginx-mimetypes`

### 3. Start and Enable Nginx
```bash
sudo systemctl start nginx    # Start the service now
sudo systemctl enable nginx   # Auto-start on every boot
```
- `start` = runs immediately
- `enable` = creates symlink in `/etc/systemd/system/multi-user.target.wants/`

### 4. Create Custom Page

**Web root on Amazon Linux:** `/usr/share/nginx/html/` (not `/var/www/html/`)

```bash
sudo tee /usr/share/nginx/html/index.html > /dev/null << 'EOF'
<!DOCTYPE html>
...custom HTML...
EOF
```
> `tee` reads stdin and writes to file. Redirecting to `/dev/null` suppresses console output.

### 5. Set File Permissions
```bash
sudo chown -R nginx:nginx /usr/share/nginx/html/
sudo chmod -R 755 /usr/share/nginx/html/
```

| Command | Meaning |
|---------|---------|
| `chown -R nginx:nginx` | Set owner=nginx, group=nginx recursively (`-R`) |
| `chmod -R 755` | `rwxr-xr-x` — owner can write, everyone can read/execute |

> Amazon Linux uses `nginx` user (not `www-data` like Ubuntu)

### 6. Test Configuration + Reload
```bash
sudo nginx -t               # Dry-run: validate nginx.conf syntax
sudo systemctl reload nginx # Graceful reload (no dropped connections)
```

Output:
```
nginx: the configuration file /etc/nginx/nginx.conf syntax is ok
nginx: configuration file /etc/nginx/nginx.conf test is successful
```

---

## Verification

```bash
# From local machine
curl -I http://100.53.186.131/
```
```
HTTP Status:  200
Content-Type: text/html
Size:         2973 bytes
Response:     0.224s
```

### Access Log Entry
```
91.35.29.103 - - [15/Mar/2026:13:56:24 +0000] "GET / HTTP/1.1" 200 2973 "-" "curl/8.7.1"
```
Format: `IP - user [timestamp] "request" status bytes referrer agent`

---

## Nginx Configuration (/etc/nginx/nginx.conf)

```nginx
user nginx;                          # Worker process runs as this user
worker_processes auto;               # One worker per CPU core

error_log /var/log/nginx/error.log notice;

http {
    log_format main '$remote_addr - $remote_user [$time_local] "$request" '
                    '$status $body_bytes_sent "$http_referer" '
                    '"$http_user_agent"';

    access_log /var/log/nginx/access.log main;
    keepalive_timeout 65;

    server {
        listen       80;             # Listen on port 80 (HTTP)
        server_name  _;              # Match any hostname
        root         /usr/share/nginx/html;   # Web root directory

        error_page 404 /404.html;   # Custom 404 page
        error_page 500 502 503 504 /50x.html; # Server error pages
    }
}
```

## Log Monitoring
```bash
# Watch access log in real time
sudo tail -f /var/log/nginx/access.log

# Watch error log in real time
sudo tail -f /var/log/nginx/error.log

# Filter for specific status codes
sudo tail -f /var/log/nginx/access.log | grep " 404 "
sudo tail -f /var/log/nginx/access.log | grep " 500 "
```

---

## Ubuntu vs Amazon Linux Differences

| Task | Ubuntu | Amazon Linux 2023 |
|------|--------|-------------------|
| Package manager | `apt` | `dnf` |
| Update packages | `sudo apt update` | `sudo dnf update -y` |
| Install nginx | `sudo apt install nginx -y` | `sudo dnf install nginx -y` |
| Web root | `/var/www/html/` | `/usr/share/nginx/html/` |
| Web user | `www-data` | `nginx` |
| Firewall | `ufw` | `firewall-cmd` (or AWS SG) |

---

# Scenario 3: Log Analysis Report
**Date:** 2026-03-15
**Instance:** 100.53.186.131 (Amazon Linux 2023)
**Analyst:** ec2-user

---

## Root Cause Summary

| # | Finding | Severity | Impact |
|---|---------|----------|--------|
| 1 | Two failed SSH login attempts using wrong username (`ubuntu`) | Low | None — key-auth blocked them |
| 2 | `amazon-ssm-agent` misconfigured — no IAM role attached | Medium | SSM features unavailable |
| 3 | CPU hardware vulnerabilities (Spectre/MDS) not fully mitigated | Low | Inherent to shared cloud hardware |
| 4 | `rngd` hardware RNG failed to initialize | Low | Falls back to software entropy |
| 5 | No `/var/log/syslog` or `/var/log/auth.log` | Info | Amazon Linux uses `journald` + `/var/log/secure` |

> **Application intermittent failure:** No application is currently deployed on this instance. The instance is clean with no app errors — deploy the application to investigate app-level failures.

---

## 1. Log Directory Structure

```bash
$ ls -lh /var/log/
```

| Log File/Dir | Purpose |
|--------------|---------|
| `/var/log/audit/audit.log` | SELinux + sudo + auth audit trail |
| `/var/log/secure` | SSH auth events (equiv. of auth.log on Ubuntu) |
| `/var/log/cloud-init.log` | Boot provisioning log |
| `/var/log/cloud-init-output.log` | Stdout of cloud-init scripts |
| `/var/log/dnf.log` | Package install/update history |
| `/var/log/journal/` | systemd journal (main log store) |
| `/var/log/btmp` | Failed login attempts |
| `/var/log/wtmp` | Login/logout history |

> **Note:** Amazon Linux 2023 does NOT have `/var/log/syslog` or `/var/log/auth.log`.
> Use `journalctl` and `/var/log/secure` instead.

---

## 2. Authentication Failures

```bash
$ sudo lastb        # Failed login attempts
$ sudo grep 'Failed password' /var/log/secure
$ sudo grep 'Invalid user' /var/log/secure
```

**Result:**
```
ubuntu   ssh:notty    91.35.29.103     Sun Mar 15 13:49 (00:00)
ubuntu   ssh:notty    91.35.29.103     Sun Mar 15 13:49 (00:00)
```

| Field | Value |
|-------|-------|
| Attacker IP | `91.35.29.103` (your own machine — this was our earlier test) |
| Attempted user | `ubuntu` (wrong — this is Amazon Linux, not Ubuntu) |
| Count | 2 attempts |
| Outcome | Blocked — SSH key authentication required |

> `/var/log/secure` had no entries because the failures happened before key exchange.
> `btmp` (binary failed login log) captured them — read with `lastb`.

---

## 3. System Errors from Journal

```bash
$ sudo journalctl -p err -n 40 --no-pager
$ sudo dmesg --level=err,warn
```

### Error 1 — SSM Agent: No IAM Role (Medium Severity)
```
ERROR EC2RoleProvider Failed to connect to Systems Manager with SSM role credentials.
AccessDeniedException: Systems Manager's instance management role is not configured
for account: 677746514416
```
- **Cause:** No IAM instance profile attached to this EC2 instance
- **Fix:** Attach an IAM role with `AmazonSSMManagedInstanceCore` policy in EC2 console

### Error 2 — rngd: Hardware RNG Init Failed (Low Severity)
```
[hwrng]: Initialization Failed
```
- **Cause:** Virtualized EC2 hardware exposes no physical HWRNG device
- **Impact:** Falls back to software entropy (`/dev/urandom`) — normal in cloud VMs

### Error 3 — RETBleed / Spectre / MDS CPU Vulnerabilities (Low Severity)
```
RETBleed: WARNING: Spectre v2 mitigation leaves CPU vulnerable to RETBleed attacks
MDS CPU bug present and SMT on, data leak possible
MMIO Stale Data CPU bug present and SMT on, data leak possible
```
- **Cause:** Intel Xeon Platinum 8259CL has known microarchitectural vulnerabilities
- **Impact:** These are kernel-level warnings — expected on shared AWS hardware
- **Fix:** AWS mitigates at hypervisor level; these warnings are informational

### Error 4 — acpi PNP0A03 (Very Low Severity)
```
acpi PNP0A03:00: fail to add MMCONFIG information
```
- **Cause:** Virtual PCI bridge doesn't expose extended config space
- **Impact:** None — ACPI falls back gracefully

---

## 4. Error Count Summary

```bash
$ sudo journalctl -p err --no-pager | grep -oP '(?<=: )[A-Z_]+' | sort | uniq -c | sort -rn
```

| Count | Error Type | Source |
|-------|-----------|--------|
| 3 | `AccessDeniedException` / credential errors | amazon-ssm-agent |
| 1 | `RETBleed WARNING` | kernel (Spectre) |
| 1 | `Initialization Failed` | rngd |
| 1 | `fail to add MMCONFIG` | ACPI/kernel |

---

## 5. Pattern Analysis

```bash
$ sudo journalctl -b --no-pager | grep -iE 'error|fail|warn' | grep -v 'sudo|audit'
```

**Pattern observed:** All errors occur at **boot time** (13:46:xx), not intermittently:

```
13:46:34  kernel: RETBleed WARNING         ← boot
13:46:35  rngd: Initialization Failed      ← boot
13:46:42  ssm-agent: no IAM role           ← boot (persists)
13:46:44  ssm-agent: AccessDeniedException ← boot (persists)
```

> No runtime errors after boot. The system is stable.

---

## 6. Real-time Log Watching

```bash
# Watch all logs live
sudo journalctl -f

# Watch only errors live
sudo journalctl -f -p err

# Watch a specific service live
sudo journalctl -f -u amazon-ssm-agent

# Watch SSH auth events
sudo tail -f /var/log/secure
```

---

## Commands Reference (Amazon Linux 2023 vs Ubuntu)

| Ubuntu Command | Amazon Linux 2023 Equivalent | Notes |
|----------------|------------------------------|-------|
| `sudo tail -f /var/log/syslog` | `sudo journalctl -f` | No syslog file |
| `sudo less /var/log/auth.log` | `sudo less /var/log/secure` | Different path |
| `sudo grep "Failed" /var/log/auth.log` | `sudo grep "Failed" /var/log/secure` | |
| `sudo grep "ERROR" /var/log/syslog` | `sudo journalctl -p err --no-pager` | |
| `netstat -tuln` | `ss -tuln` | netstat deprecated |

---

## Recommendations

| Priority | Action |
|----------|--------|
| Medium | Attach IAM role with `AmazonSSMManagedInstanceCore` to enable SSM |
| Low | CPU warnings are expected — no action needed |
| Low | `rngd` hardware failure is expected on VMs — no action needed |
| Info | Monitor `/var/log/secure` for repeated SSH brute force attempts |

---

# System Inventory Report
**Date:** 2026-03-15
**Instance Public IP:** 100.53.186.131
**Collected by:** ec2-user

---

## 1. Operating System

| Field | Value |
|-------|-------|
| OS | Amazon Linux 2023.10.20260302 |
| Kernel | 6.1.163-186.299.amzn2023.x86_64 |
| Architecture | x86_64 |
| Hostname | ip-172-31-21-229.ec2.internal |
| Support End | 2029-06-30 |

```bash
$ uname -a
Linux ip-172-31-21-229.ec2.internal 6.1.163-186.299.amzn2023.x86_64 #1 SMP PREEMPT_DYNAMIC Tue Feb 24 16:35:42 UTC 2026 x86_64 x86_64 x86_64 GNU/Linux

$ cat /etc/os-release
NAME="Amazon Linux"
VERSION="2023"
PRETTY_NAME="Amazon Linux 2023.10.20260302"
```

---

## 2. CPU

| Field | Value |
|-------|-------|
| Model | Intel(R) Xeon(R) Platinum 8259CL CPU @ 2.50GHz |
| Architecture | x86_64 |
| vCPUs | 2 |
| Cores per socket | 1 |
| Threads per core | 2 (Hyper-Threading enabled) |
| Sockets | 1 |

> 1 physical core with 2 threads = 2 vCPUs (typical of t3/t3a instance types).

---

## 3. Memory

```
               total        used        free      shared  buff/cache   available
Mem:           916Mi       169Mi       524Mi       0.0Ki       223Mi       616Mi
Swap:             0B          0B          0B
```

| Type | Total | Used | Free | Available |
|------|-------|------|------|-----------|
| RAM | 916 MiB | 169 MiB (18%) | 524 MiB | 616 MiB |
| Swap | 0 B | 0 B | 0 B | — |

> No swap configured. Memory usage is low at ~18%.

---

## 4. Disk Usage

```bash
$ df -h
Filesystem        Size  Used Avail Use% Mounted on
/dev/nvme0n1p1    8.0G  1.6G  6.4G  20% /
/dev/nvme0n1p128   10M  1.3M  8.7M  13% /boot/efi
tmpfs             459M     0  459M   0% /dev/shm
tmpfs             184M  432K  183M   1% /run
```

| Filesystem | Size | Used | Available | Use% | Mount |
|------------|------|------|-----------|------|-------|
| /dev/nvme0n1p1 | 8.0 GB | 1.6 GB | 6.4 GB | 20% | / (root) |
| /dev/nvme0n1p128 | 10 MB | 1.3 MB | 8.7 MB | 13% | /boot/efi |

> Root EBS volume is 8 GB with 80% free — plenty of space.

---

## 5. Network Configuration

```bash
$ ip addr show
```

| Interface | IP Address | Type |
|-----------|------------|------|
| lo | 127.0.0.1/8 | Loopback |
| ens5 | 172.31.21.229/20 | Private (AWS VPC) |

- **Public IP:** 100.53.186.131 (AWS-managed, not shown in `ip addr`)
- **MTU:** 9001 (jumbo frames — standard for AWS Enhanced Networking)
- **Subnet broadcast:** 172.31.31.255
- **MAC:** 0a:ff:c0:80:1e:61

---

## 6. Open Ports

```bash
$ ss -tuln
```

| Protocol | Port | Address | Purpose |
|----------|------|---------|---------|
| TCP | 22 | 0.0.0.0 | SSH (sshd) |
| UDP | 323 | 127.0.0.1 | chrony (NTP) |
| UDP | 68 | 172.31.21.229 | DHCP client |

> Only SSH port 22 is externally open. No web/app services running yet.

---

## 7. Running Services (20 active)

```bash
$ systemctl list-units --type=service --state=running
```

| Service | Description |
|---------|-------------|
| `sshd.service` | OpenSSH server daemon |
| `amazon-ssm-agent.service` | AWS Systems Manager Agent |
| `chronyd.service` | NTP client/server (time sync) |
| `auditd.service` | Security Auditing Service |
| `systemd-networkd.service` | Network Configuration |
| `systemd-resolved.service` | DNS Name Resolution |
| `systemd-journald.service` | System Journal/Logging |
| `systemd-logind.service` | User Login Management |
| `systemd-udevd.service` | Device Event Manager |
| `dbus-broker.service` | D-Bus System Message Bus |
| `irqbalance.service` | IRQ load balancing |
| `acpid.service` | ACPI Event Daemon |
| `atd.service` | Deferred execution scheduler |
| `gssproxy.service` | GSSAPI Proxy Daemon |
| `getty@tty1.service` | Virtual console login |

> 20 services total — all system/AWS services. No application services deployed.

---

## 8. Recent System Logs

```bash
$ sudo journalctl -n 20 --no-pager
```

Key events:
```
Mar 15 13:51:52  Reached target basic.target - Basic System
Mar 15 13:51:52  Startup finished in 70ms
Mar 15 13:51:52  Started user@1000.service - User Manager for UID 1000
Mar 15 13:51:52  sshd: session opened for user ec2-user (from 91.35.29.103)
Mar 15 13:51:52  USER_LOGIN: ec2-user authenticated via SSH key
```

> System started cleanly in 70ms. No errors in logs. SSH login recorded by audit daemon.

---

## Commands Used

```bash
# OS info
uname -a
cat /etc/os-release
hostname -f

# CPU
lscpu

# Memory
free -h

# Disk
df -h

# Services
systemctl list-units --type=service --state=running

# Network
ip addr show

# Ports (modern replacement for netstat)
ss -tuln

# Logs
sudo journalctl -n 20 --no-pager
```

---

## Summary

| Category | Details |
|----------|---------|
| OS | Amazon Linux 2023 (kernel 6.1.163) |
| CPU | 2 vCPUs — Intel Xeon Platinum 8259CL @ 2.50GHz |
| Memory | 916 MiB RAM, 18% used, no swap |
| Disk | 8 GB EBS root volume, 20% used |
| Private IP | 172.31.21.229/20 |
| Public IP | 100.53.186.131 |
| Open Ports | 22 (SSH only) |
| Active Services | 20 (all system-level) |
| Log Status | Clean — no errors |
