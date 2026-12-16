# Day 75 — Linux Troubleshooting, Incident Response & Interview Preparation

> **DevOps Winter Arc — Day 75**
>
> Focus: Linux troubleshooting, 60-second triage, disk-space incidents, blameless postmortems, STAR storytelling, and technical interview preparation.

---

## Table of Contents

1. Day 75 Overview
2. Learning Objectives
3. Project Folder Structure
4. The Interview Mode Daily Routine — Days 75–82
5. Practical Drill — Local Linux 60-Second Triage
6. How to Write the Triage Results
7. Blameless Postmortem — Understanding and Writing
8. Write a 2-Minute STAR Story Based on Your Postmortem
9. Linux Troubleshooting Playbook
10. Linux Troubleshooting Interview Questions and Detailed Answers
11. Important Commands Quick Reference
12. Evidence and Deliverables Checklist
13. Final Learning Summary

---

# 1. Day 75 Overview

Day 75 focuses on developing the ability to troubleshoot Linux systems systematically and communicate technical incidents clearly.

A DevOps engineer must do more than know Linux commands. They must be able to:

- Identify an issue quickly.
- Gather evidence before changing anything.
- Understand the root cause.
- Apply a safe and appropriate fix.
- Verify that the system has recovered.
- Document the incident.
- Explain the incident clearly during an interview.

This day connects three important skills:

| Skill                   | What it means                                                        |
| ----------------------- | -------------------------------------------------------------------- |
| Linux troubleshooting   | Finding and resolving system problems using commands and evidence    |
| Incident management     | Recording what happened, the impact, root cause, fix, and prevention |
| Interview communication | Explaining technical work in a structured and understandable way     |

**Important principle:**

Do not guess the cause of an incident. Observe the symptom, collect evidence, identify the cause, fix it, and verify the result.

---

# 2. Learning Objectives

By the end of Day 75, I should be able to:

- Perform a basic Linux health check in approximately 60 seconds.
- Check CPU, memory, disk, inode, processes, services, and network status.
- Identify which filesystem is running out of space.
- Find large files and directories.
- Explain inode exhaustion.
- Explain deleted-but-open files.
- Use `lsof +L1` to identify processes holding deleted files.
- Write a structured, blameless postmortem.
- Explain an incident using the STAR interview method.
- Answer Linux troubleshooting interview questions confidently.
- Maintain a troubleshooting playbook for future incidents.

---

# 3. Project Folder Structure

Keep the README, postmortem, and troubleshooting playbook as separate documents.

Recommended structure:

```text
day75-linux-troubleshooting/
│
├── README.md
│
├── postmortem.md
│
├── linux_troubleshooting_playbook.md
│
└── evidence/
    ├── system-health.txt
    ├── disk-usage.txt
    ├── inode-usage.txt
    ├── process-check.txt
    └── triage-notes.txt
```

### Purpose of each file

| File                                | Purpose                                                                                               |
| ----------------------------------- | ----------------------------------------------------------------------------------------------------- |
| `README.md`                         | Main Day 75 documentation, routine, practical drill, STAR story, and interview questions              |
| `postmortem.md`                     | Detailed incident report: problem, impact, timeline, evidence, root cause, resolution, and prevention |
| `linux_troubleshooting_playbook.md` | Reusable Linux commands, troubleshooting procedures, and production incident reference                |
| `evidence/`                         | Saved command output and screenshots from practical exercises                                         |

Do not duplicate the entire troubleshooting playbook inside this README. Keep the playbook as a separate reference and link to it:

- [Linux Troubleshooting Playbook](linux_troubleshooting_playbook.md)
- [Incident Postmortem](postmortem.md)

---

# 4. The Interview Mode Daily Routine — Days 75–82

## 4.1 What is Interview Mode?

Interview Mode means practising the skills required to explain your technical knowledge in a real DevOps or Linux interview.

It is not enough to run a command and remember its syntax. I should be able to explain:

1. What the command does.
2. Why I used it.
3. What information its output provides.
4. How I interpret the output.
5. What action I would take based on the result.

For example, instead of only saying:

"I use `df -h` to check disk space."

A stronger answer is:

"I use `df -h` to check filesystem-level disk usage. It shows total size, used space, available space, and usage percentage. If a filesystem is nearly full, I investigate the largest directories with `du`, check inode usage using `df -i`, and check for deleted files still held open using `lsof +L1`."

