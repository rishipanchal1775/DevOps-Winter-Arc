# Day 76 — AWS Networking, IAM & High Availability

**DevOps Winter Arc — Interview Mode**

**Assignment:** Cloud Architecture Defense, Policy Auditing & Failure Modes  
**Focus:** AWS VPC Networking · IAM · Least Privilege · High Availability · Troubleshooting  
**Mode:** Offline architecture and policy practice  
**Cloud Cost:** Zero — no AWS resources need to be provisioned

---

## 1. Day 76 Objectives

The goal of Day 76 is to develop the ability to explain and defend AWS architecture decisions during DevOps and Cloud Engineering interviews.

By completing this assignment, you should be able to:

- Design private EC2 connectivity to an external third-party database.
- Explain NAT Gateway, Elastic IP, and static IP allowlisting.
- Understand high availability across multiple Availability Zones.
- Identify and correct an over-permissioned IAM policy.
- Apply least-privilege access to S3.
- Explain Security Groups versus Network ACLs.
- Compare Gateway and Interface VPC Endpoints.
- Understand IAM Roles, STS, OIDC, and IRSA.
- Troubleshoot common ALB, EC2, EKS, and RDS connectivity problems.
- Explain a Multi-AZ three-tier architecture in under three minutes.

## 2. Project Folder Structure

Create the Day 76 working directory:

```bash
cd ~/DevOps-Winter-Arc/Week10

mkdir -p day76-aws-scenarios
cd day76-aws-scenarios

touch scenario-networking.md
touch fixed-iam-policy.json
touch architecture-diagram.txt
touch README.md
```

Expected structure:

```text
day76-aws-scenarios/
│
├── README.md
├── scenario-networking.md
├── fixed-iam-policy.json
└── architecture-diagram.txt
```

### Purpose of each file

| File | Purpose |
|---|---|
| `README.md` | Complete Day 76 notes and documentation |
| `scenario-networking.md` | Private EC2 to third-party database architecture |
| `fixed-iam-policy.json` | Corrected least-privilege S3 IAM policy |
| `architecture-diagram.txt` | Multi-AZ three-tier AWS architecture |

---

# PART 1 — Core AWS Revision Checklist

The assignment recommends a 45-minute revision block.

## 3. VPC and Networking

### 3.1 What is a VPC?

A Virtual Private Cloud (VPC) is a logically isolated network in AWS where you deploy resources such as:

- EC2 instances
- Load balancers
- RDS databases
- EKS worker nodes
- NAT Gateways
- VPC Endpoints

A VPC allows you to control IP ranges, subnet placement, routing, and network security.

### 3.2 Public vs Private Subnets

**Public subnet**

A subnet is considered public when its route table has a route to an Internet Gateway (IGW).

Common resources:

- Internet-facing Application Load Balancer
- NAT Gateway
- Bastion host, if required

**Private subnet**

A private subnet does not provide direct inbound internet access through an Internet Gateway.

Common resources:

- Application EC2 instances
- EKS worker nodes
- RDS databases

Why keep application servers private?

- Reduces direct exposure to the internet.
- Prevents arbitrary inbound connections from public networks.
- Allows access to be controlled through load balancers and security groups.
- Improves the security boundary of the architecture.

### 3.3 Internet Gateway (IGW)

An Internet Gateway enables communication between a VPC and the internet.

A public subnet normally has this route:

```text
0.0.0.0/0 → Internet Gateway
```

An IGW does not automatically make every instance publicly reachable. The instance also needs appropriate public addressing, routing, security-group rules, and network ACL permissions.

### 3.4 NAT Gateway

A NAT Gateway allows resources in private subnets to initiate outbound connections to the internet without receiving public IP addresses.

Example:

```text
Private EC2
    |
    v
Private Route Table
    |
    v
NAT Gateway
    |
    v
Internet Gateway
    |
    v
Internet
```

Important points:

- NAT Gateway is deployed in a public subnet.
- It is associated with an Elastic IP for a stable public source IP.
- Private instances use it for outbound internet connectivity.
- It does not provide unsolicited inbound internet connectivity to private instances.
- NAT Gateway has hourly and data-processing costs.

### 3.5 NAT Gateway High Availability

Two common designs:

**One NAT Gateway for the entire VPC**

Advantages:
- Lower cost.
- Simpler initial setup.

Disadvantages:
- A single NAT Gateway can become a failure dependency.
- Cross-AZ traffic may increase costs.
- A failure can affect outbound connectivity for multiple AZs.

**One NAT Gateway per Availability Zone**

Advantages:
- Better AZ-level resilience.
- Each private subnet can use its local NAT Gateway.
- Reduces cross-AZ dependency.

Disadvantages:
- Higher hourly cost.
- The third-party database must allowlist multiple Elastic IPs.

For production architectures, one NAT Gateway per AZ is generally the stronger availability design when the cost is justified.

### 3.6 Route Tables

A route table determines where network traffic goes.

Example public route table:

```text
Destination       Target
10.0.0.0/16       local
0.0.0.0/0         igw-xxxxxxxx
```

Example private route table:

```text
Destination       Target
10.0.0.0/16       local
0.0.0.0/0         nat-xxxxxxxx
```

The private subnet sends internet-bound traffic to the NAT Gateway.

### 3.7 VPC Peering vs Transit Gateway

**VPC Peering**

