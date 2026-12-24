# Day 83 — AWS Interview Sprint: Revision, 50 Questions & 5 Scenarios

## DevOps Winter Arc — Interview Preparation

**Assignment:** Aggressive AWS Technical Recall & Architecture Defense

**Focus Areas:** AWS Networking, IAM, EC2, Load Balancing, EKS, S3, RDS, CloudWatch, CloudTrail, AWS Systems Manager, Cost Optimization and Production Architecture Scenarios.

**Execution Mode:** Offline — Zero AWS Charges.

---

# 1. Project Overview

Day 83 focuses on strengthening AWS technical knowledge and preparing for real-world DevOps and Cloud Engineer interviews.

The objective is not to learn new technologies. Instead, the assignment emphasizes technical recall, spoken answers, troubleshooting and architecture defense.

A DevOps engineer should be able to:

- Explain AWS services clearly.
- Compare similar AWS services.
- Design secure and highly available architectures.
- Troubleshoot networking and application failures.
- Understand IAM and security controls.
- Optimize AWS infrastructure costs.
- Explain production failure scenarios.
- Defend architectural decisions using technical reasoning.

The assignment has three major sessions:

| Session | Duration | Objective |
|---|---:|---|
| Morning AWS Revision | 60 minutes | Revise AWS services and cost drivers |
| Afternoon 50-Question Drill | 90 minutes | Answer 50 AWS interview questions aloud |
| Evening Production Scenarios | 60 minutes | Design and explain five AWS architecture scenarios |

## Required Deliverables

The assignment requires two files:

1. `weak-spots.md`
2. `aws-scenarios.md`

The final project structure:

```text
day83-aws-sprint/
│
├── README.md
├── weak-spots.md
└── aws-scenarios.md
```

---

# 2. Learning Objectives

By completing Day 83, I should be able to:

1. Explain VPC architecture and AWS networking.
2. Understand public and private subnet routing.
3. Compare Security Groups and Network ACLs.
4. Explain IAM Roles, STS and OIDC.
5. Understand IRSA for EKS workloads.
6. Compare ALB and NLB.
7. Explain Auto Scaling Groups and scaling policies.
8. Compare EC2 purchasing options.
9. Understand S3 storage classes and lifecycle policies.
10. Explain S3 Versioning and Object Lock.
11. Compare EBS, EFS and S3.
12. Understand RDS Multi-AZ and Read Replicas.
13. Explain CloudWatch, CloudTrail and AWS Config.
14. Understand Systems Manager Session Manager.
15. Design secure, highly available AWS architectures.
16. Identify and optimize AWS cost drivers.
17. Answer technical interview questions confidently.

---

# 3. Morning Revision — AWS Core Services

The morning session requires revising the major AWS services and their responsibilities.

## 3.1 Amazon VPC

Amazon Virtual Private Cloud provides a logically isolated network in AWS.

A VPC allows users to define:

- IPv4 and IPv6 address ranges.
- Subnets.
- Route tables.
- Internet Gateways.
- NAT Gateways.
- Security Groups.
- Network ACLs.
- VPC Endpoints.

### Important VPC Components

| Component | Purpose |
|---|---|
| VPC | Isolated virtual network |
| CIDR | Defines the IP address range |
| Subnet | Divides a VPC address range |
| Route Table | Controls traffic routing |
| Internet Gateway | Enables internet connectivity |
| NAT Gateway | Provides outbound connectivity for private subnets |
| Security Group | Stateful network firewall |
| NACL | Stateless subnet-level network firewall |
| VPC Peering | Connects two VPCs privately |
| Transit Gateway | Central network hub |
| VPC Endpoint | Private access to supported AWS services |

### Public vs Private Subnets

A public subnet has a route to an Internet Gateway.

A private subnet does not have a direct route to an Internet Gateway.

Private instances can access the internet through a NAT Gateway when the required route and network configuration are present.