That answer demonstrates practical troubleshooting knowledge.

## 4.2 Daily routine

Use the following routine every day from Day 75 through Day 82.

| Activity                                   | Suggested time |
| ------------------------------------------ | -------------: |
| Review yesterday's concepts                |     10 minutes |
| Practise Linux commands                    |     15 minutes |
| Perform a practical troubleshooting drill  |     15 minutes |
| Answer technical interview questions aloud |     15 minutes |
| Write or improve documentation             |      5 minutes |
| **Total**                                  | **60 minutes** |

## 4.3 Step-by-step routine

### Step 1 — Review concepts

Read the relevant section of your Linux troubleshooting playbook.

Ask yourself:

- What problem does this command help identify?
- What does its output mean?
- What could cause this symptom?
- What should I investigate next?

### Step 2 — Practise commands

Run the commands yourself rather than only reading them.

For example:

```bash
uptime
free -h
df -h
df -i
lsblk
ps aux --sort=-%cpu | head
systemctl --failed
```

Observe the output and explain it in your own words.

### Step 3 — Perform a troubleshooting drill

Choose one scenario:

- Disk space is almost full.
- A service is failing.
- CPU usage is unusually high.
- Memory is running low.
- A process is consuming excessive resources.
- A port is already in use.
- DNS resolution is failing.

Follow the troubleshooting process instead of guessing.

### Step 4 — Answer interview questions aloud

Choose three to five questions.

Try to answer each question without looking at the suggested answer.

A good answer should be:

- Technically correct.
- Structured.
- Supported by an example.
- Short enough to communicate clearly.

### Step 5 — Document your learning

Write down:

- What problem you investigated.
- Which commands you used.
- What the output showed.
- What the root cause was.
- How you fixed or verified the issue.

## 4.4 Suggested focus across Days 75–82

The following is a suggested practice progression for the eight-day interview routine.

| Day    | Focus                                        | Practical target                                          |
| ------ | -------------------------------------------- | --------------------------------------------------------- |
| Day 75 | Linux health checks and disk troubleshooting | Complete the 60-second triage and disk-full investigation |
| Day 76 | CPU, load average, and processes             | Identify a CPU-heavy process and explain load average     |
| Day 77 | Memory, swap, and OOM                        | Interpret `free -h`, `vmstat`, and memory pressure        |
| Day 78 | Filesystems, inodes, and mounts              | Investigate disk and inode exhaustion                     |
| Day 79 | Services, logs, and permissions              | Diagnose a failed systemd service                         |
| Day 80 | Networking and DNS                           | Troubleshoot connectivity, ports, and name resolution     |
| Day 81 | Incident response and postmortems            | Write an evidence-based incident report                   |
| Day 82 | Mock interview and revision                  | Explain incidents and answer questions without notes      |

**Note:** This is a recommended study schedule for practising the Days 75–82 interview routine, not a claim that every day's topic is a separate required assignment.

---

# 5. Practical Drill — Local Linux 60-Second Triage

## 5.1 What is Linux triage?

Triage means quickly checking a system to identify signs of a problem and decide what needs deeper investigation.

In production environments, a DevOps engineer may receive an alert such as:

- The application is slow.
- The server is not responding.
- The disk is full.
- The service has stopped.
- The application cannot write logs.
- CPU usage is unusually high.

The first step should be to check the overall health of the system.

A 60-second triage is a quick initial assessment, not a guarantee that every root cause can be found in one minute.

## 5.2 Step 1 — Check system uptime and load

Command:

```bash
uptime
```

Example output:

```text
04:30:15 up 12 days, 3:20, 2 users,
load average: 0.45, 0.60, 0.55
```

Explanation:

- `04:30:15` — current system time.
- `up 12 days` — how long the system has been running.
- `2 users` — number of logged-in users.
- `load average` — average system load over 1, 5, and 15 minutes.

Check the number of CPU cores:

```bash
nproc
```

Interpretation:

Load average is not CPU percentage. Compare it with the number of CPU cores and investigate CPU utilisation and I/O wait before concluding that the CPU is overloaded.

## 5.3 Step 2 — Check memory

Command:

```bash
free -h
```

Example output:

```text
               total        used        free      shared
Mem:            7.7Gi       3.2Gi       1.1Gi       200Mi

               buff/cache   available
Mem:            3.4Gi       4.0Gi
```

Explanation:

- `total` — total available RAM.
- `used` — memory currently in use.
- `free` — completely unused memory.
- `buff/cache` — memory used for buffers and filesystem cache.
- `available` — estimated memory available for new applications without swapping.

**Important:** Do not assume Linux is out of memory just because the `free` column is low. The `available` column is generally more useful for judging memory pressure.

## 5.4 Step 3 — Check disk space

Command:

```bash
df -h
```

Example output:

```text
Filesystem      Size  Used  Avail  Use%  Mounted on
/dev/root        20G   12G   7.0G   64%  /
/dev/loop4       90M   88M      0  100%  /mnt/day6disk
```

Explanation:

- `Size` — total filesystem capacity.
- `Used` — consumed space.
- `Avail` — available space.
- `Use%` — percentage of filesystem space used.
- `Mounted on` — directory where the filesystem is accessible.

In this example, `/mnt/day6disk` is full even though the root filesystem has available space.

The important lesson is to identify the affected filesystem, not just look at the root filesystem.

## 5.5 Step 4 — Check inode usage

Command:

```bash
df -i
```

Example:

```text
Filesystem      Inodes   IUsed   IFree  IUse%  Mounted on
/dev/root       1000000  200000  800000    20%  /
/dev/loop4        25600      11   25589     1%  /mnt/day6disk
```

Explanation:

Inodes store filesystem metadata about files, such as ownership, permissions, and references to file data.

A filesystem can have free disk space but still be unable to create new files if all available inodes have been consumed.

## 5.6 Step 5 — Check CPU-heavy processes

Command:

```bash
ps aux --sort=-%cpu | head
```

This displays processes sorted by CPU consumption.

For memory-heavy processes:

```bash
ps aux --sort=-%mem | head
```

For a live view:

```bash
top
```

Use these commands to identify whether a particular process is consuming excessive resources.

## 5.7 Step 6 — Check failed services

Command:

```bash
systemctl --failed
```

This lists services that have entered a failed state.

For a specific service:

```bash
systemctl status nginx
```

For recent service logs:

```bash
journalctl -u nginx -n 50 --no-pager
```

Replace `nginx` with the service you are investigating.

## 5.8 Step 7 — Check listening ports

Command:

```bash
sudo ss -tulpn
```

This shows listening TCP and UDP sockets and, where available, the associated process information.

To check a particular port, for example port 8080:

```bash
sudo ss -lntp | grep ':8080'
```

This helps determine whether an application is listening on the expected port or whether another process has occupied it.

## 5.9 Complete 60-second command sequence

Run these commands one by one:

```bash
uptime
nproc
free -h
df -h
df -i
ps aux --sort=-%cpu | head
ps aux --sort=-%mem | head
systemctl --failed
sudo ss -tulpn
```

These commands provide an initial snapshot of system health.

### How to write the results

Create a notes file:

```bash
mkdir -p ~/day75-linux-troubleshooting/evidence

nano ~/day75-linux-troubleshooting/evidence/system-health.txt
```

Write your observations:

```text
DAY 75 — LOCAL LINUX 60-SECOND TRIAGE

1. Uptime and load:
   Command: uptime
   Observation:

2. CPU:
   Command: nproc
   CPU core count:

3. Memory:
   Command: free -h
   Available memory:

4. Disk:
   Command: df -h
   Filesystem with highest usage:

5. Inodes:
   Command: df -i
   Inode usage:

6. CPU-heavy processes:
   Command: ps aux --sort=-%cpu | head
   Observation:

7. Memory-heavy processes:
   Command: ps aux --sort=-%mem | head
   Observation:

8. Failed services:
   Command: systemctl --failed
   Observation:

9. Listening ports:
   Command: sudo ss -tulpn
   Observation:

10. Conclusion:
    Is the system healthy?
    What needs further investigation?
```

Save and exit Nano with `Ctrl + O`, `Enter`, and `Ctrl + X`.

**Expected result:** You should have a written record of the system's initial health and any suspicious findings.

---

# 6. How to Write the Triage Results

A troubleshooting record should describe evidence, not simply say "everything is fine."

Use this structure:

| Area      | Evidence to record   | Example conclusion                                          |
| --------- | -------------------- | ----------------------------------------------------------- |
| CPU/load  | `uptime`, `nproc`    | Load is within a reasonable range for the observed workload |
| Memory    | `free -h`            | Available memory is sufficient                              |
| Disk      | `df -h`              | Test filesystem is at 100%                                  |
| Inodes    | `df -i`              | Inode usage is only 1%                                      |
| Processes | `ps`, `top`          | No unexpected resource-heavy process identified             |
| Services  | `systemctl --failed` | No failed systemd units                                     |
| Network   | `ss -tulpn`          | Expected application port is listening                      |

Example conclusion:

```text
Initial triage identified that the root filesystem had sufficient
free space, but /mnt/day6disk was at 100% usage.

Memory and inode usage did not indicate exhaustion.

Further investigation is required on /mnt/day6disk to identify
the files consuming its available storage.
```

Use your actual command output when completing this record. Do not copy example results and present them as your own observations.

---

# 7. Blameless Postmortem — Understanding and Writing

## 7.1 What is a postmortem?

A postmortem is a document written after an incident to understand:

- What happened?
- What was affected?
- How was the issue detected?
- What evidence was collected?
- What was the root cause?
- How was the incident resolved?
- What can prevent it from happening again?

A postmortem helps an engineering team learn from an incident.

## 7.2 What does blameless mean?

A blameless postmortem focuses on systems, processes, conditions, and contributing factors instead of blaming an individual.

Bad example:

```text
The engineer made a mistake and deleted the wrong file.
```

Better example:

```text
The cleanup procedure did not clearly distinguish temporary
test files from production files. The process also lacked a
verification step before deletion.
```

The second example identifies improvements that can reduce the chance of recurrence.

Blameless does not mean avoiding accountability. It means understanding why the system allowed an incident to happen and improving it.

## 7.3 Main sections of a postmortem

### 1. Incident title

Write a short description.

Example:

```text
Disk Space Exhaustion on /mnt/day6disk
```

### 2. Incident summary

Explain what happened in two or three sentences.

Example:

```text
The test filesystem mounted at /mnt/day6disk reached 100% disk
usage after large test files were created.

The filesystem had no available blocks, which simulated an
application receiving a "No space left on device" error.
```

### 3. Impact

Describe what the issue could affect.

Example:

```text
Applications writing to /mnt/day6disk could fail to create or
extend files while the filesystem remained full.

The root filesystem was not full, so the issue was isolated
to the test mount.
```

For a real production incident, record the actual affected services, users, duration, and business impact. Do not invent impact figures.

### 4. Timeline

Record the sequence of events.

Example:

| Event         | Description                                 |
| ------------- | ------------------------------------------- |
| Detection     | `df -h` showed `/mnt/day6disk` at 100%      |
| Investigation | `du` identified large test files            |
| Validation    | `df -i` showed inode usage was low          |
| Resolution    | Test files were removed                     |
| Verification  | `df -h` showed available space had returned |

Use actual timestamps if you recorded them during the incident.

### 5. Evidence

Commands used:

```bash
df -h
df -i
sudo du -h --max-depth=1 /mnt/day6disk | sort -h
sudo du -ah /mnt/day6disk | sort -h | tail -20
sudo lsof +L1 2>/dev/null | head -30
```

Explain the evidence:

- `df -h` confirmed filesystem capacity and usage.
- `df -i` checked inode exhaustion.
- `du` identified large files and directories.
- `lsof +L1` checked for deleted files still held open.

### 6. Root cause

Example:

```text
Large test files created inside /mnt/day6disk consumed most of
the filesystem's available data blocks.

The inode usage remained low, proving that the incident was
caused by block exhaustion rather than inode exhaustion.
```

### 7. Resolution

Example:

```bash
sudo rm -f /mnt/day6disk/testfile \
  /mnt/day6disk/fill1 \
  /mnt/day6disk/fill2

sync
```

Only remove files that you created for the controlled exercise. Never use this cleanup command blindly on a production filesystem.

### 8. Verification

Commands:

```bash
df -h /mnt/day6disk
du -sh /mnt/day6disk
```

Explain:

- `df -h` confirms filesystem-level free space.
- `du -sh` shows the total size of the remaining visible files.

### 9. Preventive actions

Examples:

- Monitor filesystem usage.
- Configure disk-usage alerts.
- Implement log rotation.
- Set retention policies for temporary files.
- Review cleanup scripts.
- Document safe disk-cleanup procedures.
- Investigate recurring growth before deleting files.

## 7.4 Your existing postmortem file

You have already created `postmortem.md`.

