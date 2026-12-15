# Day 74 — Disaster Recovery, RTO/RPO & Backup/Restore Drills

> **DevOps Winter Arc | Week 10 | Day 74**  
> **Assignment:** Recovery Targets, Timed Restore Drills & DR Architecture  
> **Technology:** Docker, Docker Compose, PostgreSQL 16  
> **Environment:** Local machine — no AWS resources or cloud charges required.

---

## 1. Overview

Disaster Recovery (DR) is the process of restoring applications, infrastructure, and data after an unexpected failure or disaster.

In production environments, disasters can happen because of:

- Server or infrastructure failures.
- Database corruption.
- Accidental deletion of important data.
- Ransomware attacks.
- Cloud region outages.
- Human errors and incorrect deployments.
- Storage or hardware failures.

A reliable Disaster Recovery strategy ensures that critical business services can be restored within an acceptable timeframe and with acceptable data loss.

In this practical assignment, I performed a PostgreSQL disaster recovery drill using Docker Compose.

The exercise involved:

1. Creating a local PostgreSQL database.
2. Inserting sample production-like records.
3. Taking a logical database backup using `pg_dump`.
4. Simulating total database storage loss.
5. Rebuilding a fresh PostgreSQL database.
6. Restoring data from the SQL backup.
7. Measuring actual recovery time.
8. Verifying restored data integrity.
9. Demonstrating data loss using a fourth record inserted after the backup.
10. Comparing different Disaster Recovery architectures.

### Learning objectives

- Understand RTO and RPO.
- Differentiate High Availability and Disaster Recovery.
- Understand database backup and restore procedures.
- Perform a timed database recovery drill.
- Verify backup integrity and restored data.
- Understand the 3-2-1 backup rule.
- Compare Backup & Restore, Pilot Light, Warm Standby, and Multi-Site Active-Active.
- Understand Kubernetes Disaster Recovery using Terraform, ArgoCD, Velero, and RDS.
- Understand Point-in-Time Recovery (PITR).

---

## 2. Important Concepts

### 2.1 Recovery Time Objective (RTO)

RTO stands for **Recovery Time Objective**.

It is the maximum acceptable amount of time required to restore a service after a disaster.

Example:

Suppose a company operates an online shopping platform.

If the database goes down, the business may decide that the service must be restored within 3 minutes.

Therefore:

- Target RTO = 3 minutes.
- Target RTO = 180 seconds.

If recovery takes 90 seconds, the target is achieved.

If recovery takes 5 minutes, the target is missed.

**Formula:**

`RTO = Recovery completion time - Disaster recovery start time`

RTO helps organizations determine how quickly infrastructure and applications must recover.

### 2.2 Recovery Point Objective (RPO)

RPO stands for **Recovery Point Objective**.

It is the maximum acceptable amount of data loss, measured in time.

Example:

Suppose a database backup is taken every hour.

If the database fails just before the next backup, changes made since the previous backup may be lost.

The organization could lose approximately one hour of data.

Therefore, the backup frequency directly affects the achievable RPO.

**Example:**

| Backup frequency | Potential data loss |
|---|---|
| Every 24 hours | Up to approximately 24 hours |
| Every 6 hours | Up to approximately 6 hours |
| Every 1 hour | Up to approximately 1 hour |
| Every 15 minutes | Up to approximately 15 minutes |
| Continuous replication | Potentially seconds or less, depending on replication lag |

Actual RPO depends on the backup or replication method, its completion status, and the timing of the disaster.

### 2.3 Difference Between RTO and RPO

| RTO | RPO |
|---|---|
| Recovery Time Objective | Recovery Point Objective |
| Measures downtime | Measures potential data loss |
| Answers: How quickly must we recover? | Answers: How much data can we afford to lose? |
| Influences recovery infrastructure | Influences backup frequency and replication |
| Example: 3 minutes | Example: Last successful backup |

**Easy way to remember:**

- RTO = Time required to recover.
- RPO = Amount of data we can afford to lose.

### 2.4 High Availability (HA) vs Disaster Recovery (DR)

**High Availability:**

High Availability keeps services operational when an individual component or node fails.

Examples:
- Multiple application replicas.
- Database replication.
- Load balancers.
- Automatic failover.
- Multiple availability zones.

**Disaster Recovery:**

Disaster Recovery restores services after a major incident.

