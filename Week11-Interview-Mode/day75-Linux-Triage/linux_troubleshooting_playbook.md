# Linux Troubleshooting Quick Reference Playbook

> **DevOps Winter Arc — Day 75**  
> **Category:** Linux System Administration | DevOps | SRE | Production Troubleshooting  
> **Purpose:** Diagnose Linux server issues systematically, identify root causes, restore service safely, and prevent recurrence.

---

# 1. Linux Troubleshooting Methodology

When a production Linux server experiences an issue, avoid immediately restarting services, killing processes, or deleting files.

Follow a systematic troubleshooting approach.

## 1.1 The 7-step troubleshooting process

| Step | Activity | Objective |
|---|---|---|
| 1 | Identify the symptoms | Understand what is failing |
| 2 | Check system health | Identify CPU, memory, disk, or I/O pressure |
| 3 | Inspect processes | Identify resource-consuming processes |
| 4 | Check networking | Identify port, connection, and DNS problems |
| 5 | Inspect logs | Find errors and failure messages |
| 6 | Mitigate safely | Restore service with minimal risk |
| 7 | Verify and document | Confirm recovery and prevent recurrence |

## 1.2 Initial 60-second triage

Run these commands first:

```bash
# System uptime and load average
uptime

# Number of available CPU cores
nproc

# Memory utilization
free -h

# Filesystem utilization
df -h

# Inode utilization
df -i

# Top CPU-consuming processes
ps aux --sort=-%cpu | head -n 10

# Top memory-consuming processes
ps aux --sort=-%mem | head -n 10

# Listening TCP and UDP ports
sudo ss -tulnp

# Current kernel messages
sudo dmesg -T | tail -n 30
```

**Troubleshooting objective:** Determine whether the problem is related to CPU, memory, disk, processes, networking, or the operating system.

Do not assume that the first abnormal metric is necessarily the root cause.

---

# 2. CPU and Load Average Troubleshooting

## 2.1 Important commands

| Command | Purpose |
|---|---|
| `uptime` | Display uptime and load averages |
| `nproc` | Display available CPU processing units |
| `top` | Monitor processes and CPU utilization |
| `htop` | Interactive process monitoring |
| `mpstat -P ALL 1` | Monitor individual CPU utilization |
| `vmstat 1` | Observe CPU, memory, and process activity |
| `ps aux --sort=-%cpu` | Find CPU-intensive processes |
| `pidstat 1` | Monitor process-level CPU activity |

Install optional monitoring tools on Ubuntu:

```bash
sudo apt update
sudo apt install -y htop sysstat
```

## 2.2 Understand load average

Run:

```bash
uptime
```

Example:

```text
10:30:15 up 5 days, 2 users,
load average: 0.45, 0.60, 0.72
```

The three values represent:

- First value: Average load over 1 minute.
- Second value: Average load over 5 minutes.
- Third value: Average load over 15 minutes.

Load average represents the average number of runnable tasks and tasks in uninterruptible sleep.

Tasks in uninterruptible sleep are commonly waiting for I/O.

### Compare load average with CPU cores

```bash
nproc
```

Example:

```text
4
```

| CPU cores | Load average | Initial interpretation |
|---:|---:|---|
| 4 | 0.50 | Low load |
| 4 | 2.00 | Below CPU capacity |
| 4 | 4.00 | Around CPU capacity |
| 4 | 8.00 | Possible overload |

These are rough indicators, not universal thresholds. I/O wait, CPU utilization, workload characteristics, and load trends also matter.

## 2.3 Identify CPU-intensive processes

```bash
ps aux --sort=-%cpu | head -n 10
```

Example:

```text
USER   PID  %CPU %MEM COMMAND
root  1234  95.0  2.0 python3 app.py
```

The process with PID `1234` is consuming significant CPU.

Inspect it:

```bash
ps -fp 1234
```

Inspect its threads:

```bash
ps -L -p 1234
```

Monitor continuously:

```bash
top
```

Useful `top` keys:

| Key | Function |
|---|---|
| `P` | Sort by CPU |
| `M` | Sort by memory |
| `1` | Display individual CPUs |
| `k` | Send a signal to a process |
| `q` | Quit |

Use caution with `k`; verify the PID and service before sending a signal.