Keep that file as the main incident report. Use the structure above to check whether it contains all the required sections.

Suggested checklist:

```text
[ ] Incident title
[ ] Incident summary
[ ] Impact
[ ] Timeline
[ ] Evidence and commands
[ ] Root cause
[ ] Resolution
[ ] Verification
[ ] Preventive actions
[ ] Lessons learned
```

---

# 8. Write a 2-Minute STAR Story Based on Your Postmortem

## 8.1 What is STAR?

STAR is a structured method for answering behavioural and technical interview questions.

| Letter | Meaning   | What to explain                     |
| ------ | --------- | ----------------------------------- |
| S      | Situation | What was happening?                 |
| T      | Task      | What were you responsible for?      |
| A      | Action    | What steps did you personally take? |
| R      | Result    | What happened after your actions?   |

Interviewers use STAR to understand how you approach real problems.

## 8.2 Example STAR story — Linux disk-full incident

This example is based on the controlled `/mnt/day6disk` exercise. It should be described as a lab exercise, not as a real production outage.

### S — Situation

```text
During my Linux troubleshooting practice, I created a controlled
disk-full scenario on a test filesystem mounted at /mnt/day6disk.

After creating large test files, the filesystem reached 100%
usage. This simulated a situation where an application could
not write data and might report "No space left on device".
```

### T — Task

```text
My task was to identify why the filesystem had become full,
prove whether the issue was caused by disk blocks or inodes,
identify the files consuming the storage, and safely restore
available disk space.
```

### A — Action

```text
First, I used df -h to confirm the filesystem was at 100% usage.

Then I used df -i to check inode usage and rule out inode
exhaustion.

Next, I used du -h --max-depth=1 to identify which files and
directories were consuming the most space.

I also checked for deleted files still held open using
lsof +L1.

After identifying the large test files, I removed only the
files created for the exercise and ran sync.
```

### R — Result

```text
After cleanup, I checked df -h again and confirmed that
available filesystem space had returned.

I also checked the remaining directory size using du -sh.

This exercise helped me understand the difference between
filesystem block exhaustion, inode exhaustion, and deleted
files that remain open by a process.
```

## 8.3 Complete 2-minute interview answer

**Question: Tell me about a Linux troubleshooting problem you solved.**

```text
During my Linux hands-on practice, I created a controlled
disk-full scenario on a test filesystem mounted at
/mnt/day6disk.

The filesystem reached 100% usage after I created large test
files. This simulated a common application issue where a
program cannot write data because the filesystem has no
available space.

My responsibility was to identify the cause, collect evidence,
and safely restore the available disk space.

I started with df -h to confirm the filesystem usage. Then
I checked df -i to determine whether the issue was caused by
inode exhaustion or disk-block exhaustion.

After that, I used du to identify the largest files and
directories. I also checked for deleted files that might
still be held open by a process using lsof +L1.

The investigation showed that large test files were consuming
the available disk blocks, while inode usage was still low.

I removed only the test files created for the exercise and
ran sync. Finally, I verified the result using df -h and
du -sh.

The filesystem had available space again.

This exercise taught me to troubleshoot using evidence rather
than guessing. I also learned why checking inodes and deleted
but open files is important when investigating disk-space
problems.
```

## 8.4 How to practise your STAR story

1. Read your `postmortem.md`.
2. Identify the situation and task.
3. Explain the exact commands you used.
4. Explain what the command output proved.
5. Describe the fix and verification.
6. Speak without reading the script.
7. Record yourself and aim for approximately two minutes.

**Interview tip:** Say "I used `df -h` and it showed..." rather than simply listing commands. Explain what the output proved.

---

# 9. Linux Troubleshooting Playbook

Your detailed Linux reference is maintained separately in:

`linux_troubleshooting_playbook.md`

Use it as your reusable troubleshooting handbook.

It should cover these areas:

| Area               | Important commands                         |
| ------------------ | ------------------------------------------ |
| CPU and load       | `uptime`, `nproc`, `top`, `vmstat`         |
| Memory             | `free -h`, `vmstat`, `ps aux --sort=-%mem` |
| Disk space         | `df -h`, `du -sh`, `lsblk`                 |
| Inodes             | `df -i`, `find`                            |
| Deleted open files | `lsof +L1`                                 |
| Processes          | `ps`, `pgrep`, `kill`                      |
| Services           | `systemctl`, `journalctl`                  |
| Networking         | `ss`, `ip`, `ping`, `curl`                 |
| DNS                | `getent hosts`, `dig`, `nslookup`          |
| Logs               | `journalctl`, `tail`, `grep`               |
| Permissions        | `ls -l`, `chmod`, `chown`, `id`            |