Examples:
- Recovering from a regional cloud outage.
- Restoring a deleted database.
- Recovering corrupted application data.
- Rebuilding infrastructure after a major failure.

| High Availability | Disaster Recovery |
|---|---|
| Focuses on service continuity | Focuses on restoring service after disaster |
| Handles component failures | Handles major failures and data loss |
| Usually involves redundancy | Usually involves backups and recovery infrastructure |
| Automatic failover may be possible | Recovery may require manual or automated restoration |

HA and DR complement each other. High Availability does not replace Disaster Recovery.

---

## 3. The 3-2-1 Backup Rule

The 3-2-1 backup rule is a common backup strategy.

It recommends:

- **3 copies:** Maintain three copies of important data.
- **2 media or storage tiers:** Store copies using two different storage types or tiers.
- **1 offsite copy:** Keep at least one copy in a separate location.

### Example

| Copy | Storage location |
|---|---|
| Primary | Production database |
| Second | Local backup storage |
| Third | Remote object storage |

### Immutable backups

An immutable backup cannot be modified or deleted during its configured retention period.

Example: Amazon S3 Object Lock.

Immutable backups are important for ransomware protection because attackers may attempt to delete or encrypt production data and its backups.

Keeping a protected offsite copy helps ensure recovery remains possible.

---

## 4. Disaster Recovery Strategies

There are four classic Disaster Recovery strategies.

### 4.1 Backup & Restore

**Architecture:**

- Backups are stored separately, preferably in another region.
- Infrastructure is provisioned when disaster recovery is required.
- The application and database are restored from backups.

Characteristics:

- Lowest cost.
- Longer recovery time.
- Suitable when extended downtime is acceptable.

Typical RTO/RPO: Hours / Hours.

### 4.2 Pilot Light

**Architecture:**

- Core infrastructure remains available in the DR region.
- Database replication or other critical data services are maintained.
- Application compute is scaled up during a disaster.

Characteristics:

- Lower cost than Warm Standby.
- Requires infrastructure scaling during recovery.
- Faster recovery than Backup & Restore.

Typical RTO/RPO: Tens of minutes / Minutes.

### 4.3 Warm Standby

**Architecture:**

- A scaled-down version of the full production environment runs in the DR region.
- Application and database components are already running.
- During a disaster, infrastructure is scaled up and traffic is redirected.

Characteristics:

- Faster recovery than Pilot Light.
- Higher infrastructure cost.
- More operational complexity.

Typical RTO/RPO: Minutes / Seconds–Minutes.

### 4.4 Multi-Site Active-Active

**Architecture:**

- Multiple regions operate production capacity simultaneously.
- All active regions can serve live traffic.
- Traffic is distributed across the available regions.

Characteristics:

- Highest cost.
- Highest operational complexity.
- Very fast recovery potential.

Typical RTO/RPO: Near-zero / Near-zero.

### Comparison Table

| DR strategy | Typical RTO | Typical RPO | Relative cost |
|---|---|---|---|
| Backup & Restore | Hours | Hours | Lowest ($) |
| Pilot Light | Tens of minutes | Minutes | Low–Moderate ($$) |
| Warm Standby | Minutes | Seconds–Minutes | Moderate–High ($$$) |
| Multi-Site Active-Active | Near-zero | Near-zero | Highest ($$$$) |

*These are typical illustrative ranges from the Day 74 assignment, not guaranteed recovery times.*

### Pilot Light vs Warm Standby

| Area | Pilot Light | Warm Standby |
|---|---|---|
| Infrastructure | Core components available | Full stack running at reduced capacity |
| Application servers | Started or scaled during recovery | Already running |
| Database | Replicated | Live database copy |
| Recovery process | Provision and scale compute | Scale existing environment |
| Cost | Lower | Higher |
| Complexity | Moderate | Higher |
| RTO | Tens of minutes | Minutes |

**When to choose Pilot Light:**

When the organization wants to reduce DR infrastructure cost and can tolerate a longer recovery time.

**When to choose Warm Standby:**

When the organization needs faster recovery and can afford to keep a reduced production environment running in another region.

---

## 5. Practical Lab — PostgreSQL Disaster Recovery

### 5.1 Lab architecture

This lab uses Docker Compose to run PostgreSQL locally.

