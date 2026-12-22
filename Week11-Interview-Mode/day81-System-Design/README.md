# Day 81 — DevOps System Design & Architecture Framework

## DevOps Winter Arc — Interview Mode

**Assignment:** 10-Step Whiteboard Method, Trade-Offs & Failure Modeling

**Focus Areas:** AWS Architecture, Amazon EKS, ECS, Terraform, Kubernetes, GitOps, ArgoCD, Kyverno, Cosign, High Availability, Disaster Recovery, Security and Cost Optimization.

**Execution Mode:** Offline — no AWS resources or cloud charges required.

---

# 1. Project Overview

Day 81 focuses on DevOps system design and architecture interviews.

The main objective is to develop a structured approach to designing scalable, secure, highly available and cost-aware cloud platforms from scratch.

In senior DevOps interviews, selecting tools without understanding the requirements is a common mistake. A strong engineer first clarifies the business requirements, identifies system constraints, designs the architecture and explains the trade-offs behind every technology choice.

This assignment introduces a 10-step DevOps system design framework and applies it to two realistic architecture scenarios.

## Assignment Objectives

- Master the 10-step DevOps system design framework.
- Design a highly available AWS e-commerce application.
- Design a multi-team Amazon EKS platform hosting 100+ microservices.
- Understand high availability and Multi-AZ architecture.
- Design secure Kubernetes tenant isolation.
- Understand Terraform-based infrastructure provisioning.
- Implement the GitOps delivery architecture conceptually.
- Understand ArgoCD, Helm, Kustomize, Kyverno and Cosign.
- Design centralized observability.
- Analyze infrastructure and application failure scenarios.
- Define disaster recovery objectives.
- Optimize AWS and Kubernetes platform costs.
- Explain architecture trade-offs during technical interviews.

---

# 2. Project Structure

The Day 81 project directory contains:

```text
day81-system-design/
│
├── README.md
│
├── design1-ha-webapp.md
│
├── design2-k8s-platform.md
│
└── tradeoffs-and-team-size.md
```

## File Descriptions

| File | Purpose |
|---|---|
| README.md | Complete Day 81 documentation |
| design1-ha-webapp.md | Highly available global e-commerce architecture |
| design2-k8s-platform.md | Multi-team EKS platform for 100+ microservices |
| tradeoffs-and-team-size.md | Architecture trade-offs and small-team simplification |

These are architecture and interview-preparation documents. They do not represent deployed AWS infrastructure.

---

# 3. The 10-Step DevOps System Design Framework

The most important concept in Day 81 is the 10-step framework.

Every system design interview should follow these steps in order.

## Step 1 — Requirements

Before choosing technologies, understand what the system needs.

Clarify:

- Expected traffic and requests per second.
- Number of concurrent users.
- Latency requirements.
- Availability SLO.
- Security and compliance requirements.
- Data storage requirements.
- Expected team size.
- Budget and operational constraints.

Example:

A system requiring 5,000 requests per second and 99.95% availability needs a different design from a small internal application.

## Step 2 — Architecture

Create the high-level request flow.

A typical web application architecture:

```text
Users
  |
  v
DNS — Route 53
  |
  v
CDN / WAF — CloudFront + AWS WAF
  |
  v
Load Balancer — ALB
  |
  v
Compute — EKS / ECS / EC2
  |
  v
Cache — Redis
  |
  v
Database — RDS / DynamoDB
```

The diagram should show the major components and how traffic flows between them.

## Step 3 — Technology Choices

Every technology choice should be justified.

Examples:

| Decision | Option A | Option B |
|---|---|---|
| Container platform | EKS | ECS |
| Database | RDS | DynamoDB |
| Deployment | ArgoCD | Push-based CI/CD |
| Compute | EC2 | Fargate |
| Scaling | HPA | Manual scaling |

The best option depends on requirements, team experience, operational complexity, availability and cost.

## Step 4 — Scalability

Design the system to handle increased demand.

Important techniques:

- Stateless application services.
- Horizontal Pod Autoscaler.
- Cluster Autoscaler or Karpenter.
- Database read replicas.
- Redis caching.
- CDN caching.
- Efficient database queries.
- Resource requests and limits.