### Recommended troubleshooting flow

```text
Observe the symptom
       |
       v
Check system health
       |
       v
Collect command output and logs
       |
       v
Identify the affected resource
       |
       v
Determine the root cause
       |
       v
Choose a safe fix
       |
       v
Apply the fix
       |
       v
Verify recovery
       |
       v
Document the incident
```

**Reference:** [Open Linux Troubleshooting Playbook](linux_troubleshooting_playbook.md)

---

# 10. Linux Troubleshooting Interview Questions and Detailed Answers

Try to answer each question aloud before reading the suggested answer.

## Q1. What steps do you follow when a Linux server is slow?

**Answer:**

I follow a systematic approach.

First, I check the load average and uptime using:

```bash
uptime
```

Then I check the number of CPU cores:

```bash
nproc
```

Next, I investigate CPU usage using:

```bash
top
```

I check memory using:

```bash
free -h
```

I inspect disk usage using:

```bash
df -h
df -i
```

I also check I/O behaviour and process information using:

```bash
vmstat 1 5
ps aux --sort=-%cpu | head
```

Finally, I review relevant service logs.

This helps determine whether the problem is related to CPU, memory, disk, I/O, a process, or a service.

## Q2. What is the difference between `df` and `du`?

**Answer:**

`df` reports filesystem-level usage. It tells me the total capacity, used space, and available space of mounted filesystems.

Example:

```bash
df -h
```

`du` reports the disk space used by files and directories.

Example:

```bash
du -sh /var/log
```

I use `df` to identify which filesystem is full and `du` to investigate which files or directories are consuming space.

## Q3. What is inode exhaustion?

**Answer:**

An inode stores metadata about a file, including ownership, permissions, timestamps, and references to its data blocks.

Every filesystem has a finite number of inodes.

If all inodes are consumed, Linux may not be able to create new files even when free disk space is available.

I check inode usage using:

```bash
df -i
```

I would then investigate directories containing many small files.

For example:

```bash
find /var -xdev -type f | wc -l
```

This counts files under `/var` on the same filesystem.

## Q4. Explain why a Linux server can report "No space left on device" even when free disk space is available.

**Answer:**

This can happen because disk capacity and inode capacity are two different filesystem resources.

A filesystem can have free data blocks but no free inodes.

When all inodes are consumed, Linux cannot create additional files even though `df -h` may show available disk space.

For example, an application may create thousands or millions of small temporary files. The filesystem may run out of inodes before running out of storage capacity.

I would investigate using:

```bash
df -h
df -i
```

If `df -h` shows available space but `df -i` shows 100% inode usage, inode exhaustion is a likely cause.

I would then identify directories containing excessive numbers of files, determine whether those files are safe to remove, and apply an appropriate cleanup or retention policy.

Other possible causes of a "No space left on device" error include:

- A different mounted filesystem being full.
- A user or project quota being exceeded.
- Reserved filesystem blocks being unavailable to an ordinary user.
- Temporary storage such as `/tmp` being full.
- A container's writable layer or ephemeral storage limit being reached.

Therefore, I would check the exact filesystem and the context in which the application is writing before deciding on the fix.

## Q5. Explain what happens when a large log file is deleted with `rm`, but a process still holds an open file descriptor to it.

**Answer:**

When a file is deleted using `rm`, Linux removes its directory entry. However, the actual file data is not immediately released if a running process still has that file open.

A process may continue writing to the deleted file through its existing file descriptor.

As a result:

- The filename disappears from the directory.
- Normal directory listings no longer show the file.
- `du` may not count the deleted file because it is no longer reachable through the directory tree.
- `df -h` may still show the filesystem as using the space.
- The storage is released only when the process closes the file descriptor or exits and no other references remain.

I can investigate this using:

```bash
sudo lsof +L1
```

This lists open files that have been unlinked.

I can inspect the process and file descriptor before taking action.

For example:

```bash
sudo lsof +L1
```

If a service is holding a deleted log file open, I would identify the process and determine whether it supports log reopening or rotation.

A safe resolution may involve:

- Asking the service to reopen its log file.
- Performing a controlled service restart if appropriate.
- Allowing the process to close the file naturally.

After the file descriptor is released, I verify:

```bash
df -h
sudo lsof +L1
```

**Important:** Do not kill an important production process blindly. Identify the process, understand its role, and use the service's supported log-reopen or restart procedure.

## Q6. What is the difference between disk-block exhaustion and inode exhaustion?

**Answer:**

Disk-block exhaustion means the filesystem has run out of space for storing file data.

Inode exhaustion means the filesystem has run out of file metadata entries and cannot create additional files.

I check:

```bash
df -h
df -i
```

Large files commonly contribute to block exhaustion, while very large numbers of small files can contribute to inode exhaustion.

## Q7. Why can `df -h` and `du` show different disk usage?

**Answer:**

`df` reports filesystem-level allocation, whereas `du` calculates space used by files and directories that it can access.

Their results may differ because of:

- Deleted files still held open by processes.
- Files hidden underneath mount points.
- Filesystem metadata and reserved blocks.
- Permissions that prevent `du` from reading some directories.
- Filesystem-specific allocation and accounting behaviour.

I investigate with:

```bash
df -h
sudo du -xhd1 / 2>/dev/null | sort -h
sudo lsof +L1
```

The `-x` option prevents `du` from crossing filesystem boundaries.

## Q8. What does `lsof +L1` do?

**Answer:**

`lsof` means list open files.

The `+L1` option selects open files with a link count below one. These are generally deleted or unlinked files that are still held open by a process.

I use:

```bash
sudo lsof +L1
```

It helps identify processes that are preventing deleted file space from being released.

## Q9. What is load average in Linux?

**Answer:**

Load average represents the average number of tasks that are running or waiting for CPU and certain I/O resources over three time periods: 1, 5, and 15 minutes.

I check it using:

```bash
uptime
```

I compare the load average with the number of CPU cores using:

```bash
nproc
```

A load average greater than the core count can indicate contention, but it does not automatically mean CPU utilisation is 100%. I also investigate CPU usage and I/O wait.

## Q10. What is the difference between RAM and swap?

**Answer:**

RAM is the system's physical memory used by running applications and the operating system.

Swap is disk-backed space that Linux can use to hold memory pages that are not currently needed in RAM.

I check memory and swap using:

```bash
free -h
```

Heavy swap activity can indicate memory pressure and may affect system performance because disk access is slower than RAM access.

## Q11. What is an OOM killer?

**Answer:**

OOM stands for Out of Memory.

When Linux cannot satisfy memory allocation requirements under memory pressure, the kernel may invoke the Out Of Memory killer to terminate one or more processes to protect system stability.

I investigate kernel messages using:

```bash
sudo journalctl -k | grep -i -E 'oom|out of memory|killed process'
```

I also check memory usage using:

```bash
free -h
ps aux --sort=-%mem | head
```

## Q12. How do you identify a CPU-heavy process?

**Answer:**

I use:

```bash
top
```

or:

```bash
ps aux --sort=-%cpu | head
```

These commands help identify processes consuming the most CPU.

Before stopping a process, I check what application or service it belongs to and whether it is expected to be running.

## Q13. How do you identify a memory-heavy process?

**Answer:**

I use:

```bash
ps aux --sort=-%mem | head
```

I also use:

```bash
top
```

Then I inspect the process and its service configuration to determine whether memory consumption is expected or indicates a leak or abnormal workload.

## Q14. How do you troubleshoot a failed systemd service?

**Answer:**

First, I check the service status:

```bash
systemctl status nginx
```

Then I read recent logs:

```bash
journalctl -u nginx -n 50 --no-pager
```

I check configuration validity if the service provides a test command. For Nginx:

```bash
sudo nginx -t
```

After correcting the issue, I restart or reload the service as appropriate:

```bash
sudo systemctl restart nginx
```

Finally, I verify:

```bash
systemctl status nginx
```

I do not repeatedly restart a failing service without understanding why it failed.

## Q15. What is the difference between `kill` and `kill -9`?

**Answer:**

`kill` normally sends SIGTERM, which asks a process to terminate gracefully.

```bash
kill PID
```

`kill -9` sends SIGKILL, which forces the kernel to terminate the process. The process cannot catch or ignore SIGKILL.

```bash
kill -9 PID
```

I prefer graceful termination first because it gives an application a chance to close files, release resources, and perform cleanup.