```text
                 Local Machine
                      |
                      |
                Docker Compose
                      |
                      |
               PostgreSQL 16
                Container
              day74-postgres
                      |
                      |
                ordersdb
                      |
                      |
                 orders table
                      |
             3 sample records
                      |
                      |
                  pg_dump
                      |
                      v
              backups/ordersdb_backup.sql
                      |
                      |
               Simulated Disaster
                      |
             Delete container
             Delete pgdata volume
                      |
                      |
              Recreate PostgreSQL
                      |
                      |
                 Restore SQL
                      |
                      |
              Verify restored data
```

### 5.2 Prerequisites

Install or verify:

- Docker Engine.
- Docker Compose plugin.
- Linux terminal or another compatible shell.
- Basic SQL knowledge.

Check Docker:

```bash
docker --version
docker compose version
```

### 5.3 Create project directory

```bash
cd ~/DevOps-Winter-Arc/Week10

mkdir -p day74-dr-drill/backups

cd day74-dr-drill
```

Expected structure:

```text
day74-dr-drill/
├── docker-compose.yml
├── backups/
│   └── ordersdb_backup.sql
└── README.md
```

The backup file is generated during the practical exercise.

### 5.4 Create docker-compose.yml

```bash
nano docker-compose.yml
```

Configuration:

```yaml
services:
  postgres:
    image: postgres:16-alpine
    container_name: day74-postgres
    environment:
      - POSTGRES_USER=appuser
      - POSTGRES_PASSWORD=localdevpass
      - POSTGRES_DB=ordersdb
    volumes:
      - pgdata:/var/lib/postgresql/data
      - ./backups:/backups

volumes:
  pgdata:
```

### Explanation

| Configuration | Purpose |
|---|---|
| `postgres:16-alpine` | PostgreSQL 16 image |
| `container_name` | Sets a fixed container name |
| `POSTGRES_USER` | Database username |
| `POSTGRES_PASSWORD` | Local lab password |
| `POSTGRES_DB` | Initial database name |
| `pgdata` | Persistent database storage |
| `./backups:/backups` | Mounts local backup folder inside the container |

**Important distinction:**

The database files are stored in the Docker volume, while the SQL backup is stored in the local project directory.

This separation is essential for the disaster simulation.

### 5.5 Validate Docker Compose

```bash
docker compose config
```

Expected: Docker displays the resolved Compose configuration without errors.

### 5.6 Start PostgreSQL

```bash
docker compose up -d
```

Check running containers:

```bash
docker ps
```

Check PostgreSQL logs:

```bash
docker logs day74-postgres
```

Wait for PostgreSQL to become ready:

```bash
sleep 3
```

PostgreSQL should report that it is ready to accept connections.

### 5.7 Create database table and sample records

Run:

```bash
docker exec -i day74-postgres psql -U appuser -d ordersdb <<'EOF'
CREATE TABLE orders (
    id SERIAL PRIMARY KEY,
    item TEXT NOT NULL,
    amount INT NOT NULL
);

INSERT INTO orders (item, amount)
VALUES
    ('Cloud Server', 120),
    ('Managed DB', 250),
    ('Load Balancer', 45);

SELECT * FROM orders;
EOF
```

Expected output:

```text
 id |      item      | amount
----+----------------+--------
  1 | Cloud Server   |    120
  2 | Managed DB     |    250
  3 | Load Balancer  |     45
(3 rows)
```

### SQL explanation

- `CREATE TABLE`: Creates the orders table.
- `SERIAL`: Automatically generates an integer ID.
- `PRIMARY KEY`: Uniquely identifies every row.
- `TEXT`: Stores item names.
- `INT`: Stores numeric amounts.
- `NOT NULL`: Prevents empty values.
- `INSERT INTO`: Inserts records.
- `SELECT *`: Displays all table records.

### 5.8 Take a logical backup using pg_dump

```bash
docker exec day74-postgres pg_dump -U appuser -d ordersdb > backups/ordersdb_backup.sql
```

**What is pg_dump?**

`pg_dump` is a PostgreSQL utility used to export a database into a logical backup.

The backup includes the database objects and data needed to recreate the database.

Command explanation:

- `docker exec`: Executes a command inside the running container.
- `pg_dump`: Creates the logical backup.
- `-U appuser`: Database user.
- `-d ordersdb`: Database name.
- `>`: Redirects output to a local file.

### 5.9 Verify backup file