### Security Groups vs NACLs

| Feature | Security Group | NACL |
|---|---|---|
| Type | Stateful | Stateless |
| Attachment | Network interface | Subnet |
| Rules | Allow rules | Allow and deny |
| Return traffic | Automatically allowed | Must be explicitly permitted |
| Evaluation | All applicable rules | Ordered rules |

### Internet Gateway vs NAT Gateway

An Internet Gateway enables eligible VPC resources to communicate with the internet.

A NAT Gateway allows resources in private subnets to initiate outbound internet connections without permitting unsolicited inbound internet connections.

### VPC Peering vs Transit Gateway

VPC Peering provides a direct private connection between two VPCs and is non-transitive.

Transit Gateway provides a centralized hub for connecting multiple VPCs and on-premises networks.

### Gateway Endpoint vs Interface Endpoint

Gateway Endpoints support S3 and DynamoDB.

Interface Endpoints use AWS PrivateLink and create private network interfaces inside subnets.

Gateway Endpoints use route tables, while Interface Endpoints use endpoint network interfaces and Security Groups.

---

## 3.2 IAM and AWS Security

AWS Identity and Access Management controls access to AWS services and resources.

### Important IAM Concepts

| Concept | Explanation |
|---|---|
| IAM User | Identity that can have long-term credentials |
| IAM Role | Assumable identity providing temporary credentials |
| IAM Policy | Defines permissions |
| STS | AWS Security Token Service |
| AssumeRole | Obtains temporary role credentials |
| OIDC | Federated identity mechanism |
| IRSA | IAM Roles for Service Accounts |
| KMS | Encryption key management |
| Secrets Manager | Secure secret storage and rotation |
| Parameter Store | Configuration and parameter storage |

### IAM Roles vs IAM Users

IAM Users can have long-term access credentials.

IAM Roles provide temporary credentials and are generally preferred for applications and AWS workloads.

### STS AssumeRole

AWS Security Token Service allows an authorized principal to assume an IAM Role and receive temporary security credentials.

The role trust policy controls who can assume the role.

### OIDC with GitHub Actions

OIDC allows GitHub Actions to obtain temporary AWS credentials without storing long-lived AWS access keys.

Process:

```text
GitHub Actions Workflow
        |
        v
GitHub OIDC Identity Token
        |
        v
AWS IAM Trust Policy
        |
        v
STS AssumeRoleWithWebIdentity
        |
        v
Temporary AWS Credentials
        |
        v
AWS Resource Access
```

Trust conditions should restrict the repository, branch or deployment environment as appropriate.

### IRSA in EKS

IAM Roles for Service Accounts connects a Kubernetes ServiceAccount with an AWS IAM Role.

This allows Pods to receive temporary AWS credentials with only the required permissions.

### Explicit Deny

An explicit Deny overrides an Allow when applicable.

This is an important IAM policy evaluation rule.

### KMS

AWS Key Management Service manages cryptographic keys for encryption and decryption.

Customer-managed keys provide additional control over key policies, permissions and lifecycle.

### Secrets Manager vs Parameter Store

Secrets Manager is designed for secret storage and supports managed rotation integrations.

Parameter Store is useful for configuration values and SecureString parameters.

Choose based on rotation, access requirements, lifecycle and cost.

---

## 3.3 EC2 and Load Balancing

Amazon EC2 provides virtual servers in AWS.

### EC2 Launch Template

Defines instance launch configuration:

- AMI.
- Instance type.
- Key pair.
- Storage.
- Security Groups.
- User data.
- IAM instance profile.

Launch Templates can be versioned and used by Auto Scaling Groups.

### Auto Scaling Group

An Auto Scaling Group maintains the desired number of EC2 instances.

It supports:

- Minimum capacity.
- Maximum capacity.
- Desired capacity.
- Health checks.
- Scaling policies.
- Replacement of unhealthy instances.

### Target Tracking vs Step Scaling