## Step 5 — Availability

Prevent a single infrastructure failure from taking down the complete application.

Use:

- Multi-AZ architecture.
- Multiple application replicas.
- Health checks.
- PodDisruptionBudgets.
- Readiness, liveness and startup probes.
- Rolling deployments.
- Blue/Green deployments.
- Tested failover procedures.

## Step 6 — Security

Security should be included from the beginning.

Important controls:

- Private application subnets.
- Isolated database subnets.
- TLS encryption.
- Least-privilege IAM.
- IRSA or EKS Pod Identity.
- Kubernetes RBAC.
- NetworkPolicies.
- Secrets Manager or Vault.
- Encryption at rest.
- KMS key management.

## Step 7 — Monitoring

Monitor application and infrastructure health.

Use the three pillars of observability:

- Metrics: Prometheus.
- Dashboards: Grafana.
- Logs: Loki.
- Distributed tracing: OpenTelemetry.
- Trace visualization: Jaeger or Tempo.

Monitor Golden Signals:

- Latency.
- Traffic.
- Errors.
- Saturation.

Use SLO-based and error-budget burn-rate alerting.

## Step 8 — Failure Scenarios

Identify what happens when critical components fail.

Examples:

- Pod failure.
- Node failure.
- AZ failure.
- NAT Gateway failure.
- Database failure.
- CI/CD runner failure.
- Container registry failure.
- Observability system failure.

Explain how the system detects, contains and recovers from each failure.

## Step 9 — Disaster Recovery

Define:

- Recovery Time Objective (RTO).
- Recovery Point Objective (RPO).
- Backup strategy.
- Database recovery.
- Kubernetes resource recovery.
- Cross-region recovery.
- DNS failover.
- Recovery testing.

Use automated backups, RDS snapshots, S3 versioning and Velero where appropriate.

## Step 10 — Cost Optimization

Optimize total infrastructure and operational costs.

Examples:

- Right-size CPU and memory requests.
- Use Spot capacity for interruption-tolerant workloads.
- Use Savings Plans for predictable baseline compute.
- Use VPC Endpoints where suitable.
- Optimize NAT Gateway data transfer.
- Configure log retention.
- Reduce unnecessary cross-AZ traffic.
- Avoid excessive monitoring cardinality.
- Remove unused resources.

---

# 4. Whiteboard Drill 1 — Highly Available Global E-commerce Web Application

## 4.1 Problem Statement

Design a highly available AWS e-commerce web application with:

- 5,000 requests per second.
- 99.95% availability SLO.
- Zero-downtime deployments.
- Strict PCI-style network isolation.
- Global users.
- Secure payment processing.

The design should support traffic growth, application failures, infrastructure failures and secure payment operations.

## 4.2 High-Level Architecture

```text
                         GLOBAL USERS
                              |
                              v
                         Route 53
                              |
                              v
                       CloudFront + WAF
                              |
                              v
                   Public Application Load Balancer
                              |
                 +------------+------------+
                 |                         |
                 v                         v
              AZ-1                       AZ-2
          Private Subnets             Private Subnets
                 |                         |
             Amazon EKS                Amazon EKS
                 |                         |
          Application Pods           Application Pods
          Checkout Service           Checkout Service
          Product Service            Product Service
          Payment Service            Payment Service
                 |                         |
                 +------------+------------+
                              |
                 +------------+------------+
                 |                         |
                 v                         v
           ElastiCache Redis        RDS PostgreSQL
             Multi-AZ                Multi-AZ
                                      |
                                 Read Replicas

                   Amazon S3
                 Static Assets
                      |
                 CloudFront

Monitoring:
Prometheus + Grafana + Loki + OpenTelemetry

Security:
IAM/IRSA + KMS + Secrets Manager + NetworkPolicies
```

## 4.3 Architecture Component Responsibilities

### Route 53

- DNS management.
- Domain resolution.
- Health-based routing.
- Failover routing where configured.

### CloudFront

- Global content delivery.
- Static asset caching.
- Reduced origin traffic.
- Improved content delivery latency.