```bash
ls -lh backups/ordersdb_backup.sql
```

Check backup contents:

```bash
head -n 25 backups/ordersdb_backup.sql
```

The backup should exist and have a non-zero size.

Optional SQL parsing test:

```bash
docker exec -i day74-postgres psql -U appuser -d ordersdb -v ON_ERROR_STOP=1 < backups/ordersdb_backup.sql
```

This is only a preliminary check against the existing database. It may print messages about existing objects. The actual recovery test will restore into a newly initialized database.

### 5.10 Simulate total database storage loss

**WARNING: This command deletes the lab's PostgreSQL persistent volume.**

First verify:

```bash
pwd
ls -lh backups/ordersdb_backup.sql
```

Then execute:

```bash
docker compose down -v
```

Explanation:

- `docker compose down`: Stops and removes the Compose containers and network.
- `-v`: Removes the Compose-managed named volumes.

In this lab, the `pgdata` volume is deleted.

The SQL backup remains in the local `backups/` directory.

Verify:

```bash
docker ps -a
ls -lh backups/
```

The original container should be gone, but the backup file should remain.

### 5.11 Start recovery timer

```bash
START_TIME=$(date +%s)
```

This records the recovery start time as Unix epoch seconds.

### 5.12 Recreate PostgreSQL

```bash
docker compose up -d

sleep 4
```

Verify:

```bash
docker ps
docker logs day74-postgres
```

Wait until PostgreSQL is ready to accept connections.

### 5.13 Restore database from backup

```bash
docker exec -i day74-postgres psql -U appuser -d ordersdb < backups/ordersdb_backup.sql
```

Explanation:

- `docker exec`: Runs a command inside the new container.
- `psql`: PostgreSQL command-line client.
- `-U appuser`: Connects as the database user.
- `-d ordersdb`: Selects the target database.
- `<`: Feeds the SQL backup into PostgreSQL.

The original table and its records are recreated.

### 5.14 Stop recovery timer

Immediately after the restore command finishes:

```bash
END_TIME=$(date +%s)
```

Calculate actual recovery time:

```bash
echo "Measured Recovery Time (Actual RTO): $((END_TIME - START_TIME)) seconds"
```

Example:

```text
Measured Recovery Time (Actual RTO): 18 seconds
```

This is an illustrative example only. Record the actual value from your own terminal.

### 5.15 Compare actual RTO with target RTO

Target RTO:

```text
3 minutes = 180 seconds
```

Run:

```bash
ACTUAL_RTO=$((END_TIME - START_TIME))

if [ "$ACTUAL_RTO" -le 180 ]; then
    echo "RTO TARGET ACHIEVED"
else
    echo "RTO TARGET MISSED"
fi
```

Interpretation:

- Actual RTO less than or equal to 180 seconds: Target achieved.
- Actual RTO greater than 180 seconds: Target missed.

**Measurement note:** This lab measures from the start of recovery until the SQL restore command completes. A production RTO measurement should also include service health checks and the point at which the application is ready to serve traffic.

### 5.16 Verify restored database

```bash
docker exec day74-postgres psql -U appuser -d ordersdb -c "SELECT * FROM orders;"
```

Expected:

```text
 id |      item      | amount
----+----------------+--------
  1 | Cloud Server   |    120
  2 | Managed DB     |    250
  3 | Load Balancer  |     45
(3 rows)
```

Check record count:

```bash
docker exec day74-postgres psql -U appuser -d ordersdb -c "SELECT COUNT(*) FROM orders;"
```

Expected:

```text
 count
-------
     3
```

**Result:** The original database volume was destroyed, a fresh database was created, and all three backed-up records were restored.

---

## 6. RPO Experiment — Demonstrating Data Loss

The next exercise demonstrates why backup frequency determines how much data can be lost.

### Step 1: Insert a fourth record after the backup

```bash
docker exec day74-postgres psql -U appuser -d ordersdb -c "INSERT INTO orders (item, amount) VALUES ('Monitoring Service', 80);"
```

Verify:

```bash
docker exec day74-postgres psql -U appuser -d ordersdb -c "SELECT * FROM orders;"
```

Expected: Four records.

```text
 1 | Cloud Server
 2 | Managed DB
 3 | Load Balancer
 4 | Monitoring Service
```

### Step 2: Simulate another disaster

Verify that the original backup still exists:

```bash
ls -lh backups/ordersdb_backup.sql
```

Delete the database container and volume:

```bash
docker compose down -v
```

### Step 3: Recreate PostgreSQL

```bash
docker compose up -d

sleep 4
```

### Step 4: Restore the original backup

```bash
docker exec -i day74-postgres psql -U appuser -d ordersdb < backups/ordersdb_backup.sql
```

### Step 5: Verify restored records

```bash
docker exec day74-postgres psql -U appuser -d ordersdb -c "SELECT * FROM orders;"
```

Expected:

```text
 id |      item      | amount
----+----------------+--------
  1 | Cloud Server   |    120
  2 | Managed DB     |    250
  3 | Load Balancer  |     45
(3 rows)
```

The fourth record, `Monitoring Service`, is missing.

### Why was the fourth record lost?

The backup was created before the fourth record was inserted.

Therefore, the SQL dump contains only the database state at the backup time.

When the original database was destroyed, the fourth record was unavailable in the backup.

Restoring the old backup brought back only the three records that existed at the time of backup.

### RPO conclusion

This demonstrates that:

- A backup represents a specific recovery point.
- Data written after the backup may be lost.
- More frequent backups can reduce potential data loss.
- Continuous replication and transaction-log backups can provide finer recovery points.

To calculate a time-based RPO, record the backup completion time and disaster time, then compare them. The assignment's experiment primarily demonstrates the loss of changes made after the last snapshot.

---

## 7. Point-in-Time Recovery (PITR)

Point-in-Time Recovery allows a database to be restored to a specific time.

Example:

A developer accidentally runs:

```sql
DROP TABLE orders;
```

at 2:15 PM.

If the database has a valid base backup and the required transaction logs, PITR can restore the database to a point just before 2:15 PM.

### How PITR works

1. A base backup is created.
2. Database transaction logs are continuously archived.
3. A recovery system restores the base backup.
4. Required logs are replayed.
5. Recovery stops at the requested time.

PITR is useful when:

- A table is accidentally deleted.
- Incorrect data is inserted.
- An application writes corrupted records.
- A destructive operation must be reversed.

PITR can reduce data loss compared with restoring an older scheduled backup.

---

## 8. Kubernetes Disaster Recovery

The assignment also introduces Kubernetes DR using Terraform, ArgoCD, Velero, and Amazon RDS.

### 8.1 Terraform

Terraform is an Infrastructure as Code tool.

It can rebuild infrastructure such as:

- VPC and networking.
- Kubernetes clusters.
- Worker node groups.
- IAM roles and policies.
- Supporting cloud infrastructure.

In disaster recovery, Terraform helps recreate the infrastructure required to run applications.

### 8.2 ArgoCD

ArgoCD is a GitOps continuous delivery tool.

It monitors Git repositories and synchronizes the desired application configuration with Kubernetes.

It can recreate:

- Deployments.
- Services.
- ConfigMaps.
- Ingress resources.
- Other application manifests stored in Git.

### 8.3 Velero

Velero is a Kubernetes backup and restore tool.

It can back up:

- Kubernetes API resources.
- Namespaces.
- Deployments and Services.
- Persistent Volume Claims.
- Persistent volume data when supported storage backup integrations are configured.

Velero can restore workloads into a replacement Kubernetes cluster.

### 8.4 Amazon RDS

Amazon RDS provides managed database capabilities.

Disaster recovery options include:

- Automated database snapshots.
- Point-in-Time Recovery.
- Cross-region read replicas.

### 8.5 How the tools work together

| Tool | Responsibility |
|---|---|
| Terraform | Rebuild infrastructure and Kubernetes cluster |
| ArgoCD | Recreate stateless applications from Git |
| Velero | Restore Kubernetes resources and persistent volume data |
| Amazon RDS | Restore database using snapshots, PITR, or cross-region replicas |

### Kubernetes recovery sequence

1. A production cluster becomes unavailable.
2. Terraform provisions replacement infrastructure and a Kubernetes cluster.
3. ArgoCD connects to the replacement cluster and synchronizes application manifests from Git.
4. Velero restores backed-up Kubernetes resources and persistent volume data.
5. RDS recovery procedures restore or promote the required database.
6. Application connectivity and data integrity are verified.
7. Traffic is redirected to the recovered environment.

### Why isn't GitOps alone enough for stateful applications?

GitOps stores desired application configuration in Git.

