Pillar 1: VPC and networking — Questions 1–10

Q1. What is a CIDR block? How do you calculate the number of IPv4 addresses?

A CIDR block defines an IP address range. For IPv4, the number of addresses is \(2^{32-\text{prefix}}\).

For example, /24 contains 256 total addresses. AWS reserves five IPv4 addresses in each subnet, so a /24 subnet has 251 addresses available for allocation.

Q2. What is the difference between public and private subnets?

A public subnet has a route to an Internet Gateway. A private subnet does not have a direct route to an Internet Gateway. Private workloads may access the internet through a NAT Gateway, or access AWS services through VPC Endpoints.

Q3. What is the difference between an Internet Gateway and a NAT Gateway?

An Internet Gateway enables internet connectivity for resources with suitable public addressing and routing. A NAT Gateway allows private subnet resources to initiate outbound internet connections without accepting unsolicited inbound internet connections.

Q4. What is a Route Table?

A Route Table contains destination and target rules. For example, a private subnet can route 0.0.0.0/0 to a NAT Gateway, while a public subnet can route it to an Internet Gateway.

Q5. Security Group vs NACL?

Security Groups are stateful, attached to network interfaces and support allow rules. NACLs are stateless, applied at subnet boundaries and support ordered allow and deny rules. NACLs require appropriate inbound and outbound rules.

Q6. VPC Peering vs Transit Gateway?

VPC Peering connects two VPCs directly and is non-transitive. Transit Gateway provides a central hub for connecting many VPCs and on-premises networks.

Q7. Gateway Endpoint vs Interface Endpoint?

Gateway Endpoints support S3 and DynamoDB and use route-table entries. Interface Endpoints use AWS PrivateLink and private IP addresses on endpoint network interfaces, with security-group controls and hourly/data-processing costs.

Q8. What is AWS PrivateLink?

PrivateLink provides private connectivity to supported services through interface endpoints. It avoids requiring traffic to traverse the public internet and is useful for exposing services privately to consumers.

Q9. What is Route 53?

Route 53 is AWS's DNS and domain-routing service. It supports routing policies such as simple, weighted, latency-based, failover, geolocation and geoproximity routing.

Q10. How would you troubleshoot an EC2 instance that cannot reach the internet?

Check:
1. Subnet route table.
2. Internet Gateway or NAT Gateway route.
3. Public IP or Elastic IP requirement for direct internet access.
4. Security Group outbound rules.
5. NACL inbound and outbound rules.
6. DNS resolution.
7. NAT Gateway status and route.
8. VPC Flow Logs where available.

Pillar 2: IAM and security — Questions 11–20

Q11. IAM User vs IAM Role?

An IAM User is an identity that can have long-term credentials. An IAM Role is an assumable identity that provides temporary credentials. Roles are generally preferred for AWS workloads.

Q12. What is STS AssumeRole?

AWS Security Token Service allows a principal to assume a role and receive temporary credentials. The caller must be trusted by the role's trust policy and authorized to assume it.

Q13. How does OIDC work with GitHub Actions?

GitHub Actions obtains an OIDC identity token. AWS IAM validates the trusted issuer, audience and subject conditions and allows the workflow to assume an IAM role. The workflow receives temporary AWS credentials.

Q14. What is IRSA in EKS?

IAM Roles for Service Accounts associates a Kubernetes ServiceAccount with an IAM role. Pods using that service account can obtain temporary AWS credentials with the permissions assigned to that role.

Q15. Identity-based policy vs resource-based policy?

Identity-based policies are attached to IAM identities. Resource-based policies are attached to resources such as S3 buckets or KMS keys and can grant access to specified principals.

Q16. What happens when an explicit Deny and an Allow both apply?

Explicit Deny takes precedence over Allow. AWS evaluates applicable policies and an explicit Deny blocks the requested action.

Q17. What is AWS KMS?

AWS Key Management Service manages cryptographic keys used to encrypt and decrypt data. It supports AWS-managed keys and customer-managed keys with configurable permissions and auditability.

Q18. Secrets Manager vs SSM Parameter Store?

Secrets Manager is designed for secret storage and supports managed rotation integrations. Parameter Store stores configuration values and SecureString parameters. Select based on rotation, lifecycle and cost requirements.

Q19. How do you secure secrets in AWS?

Use Secrets Manager or encrypted SSM parameters, KMS encryption, least-privilege IAM, rotation, audit logging and private workload identity. Never hardcode secrets in source code or container images.

Q20. How do you give a GitHub Actions workflow only the AWS permissions it needs?

Use OIDC federation, a dedicated IAM role, tightly scoped trust-policy conditions and least-privilege permissions. Restrict which repositories, branches or deployment environments can assume the role.

Pillar 3: Compute and load balancing — Questions 21–30

Q21. What is an EC2 Launch Template?

A Launch Template defines instance launch settings, including AMI, instance type, key pair, storage, security groups, user data and IAM instance profile. ASGs can use versions of Launch Templates.

Q22. What is an Auto Scaling Group?

An ASG maintains a desired number of EC2 instances within configured minimum and maximum capacity. It replaces unhealthy instances and can scale in response to policies.

Q23. Target tracking vs step scaling?

Target tracking adjusts capacity to maintain a target metric such as average CPU utilization. Step scaling applies specified scaling adjustments based on alarm thresholds and how far the metric breaches them.