## 2.4 Check CPU utilization by core

```bash
mpstat -P ALL 1
```

Important columns:

- `%usr`: CPU used by user processes.
- `%sys`: CPU used by the kernel.
- `%iowait`: CPU time spent idle while I/O is outstanding.
- `%idle`: CPU idle time.

### Common CPU troubleshooting scenarios

| Symptom | Possible cause | Investigation |
|---|---|---|
| High user CPU | Application computation or runaway loop | `top`, `pidstat` |
| High system CPU | Excessive kernel activity or system calls | `mpstat`, `top` |
| High I/O wait | Storage bottleneck | `iostat -xz 1` |
| High load but low CPU usage | I/O-blocked tasks | `vmstat`, `ps` |
| One core saturated | Single-threaded workload | `mpstat -P ALL 1` |

## 2.5 CPU troubleshooting workflow

1. Run `uptime`.
2. Check available CPU cores with `nproc`.
3. Run `top` to inspect CPU utilization.
4. Identify the process consuming the most CPU.
5. Inspect the process and its logs.
6. Determine whether the workload is expected.
7. Mitigate using an application-supported method.
8. Verify CPU and service recovery.

---

# 3. Memory Troubleshooting

## 3.1 Important commands

| Command | Purpose |
|---|---|
| `free -h` | Display memory usage |
| `top` | Monitor process memory |
| `ps aux --sort=-%mem` | Find memory-intensive processes |
| `vmstat 1` | Observe memory and swap activity |
| `pmap -x PID` | Inspect process memory mappings |
| `dmesg -T` | Inspect kernel messages |
| `journalctl -k` | Inspect kernel logs |

## 3.2 Check memory utilization

```bash
free -h
```

Example:

```text
               total   used   free   shared  buff/cache  available
Mem:           7.7Gi  2.1Gi  1.2Gi   200Mi       4.4Gi       5.1Gi
Swap:          2.0Gi     0B  2.0Gi
```

Understand the columns:

| Column | Meaning |
|---|---|
| total | Total memory |
| used | Memory currently used |
| free | Completely unused memory |
| shared | Shared memory |
| buff/cache | Buffers and filesystem cache |
| available | Estimated memory available for applications |

**Important:** Linux uses otherwise idle RAM for caching. Low `free` memory does not automatically mean memory exhaustion. Check `available`, swap activity, and system behavior.

## 3.3 Identify memory-intensive processes

```bash
ps aux --sort=-%mem | head -n 10
```

Inspect a process:

```bash
ps -p PID -o pid,ppid,%mem,%cpu,rss,vsz,cmd
```

Replace `PID` with the actual process ID.

- RSS: Resident memory currently held in physical RAM.
- VSZ: Virtual memory size.

## 3.4 Understand swap

Check swap usage:

```bash
swapon --show
```

And:

```bash
free -h
```

Swap is disk-backed memory used when RAM is insufficient or when the kernel moves less-active memory pages out of RAM.

High swap usage alone does not always indicate an active problem. Look for ongoing swapping and performance degradation.

Check memory and swap activity:

```bash
vmstat 1
```

Important columns:

- `si`: Swap-in activity.
- `so`: Swap-out activity.
- `free`: Free memory.
- `r`: Runnable processes.
- `b`: Processes blocked waiting for I/O.

Persistent nonzero swap activity combined with memory pressure may indicate a memory bottleneck.

## 3.5 Understand OOM Killer

OOM stands for Out Of Memory.

When the Linux system cannot satisfy memory requirements, the Out-Of-Memory Killer may terminate processes to protect system stability.

Check OOM events:

```bash
sudo dmesg -T | grep -i -E "oom|killed process"
```

Alternative:

```bash
sudo journalctl -k | grep -i -E "oom|killed process"
```

Possible log:

```text
Out of memory: Killed process 1234 (python3)
```

Investigate:

1. Which process was killed?
2. What was its memory usage?
3. Was the host out of memory?
4. Was the process limited by a container or cgroup memory limit?
5. Did the application have a memory leak?
6. Did workload volume suddenly increase?

## 3.6 Common memory problems