- Connects two VPCs directly.
- Uses private IP connectivity.
- Does not support transitive routing.
- Suitable for a small number of VPC connections.

**Transit Gateway**

- Acts as a central network hub.
- Connects multiple VPCs and on-premises networks.
- Supports scalable hub-and-spoke architectures.
- Simplifies complex network connectivity.

---

## 4. Traffic Security — Security Groups vs NACLs

### 4.1 Security Groups

A Security Group is a virtual firewall associated with an AWS resource's network interface.

Characteristics:

- Stateful.
- Supports allow rules only.
- Rules apply at the resource/network-interface level.
- Return traffic is automatically allowed for an established permitted connection.

Example:

An application EC2 instance may allow inbound application traffic only from the ALB Security Group.

### 4.2 Network ACLs

A Network Access Control List is a firewall applied at the subnet level.

Characteristics:

- Stateless.
- Supports allow and deny rules.
- Rules are evaluated in ascending rule-number order.
- Return traffic must be explicitly allowed.
- Often used as an additional subnet-level security layer.

### 4.3 Comparison

| Feature | Security Group | Network ACL |
|---|---|---|
| Level | Resource/ENI | Subnet |
| Stateful | Yes | No |
| Allow rules | Yes | Yes |
| Deny rules | No | Yes |
| Rule evaluation | All applicable rules | Ordered rules |
| Return traffic | Automatically allowed | Must be allowed separately |

**Interview answer:** Security Groups are my primary resource-level firewall. I use NACLs when I need additional subnet-level controls, including explicit deny rules or broad network restrictions.

---

## 5. IAM and Identity

### 5.1 IAM Users

An IAM User represents a long-lived identity, often associated with a person or application that has persistent credentials.

Examples:
- Username and password.
- Access key and secret access key.

Long-lived access keys should be avoided where temporary credentials are available.

### 5.2 IAM Roles

An IAM Role is an identity that can be assumed by an authorised principal.

A role provides temporary credentials rather than requiring an application to store permanent access keys.

Examples:

- EC2 instance profile role.
- EKS workload role.
- Cross-account deployment role.
- GitHub Actions deployment role.

### 5.3 STS AssumeRole

AWS Security Token Service (STS) provides temporary security credentials.

Typical flow:

1. A user, application, or workload requests permission to assume a role.
2. AWS checks the role's trust policy.
3. If authorised, STS issues temporary credentials.
4. The principal uses those credentials to access permitted AWS resources.
5. Credentials expire automatically.

### 5.4 OIDC for GitHub Actions

OIDC means OpenID Connect.

GitHub Actions can use OIDC to obtain temporary AWS credentials without storing long-lived AWS access keys in GitHub Secrets.

Flow:

```text
GitHub Actions Workflow
          |
          v
GitHub OIDC Identity Token
          |
          v
AWS IAM OIDC Provider
          |
          v
IAM Role Trust Policy
          |
          v
AWS STS AssumeRoleWithWebIdentity
          |
          v
Temporary AWS Credentials
          |
          v
Authorised AWS Actions
```

Benefits:

- No permanent AWS access keys stored in GitHub.
- Temporary credentials.
- Trust can be restricted to a specific repository, branch, or environment.
- Better credential lifecycle management.

### 5.5 IRSA for EKS

IRSA means IAM Roles for Service Accounts.

It allows an EKS Kubernetes ServiceAccount to be associated with an IAM Role.

Typical flow:

1. A Pod runs with a Kubernetes ServiceAccount.
2. The ServiceAccount is associated with an IAM Role.
3. EKS provides a projected identity token.
4. AWS STS validates the token through the cluster's OIDC provider.
5. The Pod receives temporary AWS credentials.
6. The Pod accesses only the AWS services allowed by the role.

This avoids putting AWS access keys inside container images or Kubernetes manifests.

---

## 6. Compute and Load Balancing

### 6.1 Application Load Balancer (ALB)

An ALB operates at Layer 7 of the OSI model.

It understands HTTP and HTTPS requests.

Features:

- Host-based routing.
- Path-based routing.
- HTTP/HTTPS listener rules.
- Target Group health checks.
- Routing to EC2 instances, containers, and IP targets.

Example:

```text
example.com/api  → API Target Group
example.com/web  → Web Target Group
```

### 6.2 Network Load Balancer (NLB)

An NLB operates primarily at Layer 4.

It supports TCP, UDP, and TLS listener configurations.

Features:

- High-performance network traffic handling.
- Static IP addresses per enabled Availability Zone.
- Useful for low-latency and connection-oriented workloads.

### 6.3 Auto Scaling Group (ASG)

An Auto Scaling Group manages a group of EC2 instances.

It can:

- Maintain the desired number of instances.
- Replace unhealthy instances.
- Scale out when demand increases.
- Scale in when demand decreases.
- Distribute instances across multiple AZs.

### 6.4 ALB vs NLB

| Feature | ALB | NLB |
|---|---|---|
| OSI layer | Layer 7 | Layer 4 |
| Routing | HTTP host/path | Network connections |
| Common protocols | HTTP/HTTPS | TCP/UDP/TLS |
| Static IP | Not its standard frontend model | Supports static IP per AZ |
| Main use | Web applications and APIs | High-performance network traffic |

---

## 7. Storage and Databases

### 7.1 Amazon S3