### AWS WAF

- Web request filtering.
- Managed rule groups.
- Custom security rules.
- Protection against common web exploits.

### Application Load Balancer

- HTTP/HTTPS traffic distribution.
- Target health checks.
- Routing to healthy application workloads.
- Integration with Kubernetes through AWS Load Balancer Controller.

### Amazon EKS

- Managed Kubernetes control plane.
- Container orchestration.
- Application scheduling.
- Horizontal Pod Autoscaling.
- Rolling and progressive deployments.

### ElastiCache Redis

- Frequently accessed data caching.
- Reduced database read load.
- Low-latency data access.

### Amazon RDS PostgreSQL

- Transactional database.
- Relational queries.
- Multi-AZ availability.
- Read replicas for read scaling.

### Amazon S3

- Static asset storage.
- Versioning.
- Lifecycle management.
- Integration with CloudFront.

---

# 5. Design 1 — Ten-Step Architecture Explanation

## 5.1 Requirements

The application must support 5,000 RPS and target 99.95% availability.

It must support secure checkout, payment processing, high availability, global content delivery and zero-downtime deployment.

A 99.95% time-based availability target corresponds to approximately 21.6 minutes of downtime in a 30-day month.

Actual SLO measurement must define the measurement window and what counts as an eligible request or outage.

## 5.2 Architecture

The request flow is:

1. User requests the website.
2. Route 53 resolves the domain.
3. CloudFront serves cached content.
4. AWS WAF evaluates requests.
5. ALB distributes dynamic requests.
6. EKS Pods process application requests.
7. Redis provides frequently accessed data.
8. RDS handles transactional operations.
9. S3 stores static assets.

## 5.3 Technology Choices

### EKS vs ECS

EKS is appropriate when the organization requires Kubernetes, advanced scheduling, GitOps and a broad container ecosystem.

ECS is simpler to operate and can be suitable for teams that do not need Kubernetes-specific functionality.

### RDS vs DynamoDB

RDS PostgreSQL supports relational transactions, SQL queries and complex relationships.

DynamoDB supports highly scalable managed NoSQL workloads with access patterns designed around partition and sort keys.

### ArgoCD vs Push-Based CI/CD

ArgoCD continuously reconciles the desired Kubernetes state from Git.

Push-based pipelines deploy directly from CI/CD workflows.

ArgoCD provides a clear GitOps model and separation between image building and deployment.

## 5.4 Scalability

- Stateless application Pods.
- HPA for Pod scaling.
- Cluster Autoscaler or Karpenter for node scaling.
- Redis caching.
- RDS read replicas.
- Database connection pooling.
- CloudFront caching.
- Resource requests and limits.

## 5.5 Availability

- Application replicas across multiple AZs.
- PodDisruptionBudgets.
- Health probes.
- ALB target health checks.
- Multi-AZ database deployment.
- Rolling or canary releases.
- Sufficient surviving AZ capacity.

### Preventing a Single AZ Outage

If one AZ fails:

1. Health checks detect unhealthy targets.
2. Traffic is routed to healthy targets in surviving AZs.
3. Existing workloads in surviving AZs continue serving requests.
4. Kubernetes reschedules workloads when capacity is available.
5. Autoscaling provisions additional capacity when required.
6. Database failover is handled through the Multi-AZ database architecture.

The surviving AZs must have enough capacity to handle the increased workload.

## 5.6 Security

- Public subnets contain internet-facing load balancers.
- Application workloads run in private subnets.
- Database resources run in isolated private subnets.
- TLS protects data in transit.
- KMS encrypts stored data.
- IAM roles provide workload access.
- IRSA or EKS Pod Identity avoids long-lived AWS credentials.
- RBAC controls Kubernetes permissions.
- NetworkPolicies restrict Pod communication.

### Secrets Management

Use AWS Secrets Manager or Vault.

Applications should retrieve secrets using approved workload identity rather than hardcoded passwords or AWS access keys.

### PCI-Style Payment Isolation

- Separate payment workloads from general workloads.
- Restrict network communication.
- Protect sensitive data.
- Use tokenization through an appropriate payment provider.
- Restrict administrative access.
- Maintain audit logs and encryption.