Target tracking automatically adjusts capacity to maintain a target metric.

Step scaling applies configured scaling adjustments based on CloudWatch alarm thresholds.

### ALB vs NLB

| Feature | ALB | NLB |
|---|---|---|
| Layer | Layer 7 | Layer 4 |
| Protocols | HTTP/HTTPS | TCP/UDP/TLS |
| Routing | Host and path based | Connection-level |
| Common use | Web applications | High-performance network traffic |

### Target Groups

A Target Group contains registered backend targets and health-check settings.

The load balancer forwards requests to healthy targets.

### Connection Draining

Connection draining, also called deregistration delay, allows existing connections or requests to complete while a target is removed from service.

### EC2 Purchasing Options

| Option | Explanation |
|---|---|
| On-Demand | Flexible compute without long-term commitment |
| Spot | Discounted spare capacity with interruption risk |
| Savings Plans | Discounts in exchange for committed eligible usage |

### EKS Managed Node Groups vs Fargate

Managed Node Groups provide EC2 worker nodes with AWS-managed lifecycle operations.

Fargate runs eligible Pods on serverless compute without requiring users to manage worker nodes.

---

## 3.4 AWS Storage and Databases

### Amazon S3

S3 is an object storage service.

Common storage classes include:

- S3 Standard.
- S3 Intelligent-Tiering.
- S3 Standard-IA.
- S3 One Zone-IA.
- S3 Glacier Instant Retrieval.
- S3 Glacier Flexible Retrieval.
- S3 Glacier Deep Archive.

### S3 Lifecycle Policies

Lifecycle policies automate:

- Object transitions.
- Object expiration.
- Noncurrent version expiration.
- Incomplete multipart upload cleanup.

Storage class selection should consider access frequency, retrieval charges, minimum storage duration and recovery requirements.

### S3 Versioning

Versioning stores multiple versions of an object.

It helps recover from accidental overwrites and deletions.

Versioning alone does not guarantee protection from permanent deletion of all versions.

### S3 Object Lock

Object Lock provides WORM protection for object versions.

Two important modes:

**Governance Mode**

Authorized principals with the required permissions can bypass retention.

**Compliance Mode**

Protected object versions cannot be deleted or modified during the retention period, including by the account root user.

### EBS gp3 vs io2

| Feature | gp3 | io2 |
|---|---|---|
| Type | General-purpose SSD | Provisioned IOPS SSD |
| Main purpose | General workloads | I/O-intensive workloads |
| Performance | Configurable IOPS and throughput | High-performance I/O |
| Typical use | General application storage | Critical databases and demanding workloads |

### EFS vs EBS

EBS provides block storage typically attached to EC2.

EFS provides shared elastic file storage that multiple Linux instances can mount.

### RDS Multi-AZ vs Read Replica

| Feature | Multi-AZ | Read Replica |
|---|---|---|
| Primary purpose | High availability | Read scaling |
| Failover | Designed for managed failover | Not equivalent to automatic Multi-AZ failover |
| Traffic | Primarily primary database traffic | Read traffic |
| Use case | Availability and recovery | Read-heavy workloads |

### RDS Backups

Automated backups support recovery within the configured retention period.

Point-in-Time Recovery allows restoration to a selected time within the available recovery window.

---

## 3.5 AWS Monitoring and Operations

### CloudWatch

CloudWatch collects metrics, logs and events.

It supports dashboards, alarms and operational automation.

### CloudWatch Metrics

Numerical time-series data such as:

- EC2 CPU utilization.
- Network throughput.
- ALB request count.
- RDS connections.
- Application latency.

### CloudWatch Logs

Stores:

- Application logs.
- System logs.
- Service logs.
- Custom application events.

### CloudWatch Alarms

Evaluate metrics against configured thresholds and trigger actions.

### CloudTrail

CloudTrail records AWS API activity.

It helps answer:

- Who performed an action?
- Which AWS API was called?
- When was it called?
- Which resource was affected?

### VPC Flow Logs

VPC Flow Logs record network traffic metadata.

They are useful for investigating accepted and rejected traffic.

They do not record packet payload contents.

### AWS Config

AWS Config records resource configuration changes and evaluates configurations against compliance rules.

### Systems Manager Session Manager

Session Manager provides managed access to EC2 without requiring inbound SSH or public bastion hosts.

It uses:

- SSM Agent.
- IAM authorization.
- Systems Manager connectivity.
- Optional session logging.

### AWS Organizations and SCPs

AWS Organizations centrally manages multiple AWS accounts.

Service Control Policies define the maximum available permissions for principals in member accounts.

An SCP does not grant permissions by itself.

---

# 4. Afternoon Drill — 50 AWS Interview Questions

The assignment requires answering 50 AWS questions aloud.

Each answer should take no more than 90 seconds.

If a question takes more than ten seconds to begin answering, mark it as a weak spot.

The five pillars are:

| Pillar | Question Numbers | Count |
|---|---|---:|
| VPC and Networking | Q1–Q10 | 10 |
| IAM and Security | Q11–Q20 | 10 |
| Compute and Load Balancing | Q21–Q30 | 10 |
| Storage and Databases | Q31–Q40 | 10 |
| Monitoring and Operations | Q41–Q50 | 10 |

## 4.1 VPC and Networking — Q1 to Q10

1. What is a CIDR block and how do you calculate IP addresses?
2. What is the difference between public and private subnets?
3. Internet Gateway vs NAT Gateway?
4. What is a Route Table?
5. Security Group vs NACL?
6. VPC Peering vs Transit Gateway?
7. Gateway Endpoint vs Interface Endpoint?
8. What is AWS PrivateLink?
9. What is Route 53?
10. How would you troubleshoot an EC2 instance that cannot reach the internet?

## 4.2 IAM and Security — Q11 to Q20

11. IAM Role vs IAM User?
12. What is STS AssumeRole?
13. How does OIDC work with GitHub Actions?
14. What is IRSA in EKS?
15. Identity-based policy vs resource-based policy?
16. What happens when Explicit Deny and Allow both apply?
17. What is AWS KMS?
18. Secrets Manager vs Parameter Store?
19. How do you secure AWS secrets?
20. How do you restrict GitHub Actions to only required AWS permissions?

## 4.3 Compute and Load Balancing — Q21 to Q30

21. What is an EC2 Launch Template?
22. What is an Auto Scaling Group?
23. Target Tracking vs Step Scaling?
24. ALB vs NLB?
25. What is a Target Group?
26. What are load balancer health checks?
27. What is connection draining?
28. Spot vs On-Demand vs Savings Plans?
29. EKS Managed Node Groups vs Fargate?
30. CPU is only 40%, but an application is slow. What would you investigate?

## 4.4 Storage and Databases — Q31 to Q40

31. What are common S3 storage classes?
32. What is an S3 Lifecycle Policy?
33. What is S3 Versioning?
34. What is S3 Object Lock?
35. EBS gp3 vs io2?
36. EFS vs EBS?
37. RDS Multi-AZ vs Read Replica?
38. What is an RDS automated backup?
39. What is Point-in-Time Recovery?
40. How do you protect important financial audit logs in S3?

## 4.5 Monitoring and Operations — Q41 to Q50

41. What is Amazon CloudWatch?
42. CloudWatch Metrics vs Logs?
43. What is a CloudWatch Alarm?
44. What is AWS CloudTrail?
45. What are VPC Flow Logs?
46. What is AWS Config?
47. What is Systems Manager Session Manager?
48. Session Manager vs SSH?
49. What is AWS Organizations?
50. What is an SCP?

---

# 5. Weak Spots Tracking

The `weak-spots.md` file tracks questions that require additional revision.

## Confidence Scale