| Problem | Symptoms | Possible solution |
|---|---|---|
| Memory leak | Memory usage grows continuously | Investigate application allocations |
| OOM kill | Process unexpectedly terminates | Inspect kernel logs and memory limits |
| Excessive swapping | Slow response times | Investigate memory pressure |
| Large cache | Low free RAM but high available RAM | Often normal Linux behavior |
| Container memory limit | Container process killed despite host RAM availability | Inspect container/cgroup limits |

---

# 4. Disk Space Troubleshooting

## 4.1 Important commands

| Command | Purpose |
|---|---|
| `df -h` | Check filesystem capacity |
| `df -Th` | Check filesystem type and capacity |
| `du -sh DIR` | Check directory size |
| `du -ah DIR` | Inspect file and directory sizes |
| `lsblk` | List block devices |
| `findmnt` | Inspect mounted filesystems |
| `lsof +L1` | Find deleted-but-open files |
| `find` | Search for large or old files |

## 4.2 Check filesystem usage

```bash
df -h
```

Example:

```text
Filesystem      Size  Used Avail Use% Mounted on
/dev/sda1        50G   48G  2.0G  96% /
```

The root filesystem is 96% full.

Investigate before deleting files.

## 4.3 Identify large directories

```bash
sudo du -xhd1 / 2>/dev/null | sort -h
```

This examines directories under the root filesystem without crossing into other mounted filesystems.

Check log directory size:

```bash
sudo du -sh /var/log
```

Check application directories:

```bash
sudo du -sh /var/*
```

Find large files:

```bash
sudo find /var -xdev -type f -size +500M -ls
```

The command searches for files larger than 500 MB on the `/var` filesystem.

## 4.4 Find old log files

```bash
sudo find /var/log -type f -mtime +30 -ls
```

This lists files last modified more than 30 days ago.

Do not automatically delete every file returned. Check retention requirements and whether the file is managed by a logging service.

## 4.5 Safely clean package caches on Ubuntu

Check cache size:

```bash
sudo du -sh /var/cache/apt
```

Clean downloaded package files:

```bash
sudo apt clean
```

This is generally safer than manually deleting unknown system files.

## 4.6 Check disk I/O performance

Install tools if necessary:

```bash
sudo apt install -y sysstat
```

Run:

```bash
iostat -xz 1
```

Useful columns include:

- `r/s`: Reads per second.
- `w/s`: Writes per second.
- `r_await`: Average read request wait time.
- `w_await`: Average write request wait time.
- `%util`: Device utilization.

High latency and sustained utilization may indicate storage contention. Interpret these metrics in the context of the device type and workload; `%util` alone is not a universal saturation measure for modern storage.

## 4.7 Common disk problems

| Symptom | Possible cause | Investigation |
|---|---|---|
| Filesystem 100% full | Large logs or files | `df -h`, `du` |
| Application cannot create files | Inode exhaustion | `df -i` |
| Disk space not released after deletion | Deleted-but-open file | `lsof +L1` |
| Slow disk operations | Storage I/O bottleneck | `iostat -xz 1` |
| Unexpected filesystem usage | Hidden files or mount issue | `du`, `findmnt` |

---

# 5. Inode Troubleshooting

## 5.1 What is an inode?

An inode is a filesystem data structure that stores file metadata, such as:

- File ownership.
- Permissions.
- File type.
- Timestamps.
- Pointers to file data blocks.

Each filesystem has a finite inode capacity.

A filesystem can run out of inodes even if it has free disk space.

## 5.2 Check inode utilization

```bash
df -i
```

Example:

```text
Filesystem      Inodes   IUsed   IFree IUse% Mounted on
/dev/sda1      1000000 1000000       0  100% /
```

The filesystem has exhausted its inodes.

## 5.3 Identify directories containing many files

Example:

```bash
sudo find /var -xdev -type f | cut -d/ -f1-4 | sort | uniq -c | sort -n | tail
```

This provides a rough count of files grouped by directory path depth.

For a more targeted investigation:

```bash
sudo find /var/log -xdev -type f | wc -l
```

## 5.4 Resolution

1. Identify the directory creating excessive files.
2. Determine which application owns those files.
3. Check whether files are temporary, cache, session, or log files.
4. Confirm retention and application requirements.
5. Remove only files confirmed safe to remove.
6. Fix the application or retention process creating excessive files.
7. Recheck `df -i`.