This design describes PCI-style security controls; it does not certify PCI DSS compliance.

## 5.7 Monitoring

Use:

| Tool | Responsibility |
|---|---|
| Prometheus | Metrics collection |
| Grafana | Dashboards |
| Loki | Centralized logs |
| OpenTelemetry | Instrumentation and telemetry |
| Jaeger/Tempo | Distributed trace visualization |
| Alertmanager | Alert routing and notification management |

Monitor:

- p95 and p99 latency.
- Request rate.
- HTTP 5xx errors.
- CPU and memory.
- Pod restarts.
- Database connections.
- Error-budget burn rate.

## 5.8 Failure Scenarios

### Pod Failure

Kubernetes replaces failed Pods through the workload controller.

### Node Failure

Pods are rescheduled when capacity is available on healthy nodes.

### AZ Failure

Surviving AZs continue serving traffic if sufficient capacity and healthy dependencies remain.

### NAT Gateway Failure

Private subnet internet access may be interrupted if workloads depend on that gateway.

Deploy NAT Gateways per AZ where required for resilience, and use suitable VPC Endpoints.

### CI/CD Runner Failure

Application workloads continue operating. Pipeline execution can be retried using another healthy runner.

## 5.9 Disaster Recovery

Proposed example objectives:

- RTO: 30 minutes.
- RPO: 5 minutes.

These values require business approval and validation.

Recovery mechanisms:

- Automated RDS backups.
- RDS snapshots.
- Point-in-time recovery.
- S3 versioning.
- Cross-region backups.
- Velero for Kubernetes resource backup.
- Terraform for infrastructure recreation.
- Route 53 failover.

Recovery procedures must be tested regularly.

## 5.10 Cost Optimization

- Right-size CPU and memory.
- Use Spot capacity for interruption-tolerant workloads.
- Use Savings Plans for predictable baseline usage.
- Use CloudFront caching.
- Use suitable VPC Endpoints.
- Reduce NAT Gateway processing.
- Optimize cross-AZ data transfer.
- Apply log retention.
- Review unused storage and snapshots.

---

# 6. Whiteboard Drill 2 — Multi-Team EKS Platform for 100+ Microservices

## 6.1 Problem Statement

Design a multi-team Amazon EKS platform hosting more than 100 microservices.

Requirements:

- GitOps-based delivery.
- Strong tenant isolation.
- Centralized observability.
- Automated security guardrails.
- Scalable infrastructure.
- Standardized deployments.

## 6.2 High-Level Architecture

```text
                 ENGINEERING TEAMS
                         |
                         v
                    GitHub Repos
                         |
                         v
                  GitHub Actions
                         |
          +--------------+--------------+
          |              |              |
          v              v              v
        Tests          Scans         SBOM
          |              |              |
          +--------------+--------------+
                         |
                         v
                 Cosign Image Signing
                         |
                         v
                 Container Registry
                         |
                         v
                  GitOps Repository
                         |
                         v
                       ArgoCD
                         |
                         v
                    Amazon EKS
                         |
       +-----------------+-----------------+
       |                 |                 |
       v                 v                 v
   Team A NS         Team B NS         Team C NS
       |                 |                 |
   Microservices      Microservices     Microservices
       |                 |                 |
   ResourceQuota      ResourceQuota     ResourceQuota
   LimitRange         LimitRange        LimitRange
   RBAC               RBAC              RBAC
   NetworkPolicy      NetworkPolicy     NetworkPolicy

                         |
                         v
                 Kyverno Admission
                         |
                 Cosign Verification

Central Observability:
Prometheus + Grafana + Loki + OpenTelemetry Collector

Infrastructure:
Terraform + VPC + EKS + IAM + Node Groups
```

## 6.3 Architecture Component Responsibilities

### Terraform

Provisions:

- VPC.
- Public and private subnets.
- EKS cluster.
- IAM roles.
- Security groups.
- Worker node groups.
- Supporting infrastructure.

### GitHub Actions

Builds and validates application images.

Typical workflow:

1. Checkout code.
2. Run unit tests.
3. Build container image.
4. Scan image and dependencies.
5. Generate SBOM.
6. Sign image with Cosign.
7. Push image to registry.
8. Update GitOps repository through an approved workflow.

### Container Registry

Stores versioned container images.

Images should use immutable identifiers or digests for deployment promotion.

### ArgoCD

- Watches Git repositories.
- Reconciles desired state.
- Applies Helm or Kustomize configurations.
- Detects configuration drift.
- Supports Git-based deployment workflows.

### Helm and Kustomize

Helm provides reusable charts and parameterized templates.

Kustomize provides reusable base manifests and environment overlays.

### Kyverno

Enforces Kubernetes admission policies.

Examples:

- Require signed images.
- Restrict privileged containers.
- Require resource requests and limits.
- Require approved registries.
- Enforce required labels.

### Cosign

Signs container images and provides signature verification.

Kyverno can verify signatures before allowing an image to run.

---

# 7. Design 2 — Ten-Step Architecture Explanation

## 7.1 Requirements

Support 100+ microservices across multiple engineering teams.

Provide independent deployment, centralized observability, tenant isolation and automated security.

## 7.2 Architecture

Terraform provisions infrastructure.

GitHub Actions builds and scans images.

Cosign signs approved images.

ArgoCD reconciles desired application state.

Kyverno validates image signatures and admission policies.

Prometheus, Grafana, Loki and OpenTelemetry provide centralized observability.

## 7.3 Technology Choices

| Tool | Responsibility |
|---|---|
| Terraform | Infrastructure as Code |
| Amazon EKS | Kubernetes platform |
| GitHub Actions | Continuous Integration |
| Container Registry | Image storage |
| Cosign | Image signing |
| ArgoCD | GitOps delivery |
| Helm/Kustomize | Kubernetes configuration management |
| Kyverno | Admission policy enforcement |
| Prometheus | Metrics |
| Grafana | Dashboards |
| Loki | Logs |
| OpenTelemetry | Telemetry collection |

## 7.4 Scalability

- Horizontal Pod Autoscaler.
- Cluster Autoscaler or Karpenter.
- Multiple worker nodes.
- Resource requests and limits.
- Workload-specific node pools.
- Topology spread constraints.
- Capacity monitoring.

## 7.5 Availability

- Multi-AZ worker capacity.
- Multiple replicas for critical services.
- PodDisruptionBudgets.
- Health probes.
- Rolling deployments.
- GitOps reconciliation.
- Registry and observability availability planning.

## 7.6 Security and Tenant Isolation

Use namespace-per-team.

Example:

```text
team-a
team-b
team-c
team-platform
```

Apply:

### ResourceQuota

Limits total namespace resource consumption.

### LimitRange

Defines default and permitted CPU and memory resource settings.

### RBAC RoleBindings

Restricts users and service accounts to approved permissions.

### Default-Deny NetworkPolicies

Blocks unnecessary communication until explicit allow rules are configured.

The cluster networking plugin must enforce Kubernetes NetworkPolicies.

### Kyverno

Enforces admission rules for:

- Signed images.
- Approved registries.
- Required resource limits.
- Privileged container restrictions.
- Required metadata.

### Secrets Management

Use AWS Secrets Manager or Vault with workload identity.

Never store plaintext credentials in Git repositories or container images.

## 7.7 Monitoring

Standardized labels:

- `team`
- `service`
- `env`

Prometheus collects metrics.

Grafana provides dashboards.

Loki stores logs.

OpenTelemetry Collector receives and exports telemetry.

Use consistent metadata to support cross-service investigation.

Avoid high-cardinality labels such as unique request IDs and user IDs.

## 7.8 Failure Scenarios

### Pod Failure

Kubernetes replaces the failed Pod according to its controller.

### Node Failure

Pods can be rescheduled onto healthy nodes when capacity is available.

### AZ Failure

Workloads in surviving AZs continue running if capacity is sufficient.

### ArgoCD Failure

Existing application workloads continue operating, but new reconciliation is delayed.

### GitHub Actions Runner Failure

Pipeline jobs can be retried using healthy runners.