Amazon S3 is an object storage service.

Important security and reliability features:

- Bucket policies.
- IAM permissions.
- Block Public Access.
- Encryption.
- Versioning.
- Lifecycle policies.

### 7.2 RDS Multi-AZ

RDS Multi-AZ is designed for high availability.

In a traditional Multi-AZ DB instance deployment:

- The primary database handles normal read/write traffic.
- A standby is maintained in another AZ.
- AWS can fail over to the standby when required.
- The database endpoint is maintained through the failover process.

The standby is not normally used as a read-scaling endpoint in this deployment model.

### 7.3 RDS Read Replicas

Read Replicas are primarily used to scale read workloads.

They help distribute read traffic away from the primary database.

### 7.4 Multi-AZ vs Read Replica

| Feature | Multi-AZ | Read Replica |
|---|---|---|
| Main purpose | High availability | Read scaling |
| Main benefit | Failover | More read capacity |
| Typical role | Standby | Read-serving replica |
| Primary use | Resilience | Read-heavy applications |

**Remember:** Multi-AZ primarily provides availability; Read Replicas primarily provide read scaling.

---

# PART 2 — Scenario Drill 1: Private EC2 to Third-Party Database

## 8. Problem Statement

An application runs on EC2 instances inside private subnets across multiple Availability Zones.

It must connect to an external third-party database.

The third-party database accepts connections only from static, allowlisted public IP addresses.

The application EC2 instances must remain private and must not receive public IP addresses.

### Main challenge

How can private EC2 instances connect to an external database while the external provider sees a stable public source IP?

### Solution

Use a NAT Gateway with an Elastic IP address.

The private EC2 instances send outbound traffic through the NAT Gateway. The third-party database sees the NAT Gateway's Elastic IP as the source address.

## 9. Architecture Design

Recommended architecture:

```text
                    AWS VPC
        --------------------------------
        
             Availability Zone A
        -------------------------------
        
        Public Subnet A
        ┌──────────────────────┐
        │ NAT Gateway A        │
        │ Elastic IP: EIP-A    │
        └──────────┬───────────┘
                   |
                   |
        Private Subnet A
        ┌──────────────────────┐
        │ EC2 Application A    │
        │ No Public IP         │
        └──────────────────────┘


             Availability Zone B
        -------------------------------

        Public Subnet B
        ┌──────────────────────┐
        │ NAT Gateway B        │
        │ Elastic IP: EIP-B    │
        └──────────┬───────────┘
                   |
                   |
        Private Subnet B
        ┌──────────────────────┐
        │ EC2 Application B    │
        │ No Public IP         │
        └──────────────────────┘


        Both NAT Gateways
                |
                v
          Internet Gateway
                |
                v
      Third-Party Database
      Allowlisted IPs:
          EIP-A
          EIP-B
```

## 10. Traffic Flow — Step by Step

1. The application running on private EC2 initiates a database connection.
2. The private subnet's route table sends the outbound traffic to its NAT Gateway.
3. The NAT Gateway performs source network address translation.
4. The outbound request reaches the Internet Gateway.
5. The request reaches the third-party database.
6. The third-party database sees the NAT Gateway's Elastic IP as the source IP.
7. The database accepts the connection if that IP is allowlisted.
8. The response returns through the NAT Gateway to the private EC2 instance.

### Why use an Elastic IP?

An Elastic IP provides a stable public IPv4 address associated with the NAT Gateway.

Without a stable source IP, the third-party provider could not reliably maintain an IP allowlist.

## 11. Security Controls

The architecture must follow least privilege.

### Security Group Egress

Restrict outbound traffic from application EC2 instances to:

- The exact third-party database IP or CIDR.
- The required database port.
- Only the necessary protocols.

Avoid unrestricted egress when it is not required.

### TLS Encryption

Use TLS to encrypt communication between the application and the third-party database.

This protects credentials and application data while in transit.

### AWS Secrets Manager

Do not hardcode database usernames and passwords in:

- Source code.
- Docker images.
- GitHub repositories.
- Plain-text configuration files.

Store database credentials in AWS Secrets Manager.

### IAM Instance Profile

Attach an IAM Role to the EC2 instance through an Instance Profile.

Give the role only the permission required to retrieve the specific database secret.

The application obtains credentials through the AWS SDK or another supported Secrets Manager integration.

## 12. Enterprise Alternatives

NAT Gateway is appropriate when the provider requires static public source IPs.

However, private connectivity may be better when the provider supports it.

### AWS PrivateLink

- Establishes private connectivity to supported services.
- Avoids exposing the service connection through the public internet.
- Requires the third-party provider to support the relevant PrivateLink arrangement.

### Site-to-Site VPN

- Creates an encrypted connection between AWS and an external network.
- Useful when the provider supports VPN connectivity.

### AWS Direct Connect

- Provides dedicated network connectivity between AWS and an external network.
- Useful for enterprise workloads requiring predictable private connectivity.

## 13. Trade-Offs

| Design | Advantages | Disadvantages |
|---|---|---|
| One NAT Gateway | Lower cost, simpler setup | Single failure dependency |
| NAT Gateway per AZ | Better AZ resilience | Higher cost, multiple EIPs to allowlist |
| PrivateLink | Private service connectivity | Provider support and setup required |
| Site-to-Site VPN | Encrypted private network connection | VPN setup and operational management |
| Direct Connect | Dedicated network connectivity | Higher complexity and setup requirements |

