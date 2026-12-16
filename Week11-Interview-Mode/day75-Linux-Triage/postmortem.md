
# Incident Postmortem — Simulated Linux Disk-Full Outage

**Incident ID:** DAY75-001  
**Environment:** Local Linux lab (simulated incident)  
**Severity:** SEV-2 (illustrative classification)  
**Status:** Resolved  
**Date:** 16 December 2026

## 1. Summary & Impact

A simulated Linux disk-full incident caused an application to fail when writing new log entries and temporary files.

The affected application experienced write failures and could not operate normally until filesystem capacity was restored.

**Impact:**
- Application log writes failed.
- Temporary file creation was affected.
- Application functionality was degraded.
- No actual customer or production impact occurred because this was a simulated lab incident.

**Duration:** Illustrative timeline; actual incident duration was not measured.

## 2. Timeline

| Time | Event |
|---|---|
| 10:00 | Simulated disk usage reaches a critical threshold. |
| 10:01 | Application begins reporting file write errors. |
| 10:02 | Troubleshooting begins with `df -h`. |
| 10:03 | Inode usage is checked using `df -i`. |
| 10:04 | Large log directories are investigated using `du`. |
| 10:06 | Log growth is identified as the primary contributor. |
| 10:08 | Safe cleanup and log management actions are planned. |
| 10:10 | Filesystem capacity is restored. |
| 10:12 | Application write functionality is verified. |

*Times are illustrative and must be replaced if actual drill timestamps are collected.*

## 3. Root Cause

The simulated incident was caused by uncontrolled application log growth.

The system did not have sufficient log rotation controls or proactive disk usage alerts.

The technical chain of events was:

1. Application logs continued growing.
2. Old logs were not rotated or compressed.
3. Filesystem capacity decreased.
4. The application could no longer write additional data.
5. Application operations began failing.

The incident exposed missing operational safeguards rather than an individual failure.

## 4. What Went Well / What Went Wrong

### What Went Well
- The Linux diagnostic commands helped identify filesystem usage.
- `df -h` provided an initial view of disk capacity.
- `df -i` helped rule out inode exhaustion.
- `du` helped identify large directories.
- The investigation followed a structured troubleshooting process.

### What Went Wrong
- No proactive disk usage alert existed.
- Log rotation was not sufficiently controlled.
- There was no automated cleanup policy for old logs.
- The recovery procedure was not documented before the exercise.

## 5. Action Items

| Action | Owner | Priority |
|---|---|---|
| Configure log rotation and compression | Linux/Platform Team | High |
| Add disk usage alerts at 80% | Monitoring Team | High |
| Add inode usage alerts | Monitoring Team | High |
| Document a disk-full recovery runbook | DevOps Team | Medium |
| Review application log retention | Application Team | Medium |
| Schedule periodic incident drills | SRE Team | Medium |

**Final lesson:** Improve system guardrails, monitoring, and recovery procedures so the same failure is less likely to recur.