| Score | Meaning |
|---|---|
| 3 | Strong answer |
| 2 | Partial answer |
| 1 | Weak answer |
| 0 | Could not answer |

## Required Weak Spots Format

For each of the five weakest questions, document:

- Question.
- What was difficult.
- Correct answer in three concise bullets.
- Final re-review status.

Example:

### Example — NAT Gateway vs VPC Endpoint

**Question:** Why use VPC Endpoints instead of NAT Gateway for S3 traffic?

**Weakness:** I initially assumed all AWS service traffic must traverse NAT.

**Correct answer:**

- S3 Gateway Endpoint provides private access through route tables.
- Supported S3 traffic can bypass NAT Gateway data processing.
- Correct route-table associations and endpoint policies are important.

Re-answer the question without reading before marking it complete.

---

# 6. Evening Drill — Five Production AWS Scenarios

The assignment requires five architecture scenarios.

Every scenario must explain:

1. Architecture.
2. Security.
3. Monitoring.
4. At least two trade-offs.
5. Failure handling or operational considerations.

Each scenario should be explained aloud for approximately three minutes.

---

# 7. Scenario 1 — Private EC2 to Third-Party Database

## Problem

A private EC2 instance must connect to an external database that requires static public IP allowlisting.

## Architecture

```text
                   AWS VPC
                      |
             +--------+--------+
             |                 |
            AZ-1              AZ-2
             |                 |
        Private EC2       Private EC2
             |                 |
        Route Table        Route Table
             |                 |
          NAT GW            NAT GW
             |                 |
          EIP-1              EIP-2
             |                 |
             +--------+--------+
                      |
                   Internet
                      |
                      v
             Third-Party Database
             Allows EIP-1 and EIP-2
```

## Architecture Design

1. Place EC2 instances in private subnets.
2. Deploy a NAT Gateway in each required AZ.
3. Associate each NAT Gateway with an Elastic IP.
4. Route private subnet outbound traffic through its same-AZ NAT Gateway.
5. Provide both Elastic IP addresses to the database provider.

## Security Controls

- Restrict EC2 Security Group egress to the required database destination and port.
- Use TLS.
- Store credentials in AWS Secrets Manager.
- Attach a least-privilege IAM instance profile.
- Keep EC2 instances private.
- Avoid exposing database credentials in user data or scripts.

## Monitoring

- NAT Gateway CloudWatch metrics.
- VPC Flow Logs.
- Database connection errors.
- Application logs.
- Database latency.

## Alternatives

- PrivateLink, if the database provider supports it.
- Site-to-Site VPN.
- Direct Connect where appropriate.

## Trade-Offs

1. One NAT Gateway per AZ improves availability but increases hourly and data-processing costs.
2. One shared NAT Gateway is cheaper but introduces an AZ dependency and possible cross-AZ data transfer.
3. Private connectivity may improve security but requires provider support and additional configuration.

---

# 8. Scenario 2 — Zero-Bastion SSH Access

## Problem

Security prohibits opening port 22 or operating public bastion hosts, but engineers need emergency shell access to private EC2 nodes.

## Architecture

```text
Engineer
   |
   v
AWS Console / CLI
   |
   v
IAM Authentication
   |
   v
Systems Manager
   |
   v
VPC Interface Endpoints
   |
   v
SSM Agent
   |
   v
Private EC2 Instance
```

## Architecture Design

1. Install or use SSM Agent on EC2.
2. Attach an appropriate IAM instance profile.
3. Create required Systems Manager interface endpoints.
4. Configure private DNS where appropriate.
5. Ensure EC2 can reach endpoint ENIs over HTTPS.
6. Use Session Manager through the AWS Console or CLI.

Common interface endpoints include:

- `ssm`
- `ssmmessages`
- `ec2messages` where required by the region and agent configuration.

## Security Controls