### Recommended Interview Answer

I would place the EC2 application instances in private subnets across two Availability Zones. Each AZ would have a NAT Gateway in its public subnet with an Elastic IP. The private subnet route tables would direct outbound traffic through the local NAT Gateway.

I would provide both Elastic IPs to the third-party provider for allowlisting. I would restrict Security Group egress to the database IP and port, enforce TLS, and store credentials in Secrets Manager. An EC2 IAM Instance Profile would allow the application to retrieve only the required secret.

For high availability, I prefer one NAT Gateway per AZ. This increases cost but avoids a single NAT Gateway becoming an AZ-level failure dependency.

If the provider supports PrivateLink, VPN, or Direct Connect, I would evaluate private connectivity as an alternative.

---

# PART 3 — Scenario Drill 2: Fix an Over-Permissioned IAM Policy

## 14. Understand the Problem

The assignment provides this flawed IAM policy:

```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Action": "s3:*",
      "Resource": "*"
    }
  ]
}
```

### Why is this policy dangerous?

The policy allows every S3 action on every S3 resource.

The application may be able to:

- Read objects.
- Upload objects.
- Delete objects.
- Modify bucket configurations, subject to applicable permissions.
- Access unrelated buckets if no other policy boundary prevents it.

This violates the principle of least privilege.

### What does least privilege mean?

Least privilege means giving an identity only the permissions required to perform its intended task.

The application needs only:

1. Read objects under `invoices/`.
2. Upload objects under `invoices/`.
3. List only the `invoices/` prefix.
4. Use secure HTTPS transport.

## 15. Create the Corrected IAM Policy

Open the file:

```bash
nano fixed-iam-policy.json
```

Add:

```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Sid": "AllowReadInvoiceObjects",
      "Effect": "Allow",
      "Action": [
        "s3:GetObject"
      ],
      "Resource": "arn:aws:s3:::company-orders-prod/invoices/*"
    },
    {
      "Sid": "AllowUploadInvoiceObjects",
      "Effect": "Allow",
      "Action": [
        "s3:PutObject"
      ],
      "Resource": "arn:aws:s3:::company-orders-prod/invoices/*"
    },
    {
      "Sid": "AllowListOnlyInvoicesPrefix",
      "Effect": "Allow",
      "Action": [
        "s3:ListBucket"
      ],
      "Resource": "arn:aws:s3:::company-orders-prod",
      "Condition": {
        "StringLike": {
          "s3:prefix": [
            "invoices",
            "invoices/",
            "invoices/*"
          ]
        }
      }
    },
    {
      "Sid": "DenyInsecureTransport",
      "Effect": "Deny",
      "Action": [
        "s3:*"
      ],
      "Resource": [
        "arn:aws:s3:::company-orders-prod",
        "arn:aws:s3:::company-orders-prod/*"
      ],
      "Condition": {
        "Bool": {
          "aws:SecureTransport": "false"
        }
      }
    }
  ]
}
```

Save and exit:

- Press `CTRL + O`.
- Press `ENTER`.
- Press `CTRL + X`.

## 16. Understand Every Policy Statement

### Statement 1 — Read Invoice Objects

```json
{
  "Sid": "AllowReadInvoiceObjects",
  "Effect": "Allow",
  "Action": [
    "s3:GetObject"
  ],
  "Resource": "arn:aws:s3:::company-orders-prod/invoices/*"
}
```

Explanation:

- `Sid`: Statement identifier.
- `Effect`: Allows the requested action.
- `Action`: `s3:GetObject` permits reading objects.
- `Resource`: Restricts access to objects under the `invoices/` prefix.

The application cannot use this statement to read objects in another prefix.

### Statement 2 — Upload Invoice Objects

```json
{
  "Sid": "AllowUploadInvoiceObjects",
  "Effect": "Allow",
  "Action": [
    "s3:PutObject"
  ],
  "Resource": "arn:aws:s3:::company-orders-prod/invoices/*"
}
```

Explanation:

- `s3:PutObject` allows uploading objects.
- The resource limits uploads to the invoices prefix.

### Statement 3 — List Only the Invoices Prefix

```json
{
  "Sid": "AllowListOnlyInvoicesPrefix",
  "Effect": "Allow",
  "Action": [
    "s3:ListBucket"
  ],
  "Resource": "arn:aws:s3:::company-orders-prod",
  "Condition": {
    "StringLike": {
      "s3:prefix": [
        "invoices",
        "invoices/",
        "invoices/*"
      ]
    }
  }
}
```

Important distinction:

- `s3:GetObject` and `s3:PutObject` operate on object ARNs.
- `s3:ListBucket` operates on the bucket ARN.
- The `s3:prefix` condition restricts which object-key prefixes can be listed.

### Statement 4 — Deny Insecure Transport

```json
{
  "Sid": "DenyInsecureTransport",
  "Effect": "Deny",
  "Action": [
    "s3:*"
  ],
  "Resource": [
    "arn:aws:s3:::company-orders-prod",
    "arn:aws:s3:::company-orders-prod/*"
  ],
  "Condition": {
    "Bool": {
      "aws:SecureTransport": "false"
    }
  }
}
```

Explanation:

- `aws:SecureTransport` indicates whether the request uses secure transport.
- When it is `false`, the explicit Deny applies.
- HTTPS requests are not denied by this statement.

An explicit Deny overrides an Allow.

## 17. Validate the JSON File

Run:

```bash
python3 -m json.tool fixed-iam-policy.json
```

Expected result:

The JSON should be printed in a formatted structure without syntax errors.

If you see an error:

- Check commas.
- Check quotation marks.
- Check opening and closing braces.
- Check square brackets.
- Ensure the file contains valid JSON.

### Important IAM Note

A syntactically valid policy does not guarantee that access will succeed. Other controls can still deny access, including:

- S3 bucket policies.
- Service Control Policies.
- Permissions boundaries.
- Explicit Deny statements in other policies.
- KMS key permissions when objects use SSE-KMS encryption.

The policy is an IAM identity policy example. It does not require you to deploy it to AWS for this assignment.

---

# PART 4 — AWS Troubleshooting Quick Reference

## 18. Common AWS Failure Scenarios

| Failure symptom | First checks in order | Common root cause |
|---|---|---|
| ALB returns 502/503/504 | Target Group health checks → EC2 Security Group → application logs | Health-check path returns non-200, SG blocks ALB port, or backend timeout |
| Private EC2 cannot reach internet | Subnet route table → NAT Gateway state → NACL egress/ephemeral ports | Missing default route to NAT or NAT placed in a private subnet |
| EKS Pod gets S3 AccessDenied | Pod ServiceAccount annotation → IAM Role trust policy → permission policy | Missing OIDC trust condition or KMS decrypt permission |
| RDS connection timeout | RDS Security Group → subnet routing → public accessibility configuration | RDS SG does not allow inbound DB traffic from the application SG |

## 19. Troubleshooting ALB 502 / 503 / 504

### Step 1 — Check Target Group Health

```text
EC2 Console
    |
    v
Target Groups
    |
    v
Select Target Group
    |
    v
Check Target Health
```

Identify whether the targets are:

- Healthy.
- Unhealthy.
- Initial.
- Draining.

Check the target health reason.

### Step 2 — Check Health-Check Configuration

Verify:

- Health-check path.
- Health-check protocol.
- Health-check port.
- Expected success response codes.

For example, if the ALB checks `/health` but the application only supports `/`, the target can remain unhealthy.

### Step 3 — Check EC2 Security Group

The EC2 application Security Group must allow inbound traffic from the ALB Security Group on the application port.

Avoid using a broad public source when the ALB Security Group can be used as the source.

### Step 4 — Check Application Logs

Check whether the application is:

- Running.
- Listening on the expected port.
- Returning the expected health-check response.
- Experiencing slow database calls.
- Crashing or restarting.

### Step 5 — Understand the Status Codes

**502 Bad Gateway**

The ALB received an invalid or unexpected response from the target, or encountered a connection problem.

**503 Service Unavailable**

The ALB has no healthy or usable targets available to serve the request.

**504 Gateway Timeout**

The target did not respond within the allowed time.

Do not diagnose solely from the status code; inspect target health and ALB reason details.

---

## 20. Troubleshooting Private EC2 Internet Connectivity

If a private EC2 instance cannot reach the internet, check in this order:

1. Is the EC2 instance in the expected private subnet?
2. Does the private subnet route table have the correct route?
3. Is the NAT Gateway available?
4. Is the NAT Gateway deployed in a public subnet?
5. Does that public subnet have a route to the Internet Gateway?
6. Are Security Group egress and NACL rules allowing the traffic?
7. Are DNS settings and the destination hostname correct?

Expected routing:

```text
Private EC2
    |
    v
Private Route Table
    |
    | 0.0.0.0/0
    v
NAT Gateway
    |
    v
Public Route Table
    |
    | 0.0.0.0/0
    v
Internet Gateway
```

A common mistake is creating a NAT Gateway in a private subnet or forgetting the public subnet's IGW route.

---

## 21. Troubleshooting EKS Pod S3 AccessDenied

When an EKS Pod receives `AccessDenied` while accessing S3, inspect identity and permissions.

Check:

1. Which Kubernetes ServiceAccount is the Pod using?
2. Is the ServiceAccount associated with the intended IAM Role?
3. Does the IAM Role trust policy reference the correct OIDC provider?
4. Are the namespace and ServiceAccount conditions correct?
5. Does the IAM permission policy allow the required S3 action and resource?
6. Does the bucket policy contain an explicit Deny?
7. If the object uses SSE-KMS, does the workload have the required KMS permissions?

The issue may be authentication, authorisation, bucket policy, or KMS access. Do not assume every `AccessDenied` is caused by a missing S3 action.

---

## 22. Troubleshooting RDS Connection Timeout

Check in this order:

1. Confirm the RDS database is available.
2. Confirm the hostname and port.
3. Confirm the application is using the correct endpoint.
4. Check the RDS Security Group inbound rule.
5. Allow the database port from the application Security Group.
6. Check subnet routing and NACL rules.
7. Check DNS resolution.
8. Check database connection limits and application logs.

Example:

```text
App EC2 Security Group
          |
          | TCP 5432
          v
RDS Security Group
          |
          v
RDS Database
```

For PostgreSQL, the default port is `5432`; for MySQL, it is `3306`.

The RDS Security Group should reference the application Security Group where practical, rather than allowing access from the entire internet.