Never delete files from system directories indiscriminately.

---

# 6. Deleted-but-Open Files

## 6.1 Understand the problem

A process can continue holding a deleted file open.

When a file is deleted, its directory entry is removed. However, the storage is not released until all open file descriptors referencing that file are closed.

This can cause:

- `df -h` to show high disk usage.
- `du` to show less usage than expected.
- Applications to report `No space left on device`.

## 6.2 Find deleted-but-open files

Install `lsof`:

```bash
sudo apt install -y lsof
```

Run:

```bash
sudo lsof +L1
```

Example:

```text
COMMAND PID USER FD TYPE DEVICE SIZE/OFF NLINK NAME
app     123 user 5w REG  8,1    2G       0     /var/log/app.log (deleted)
```

Interpretation:

- `app`: Process name.
- `123`: PID.
- `5w`: File descriptor.
- `2G`: Approximate file size.
- `(deleted)`: File was deleted but is still open.

## 6.3 Resolve safely

1. Identify the process.
2. Confirm the service and the open file.
3. Check application logging documentation.
4. Use a supported log-reopen signal or mechanism, if available.
5. If necessary, arrange a controlled service restart.
6. Verify that the process releases the file descriptor.
7. Check `df -h` again.

Do not blindly truncate `/proc/PID/fd/FD` or kill unknown processes.

---

# 7. Process Management Troubleshooting

## 7.1 Important commands

| Command | Purpose |
|---|---|
| `ps aux` | List processes |
| `ps -ef` | Detailed process list |
| `top` | Interactive process monitor |
| `pgrep` | Search for processes |
| `pidof` | Find process IDs by name |
| `pstree` | Show process hierarchy |
| `kill -TERM PID` | Request graceful termination |
| `kill -KILL PID` | Force termination |
| `nice` | Start a process with a priority adjustment |
| `renice` | Adjust an existing process priority |

## 7.2 Find a process

```bash
ps aux | grep nginx
```

A better process-name lookup:

```bash
pgrep -a nginx
```

Inspect process details:

```bash
ps -fp PID
```

Inspect parent-child relationships:

```bash
pstree -p
```

## 7.3 SIGTERM vs SIGKILL

| Signal | Number | Behavior |
|---|---:|---|
| SIGTERM | 15 | Requests graceful termination |
| SIGKILL | 9 | Immediately terminates a process |

Graceful termination:

```bash
kill -TERM PID
```

Check whether the process remains:

```bash
ps -p PID
```

Only if the process is confirmed safe to terminate and will not stop gracefully:

```bash
kill -KILL PID
```

**Production rule:** Try graceful termination first. Investigate why the process is not exiting before forcing termination.

## 7.4 Zombie processes

A zombie process has completed execution, but its parent has not collected its exit status.

Check:

```bash
ps aux | awk '$8 ~ /Z/ {print}'
```

A zombie process:

- Has already exited.
- Does not execute code.
- Remains as a process-table entry.
- Cannot be removed by sending SIGKILL to the zombie itself.

Investigate the parent process:

```bash
ps -o pid,ppid,stat,cmd -p PID
```

The parent must collect the child's exit status. If the parent exits, the child is adopted and can be reaped by the system's reaper.

## 7.5 Process troubleshooting checklist

- Confirm the process name.
- Identify its PID and parent PID.
- Check CPU and memory usage.
- Inspect open files and network sockets if relevant.
- Inspect application logs.
- Determine whether the process is managed by systemd, Docker, or Kubernetes.
- Prefer the service manager's supported stop/restart procedure.
- Verify the process and service state afterward.

---

# 8. Network and Port Troubleshooting

## 8.1 Important commands

| Command | Purpose |
|---|---|
| `ip addr` | Display network interfaces and addresses |
| `ip route` | Display routing table |
| `ping` | Test basic IP reachability |
| `ss -tulnp` | Inspect listening TCP/UDP sockets |
| `ss -ant` | Inspect TCP socket states |
| `curl -v URL` | Inspect HTTP connectivity |
| `getent hosts DOMAIN` | Resolve hostnames |
| `dig DOMAIN` | Query DNS |
| `nc -vz HOST PORT` | Test TCP port connectivity |
| `traceroute HOST` | Trace network path |