- No inbound SSH port 22.
- No public IP requirement.
- Least-privilege IAM session permissions.
- Organizational MFA controls where applicable.
- Session encryption.
- Session logging to CloudWatch Logs or S3.

## Monitoring

- CloudTrail session-related API activity.
- Session Manager logs.
- SSM managed-node health.
- Alerts for unexpected administrative sessions.

## Trade-Offs

1. Session Manager avoids bastion infrastructure and inbound SSH exposure but requires SSM Agent and correct IAM configuration.
2. Interface Endpoints introduce hourly and processing costs but allow private connectivity.
3. Centralized session logging improves auditability but increases storage costs.

---

# 9. Scenario 3 — Sudden NAT Gateway Bill Spike

## Problem

The monthly AWS bill increases by $1,200 due to NAT Gateway data processing.

## Investigation

1. Open Cost Explorer.
2. Filter NAT Gateway usage and data-processing charges.
3. Compare current and previous billing periods.
4. Identify high-volume VPCs and workloads.
5. Inspect VPC Flow Logs.
6. Check whether S3, DynamoDB or ECR traffic unnecessarily traverses NAT.
7. Review cross-AZ traffic and route-table configuration.

## Architecture Improvements

- Add S3 Gateway Endpoints.
- Add DynamoDB Gateway Endpoints.
- Add ECR API Interface Endpoints.
- Add ECR Docker Registry Interface Endpoints.
- Ensure required S3 access for container image layers.
- Keep NAT for genuine external internet traffic.

## Security Controls

- Restrict endpoint policies where applicable.
- Review endpoint Security Groups.
- Use private DNS where appropriate.
- Enforce least-privilege IAM permissions.

## Monitoring

- Cost Explorer.
- VPC Flow Logs.
- NAT Gateway CloudWatch metrics.
- AWS Budgets.
- Cost Anomaly Detection.

## Trade-Offs

1. Gateway Endpoints reduce NAT processing for supported services but require route-table configuration.
2. Interface Endpoints have hourly and data-processing costs but enable private connectivity.
3. NAT provides flexible internet access but creates recurring hourly and data-processing costs.

---

# 10. Scenario 4 — ALB 504 Gateway Timeout

## Problem

Users receive ALB 504 Gateway Timeout errors during a marketing campaign, but EC2 CPU utilization is only 40%.

## Investigation

Check:

- `HTTPCode_ELB_5XX_Count`
- `HTTPCode_Target_5XX_Count`
- `TargetResponseTime`
- `HealthyHostCount`
- `RequestCount`

Then investigate:

- Application response time.
- Database query latency.
- RDS connection count.
- Connection pool exhaustion.
- Application thread pools.
- Worker queues.
- Network connectivity.
- ASG scaling activity.

## Possible Root Causes

- Slow database queries.
- RDS connection exhaustion.
- Application worker pool saturation.
- Downstream dependency delays.
- Network latency.
- Insufficient application capacity.

## Remediation

- Optimize slow queries.
- Correct connection pool sizing.
- Add caching where suitable.
- Scale application instances.
- Tune ASG policies and warm-up behavior.
- Use asynchronous queues for suitable long-running work.

## Timeout Considerations

ALB idle timeout controls how long the load balancer waits without receiving data.

Application keep-alive timeout controls how long an application maintains idle connections.

These settings should be compatible.

Increasing the ALB timeout alone does not resolve slow database queries or exhausted connection pools.

## Security

- Keep databases in private subnets.
- Restrict RDS Security Group ingress to application Security Groups.
- Use TLS.
- Store credentials securely.

## Monitoring

- ALB target response time.
- ALB 5xx metrics.
- RDS connection count.
- Database latency.
- Application queues.
- ASG scaling activity.

## Trade-Offs

1. Increasing connection pool size can improve throughput but may overwhelm the database.
2. Increasing ASG minimum capacity reduces scaling delay but raises baseline cost.
3. Caching reduces database load but introduces invalidation and stale-data complexity.

