
# Day 83 — Five Production AWS Scenarios

## Scenario 1 — Private EC2 to Third-Party Database

### Problem
Private EC2 instances must connect to an external database that
requires static public IP allowlisting.

### Architecture
- EC2 instances run in private subnets.
- Deploy one NAT Gateway per AZ.
- Associate each NAT Gateway with an Elastic IP.
- Route each private subnet through its same-AZ NAT Gateway.
- Provide all NAT Elastic IPs to the third-party provider.

### Security
- Restrict Security Group egress to the database destination and port.
- Use TLS for database connections.
- Store credentials in Secrets Manager.
- Use an EC2 instance profile with least-privilege permissions.
- Keep EC2 instances private.

### Monitoring
- NAT Gateway CloudWatch metrics.
- VPC Flow Logs.
- Database connection errors.
- Application logs and database latency.

### Alternatives
- PrivateLink if supported by the provider.
- Site-to-Site VPN.
- Direct Connect where appropriate.

### Trade-offs
1. One NAT Gateway per AZ improves resilience but increases cost.
2. One shared NAT Gateway is cheaper but introduces an AZ dependency
   and possible cross-AZ data transfer.
3. PrivateLink or VPN offers private connectivity but requires
   provider support and additional setup.

---

## Scenario 2 — Zero-Bastion SSH Access

### Problem
Engineers require emergency shell access to private EC2 instances,
but public bastion hosts and inbound SSH are prohibited.

### Architecture
- Use AWS Systems Manager Session Manager.
- Install or use SSM Agent.
- Attach an IAM instance profile.
- Configure required Systems Manager VPC Interface Endpoints.
- Enable private DNS where appropriate.
- Engineers connect using the AWS Console or CLI.

### Security
- No inbound TCP 22 rule.
- No public EC2 IP requirement.
- Restrict session permissions through IAM.
- Require organizational MFA controls where applicable.
- Encrypt and centrally log sessions.

### Monitoring
- CloudTrail API activity.
- Session Manager session logs in CloudWatch Logs or S3.
- SSM managed-node health.

### Trade-offs
1. Session Manager eliminates bastion maintenance and inbound SSH
   exposure but requires SSM Agent, IAM and endpoint connectivity.
2. Interface Endpoints add hourly and data-processing charges
   but enable private service access.
3. Centralized logging improves auditability but adds storage costs.

---

## Scenario 3 — Sudden NAT Gateway Bill Spike

### Problem
The AWS bill increased by $1,200 due to NAT Gateway data processing.

### Investigation
1. Review Cost Explorer.
2. Filter NAT Gateway usage and data processing.
3. Compare billing periods.
4. Identify high-volume VPCs and workloads.
5. Inspect VPC Flow Logs.
6. Check S3, DynamoDB and ECR traffic traversing NAT.
7. Review cross-AZ traffic and route tables.

### Architecture Improvements
- Add S3 Gateway Endpoints.
- Add DynamoDB Gateway Endpoints.
- Add ECR API Interface Endpoints.
- Add ECR Docker Registry Interface Endpoints.
- Ensure required S3 access for image layers.
- Keep NAT for genuine external internet traffic.

### Security
- Restrict endpoint policies where applicable.
- Review endpoint Security Groups.
- Use private DNS where appropriate.
- Enforce least-privilege IAM.

### Monitoring
- Cost Explorer.
- VPC Flow Logs.
- NAT Gateway metrics.
- AWS Budgets.
- Cost Anomaly Detection.

### Trade-offs
1. Gateway Endpoints reduce NAT processing for supported services
   but require correct route-table configuration.
2. Interface Endpoints have hourly and processing costs but provide
   private connectivity to supported AWS services.
3. NAT is flexible for internet access but creates recurring costs.

---

## Scenario 4 — ALB 504 Gateway Timeout

### Problem
Users receive ALB 504 errors during a traffic surge, while EC2 CPU
utilization is only 40%.

### Investigation
- Check ALB HTTPCode_ELB_5XX_Count.
- Check HTTPCode_Target_5XX_Count.
- Check TargetResponseTime.
- Check HealthyHostCount.
- Review application logs and response times.
- Investigate slow database queries.
- Check RDS connection pool exhaustion.
- Inspect application worker queues.
- Review ASG scaling activity and capacity.

### Possible Causes
- Slow database queries.
- RDS connection exhaustion.
- Application thread or worker pool saturation.
- Network latency.
- Downstream dependency delay.
- Insufficient scaling capacity.

### Remediation
- Optimize slow queries.
- Correct database connection pooling.
- Add caching where appropriate.
- Scale application instances.
- Tune ASG scaling and warm-up behavior.
- Use queues for suitable long-running operations.

### Security
- Keep RDS in private subnets.
- Allow database traffic only from approved application
  Security Groups.
- Use TLS.
- Store credentials securely.

### Monitoring
- ALB target response time.
- ALB 5xx errors.
- RDS connections and latency.
- Application worker queues.
- ASG capacity and scaling activity.

### Trade-offs
1. Increasing connection pool size can improve throughput but
   excessive connections may overwhelm the database.
2. Increasing minimum ASG capacity reduces scaling delay but
   increases baseline compute cost.
3. Caching reduces database load but introduces stale-data
   and invalidation complexity.

---

## Scenario 5 — Accidental S3 Deletion / Ransomware Risk

### Problem
Financial audit logs must be protected so that even an administrator
cannot silently delete retained records.

### Architecture
- Dedicated S3 audit bucket.
- Block Public Access enabled.
- Versioning enabled.
- Object Lock Compliance mode enabled.
- Retention period based on legal requirements.
- SSE-KMS encryption using a customer-managed key where required.
- Cross-account replication to a separate backup account.
- Independently protected destination bucket and KMS key.

### Security
- Restrictive bucket policies.
- Restrict deletion and lifecycle permissions.
- Separate production and backup accounts.
- Protect KMS key administration.
- Enable CloudTrail S3 data events where required.
- Monitor changes to Object Lock and replication configuration.

### Monitoring
- CloudTrail management and data events.
- S3 replication metrics.
- KMS key usage.
- AWS Config compliance.
- Alerts on bucket policy, versioning and Object Lock changes.

### Important Object Lock Difference
- Governance mode can be bypassed by specially authorized principals.
- Compliance mode prevents deletion or alteration of protected
  object versions during retention, including by the account root user.
- Bucket and account-level controls are still necessary to protect
  the overall audit system.

### Trade-offs
1. Compliance mode provides strong immutability but prevents early
   deletion, even for legitimate corrections.
2. Cross-account replication improves recovery from account compromise
   but adds storage and data-transfer costs.
3. Customer-managed KMS keys provide greater control but require
   careful key-policy and recovery management.

---

# Final Scenario Review

For every scenario, explain:

1. Problem and business impact.
2. Proposed architecture.
3. Security controls.
4. Monitoring and detection.
5. Failure recovery.
6. At least two explicit trade-offs.

## Speaking Practice

Target approximately three minutes per scenario.

Do not merely list services. Explain why each service is used
and what problem it solves.