Optional tools:

```bash
sudo apt update
sudo apt install -y dnsutils netcat-openbsd traceroute
```

## 8.2 Check network interfaces

```bash
ip addr
```

Check routing:

```bash
ip route
```

Look for:

- Correct IP address.
- Interface state.
- Default gateway.
- Unexpected routing configuration.

## 8.3 Check listening ports

```bash
sudo ss -tulnp
```

Filter for a particular port:

```bash
sudo ss -tulnp | grep ':8080'
```

Check TCP listening sockets:

```bash
sudo ss -ltnp
```

Check UDP listening sockets:

```bash
sudo ss -lunp
```

## 8.4 Understand common TCP states

| State | Meaning |
|---|---|
| LISTEN | Waiting for incoming connections |
| ESTABLISHED | Active TCP connection |
| TIME-WAIT | Waiting period after connection closure |
| CLOSE-WAIT | Local application has not closed its socket |
| SYN-SENT | Connection request sent; awaiting response |
| SYN-RECV | Connection request received; handshake in progress |

A large number of `TIME-WAIT` sockets is not automatically a problem. Investigate trends and connection behavior.

A large number of `CLOSE-WAIT` sockets may indicate that an application is not closing connections properly.

## 8.5 Test network connectivity

Test local connectivity:

```bash
ping -c 4 127.0.0.1
```

Test a remote host:

```bash
ping -c 4 8.8.8.8
```

Test DNS:

```bash
getent hosts google.com
```

Test HTTP:

```bash
curl -v https://example.com
```

Test a TCP port:

```bash
nc -vz example.com 443
```

Remember that ICMP ping may be blocked by a firewall. A failed ping does not prove that the application is unreachable.

## 8.6 Common network failures

| Symptom | Possible cause | Investigation |
|---|---|---|
| Connection refused | No listener or active rejection | `ss`, service logs |
| Connection timed out | Firewall, routing, unavailable host | `ip route`, `nc`, network policy |
| Address already in use | Another process owns the port | `ss -tulnp` |
| DNS resolution failure | DNS configuration or resolver issue | `getent`, `dig` |
| HTTP 502 | Upstream application unavailable | Proxy and backend logs |
| HTTP 504 | Upstream response timeout | Backend latency and connectivity |

---

# 9. Port Conflict Troubleshooting Drill

## 9.1 Start a Python HTTP server

Terminal 1:

```bash
python3 -m http.server 8089
```

Expected:

```text
Serving HTTP on 0.0.0.0 port 8089 ...
```

Keep the process running.

## 9.2 Find the listener

Terminal 2:

```bash
sudo ss -ltnp 'sport = :8089'
```

Example:

```text
tcp LISTEN 0 5 0.0.0.0:8089 0.0.0.0:* users:(("python3",pid=24567,fd=3))
```

Identify the PID.

## 9.3 Inspect the process

```bash
ps -fp 24567
```

Replace the example PID with the actual PID.

## 9.4 Test the server

```bash
curl -I http://127.0.0.1:8089
```

Expected:

```text
HTTP/1.0 200 OK
```

## 9.5 Terminate gracefully

```bash
kill -TERM 24567
```

## 9.6 Verify recovery

```bash
sudo ss -ltnp 'sport = :8089'
```

Expected: No listening socket.

Test again:

```bash
curl --max-time 2 http://127.0.0.1:8089
```

Expected: Connection failure.

**Lesson:** Identify the listener and its owner before attempting to start, stop, or reconfigure a service.

---

# 10. DNS Troubleshooting

## 10.1 Important commands

```bash
# Resolve a hostname
getent hosts example.com

# Query DNS
dig example.com

# Query a specific DNS server
dig @8.8.8.8 example.com

# Inspect resolver configuration
cat /etc/resolv.conf

# Inspect systemd resolver status
resolvectl status
```

## 10.2 Troubleshooting workflow

1. Check whether the hostname resolves.
2. Test resolution using `getent`.
3. Inspect DNS server configuration.
4. Query a known DNS server if network policy permits.
5. Check whether the problem affects one hostname or all hostnames.
6. Investigate application-specific DNS caching.
7. Verify the application after resolution recovers.