---

# 11. Scenario 5 — Accidental S3 Deletion / Ransomware Risk

## Problem

Financial audit logs must be protected so that even an administrator cannot silently erase retained records.

## Architecture

```text
Financial Audit Log Producers
           |
           v
       S3 Bucket
           |
     +-----+------+
     |            |
     v            v
Versioning    KMS Encryption
     |
     v
Object Lock
Compliance Mode
     |
     v
Cross-Account Replication
     |
     v
Separate Backup Account
     |
     v
Protected Backup Bucket
```

## Architecture Design

1. Create a dedicated S3 audit bucket.
2. Enable Block Public Access.
3. Enable versioning.
4. Enable Object Lock Compliance mode.
5. Select retention based on legal requirements.
6. Encrypt objects using SSE-KMS and a customer-managed key where required.
7. Configure cross-account replication.
8. Protect the backup bucket and its KMS key separately.

## Security Controls

- Restrictive bucket policies.
- Restrict deletion and lifecycle permissions.
- Separate production and backup accounts.
- Protect KMS key administration.
- Enable CloudTrail S3 data events where required.
- Monitor changes to versioning, Object Lock and replication.

## Object Lock Difference

**Governance Mode**

Authorized principals with the required permissions can bypass retention.

**Compliance Mode**

Protected object versions cannot be deleted or altered during the retention period, including by the account root user.

Object Lock does not replace account-level security and bucket administration controls.

## Monitoring

- CloudTrail management events.
- CloudTrail S3 data events.
- S3 replication metrics.
- KMS key activity.
- AWS Config.
- Alerts for bucket policy and Object Lock changes.

## Trade-Offs

1. Compliance mode provides strong immutability but prevents early deletion during the retention period.
2. Cross-account replication improves resilience but adds storage and transfer costs.
3. Customer-managed KMS keys provide control but require careful key-policy and recovery management.

---

# 12. Interview Speaking Framework

Use a consistent structure for every technical answer.

## The Four-Step Method

### 1. Define

Explain the AWS service or concept.

### 2. Differentiate

Compare it with similar AWS services.

### 3. Apply

Explain where it fits into a real architecture.

### 4. Trade-Off

Explain the cost, availability, security or operational implications.

## Example: NAT Gateway vs VPC Endpoint

**Define:**

NAT Gateway allows private subnet workloads to initiate outbound internet connections.

A VPC Endpoint provides private connectivity to supported AWS services.

**Differentiate:**

S3 and DynamoDB support Gateway Endpoints, while many other services use Interface Endpoints.

**Apply:**

For private EC2 instances downloading S3 objects, an S3 Gateway Endpoint can avoid routing supported S3 traffic through NAT.

**Trade-Off:**

Gateway Endpoints reduce NAT processing costs, while Interface Endpoints have their own hourly and data-processing costs.

---

# 13. Cost Optimization Concepts

Day 83 specifically requires understanding AWS cost drivers.

Important cost areas include:

| Service | Common Cost Driver |
|---|---|
| NAT Gateway | Hourly charge and data processing |
| EC2 | Instance runtime and attached storage |
| EBS | Provisioned storage and performance |
| S3 | Storage, requests, retrieval and transfer |
| EKS | Cluster charge and underlying compute |
| ALB/NLB | Running hours and usage dimensions |
| RDS | Database compute, storage and backups |
| Interface Endpoints | Hourly and data-processing charges |
| CloudWatch | Metrics, logs, ingestion and retention |
| Data Transfer | Internet, inter-AZ and cross-region transfer |

## Cost Optimization Techniques

- Right-size EC2 instances.
- Use Savings Plans for suitable steady-state usage.
- Use Spot for interruption-tolerant workloads.
- Add S3 and DynamoDB Gateway Endpoints.
- Optimize NAT traffic.
- Configure S3 Lifecycle policies.
- Remove unused EBS volumes and snapshots.
- Review log retention.
- Reduce unnecessary cross-AZ transfer.
- Monitor billing through Cost Explorer and AWS Budgets.