However, Git does not automatically contain the actual records stored in database persistent volumes.

For example, ArgoCD may recreate a PostgreSQL Deployment and PVC, but the database records still need to be restored from a data backup or replication system.

Therefore, GitOps must be combined with a suitable data recovery strategy.

---

## 9. DR Runbook

A Disaster Recovery Runbook documents the commands and checks required to restore a service.

### Objective

Restore PostgreSQL after losing its container and persistent volume.

### Recovery targets

- Target RTO: 180 seconds.
- Target RPO: Last successful backup.

### Prerequisites

- Docker and Docker Compose installed.
- Valid `docker-compose.yml`.
- Valid backup at `backups/ordersdb_backup.sql`.

### Step 1: Verify backup

```bash
ls -lh backups/ordersdb_backup.sql
```

Confirm the file exists and is not empty.

### Step 2: Simulate disaster

```bash
docker compose down -v
```

### Step 3: Start recovery timer

```bash
START_TIME=$(date +%s)
```

### Step 4: Rebuild database

```bash
docker compose up -d
sleep 4
docker logs day74-postgres
```

Confirm PostgreSQL is ready.

### Step 5: Restore backup

```bash
docker exec -i day74-postgres psql -U appuser -d ordersdb < backups/ordersdb_backup.sql
```

### Step 6: Stop timer and calculate RTO

```bash
END_TIME=$(date +%s)

echo "Actual RTO: $((END_TIME - START_TIME)) seconds"
```

### Step 7: Verify records

```bash
docker exec day74-postgres psql -U appuser -d ordersdb -c "SELECT * FROM orders;"
```

### Step 8: Confirm recovery

Check that:

- PostgreSQL is ready.
- The database exists.
- The orders table exists.
- All expected records are present.
- The measured recovery time is within the target.

---

## 10. Troubleshooting

### Problem 1: Docker command not found

Check:

```bash
docker --version
```

Install Docker Engine and the Compose plugin if they are missing.

### Problem 2: Container is not running

Check:

```bash
docker ps -a
docker logs day74-postgres
```

Inspect the container logs for initialization errors.

### Problem 3: PostgreSQL is not ready

Check:

```bash
docker exec day74-postgres pg_isready -U appuser -d ordersdb
```

Wait for the database to finish initialization before restoring.

### Problem 4: Backup file is missing

Check:

```bash
ls -lah backups/
```

If the backup was accidentally deleted, the database cannot be restored using that backup. Recreate the database and take a new backup if the original data is still available.

### Problem 5: Permission denied

Check local file permissions:

```bash
ls -l backups/
```

Ensure the current user can read the backup file.

### Problem 6: Restore reports SQL errors

Use:

```bash
docker exec -i day74-postgres psql -U appuser -d ordersdb -v ON_ERROR_STOP=1 < backups/ordersdb_backup.sql
```

Inspect the first reported SQL error rather than assuming the restore succeeded.

### Problem 7: Database is empty after restore

Check:

```bash
docker logs day74-postgres

docker exec day74-postgres psql -U appuser -d ordersdb -c "\dt"
```

Confirm the correct database and backup file were used.

---

## 11. Submission Checklist

- [ ] Submit `docker-compose.yml`.
- [ ] Submit a short DR runbook containing the exact restore commands.
- [ ] Capture terminal output showing backup file size.
- [ ] Capture the simulated disaster command: `docker compose down -v`.
- [ ] Capture measured recovery time in seconds.
- [ ] Capture `SELECT * FROM orders;` after restoration.
- [ ] Compare actual RTO with the 3-minute target.
- [ ] Explain why the fourth record was lost.
- [ ] Compare Pilot Light and Warm Standby in terms of cost, complexity, and RTO.
- [ ] Explain how Terraform, ArgoCD, and Velero work together to recover a lost Kubernetes cluster.

### Suggested evidence screenshots

1. PostgreSQL container running.
2. Three records inserted into the orders table.
3. Backup file created and its size displayed.
4. Database volume destruction using `docker compose down -v`.
5. Fresh PostgreSQL container running after disaster.
6. Database restoration command.
7. Actual RTO measurement.
8. Restored three-record result.
9. Fourth record inserted.
10. Second disaster and restore showing the fourth record missing.

---

## 12. Interview Questions and Answers

### Q1. What is the difference between RTO and RPO?