## 10.3 Common DNS failures

| Error | Possible reason |
|---|---|
| NXDOMAIN | Name does not exist according to the DNS response |
| SERVFAIL | DNS server failed to complete resolution |
| Connection timed out | DNS server is unreachable or not responding |
| Temporary failure in name resolution | Resolver or connectivity problem |

Do not edit `/etc/resolv.conf` blindly. It may be managed by NetworkManager, systemd-resolved, or another network service.

---

# 11. Linux Service Troubleshooting with systemd

## 11.1 Important commands

| Command | Purpose |
|---|---|
| `systemctl status SERVICE` | Check service status |
| `systemctl start SERVICE` | Start a service |
| `systemctl stop SERVICE` | Stop a service |
| `systemctl restart SERVICE` | Restart a service |
| `systemctl reload SERVICE` | Reload service configuration |
| `systemctl enable SERVICE` | Enable service at boot |
| `systemctl disable SERVICE` | Disable service at boot |
| `journalctl -u SERVICE` | View service logs |
| `journalctl -xe` | Inspect recent system journal errors |

## 11.2 Investigate a failed service

Example with SSH:

```bash
sudo systemctl status ssh
```

View the latest logs:

```bash
sudo journalctl -u ssh -n 50
```

Follow logs live:

```bash
sudo journalctl -u ssh -f
```

Check whether a service is enabled:

```bash
systemctl is-enabled ssh
```

Check whether it is active:

```bash
systemctl is-active ssh
```

## 11.3 Common reasons services fail

- Invalid configuration.
- Port already occupied.
- Missing environment variables.
- Incorrect ownership or permissions.
- Missing dependencies.
- Failed database connection.
- Insufficient memory.
- Filesystem full.
- Incorrect service startup configuration.

## 11.4 Safe service recovery

1. Check `systemctl status`.
2. Inspect `journalctl`.
3. Validate the configuration using the application's validation command.
4. Identify the cause.
5. Make a controlled correction.
6. Restart or reload only when appropriate.
7. Check service status and application health.
8. Confirm that the issue has not returned.

---

# 12. File Permissions and Ownership Troubleshooting

## 12.1 Important commands

```bash
# View permissions and ownership
ls -l

# View directory permissions
ls -ld /path/to/directory

# Change file permissions
chmod 644 file.txt

# Change executable permissions
chmod 755 script.sh

# Change ownership
sudo chown user:group file.txt

# Inspect directory tree permissions
namei -l /path/to/file
```

## 12.2 Understand Linux permissions

Example:

```text
-rwxr-xr--
```

This represents:

- Owner: Read, write, execute.
- Group: Read, execute.
- Others: Read only.

| Permission | Numeric value |
|---|---:|
| Read | 4 |
| Write | 2 |
| Execute | 1 |

Examples:

| Mode | Meaning |
|---|---|
| `644` | Owner read/write; group and others read |
| `755` | Owner full access; group and others read/execute |
| `600` | Owner read/write only |
| `700` | Owner full access only |

## 12.3 Diagnose permission denied

Check:

```bash
ls -l file.txt
```

Check parent directories:

```bash
namei -l /path/to/file
```

Check current user:

```bash
whoami
id
```

A user needs appropriate permissions on the file and the parent directory path.

Avoid using `chmod -R 777` as a quick fix. It can expose sensitive files and create security problems.

---

# 13. Kernel and System Logs

## 13.1 Important commands

```bash
# Recent kernel messages
dmesg -T | tail -n 50

# Recent system journal
journalctl -xe

# Logs from the current boot
journalctl -b

# Logs from previous boot, if retained
journalctl -b -1

# Kernel messages
journalctl -k

# Follow journal output
journalctl -f
```

## 13.2 Search for important events

OOM:

```bash
sudo journalctl -k | grep -i oom
```

Disk errors:

```bash
sudo journalctl -k | grep -i -E "I/O error|filesystem|ext4|xfs"
```

Network events:

```bash
sudo journalctl -k | grep -i -E "network|link is down"
```

Authentication failures:

```bash
sudo journalctl | grep -i "authentication failure"
```

Log paths and available services vary by Linux distribution.

---