---

# 14. Validation and Completion Commands

Navigate to the project:

```bash
cd ~/DevOps-Winter-Arc/Week10/day83-aws-sprint
```

Check files:

```bash
ls -lh
```

Review weak spots:

```bash
cat weak-spots.md
```

Review scenarios:

```bash
cat aws-scenarios.md
```

Check documentation line counts:

```bash
wc -l *.md
```

Check all five scenario headings:

```bash
grep -n "^## Scenario" aws-scenarios.md
```

Expected scenario headings:

```text
Scenario 1 — Private EC2 to Third-Party Database
Scenario 2 — Zero-Bastion SSH Access
Scenario 3 — Sudden NAT Gateway Bill Spike
Scenario 4 — ALB 504 Gateway Timeout
Scenario 5 — Accidental S3 Deletion / Ransomware Risk
```

No AWS deployment or application build is required.

Validation consists of checking documentation completeness and confirming that the spoken interview drills have been performed.

---

# 15. Final Submission Checklist

## Morning AWS Revision

- [ ] Reviewed VPC and networking.
- [ ] Reviewed IAM and security.
- [ ] Reviewed EC2 and load balancing.
- [ ] Reviewed S3 and databases.
- [ ] Reviewed monitoring and operations.
- [ ] Reviewed AWS cost drivers.

## Afternoon 50-Question Drill

- [ ] Answered all 50 questions aloud.
- [ ] Kept answers within 90 seconds.
- [ ] Recorded confidence scores.
- [ ] Identified the top five weak questions.
- [ ] Wrote three-bullet corrections for each.
- [ ] Re-reviewed the weak questions.

## Evening Five Scenarios

- [ ] Completed private EC2 to third-party database scenario.
- [ ] Completed zero-bastion access scenario.
- [ ] Completed NAT Gateway bill spike scenario.
- [ ] Completed ALB 504 scenario.
- [ ] Completed S3 audit log protection scenario.
- [ ] Included architecture for every scenario.
- [ ] Included security controls for every scenario.
- [ ] Included monitoring for every scenario.
- [ ] Included at least two trade-offs for every scenario.
- [ ] Practiced each scenario aloud.

## Final Files

- [ ] `README.md` completed.
- [ ] `weak-spots.md` completed.
- [ ] `aws-scenarios.md` completed.
- [ ] Project structure verified.

---

# 16. Cost and Safety Notes

Day 83 is entirely offline and interview-focused.

No AWS resources need to be created.

No EC2 instances, NAT Gateways, EKS clusters, RDS databases, S3 buckets or VPC Endpoints need to be deployed.

**Expected AWS infrastructure charges: Zero.**

Do not create resources simply to demonstrate completion of this assignment.

The goal is to strengthen technical recall, architecture reasoning and interview communication.

---

# 17. Final Learning Summary

Day 83 strengthens the ability to explain AWS infrastructure decisions confidently.

The most important takeaways are:

1. Understand AWS networking and routing.
2. Apply IAM least privilege and temporary credentials.
3. Select suitable load balancers and scaling policies.
4. Choose storage based on workload requirements.
5. Understand RDS availability and read scaling.
6. Use CloudWatch, CloudTrail and AWS Config for operations.
7. Troubleshoot real production failures systematically.
8. Identify AWS cost drivers.
9. Defend architecture choices using trade-offs.
10. Communicate technical answers clearly and calmly.

## Final Takeaway

**Think in trade-offs. Speak with structure. Own the cloud.**

A strong AWS interview answer is not simply a definition of an AWS service.

It explains why the service is required, how it fits into the architecture, how it is secured, how it is monitored and what operational or financial trade-offs it introduces.

Day 83 turns AWS technical knowledge into practical architecture-defense and interview skills.