Q24. ALB vs NLB?

ALB operates at Layer 7 and supports HTTP/HTTPS routing, host-based routing and path-based routing. NLB operates at Layer 4 and supports TCP, UDP and TLS traffic with high performance and static IP options.

Q25. What is a Target Group?

A Target Group defines the backend targets to which a load balancer forwards traffic. It includes protocol, port, health-check configuration and registered targets.

Q26. What are load balancer health checks?

Health checks test whether registered targets can serve requests. Unhealthy targets are removed from normal traffic routing until they pass health checks again.

Q27. What is connection draining?

Connection draining, also called deregistration delay for ALB target groups, allows existing requests or connections to complete while a target is removed from service. The application should handle termination gracefully.

Q28. Spot vs On-Demand vs Savings Plans?

Spot uses spare AWS capacity at a discount but can be interrupted. On-Demand provides flexible compute without a long-term commitment. Savings Plans offer discounts in exchange for a committed hourly spend over a term.

Q29. EKS Managed Node Groups vs Fargate?

Managed Node Groups use EC2 worker nodes whose lifecycle AWS manages. Fargate runs eligible Pods on serverless compute, so users do not manage worker nodes. Fargate has workload and configuration limitations compared with EC2-backed nodes.

Q30. CPU is only 40%, but an application is slow. What would you investigate?

Check memory pressure, disk I/O, network latency, database queries, connection pools, thread pools, application locks, downstream dependencies and load balancer metrics. CPU alone does not establish application health.

Pillar 4: Storage and databases — Questions 31–40

Q31. What are common S3 storage classes?

S3 offers classes for different access patterns, including S3 Standard, Intelligent-Tiering, Standard-IA, One Zone-IA, Glacier Instant Retrieval, Glacier Flexible Retrieval and Glacier Deep Archive.

Q32. What is an S3 Lifecycle Policy?

A lifecycle policy automatically transitions objects to suitable storage classes or expires them according to configured rules. Consider minimum storage durations, retrieval charges and object size when designing transitions.

Q33. What is S3 Versioning?

Versioning retains multiple versions of an object. It helps recover from accidental overwrites and deletions, but all versions consume storage until lifecycle or deletion policies remove them.

Q34. What is S3 Object Lock?

Object Lock uses a WORM model to protect object versions against deletion or modification for a retention period. Governance mode can be bypassed by authorized principals with the required permission; Compliance mode cannot be bypassed during the retention period.

Q35. EBS gp3 vs io2?

gp3 is general-purpose SSD storage with independently configurable IOPS and throughput within service limits. io2 is designed for high-performance, high-durability I/O-intensive workloads and provides higher performance options.

Q36. EFS vs EBS?

EBS provides block storage typically attached to EC2 instances. EFS provides shared, elastic file storage that can be mounted by multiple Linux clients across Availability Zones.

Q37. RDS Multi-AZ vs Read Replica?

Multi-AZ is primarily designed for availability and failover. A Read Replica is primarily for read scaling and can also support certain disaster recovery strategies depending on engine and configuration.

Q38. What is an RDS automated backup?

Automated backups preserve database recovery information for a configured retention period and support point-in-time recovery within the available backup window.

Q39. What is Point-in-Time Recovery?

PITR restores a database to a selected time within the available recovery window, using automated backups and transaction logs where supported.

Q40. How do you protect important S3 financial audit logs?

Enable Block Public Access, versioning, Object Lock Compliance mode with an appropriate retention period, KMS encryption using a customer-managed key where required, restrictive IAM and bucket policies, and cross-account backup replication. Protect the replication destination and its keys separately.

Pillar 5: Monitoring and operations — Questions 41–50

Q41. What is Amazon CloudWatch?

CloudWatch collects metrics, logs and events from AWS resources and applications. It supports dashboards, alarms, log analysis and operational automation.

Q42. CloudWatch Metrics vs Logs?

Metrics are numerical time-series measurements such as CPU utilization. Logs are event records such as application errors, access messages and system events.

Q43. What is a CloudWatch Alarm?

A CloudWatch Alarm evaluates a metric against configured thresholds over evaluation periods and can trigger actions such as notifications or Auto Scaling actions.

Q44. What is AWS CloudTrail?

CloudTrail records AWS API activity, including who made an API call, which service was called and when. It is essential for auditing and security investigations.

Q45. What are VPC Flow Logs?

VPC Flow Logs capture network traffic metadata for VPCs, subnets or network interfaces. They help investigate accepted and rejected traffic but do not capture packet payloads.

Q46. What is AWS Config?

AWS Config records resource configuration changes and evaluates resource configurations against rules. It supports compliance visibility and configuration history.

Q47. What is Systems Manager Session Manager?

Session Manager provides managed access to EC2 instances without opening inbound SSH or RDP ports or operating a public bastion host. Access is controlled through IAM and can be logged.

Q48. What is the difference between Session Manager and SSH?

SSH normally requires network reachability and an SSH credential. Session Manager uses the SSM Agent and IAM authorization to establish managed sessions, avoiding inbound SSH access.

Q49. What is AWS Organizations?

AWS Organizations centrally manages multiple AWS accounts. It supports organizational units, consolidated billing and policy-based governance.

Q50. What is an SCP?

A Service Control Policy defines the maximum permissions available to principals in member accounts of an organization. It does not grant permissions by itself; IAM policies must also allow the action.