# 14. Common Production Incident Scenarios

## Scenario 1: Server is slow

**Symptoms:**
- High response times.
- Users report timeouts.
- Application processes are slow.

**Commands:**

```bash
uptime
nproc
top
free -h
vmstat 1
iostat -xz 1
```

**Investigate:**
- CPU saturation.
- Memory pressure.
- Swap activity.
- Disk I/O wait.
- Application-level bottlenecks.

**Mitigation:**
- Reduce or pause the offending workload if safe.
- Scale application capacity when appropriate.
- Fix the underlying application or infrastructure issue.

## Scenario 2: Application reports No space left on device

**Commands:**

```bash
df -h
df -i
sudo du -xhd1 / 2>/dev/null | sort -h
sudo lsof +L1
```

**Investigate:**
- Filesystem blocks.
- Inodes.
- Large logs.
- Deleted-but-open files.

**Mitigation:**
- Apply approved cleanup.
- Fix log rotation.
- Address excessive temporary-file creation.
- Safely release deleted-but-open files.

## Scenario 3: Service will not start

**Commands:**

```bash
systemctl status SERVICE
journalctl -u SERVICE -n 50
sudo ss -tulnp
```

**Investigate:**
- Configuration errors.
- Port conflicts.
- Permissions.
- Missing dependencies.
- Environment variables.

**Mitigation:**
- Correct the identified problem.
- Validate configuration.
- Restart or reload the service.
- Confirm application health.

## Scenario 4: Process unexpectedly terminated

**Commands:**

```bash
free -h
sudo dmesg -T | grep -i -E "oom|killed process"
ps aux --sort=-%mem | head
```

**Investigate:**
- OOM Killer events.
- Container memory limits.
- Application memory leaks.
- Sudden workload increases.

**Mitigation:**
- Correct memory limits or workload behavior.
- Fix application memory usage.
- Add appropriate memory monitoring.

## Scenario 5: Port already in use

**Commands:**

```bash
sudo ss -ltnp
sudo lsof -i :8080
```

**Investigate:**
- Process owning the port.
- Whether the process is expected.
- Whether another application needs the port.

**Mitigation:**
- Reconfigure the service to use an available port, or
- Stop the conflicting service through its supported service manager if it is safe to do so.

## Scenario 6: Website returns HTTP 502 or 504

**Commands:**

```bash
curl -v https://example.com
sudo ss -tulnp
systemctl status nginx
journalctl -u nginx -n 50
```

**Investigate:**
- Reverse proxy health.
- Upstream service availability.
- Backend response latency.
- DNS resolution.
- Firewall and routing.

**Mitigation:**
- Restore backend availability.
- Correct upstream configuration.
- Verify proxy-to-backend connectivity.
- Confirm the endpoint returns a successful response.

---

# 15. Safe Troubleshooting and Production Rules

Follow these principles during incidents.

1. **Observe before changing:** Collect process, system, and log evidence first.
2. **Confirm the scope:** Identify affected hosts, services, users, and regions.
3. **Preserve evidence:** Save relevant logs and timestamps.
4. **Use least privilege:** Use `sudo` only when required.
5. **Avoid blind restarts:** Understand the likely impact before restarting.
6. **Prefer graceful termination:** Use SIGTERM before SIGKILL.
7. **Protect data:** Never delete unknown files or database directories.
8. **Make reversible changes:** Prefer small, documented changes.
9. **Verify recovery:** Check service health, application response, and resource usage.
10. **Document the incident:** Record cause, impact, timeline, mitigation, and action items.

---

# 16. Linux Troubleshooting Command Cheat Sheet