### Container Registry Failure

New image pulls and deployments may be affected. Use appropriate registry availability and image distribution controls.

### Kyverno Failure

Admission webhook failure policy affects whether new resource creation is blocked or allowed. Security-critical verification must not be silently bypassed.

### Observability Failure

Applications should continue operating where possible, while monitoring infrastructure health is detected separately.

## 7.9 Disaster Recovery

- Terraform-based infrastructure recreation.
- Velero for Kubernetes resource backup.
- Database backups.
- Persistent volume backup.
- Protected GitOps repositories.
- Container image retention.
- Tested restoration procedures.
- Defined RTO and RPO.

A Kubernetes resource backup does not automatically protect application database or persistent volume data.

## 7.10 Cost Optimization

- Right-size workloads.
- Use HPA and node autoscaling.
- Use Spot capacity for interruption-tolerant workloads.
- Use Savings Plans for predictable usage.
- Reduce NAT Gateway processing.
- Use suitable VPC Endpoints.
- Control logs and metrics retention.
- Avoid excessive cross-AZ data transfer.
- Avoid unnecessary clusters.

---

# 8. Architecture Trade-Offs

System design is about choosing the most suitable solution based on requirements and constraints.

## 8.1 EKS vs ECS

| EKS | ECS |
|---|---|
| Kubernetes ecosystem | AWS-native orchestration |
| More flexible | Simpler operational model |
| Advanced scheduling | Lower platform overhead |
| More operational complexity | Easier for smaller teams |

Decision:

Use EKS when Kubernetes capabilities and ecosystem justify the additional complexity.

Use ECS when simplicity and operational efficiency are the priority.

## 8.2 Multi-AZ vs Single-AZ

Multi-AZ improves resilience but increases infrastructure and networking costs.

Single-AZ is cheaper but introduces a larger availability risk.

For critical checkout workloads, Multi-AZ is the preferred design.

## 8.3 Redis vs Direct Database Access

Redis reduces read latency and database load.

However, it introduces cache invalidation, stale data and operational complexity.

Use Redis for frequently accessed data and keep the database as the source of truth.

## 8.4 Shared EKS Cluster vs Separate Clusters

A shared cluster improves resource utilization and reduces infrastructure overhead.

However, namespace isolation is not equivalent to a separate cluster or AWS account.

Separate clusters provide stronger administrative and failure boundaries but increase costs and operational workload.

## 8.5 ArgoCD vs Push-Based CI/CD

ArgoCD provides Git-based reconciliation and drift correction.

Push-based deployment is simpler initially but may require more careful permission and drift management.

Choose the approach based on organizational scale and deployment requirements.

## 8.6 Centralized Observability vs Team-Owned Monitoring

Centralized observability provides consistent dashboards, alerting and cross-service investigation.

However, it requires governance, retention controls and ingestion-cost management.

Team-owned monitoring provides autonomy but can produce inconsistent standards.

A shared observability platform with team-level ownership is a useful balance.

---

# 9. Simplifying Design 2 for a Three-Engineer Company

A company with three engineers should avoid building a large internal platform before it is necessary.

Recommended simplifications:

1. Consider ECS Fargate if Kubernetes is not a strict requirement.
2. If EKS is required, start with one well-managed cluster.
3. Use managed AWS services.
4. Use GitHub Actions for CI.
5. Use a simple ArgoCD workflow.
6. Start with a small set of reusable Helm charts.
7. Apply essential RBAC and namespace quotas.
8. Start with a small set of Kyverno security policies.
9. Use managed or lightweight observability.
10. Automate backups and Terraform provisioning.

The objective is to preserve essential security and reliability while reducing operational overhead.

Avoid adopting advanced platform components merely because they are popular.

---

# 10. Important Failure Scenarios