---

# PART 5 — VPC Endpoints

## 23. What Is a VPC Endpoint?

A VPC Endpoint allows resources inside a VPC to connect privately to supported AWS services without requiring the normal public-internet route through a NAT Gateway.

Benefits:

- Reduces dependence on NAT for supported AWS service traffic.
- Helps keep service traffic private.
- Can reduce NAT data-processing costs.
- Supports more controlled network architectures.

There are two endpoint types in this assignment.

## 24. Gateway VPC Endpoint

Gateway Endpoints are available for:

- Amazon S3.
- Amazon DynamoDB.

Characteristics:

- Associated with route tables.
- Do not create endpoint network interfaces in subnets.
- No additional standard hourly endpoint charge.
- Traffic to the supported service is routed through the endpoint.

Example:

```text
Private EC2 / EKS Node
          |
          v
      Route Table
          |
          v
    S3 Gateway Endpoint
          |
          v
       Amazon S3
```

## 25. Interface VPC Endpoint

Interface Endpoints use AWS PrivateLink.

Characteristics:

- Create Elastic Network Interfaces (ENIs).
- ENIs receive private IP addresses in selected subnets.
- Use Security Groups to control access.
- Support private DNS.
- Generally have hourly and data-processing charges.

Examples include:

- AWS Secrets Manager.
- Amazon ECR API.
- Amazon ECR Docker Registry.
- AWS Systems Manager.

Example:

```text
Private EC2
     |
     v
Interface Endpoint ENI
     |
     v
AWS PrivateLink
     |
     v
Supported AWS Service
```

## 26. Gateway vs Interface Endpoint

| Feature | Gateway Endpoint | Interface Endpoint |
|---|---|---|
| Technology | Route-table target | AWS PrivateLink |
| Network interface | No endpoint ENI | Creates endpoint ENIs |
| Main services | S3, DynamoDB | Many AWS services |
| Security control | Endpoint policy, route and resource policies | Endpoint Security Group and endpoint policy |
| Standard hourly charge | No additional standard hourly endpoint charge | Generally charged hourly |
| DNS | Service-specific routing | Supports private DNS |

### EKS Image Pull Example

When EKS worker nodes pull images from ECR, they may need:

- ECR API Interface Endpoint.
- ECR Docker Registry Interface Endpoint.
- S3 Gateway Endpoint for image-layer access.

The S3 endpoint alone is not sufficient for every ECR image pull because the ECR API and registry endpoints are also involved.

**Important:** A VPC Endpoint replaces NAT for traffic to supported services. It does not automatically provide general internet connectivity.

---

# PART 6 — Multi-AZ Three-Tier Architecture

## 27. Assignment Requirement

Draw a clean text or paper diagram of a Multi-AZ three-tier AWS architecture containing:

1. Application Load Balancer.
2. Private EC2 Auto Scaling Group.
3. Multi-AZ RDS database.

Save the diagram in:

```text
architecture-diagram.txt
```

## 28. Three-Tier Architecture Explanation

### Tier 1 — Presentation Layer

Application Load Balancer in public subnets across two Availability Zones.

Responsibilities:

- Accept incoming HTTPS requests.
- Perform health checks.
- Route requests to application instances.
- Distribute traffic across healthy targets.

### Tier 2 — Application Layer

EC2 instances in private subnets managed by an Auto Scaling Group.

Responsibilities:

- Run the application.
- Process user requests.
- Communicate with the database.
- Scale based on demand.

Security:

- No public IPs.
- Inbound application traffic only from the ALB Security Group.
- IAM Role attached through an Instance Profile where AWS access is required.

### Tier 3 — Database Layer

Amazon RDS Multi-AZ deployment in private database subnets.

Responsibilities:

- Store application data.
- Provide managed database availability.
- Support failover to a standby in another AZ.

Security:

- No public accessibility.
- Database Security Group allows inbound traffic only from the application Security Group.
- Enable appropriate encryption and backup settings.

## 29. Text Architecture Diagram

Save the following in `architecture-diagram.txt`:

```text
                    INTERNET USERS
                          |
                          | HTTPS
                          v
                INTERNET GATEWAY
                          |
                          v
        +------------------------------------+
        |       PUBLIC SUBNETS               |
        |                                    |
        |  Availability Zone A  Zone B       |
        |       ALB Node       ALB Node       |
        |           \           /            |
        +------------\---------/-------------+
                      |
                      v
        +------------------------------------+
        |       PRIVATE APP SUBNETS          |
        |                                    |
        |  Availability Zone A  Zone B       |
        |       EC2 App A       EC2 App B     |
        |            \           /           |
        |       Auto Scaling Group           |
        +------------------+-----------------+
                           |
                           | Database Traffic
                           v
        +------------------------------------+
        |       PRIVATE DB SUBNETS           |
        |                                    |
        |       RDS Multi-AZ                 |
        |                                    |
        |   Primary DB  <-->  Standby DB     |
        |      AZ-A              AZ-B        |
        +------------------------------------+
```

### Security Group Relationships

```text
Internet / Approved Clients
          |
          | HTTPS 443
          v
      ALB Security Group
          |
          | Application Port
          v
      App Security Group
          |
          | Database Port
          v
      RDS Security Group
```

### Important Design Decisions