| Requirement | Command |
|---|---|
| OS information | `cat /etc/os-release` |
| Kernel version | `uname -r` |
| Current user | `whoami` |
| Uptime | `uptime` |
| CPU core count | `nproc` |
| CPU and processes | `top` |
| CPU-intensive processes | `ps aux --sort=-%cpu \| head` |
| Memory | `free -h` |
| Memory-intensive processes | `ps aux --sort=-%mem \| head` |
| Swap | `swapon --show` |
| Disk space | `df -h` |
| Filesystem type | `df -Th` |
| Inodes | `df -i` |
| Directory size | `du -sh DIRECTORY` |
| Large files | `find DIRECTORY -type f -size +500M -ls` |
| Deleted open files | `sudo lsof +L1` |
| Process details | `ps -fp PID` |
| Process hierarchy | `pstree -p` |
| TCP/UDP listeners | `sudo ss -tulnp` |
| TCP connections | `ss -ant` |
| Network interfaces | `ip addr` |
| Routing table | `ip route` |
| DNS resolution | `getent hosts DOMAIN` |
| DNS query | `dig DOMAIN` |
| HTTP check | `curl -v URL` |
| TCP port test | `nc -vz HOST PORT` |
| Service status | `systemctl status SERVICE` |
| Service logs | `journalctl -u SERVICE -n 50` |
| Kernel logs | `dmesg -T` |
| System journal | `journalctl -xe` |
| Graceful termination | `kill -TERM PID` |
| Forced termination | `kill -KILL PID` |

---

# 17. Interview Quick Revision

### Q1. What is load average?

It represents the average number of runnable and uninterruptible tasks over 1, 5, and 15 minutes.

### Q2. How do you identify a CPU-intensive process?

Use:

```bash
ps aux --sort=-%cpu | head
```

### Q3. What is the difference between free and available memory?

Free is completely unused RAM. Available estimates how much memory can be used by new applications without significant swapping.

### Q4. What is the OOM Killer?

A Linux kernel mechanism that can terminate processes when memory resources are exhausted.

### Q5. What is inode exhaustion?

A filesystem has no free inodes available for creating additional files, even if disk space remains.

### Q6. Why can deleted files still consume disk space?

A running process may still hold an open file descriptor referencing a deleted file.

### Q7. What is the difference between SIGTERM and SIGKILL?

SIGTERM requests graceful termination. SIGKILL forcibly terminates a process.

### Q8. What is a zombie process?

A process that has exited but whose parent has not collected its exit status.

### Q9. How do you find which process uses port 8080?

```bash
sudo ss -ltnp 'sport = :8080'
```

### Q10. How do you investigate a failed systemd service?

```bash
systemctl status SERVICE
journalctl -u SERVICE -n 50
```

### Q11. What would you do if disk space is available but the application reports no space?

Check inode utilization using `df -i` and deleted-but-open files using `lsof +L1`.

### Q12. How do you investigate an unresponsive Linux server?

Start with load, CPU, memory, disk, process, network, and system-log checks. Then isolate the failing component before applying mitigation.

---

# 18. Incident Response Checklist

Use this checklist during a real incident.

## Before remediation

- [ ] Identify the affected system.
- [ ] Confirm the scope and severity.
- [ ] Record the incident start time.
- [ ] Collect CPU, memory, disk, and network metrics.
- [ ] Inspect relevant application and system logs.
- [ ] Identify the likely cause.
- [ ] Assess the risk of proposed changes.

## During remediation

- [ ] Choose the smallest safe corrective action.
- [ ] Notify relevant stakeholders.
- [ ] Preserve logs and diagnostic evidence.
- [ ] Avoid unnecessary service restarts.
- [ ] Record every important action and timestamp.

## After remediation

- [ ] Verify service availability.
- [ ] Verify application functionality.
- [ ] Confirm resource metrics have recovered.
- [ ] Confirm there are no recurring errors.
- [ ] Record actual recovery time.
- [ ] Prepare a blameless postmortem.
- [ ] Create preventive action items.

---

# 19. Final Learning Summary

Linux troubleshooting is not about memorizing commands. It is about understanding what each command measures and using the evidence to isolate the actual problem.

The most important troubleshooting areas are:

- CPU and load average.
- Memory and OOM events.
- Disk capacity and inode exhaustion.
- Deleted-but-open files.
- Process management.
- Networking and port conflicts.
- DNS resolution.
- systemd service failures.
- File permissions.
- Kernel and system logs.

A good DevOps engineer or SRE should be able to explain:

1. What is failing?
2. How do I know it is failing?
3. What evidence supports my diagnosis?
4. What is the safest way to restore service?
5. How do I verify recovery?
6. What engineering improvement prevents recurrence?

**Day 75 principle: Diagnose with evidence, mitigate safely, verify recovery, and prevent recurrence.**