| Failure | Impact | Mitigation |
|---|---|---|
| Pod failure | Application replica unavailable | Kubernetes replacement |
| Node failure | Multiple Pods affected | Reschedule onto healthy nodes |
| AZ failure | Workloads in one AZ unavailable | Multi-AZ architecture and spare capacity |
| NAT Gateway failure | Private subnet egress disrupted | AZ-aware NAT design and VPC Endpoints |
| Database failure | Application data access affected | Multi-AZ failover and tested recovery |
| ArgoCD failure | New reconciliation delayed | Restore ArgoCD; existing workloads continue |
| CI runner failure | Build/deployment job delayed | Retry on healthy runner |
| Registry failure | New image pulls affected | Registry availability and artifact retention |
| Kyverno failure | Admission control affected | Carefully configured webhook failure policy |
| Observability failure | Monitoring visibility reduced | Monitor telemetry infrastructure separately |

---

# 11. Disaster Recovery Concepts

## RTO — Recovery Time Objective

The maximum targeted time to restore service after a failure.

Example:

RTO = 30 minutes.

## RPO — Recovery Point Objective

The maximum acceptable data-loss window.

Example:

RPO = 5 minutes.

These are example targets and must be validated against business requirements and recovery capabilities.

## Disaster Recovery Tools

| Tool | Purpose |
|---|---|
| Terraform | Recreate infrastructure |
| RDS Backups | Database recovery |
| RDS Snapshots | Database backup |
| S3 Versioning | Object recovery |
| Velero | Kubernetes resource and supported volume backup |
| Route 53 | DNS routing and failover |

Recovery plans must be tested. Merely creating backups does not guarantee successful recovery.

---

# 12. Cost Optimization Strategy

Cloud costs can grow rapidly on Kubernetes platforms.

Important cost drivers:

### Compute Costs

- Oversized worker nodes.
- Excessive replicas.
- Idle environments.
- Incorrect CPU and memory requests.
- Unused resources.

Solutions:

- Right-sizing.
- HPA.
- Cluster Autoscaler or Karpenter.
- Spot capacity for interruption-tolerant workloads.
- Savings Plans for predictable usage.

### Networking Costs

- NAT Gateway data processing.
- Cross-AZ traffic.
- Unnecessary internet egress.
- Excessive image downloads.

Solutions:

- VPC Endpoints.
- CloudFront caching.
- Efficient image distribution.
- Reduced unnecessary cross-AZ traffic.

### Observability Costs

- Excessive logs.
- High-cardinality metrics.
- Long retention periods.
- Excessive trace ingestion.
- Unnecessary dashboard queries.

Solutions:

- Log retention.
- Trace sampling.
- Cardinality controls.
- Recording rules.
- Monitoring usage and ingestion volume.

---

# 13. Day 81 Interview Questions and Answers

## Q1. What are the first four questions you ask when given a vague AWS system design prompt?

**Answer:**

1. What is the expected traffic and user scale?
2. What are the availability and latency requirements?
3. What are the data, security and compliance requirements?
4. What are the budget and team capabilities?

These clarify the design constraints before technology selection.

## Q2. How do you choose between ECS Fargate and EKS?

**Answer:**

ECS Fargate is suitable when simplicity and reduced operational overhead are priorities.

EKS is suitable when Kubernetes functionality, ecosystem integration, advanced scheduling and GitOps are important.

## Q3. What can remain a single point of failure in a Multi-AZ architecture?

**Answer:**

A single NAT Gateway, a database without tested failover, a single application replica, an AZ-specific dependency or incorrect DNS failover can still create a single point of failure.

## Q4. How do you stop one noisy microservice team from exhausting cluster resources?

**Answer:**

Use namespace-per-team, ResourceQuota, LimitRange, CPU and memory requests and limits, RBAC, NetworkPolicies and monitoring.

For stronger isolation, consider dedicated node pools, separate clusters or separate AWS accounts.

## Q5. What are the top three causes of uncontrolled Kubernetes cloud bills?

**Answer:**

1. Over-provisioned compute.
2. Networking charges, particularly NAT processing and cross-AZ transfer.
3. Excessive observability ingestion and storage.

Right-sizing, VPC Endpoints, autoscaling and retention policies help control these costs.

## Q6. How do you balance security with developer velocity?

**Answer:**

Automate security controls through reusable CI/CD pipelines, Terraform modules, standard Helm charts, Kyverno policies, workload identity and approved self-service access.