- ALB is internet-facing and placed in public subnets.
- Application EC2 instances remain in private subnets.
- Auto Scaling Group distributes application instances across AZs.
- RDS uses private database subnets.
- RDS allows inbound database connections only from the application Security Group.
- Multi-AZ database deployment provides high availability through failover.

A traditional RDS Multi-AZ DB instance standby is for availability, not normal read scaling.

---

# PART 7 — Interview Questions and Detailed Answers

## 30. Question 1: What is the difference between a Security Group and a Network ACL? When would you use a NACL?

**Answer:**

A Security Group is a stateful firewall attached to an AWS resource or network interface. It supports allow rules only. When an inbound connection is allowed, the response traffic is automatically permitted.

A Network ACL is a stateless firewall applied at the subnet level. It supports both allow and deny rules, and rules are processed in numerical order. Since it is stateless, inbound and outbound traffic must be considered separately.

I use Security Groups for primary resource-level access control. I use NACLs when additional subnet-level restrictions or explicit deny rules are required.

**Example:**

The ALB Security Group allows HTTPS from approved clients. The application Security Group allows application traffic only from the ALB Security Group. A NACL can provide an additional subnet-level restriction.

---

## 31. Question 2: Why should application servers sit in private subnets while the ALB sits in public subnets?

**Answer:**

The ALB is the controlled entry point for internet traffic. It receives HTTPS requests and forwards them to healthy application instances.

Application servers do not need direct public internet exposure. Placing them in private subnets reduces the attack surface and prevents users from connecting directly to EC2 instances.

The application Security Group permits inbound traffic only from the ALB Security Group.

For outbound internet access, private instances can use NAT Gateways. For supported AWS services, VPC Endpoints can provide private connectivity.

This design separates the public entry layer from the private application layer.

---

## 32. Question 3: How does IAM Role assumption work, and why is OIDC preferred over long-lived IAM access keys in GitHub Actions?

**Answer:**

An IAM Role contains permissions and a trust policy. A trusted principal requests to assume that role.

AWS STS validates the request and returns temporary credentials if the trust policy permits it.

In GitHub Actions, OIDC allows the workflow to obtain an identity token. AWS validates the token through its configured OIDC provider and role trust policy. STS then issues temporary credentials.

OIDC is preferred because:

- It avoids storing long-lived AWS access keys in GitHub.
- Credentials are temporary.
- Access can be restricted to a repository, branch, or environment.
- Credential rotation and exposure risks are reduced.

I would still restrict the role's permissions to only the AWS actions required by the workflow.

---

## 33. Question 4: What is the difference between RDS Multi-AZ and RDS Read Replicas? Which provides High Availability and which provides read scaling?

**Answer:**

RDS Multi-AZ is primarily used for high availability. AWS maintains a standby in another Availability Zone and can fail over when the primary database becomes unavailable.

A Read Replica is primarily used to scale read workloads. It allows applications to send read traffic to another database instance rather than sending every read request to the primary.

Therefore:

- Multi-AZ = High Availability and failover.
- Read Replica = Read scaling.

They solve different problems and may be used together.

---

## 34. Question 5: Your ALB target group shows all instances as Unhealthy, even though the app responds locally on EC2. Walk through your debugging order.

**Answer:**

I would troubleshoot from the load balancer toward the application.

1. Check the Target Group target health and reason for failure.
2. Verify the health-check protocol, port, path, and success codes.
3. Confirm the application is listening on the expected interface and port.
4. Confirm the EC2 Security Group allows inbound traffic from the ALB Security Group.
5. Check NACL rules and routing.
6. Test the application from a network location that can reach the target.
7. Inspect application logs and health-check responses.

A common cause is that the application works locally but the ALB cannot reach it because of an incorrect health-check path, wrong port, or Security Group rule.

A local test alone does not prove that the load balancer can reach the application.

---

## 35. Question 6: How do VPC Endpoints save NAT Gateway data-processing costs when EKS nodes pull images from ECR or read from S3?

**Answer:**

Without VPC Endpoints, private EKS nodes may route supported AWS service traffic through a NAT Gateway.

A VPC Endpoint allows supported service traffic to use private connectivity instead.

For EKS image pulls, the architecture may use:

- ECR API Interface Endpoint.
- ECR Docker Registry Interface Endpoint.
- S3 Gateway Endpoint for image layers.

This reduces the need to route that supported service traffic through NAT, which can reduce NAT data-processing costs.

The endpoint itself may have charges, particularly Interface Endpoints, so the cost benefit should be evaluated against actual traffic and endpoint pricing.

---

## 36. Question 7: What is the difference between High Availability and Fault Tolerance in AWS architecture?

**Answer:**

High Availability means designing a system to minimise downtime and restore service quickly when a component fails.

Fault Tolerance means designing a system to continue operating despite a component failure, ideally without service interruption.

Example of High Availability:

An application runs across two AZs using an ALB and Auto Scaling Group. If one AZ fails, the remaining AZ can continue serving traffic, although capacity may be reduced during recovery.

Example of Fault Tolerance:

A system has sufficient redundant components and capacity to continue operating through a failure with little or no interruption.

High Availability focuses on reducing downtime. Fault Tolerance focuses on continuing operation despite failures.

---

# PART 8 — Three-Minute Architecture Explanation

## 37. How to Explain Your AWS Architecture in an Interview

Use this structure:

### First 30 Seconds — Business Goal

Explain what the application does and what problem the architecture solves.

Example:

"The application serves customer requests and needs to be secure, scalable, and highly available. The main goals are to protect the application layer, support traffic growth, and avoid a single Availability Zone becoming a single point of failure."

### Next 60 Seconds — Architecture

Explain the request flow:

1. Users access the application over HTTPS.
2. The ALB receives traffic in public subnets.
3. The ALB forwards requests to private EC2 instances.
4. The EC2 instances are managed by an Auto Scaling Group across multiple AZs.
5. The application accesses RDS through private networking.
6. RDS Multi-AZ provides database availability.

### Next 45 Seconds — Security

Explain:

- Public ALB, private application servers.
- Security Group relationships.
- Least-privilege IAM Roles.
- Secrets Manager for credentials.
- Encryption in transit and at rest.
- VPC Endpoints for supported private AWS service access.

### Final 45 Seconds — Failure Modes

Explain how the system responds to:

- EC2 instance failure: Auto Scaling can replace unhealthy instances.
- AZ failure: workloads in another AZ can continue serving traffic if sufficient capacity exists.
- Database primary failure: RDS Multi-AZ can fail over.
- ALB target failure: health checks stop routing requests to unhealthy targets.

Conclude by discussing the cost and availability trade-offs.

---

# PART 9 — 45-Minute Daily Revision Routine

## 38. Recommended Study Schedule

| Time | Topic | What to revise |
|---|---|---|
| 0–10 min | VPC and Networking | Public/private subnets, IGW, NAT, route tables, endpoints |
| 10–18 min | Security | Security Groups vs NACLs |
| 18–27 min | IAM | Roles, STS, AssumeRole, OIDC, IRSA |
| 27–35 min | Compute and Load Balancing | ALB, NLB, Auto Scaling |
| 35–45 min | Storage and Databases | S3, encryption, versioning, RDS Multi-AZ, Read Replicas |

### How to use this routine

1. Read the topic briefly.
2. Close your notes.
3. Explain the topic out loud.
4. Give a real architecture example.
5. State one failure scenario.
6. Explain how you would troubleshoot it.

The goal is not simply to memorise definitions. The goal is to explain why you would choose one AWS design over another.

---

# PART 10 — Validation and Submission Checklist

## 39. Validate the Project Files

Check your current directory:

```bash
pwd
ls -la
```

Validate the IAM policy:

```bash
python3 -m json.tool fixed-iam-policy.json
```

Review the architecture response:

```bash
cat scenario-networking.md
```

Review the diagram:

```bash
cat architecture-diagram.txt
```

Check all expected files:

```bash
ls -l README.md scenario-networking.md fixed-iam-policy.json architecture-diagram.txt
```

## 40. Final Deliverables Checklist

- [ ] Created `day76-aws-scenarios/`.
- [ ] Created `scenario-networking.md`.
- [ ] Explained private EC2 to third-party database connectivity.
- [ ] Included NAT Gateway and Elastic IP architecture.
- [ ] Explained one NAT Gateway per AZ and its cost/HA trade-off.
- [ ] Included PrivateLink, VPN, and Direct Connect alternatives.
- [ ] Explained Security Group egress, TLS, Secrets Manager, and IAM Instance Profile.
- [ ] Created `fixed-iam-policy.json`.
- [ ] Removed unrestricted `s3:*` access from the Allow statements.
- [ ] Restricted S3 object access to `invoices/*`.
- [ ] Restricted `s3:ListBucket` to the invoices prefix.
- [ ] Added explicit Deny for insecure transport.
- [ ] Validated the JSON file.
- [ ] Created `architecture-diagram.txt`.
- [ ] Included ALB, private ASG, and Multi-AZ RDS.
- [ ] Explained Gateway vs Interface VPC Endpoints.
- [ ] Practised the seven interview questions.
- [ ] Practised the three-minute architecture explanation.
- [ ] Completed the 45-minute revision routine.

---

# PART 11 — Important Security and Cost Notes

1. This assignment is designed to be completed offline.
2. Do not create NAT Gateways, EC2 instances, RDS databases, or load balancers for this exercise.
3. No AWS deployment is required.
4. Never commit real AWS access keys, secret keys, account IDs, or production credentials to a public repository.
5. Do not use root credentials for application workloads.
6. Prefer IAM Roles and temporary credentials.
7. Use Secrets Manager for sensitive application credentials.
8. Apply least privilege to every IAM policy.
9. Do not make private application or database resources publicly accessible merely to fix connectivity issues.

---

# Final Learning Summary

By completing Day 76, you should be able to defend the following architecture decisions:

- Why EC2 application instances belong in private subnets.
- How NAT Gateway and Elastic IP enable static source-IP allowlisting.
- Why one NAT Gateway per AZ improves availability.
- How Security Groups and NACLs control traffic.
- Why IAM Roles and STS are preferable to long-lived access keys.
- How OIDC secures GitHub Actions deployments.
- How IRSA gives EKS workloads AWS permissions.
- Why least-privilege IAM policies are important.
- How Gateway and Interface VPC Endpoints work.
- How ALB, Auto Scaling, and RDS Multi-AZ support a resilient three-tier application.
- How to troubleshoot common AWS networking and service failures.

**Day 76 principle: Design for failure. Lock down identity. State every trade-off.**