SIGKILL is a last resort.

## Q16. How do you troubleshoot a port conflict?

**Answer:**

I identify which process is listening on the required port.

For example:

```bash
sudo ss -lntp | grep ':8080'
```

I inspect the process and determine whether it is the expected application or another service.

I then decide whether to change the application port, stop an unnecessary service, or correct the service configuration.

I avoid killing a process without first identifying it.

## Q17. How do you troubleshoot DNS resolution?

**Answer:**

I check whether the hostname resolves:

```bash
getent hosts example.com
```

I can also use:

```bash
nslookup example.com
```

or:

```bash
dig example.com
```

I inspect DNS configuration and distinguish DNS resolution problems from general network connectivity problems.

## Q18. What is a blameless postmortem?

**Answer:**

A blameless postmortem is an incident review that focuses on understanding technical and process-related causes instead of blaming individuals.

It documents the incident, impact, timeline, evidence, root cause, resolution, and preventive actions.

The objective is to improve system reliability and reduce the likelihood of similar incidents.

## Q19. What is the STAR method?

**Answer:**

STAR stands for Situation, Task, Action, and Result.

- Situation: Describe the problem.
- Task: Explain your responsibility.
- Action: Explain the steps you personally took.
- Result: Describe the outcome.

It helps communicate technical incidents clearly during interviews.

## Q20. What would you do if a production filesystem reached 100% usage?

**Answer:**

First, I would confirm the affected filesystem using:

```bash
df -h
```

Then I would check inode usage:

```bash
df -i
```

I would identify large directories and files:

```bash
sudo du -xhd1 / 2>/dev/null | sort -h
```

I would investigate deleted-but-open files:

```bash
sudo lsof +L1
```

I would also check application logs, temporary directories, quotas, and container storage if relevant.

Once I identify the cause, I would apply a safe fix, such as log rotation, retention cleanup, or a controlled service log reopen.

Finally, I would verify filesystem usage and application health.

I would never delete unknown production files just to make space quickly.

---

# 11. Important Commands Quick Reference

| Command                    | Purpose                                            |
| -------------------------- | -------------------------------------------------- |
| `uptime`                   | Check uptime and load average                      |
| `nproc`                    | Display CPU core count                             |
| `free -h`                  | Check memory and swap                              |
| `df -h`                    | Check filesystem disk usage                        |
| `df -i`                    | Check inode usage                                  |
| `lsblk -f`                 | Inspect block devices and filesystems              |
| `du -sh PATH`              | Check directory size                               |
| `du -xhd1 /`               | Find large top-level directories on one filesystem |
| `sudo lsof +L1`            | Find deleted-but-open files                        |
| `ps aux`                   | List processes                                     |
| `top`                      | Live resource monitoring                           |
| `vmstat 1 5`               | Observe memory, CPU, and I/O statistics            |
| `systemctl --failed`       | List failed systemd units                          |
| `systemctl status SERVICE` | Inspect service status                             |
| `journalctl -u SERVICE`    | Inspect service logs                               |
| `sudo ss -tulpn`           | Inspect listening sockets                          |
| `getent hosts DOMAIN`      | Test hostname resolution                           |
| `curl -I URL`              | Inspect HTTP response headers                      |

---

# 12. Final Learning Summary

Day 75 is about building a repeatable Linux troubleshooting mindset.

The most important lesson is:

**Observe → Investigate → Prove → Fix → Verify → Document.**

A good DevOps engineer should be able to:

1. Check Linux system health quickly.
2. Identify the resource causing a problem.
3. Use commands to collect evidence.
4. Understand disk blocks, inodes, and deleted-but-open files.
5. Resolve incidents safely.
6. Document incidents without blame.
7. Explain technical work confidently in interviews.

## My Day 75 takeaway

```text
I learned how to perform an initial Linux health check,
investigate filesystem and inode usage, identify large files,
and understand why deleted files can continue consuming disk
space while a process holds them open.

I also practised writing an incident postmortem and converting
the troubleshooting experience into a STAR-based interview
answer.

My goal is not just to remember Linux commands, but to
understand their output, make safe decisions, and explain
the reasoning behind every troubleshooting step.
```

**Day 75 completion goal:** I can perform a basic Linux triage, explain a disk-space incident using evidence, write a blameless postmortem, and confidently describe my troubleshooting process in a technical interview.