This makes secure deployment the normal development path.

---

# 14. Five-Minute Design 1 Interview Presentation

A strong system design explanation should follow the ten steps.

Suggested time allocation:

| Section | Approximate Time |
|---|---:|
| Requirements | 30 seconds |
| Architecture | 45 seconds |
| Technology choices | 30 seconds |
| Scalability | 30 seconds |
| Availability | 30 seconds |
| Security | 40 seconds |
| Monitoring | 25 seconds |
| Failure scenarios | 30 seconds |
| Disaster recovery | 25 seconds |
| Cost optimization and conclusion | 35 seconds |

Practice explaining the architecture without reading the document.

Memorize the sequence:

**Requirements → Architecture → Technology → Scalability → Availability → Security → Monitoring → Failures → DR → Cost.**

---

# 15. Validation and Verification

Check the project directory:

```bash
cd ~/DevOps-Winter-Arc/Week10/day81-system-design
```

List files:

```bash
ls -lh
```

Check the first design:

```bash
cat design1-ha-webapp.md
```

Check the second design:

```bash
cat design2-k8s-platform.md
```

Check trade-offs:

```bash
cat tradeoffs-and-team-size.md
```

Check documentation length:

```bash
wc -l *.md
```

Expected project structure:

```text
day81-system-design/
├── README.md
├── design1-ha-webapp.md
├── design2-k8s-platform.md
└── tradeoffs-and-team-size.md
```

There is no application to compile or cloud infrastructure to deploy for this assignment.

Validation means confirming that both architecture documents cover all ten dimensions and that the trade-offs and failure scenarios are clearly explained.

---

# 16. Submission Checklist

- [ ] Created `day81-system-design` directory.
- [ ] Created `design1-ha-webapp.md`.
- [ ] Completed the 10-step Design 1 architecture.
- [ ] Included an ASCII architecture diagram.
- [ ] Explained 5,000 RPS and 99.95% availability requirements.
- [ ] Explained Multi-AZ failure handling.
- [ ] Explained secrets management.
- [ ] Explained NAT Gateway cost optimization.
- [ ] Created `design2-k8s-platform.md`.
- [ ] Completed the 10-step Design 2 architecture.
- [ ] Explained namespace-per-team isolation.
- [ ] Included ResourceQuota, LimitRange, RBAC and NetworkPolicies.
- [ ] Explained Terraform and GitHub Actions.
- [ ] Explained ArgoCD, Helm/Kustomize, Kyverno and Cosign.
- [ ] Explained centralized observability.
- [ ] Created `tradeoffs-and-team-size.md`.
- [ ] Documented at least three explicit trade-offs.
- [ ] Explained simplification for a three-engineer team.
- [ ] Rehearsed the five-minute Design 1 presentation.
- [ ] Practiced all six interview questions.
- [ ] Completed README documentation.

---

# 17. Cost and Safety Notes

This assignment is an offline system-design and whiteboard exercise.

- No AWS resources need to be created.
- No EKS cluster needs to be deployed.
- No NAT Gateway or RDS instance needs to be provisioned.
- No cloud charges are incurred by completing the written work.

The architecture examples are conceptual. Actual deployment would require security reviews, capacity testing, cost estimation, failure testing and validation of business-approved SLO, RTO and RPO targets.

---

# 18. Final Learning Summary

Day 81 teaches how to think like a senior DevOps or Platform Engineer.

The most important lessons are:

1. Clarify requirements before selecting tools.
2. Design the complete architecture and request flow.
3. Justify technology choices using trade-offs.
4. Design stateless and scalable workloads.
5. Plan for AZ, node, Pod and dependency failures.
6. Build security into infrastructure and delivery.
7. Monitor systems through metrics, logs and traces.
8. Define disaster recovery objectives and test recovery.
9. Control compute, networking and observability costs.
10. Adapt architecture complexity to the size and capabilities of the engineering team.

## Final Takeaway

**Clarify first. Architect simply. Defend every trade-off.**

A strong DevOps system design is not the architecture with the most tools. It is the architecture that satisfies business requirements with the right balance of reliability, security, scalability, operational simplicity and cost.