RTO is the maximum acceptable recovery time after a disaster. RPO is the maximum acceptable data loss measured in time.

### Q2. How do RTO and RPO influence infrastructure cost?

Lower RTO requires faster recovery infrastructure, automation, and standby environments. Lower RPO requires more frequent backups or continuous replication. These requirements generally increase cost.

### Q3. What is the difference between HA and DR?

HA maintains service availability during individual component failures. DR restores services after major incidents such as regional outages, corruption, or accidental deletion.

### Q4. Explain Backup & Restore.

Backups are stored separately. After a disaster, infrastructure is provisioned and data is restored from the backup. It is economical but generally has a longer RTO.

### Q5. What is Pilot Light?

Pilot Light keeps core infrastructure and data services ready in a DR region. Compute resources are started or scaled during recovery.

### Q6. What is Warm Standby?

Warm Standby maintains a scaled-down copy of the complete application environment in another region. It can be scaled up during a disaster.

### Q7. What is Multi-Site Active-Active?

Multiple production regions serve traffic simultaneously, offering fast recovery but requiring more infrastructure and operational complexity.

### Q8. Why is an untested backup not a reliable backup?

A backup may be corrupted, incomplete, inaccessible, or impossible to restore. Restore drills verify that the backup actually works.

### Q9. Explain the 3-2-1 backup rule.

Keep three copies of data, on two different storage media or tiers, with one copy offsite or immutable.

### Q10. Why are immutable backups important?

They protect backup data from unauthorized modification and deletion, particularly during ransomware attacks.

### Q11. How does Velero help with Kubernetes DR?

Velero backs up Kubernetes resources and can coordinate persistent volume backups. It can restore these resources into a replacement cluster.

### Q12. Why isn't GitOps alone enough for stateful applications?

GitOps can recreate application configuration, but it does not automatically restore the actual database records stored in persistent volumes.

### Q13. What is Point-in-Time Recovery?

PITR restores a database to a selected point in time using a base backup and transaction logs.

### Q14. How can a company reduce RPO?

By taking backups more frequently, using transaction-log archiving, and implementing suitable database replication.

### Q15. How can a company reduce RTO?

By automating infrastructure provisioning, maintaining standby environments, documenting recovery procedures, and regularly testing restore operations.

---

## 13. Cleanup

After completing the practical exercise and collecting all evidence:

```bash
docker compose down -v
```

This removes:

- PostgreSQL container.
- Compose network.
- PostgreSQL persistent volume.

The local backup remains in:

```text
backups/ordersdb_backup.sql
```

To delete it when no longer required:

```bash
rm backups/ordersdb_backup.sql
```

**Important:** The assignment uses PostgreSQL development credentials and local development configuration. Do not reuse these settings in production.

In production:

- Encrypt backups at rest.
- Restrict access to backup storage.
- Keep backups in a separate account or region where appropriate.
- Use immutable retention where required.
- Test recovery regularly.
- Monitor backup completion and restore success.

---

## 14. Final Learning Summary

In Day 74, I learned how to plan and test Disaster Recovery procedures.

I understood that RTO defines how quickly a service must recover, while RPO defines how much data loss is acceptable.

I used Docker Compose to deploy PostgreSQL, created an orders database, inserted three sample records, and took a logical backup using `pg_dump`.

I then simulated a complete loss of the database container and persistent volume using `docker compose down -v`.

After recreating PostgreSQL, I restored the SQL backup using `psql`, measured the recovery time, and verified the restored records.

I also inserted a fourth record after the original backup and repeated the disaster recovery process. The fourth record was lost because it was not included in the earlier backup. This demonstrated the relationship between backup frequency and RPO.

Finally, I studied the 3-2-1 backup rule, immutable backups, Point-in-Time Recovery, the four classic DR strategies, and Kubernetes Disaster Recovery using Terraform, ArgoCD, Velero, and Amazon RDS.

### Key takeaways

- A backup is useful only when it can be restored.
- RTO measures recovery time.
- RPO measures acceptable data loss.
- Backup frequency influences RPO.
- Recovery automation helps reduce RTO.
- Immutable offsite backups improve resilience.
- Regular disaster recovery drills validate recovery procedures.
- Kubernetes GitOps must be combined with persistent data recovery for stateful applications.

**Day 74 motto: Back it up. Break it safely. Prove the restore.**
