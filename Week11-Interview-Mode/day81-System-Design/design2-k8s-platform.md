# Design 2 — Multi-Team Amazon EKS Platform for 100+ Microservices

## Problem Statement

Design a shared Amazon EKS platform hosting more than
100 microservices across multiple engineering teams.

Requirements:

- GitOps-based application delivery.
- Strong tenant isolation.
- Centralized observability.
- Automated security guardrails.
- Scalable infrastructure.
- Reliable and repeatable deployments.

This is an offline system design exercise. No AWS resources
or Kubernetes clusters are deployed.

---

## 1. Requirements

### Functional Requirements

- Support 100+ microservices.
- Support multiple independent engineering teams.
- Provide standardized application deployment workflows.
- Provide centralized monitoring and logging.
- Enforce security policies automatically.
- Allow teams to deploy approved applications independently.

### Non-Functional Requirements

- Strong workload isolation.
- Reliable deployment processes.
- Scalable compute infrastructure.
- Least-privilege access.
- Centralized security controls.
- Auditability.
- Cost visibility.
- Platform maintainability.

### Assumptions

- Amazon EKS is the shared container platform.
- Each engineering team receives dedicated namespaces.
- Platform engineering manages shared infrastructure.
- Teams own their application code and deployment configuration.
- Production access is restricted and audited.

---

## 2. High-Level Architecture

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
   Services           Services          Services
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

---

## 3. Technology Choices

### Terraform

Use Terraform to provision:

- VPC.
- Public and private subnets.
- EKS cluster.
- Node groups.
- IAM roles and policies.
- Security groups.
- Supporting infrastructure.

Infrastructure changes are reviewed through version-controlled code.

### GitHub Actions

Use GitHub Actions for CI:

1. Checkout source code.
2. Run unit tests.
3. Build container images.
4. Scan dependencies and images.
5. Generate SBOM.
6. Sign images using Cosign.
7. Push approved images to the registry.
8. Update the GitOps repository through an approved process.

### ArgoCD

ArgoCD handles deployment reconciliation.

It watches the GitOps repository and applies the declared Helm or Kustomize configuration.

Application changes are made through Git pull requests.

### Kyverno and Cosign

Kyverno enforces admission policies.

Cosign signs trusted container images.

Kyverno verifies image signatures before allowing approved images to run.

### Prometheus, Grafana, Loki and OpenTelemetry

- Prometheus: Metrics collection.
- Grafana: Dashboards.
- Loki: Centralized logs.
- OpenTelemetry Collector: Telemetry collection and export.

---

## 4. Scalability

- Use multiple EKS worker nodes.
- Use HPA for Pod scaling.
- Use Cluster Autoscaler or Karpenter for node scaling.
- Right-size CPU and memory requests.
- Separate workload pools when isolation or workload characteristics require it.
- Use topology spread constraints for critical workloads.
- Monitor cluster capacity and pending Pods.
- Scale observability components according to ingestion volume.

Avoid allocating a separate cluster for every small service unless
security or operational requirements justify the extra cost.

---

## 5. Availability

- Deploy worker capacity across multiple AZs.
- Use managed EKS control-plane availability.
- Maintain sufficient worker capacity.
- Use multiple replicas for critical services.
- Configure readiness, liveness and startup probes.
- Use PodDisruptionBudgets.
- Use rolling or progressive deployments.
- Maintain reliable registry and GitOps availability.
- Back up important Kubernetes resources and application data.

A cluster spread across AZs still requires capacity planning
to survive the loss of an AZ.

---

## 6. Security and Tenant Isolation

### Namespace-per-Team

Create a separate namespace for each team.

Example:

- team-a
- team-b
- team-c
- team-platform

### ResourceQuota

Limits total namespace consumption.

Protects the shared cluster from one team consuming all resources.

### LimitRange

Defines default and permitted CPU and memory requests and limits.

### RBAC RoleBindings

Grant users and service accounts only the permissions needed
inside their assigned namespaces.

### Default-Deny NetworkPolicies

Start by denying unnecessary ingress and egress traffic.

Create explicit allow policies for required communication.

The cluster networking plugin must support NetworkPolicy enforcement.

### Kyverno

Enforce security policies such as:

- Require approved image registries.
- Require signed images.
- Restrict privileged containers.
- Require resource requests and limits.
- Enforce required labels.
- Reject disallowed configurations.

### Secrets

- Use AWS Secrets Manager or Vault.
- Integrate workloads through approved identity mechanisms.
- Avoid storing plaintext credentials in Git.
- Encrypt Kubernetes secrets at rest.
- Rotate sensitive credentials.

---

## 7. Centralized Monitoring and Observability

Use standard labels across workloads:

- team
- service
- env

### Prometheus

Collect:

- CPU and memory usage.
- Request rate.
- Error rate.
- Latency.
- Pod restarts.
- Node health.
- Kubernetes control-plane and workload metrics.

### Grafana

Provide dashboards for:

- Cluster health.
- Namespace resource consumption.
- Service-level metrics.
- Team-level capacity.
- Deployment health.

### Loki

Collect application and infrastructure logs.

Use consistent labels while avoiding unbounded label cardinality.

### OpenTelemetry Collector

Collect and export:

- Traces.
- Metrics where configured.
- Application telemetry.

Standardized service metadata supports correlation across teams.

### Alerting

Alert on:

- Service availability.
- SLO burn rate.
- High error ratio.
- High p99 latency.
- Cluster capacity exhaustion.
- Node failures.
- Admission policy violations.

---

## 8. Failure Scenarios

### Pod Failure

Kubernetes replaces failed Pods according to the workload controller.

Readiness probes prevent unhealthy Pods from receiving normal traffic.

### Node Failure

The scheduler places replacement Pods on healthy nodes
when sufficient capacity is available.

Autoscaling can add replacement nodes.

### AZ Failure

Workloads in surviving AZs continue running if sufficient
capacity is available.

Critical services should be distributed across AZs.

### ArgoCD Failure

Existing running workloads continue serving traffic.

New GitOps reconciliation is delayed until ArgoCD recovers.

### GitHub Actions Runner Failure

The job can be retried on another available runner.

Previously published images remain available in the registry.

### Container Registry Failure

New image pulls or deployments may fail.

Use registry availability controls, appropriate image caching
and controlled recovery procedures.

### Kyverno Failure

Admission behavior depends on webhook failure policy.

Use carefully tested failure policies. Critical security
verification should not be silently bypassed.

### Observability Failure

Applications should continue operating where possible.

Monitoring failures must be detected separately so telemetry
problems do not go unnoticed.

---

## 9. Disaster Recovery

- Use Terraform to reproduce infrastructure.
- Back up critical Kubernetes resources using Velero.
- Back up persistent application data separately.
- Maintain database backups and snapshots.
- Store critical configuration in version control.
- Protect GitOps repositories and container artifacts.
- Define RTO and RPO with stakeholders.
- Test restore procedures.
- Document cluster and regional recovery procedures.

A Kubernetes manifest backup alone does not protect application
data stored in persistent volumes or databases.

---

## 10. Cost Optimization

### Compute

- Right-size CPU and memory requests.
- Use HPA and node autoscaling.
- Use Spot capacity for interruption-tolerant workloads.
- Use Savings Plans for predictable baseline usage.
- Remove unused workloads and node capacity.

### Networking

- Use suitable VPC Endpoints.
- Review NAT Gateway data processing.
- Reduce unnecessary cross-AZ traffic.
- Use efficient image distribution.

### Observability

- Apply log retention policies.
- Avoid high-cardinality labels.
- Use recording rules.
- Review metrics ingestion and trace sampling.
- Control dashboard query costs.

### Platform Operations

- Standardize shared components.
- Avoid unnecessary clusters.
- Automate common platform tasks.
- Allocate cost by team and environment.

---

## Explicit Architecture Trade-Offs

1. Namespace-per-team reduces administrative overhead compared
   with separate clusters, but it does not provide the same
   isolation boundary as separate clusters or accounts.

2. ArgoCD improves deployment consistency and drift correction,
   but introduces an additional platform component to operate.

3. Centralized observability simplifies operations, but increases
   ingestion, storage and query costs.

4. Strict Kyverno admission controls improve security,
   but poorly tested policies can block valid deployments.

5. Spot capacity reduces compute costs, but workloads must tolerate
   interruptions and use appropriate disruption handling.

6. A shared EKS cluster improves infrastructure utilization,
   but requires strong resource quotas, RBAC and network isolation.

---

## Simplifying the Platform for a Three-Engineer Company

If the company has only three engineers instead of fifty:

- Start with a simpler EKS configuration or consider ECS Fargate.
- Avoid building a complex internal platform too early.
- Use managed AWS services wherever practical.
- Start with a small number of namespaces.
- Use GitHub Actions and a simple GitOps workflow.
- Adopt a small set of standard Helm charts.
- Use managed observability where cost-effective.
- Apply a small set of essential security policies.
- Automate backups and infrastructure provisioning.
- Expand platform complexity only when real requirements justify it.

The objective is to reduce operational burden while preserving
essential security, reliability and deployment controls.

---

## Final Design Summary

This design uses Terraform, Amazon EKS, GitHub Actions,
container image scanning and signing, ArgoCD, Kyverno,
Cosign and centralized observability.

It provides a standardized shared platform for 100+
microservices while controlling resource consumption,
access permissions, network communication and deployment security.

The architecture should evolve with team size and operational
requirements instead of introducing unnecessary complexity.
