
# Day 82 — Flagship Project Defense

## Project Deep-Dive and Technical Interview Preparation

This document prepares me to explain and defend two flagship DevOps project architectures.

The projects are:

1. AWS CI/CD Pipeline.
2. Production EKS GitOps Platform.

The explanations should reflect the actual implementation, tools,
decisions and testing performed in each project.

---

# PROJECT 1 — AWS CI/CD PIPELINE

## Project Overview

### Business Requirement

The objective is to automate application build, testing, security
validation and deployment using a repeatable CI/CD pipeline.

Traditional manual deployments can introduce:

- Human errors.
- Inconsistent deployment processes.
- Slow release cycles.
- Limited deployment traceability.
- Security checks being performed too late.

The proposed pipeline automates these activities and provides
a consistent release process.

## 1. Business Requirement

The pipeline should:

- Automatically trigger on code changes.
- Build application artifacts.
- Execute tests.
- Scan application dependencies and container images.
- Publish approved container images.
- Deploy approved versions.
- Support rollback.
- Provide deployment visibility.

## 2. Architecture

```text
Developer
    |
    v
GitHub Repository
    |
    v
GitHub Actions
    |
    v
Build and Unit Tests
    |
    v
Security Scanning
    |
    v
Docker Image Build
    |
    v
Amazon ECR
    |
    v
Deployment Workflow
    |
    v
Application Environment
    |
    v
Monitoring and Alerts
```

![AWS CICD Pipeline Architecture](AWS-CICD-Pipeline.png)

### Architecture Explanation

1. Developers push code to GitHub.
2. GitHub Actions starts the CI workflow.
3. The pipeline runs tests and validation.
4. Security scanners inspect dependencies and images.
5. Docker builds the application image.
6. The image is tagged and published to Amazon ECR.
7. An approved deployment process releases the image.
8. Monitoring verifies application health.

## 3. Implementation

Important components:

- GitHub Actions YAML workflows.
- Dockerfile.
- Docker image tagging.
- Amazon ECR repository.
- CI test stages.
- Security scanning.
- Deployment workflow.
- Rollback procedure.

Example workflow stages:

```text
Checkout
   |
   v
Install Dependencies
   |
   v
Unit Tests
   |
   v
Code Quality Checks
   |
   v
Security Scan
   |
   v
Docker Build
   |
   v
Image Scan
   |
   v
Push to ECR
   |
   v
Deploy
   |
   v
Health Verification
```

Use immutable image identifiers such as Git commit SHA
or image digest instead of relying on the mutable `latest` tag.

## 4. Security

Security controls include:

- GitHub Actions workflow permissions.
- AWS IAM least privilege.
- GitHub Actions OIDC federation where configured.
- Short-lived AWS credentials.
- ECR repository access controls.
- Trivy image and dependency scanning.
- Secret scanning.
- Protected deployment environments.
- Approval gates for production deployments.

Avoid storing long-lived AWS access keys in GitHub repository
secrets when OIDC federation is available.

## 5. Monitoring and SLOs

Monitor:

- Pipeline success and failure rates.
- Build duration.
- Deployment duration.
- Application availability.
- HTTP error ratio.
- Application latency.
- Container health.

Monitoring can use:

- Prometheus.
- Grafana.
- Loki.
- Alertmanager.

Define deployment and application SLOs based on business requirements.

## 6. Failure Modes

### Build Failure

The pipeline stops before deployment.

Investigate dependency installation, tests and build logs.

### Security Scan Failure

Reject the artifact according to the configured security policy.

Investigate the vulnerability and use an approved remediation.

### ECR Push Failure

Check authentication, IAM permissions, repository configuration
and network connectivity.

### Deployment Failure

Stop promotion, inspect health checks and restore the previous
known-good version if required.

### Runner Failure

Retry the pipeline on a healthy runner.

Previously published artifacts should remain available in the registry.

## 7. Cost Awareness

Major cost drivers:

- GitHub Actions runner usage.
- Container registry storage.
- Build compute.
- ECR data transfer.
- Deployment infrastructure.
- Monitoring and log retention.

Cost controls:

- Optimize Docker build caching.
- Remove unused images through lifecycle policies.
- Avoid unnecessary pipeline executions.
- Right-size build runners.
- Set log retention.
- Reuse approved build artifacts.

## 8. Trade-Offs

### GitHub Actions vs Jenkins

GitHub Actions provides native GitHub integration and
reduces the need to operate a separate CI server.

Jenkins offers extensive plugin flexibility but requires
additional infrastructure and maintenance.

### Push-Based Deployment vs GitOps

Push-based deployment is straightforward for simpler environments.

GitOps provides desired-state reconciliation and drift detection,
but introduces additional components and operational requirements.

### Security Gates vs Deployment Speed

Security scanning may increase pipeline duration.

However, it reduces the risk of releasing vulnerable artifacts.
Critical security checks should not be bypassed merely to improve speed.

## 60-Second Executive Pitch

"The objective of this project is to automate the application
delivery process and make deployments more consistent and secure.

The architecture starts with developers pushing code to GitHub.
GitHub Actions runs the CI pipeline, executes tests, performs
security checks and builds a Docker image.

The approved image is tagged and pushed to Amazon ECR.
The deployment process then releases the approved artifact
to the target application environment.

For security, I use least-privilege IAM and OIDC federation
where configured, so pipelines can obtain short-lived AWS
credentials instead of depending on long-lived access keys.

The pipeline also includes security scanning, deployment
verification and rollback planning.

The main benefit is a repeatable delivery process with better
traceability, security validation and fewer manual deployment steps."

## Three Tough Follow-Up Questions

### Q1. Why use OIDC instead of storing AWS access keys?

OIDC allows GitHub Actions to obtain short-lived AWS credentials
through a trusted identity relationship. This avoids maintaining
long-lived access keys, while IAM trust conditions and permissions
must still be restricted.

### Q2. What happens if the pipeline fails after pushing an image?

The image remains in the registry, but deployment promotion
should stop unless all required checks succeed. I would inspect
the failed stage, preserve the artifact and retry or correct
the issue before deployment.

### Q3. How would you roll back a bad deployment?

I would identify the last known-good image digest, restore
the previous application version through the approved deployment
process and verify health metrics. I would then investigate
the failed release and add corrective tests or controls.

---

# PROJECT 2 — PRODUCTION EKS GITOPS PLATFORM

## Project Overview

### Business Requirement

The objective is to provide a scalable Kubernetes platform
with standardized application delivery, security controls,
monitoring and repeatable infrastructure management.

The platform should reduce manual deployment work and provide
a consistent operating model for multiple applications.

## 1. Business Requirement

The platform should provide:

- Container orchestration.
- Scalable workloads.
- GitOps-based deployments.
- Centralized monitoring.
- Controlled access.
- Network isolation.
- Secure image admission.
- Recovery from application and infrastructure failures.

## 2. Architecture

```text
Developer
    |
    v
GitHub Application Repository
    |
    v
GitHub Actions
    |
    v
Build + Test + Security Scan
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
    +----------------------+
    |                      |
    v                      v
Application Pods       Kubernetes Services
    |
    v
Monitoring and Logging

Security:
RBAC + NetworkPolicies + Kyverno + Secrets Management

Observability:
Prometheus + Grafana + Loki + OpenTelemetry
```

Infrastructure provisioning:

```text
Terraform
    |
    v
VPC + Subnets + IAM
    |
    v
Amazon EKS
    |
    v
Node Groups / Karpenter
```

![Production EKS GitOps Platform Architecture](Production-EKS-GitOps-Platform.png)

## 3. Implementation

### Terraform

Provision infrastructure such as:

- VPC.
- Subnets.
- EKS cluster.
- IAM roles.
- Security groups.
- Worker nodes.
- Supporting AWS resources.

### GitHub Actions

- Checkout source code.
- Run tests.
- Build container images.
- Scan images.
- Publish approved artifacts.

### ArgoCD

- Monitors GitOps repositories.
- Reads desired Kubernetes configuration.
- Reconciles the cluster.
- Detects drift.
- Supports controlled application promotion.

### Helm and Kustomize

Helm provides reusable charts and configurable templates.

Kustomize provides base manifests and environment-specific overlays.

## 4. Security

### IAM and IRSA

Provide AWS permissions to workloads through approved identities.

### RBAC

Restrict access to Kubernetes resources based on roles.

### NetworkPolicies

Control Pod-to-Pod traffic using explicit ingress and egress rules.

The cluster networking plugin must enforce these policies.

### Kyverno

Enforce admission controls, such as:

- Approved image registries.
- Signed images.
- Resource requests and limits.
- Restricted privileged containers.

### Cosign

Sign container images and provide image signature verification.

### Trivy

Scan container images and dependencies for known vulnerabilities.

### Vault or Secrets Manager

Securely store application credentials and sensitive configuration.

## 5. Monitoring and SLOs

Use:

- Prometheus for metrics.
- Grafana for dashboards.
- Loki for logs.
- OpenTelemetry for instrumentation and telemetry collection.
- Jaeger or Tempo for trace visualization.
- Alertmanager for alert routing.

Monitor:

- Application latency.
- Request rate.
- Error ratio.
- CPU and memory.
- Pod restarts.
- Node health.
- Deployment status.
- Database and external dependency health.

Define SLOs for critical services and alert on excessive error-budget burn.

## 6. Failure Modes

### Pod Failure

Kubernetes replaces failed Pods through their workload controllers.

### Node Failure

Pods are rescheduled onto healthy nodes when capacity is available.

### AZ Failure

Workloads in surviving AZs continue serving traffic if sufficient
capacity and healthy dependencies remain.

### Bad Deployment

ArgoCD can reconcile the cluster to the desired Git state.
A rollback can be performed by reverting to a previously approved
configuration and image digest.

### ArgoCD Failure

Existing workloads normally continue running, but GitOps
reconciliation is delayed until ArgoCD recovers.

### NetworkPolicy Error

Incorrect rules can block required service communication.
Validate policies in a test environment and ensure the CNI enforces them.

## 7. Cost Awareness

Main cost drivers:

- EKS worker nodes.
- NAT Gateway traffic.
- Load balancers.
- Persistent volumes.
- Container registry storage.
- Metrics and logs ingestion.
- Cross-AZ data transfer.

Cost controls:

- Right-size node capacity.
- Use HPA and node autoscaling.
- Use Spot capacity for interruption-tolerant workloads.
- Use VPC Endpoints where suitable.
- Apply log retention.
- Reduce metric cardinality.
- Remove unused resources.

## 8. Trade-Offs

### EKS vs ECS

EKS provides Kubernetes flexibility and ecosystem support,
but requires more operational knowledge.

ECS provides a simpler AWS-native orchestration experience.

### ArgoCD vs Push-Based CI/CD

ArgoCD provides continuous reconciliation and Git-based
desired-state management.

Push-based deployment can be simpler but requires careful
management of deployment permissions and configuration drift.

### Shared Cluster vs Separate Clusters

A shared cluster improves resource utilization but requires
strong tenant isolation.

Separate clusters provide stronger administrative boundaries
but increase infrastructure and operational costs.

### Strict Security vs Developer Velocity

Security controls can slow deployment when poorly implemented.

Automated policies, reusable templates and self-service workflows
help maintain both security and developer productivity.

## 60-Second Executive Pitch

"This project focuses on creating a scalable Kubernetes platform
with GitOps-based deployment and centralized operations.

Terraform provisions the underlying AWS infrastructure and
Amazon EKS cluster.

Developers commit application code to GitHub, where GitHub Actions
runs tests, builds images and performs security scanning.

The approved images are stored in a container registry.
ArgoCD watches the GitOps repository and reconciles the desired
Kubernetes state with the running cluster.

For security, the platform uses RBAC, NetworkPolicies,
image scanning and admission policies through Kyverno.
Cosign provides image signing and signature verification.

For observability, Prometheus collects metrics, Grafana
provides dashboards, Loki handles logs and OpenTelemetry
supports distributed tracing.

The main objective is to standardize deployments, strengthen
security, improve visibility and reduce manual operational work."

## Three Tough Follow-Up Questions

### Q1. Why choose ArgoCD instead of GitHub Actions pushing directly to EKS?

ArgoCD continuously reconciles the desired state stored in Git,
which improves drift detection and separates deployment credentials
from the build pipeline. Push-based deployment can be simpler,
but it needs careful permission and state management.

### Q2. What happens if Terraform state locking occurs during a pipeline?

The pipeline should stop and report that the state operation
cannot proceed. I would inspect the active operation and lock owner,
avoid force-unlocking an active operation, and only recover a stale
lock after confirming that no operation is running.

### Q3. How does Kyverno verify signed images?

Kyverno uses configured verification policies and trusted public
keys or supported keyless verification identities to check image
signatures at admission. Images that fail the required policy
are rejected according to the policy enforcement configuration.

---

# Final Project Defense Reminder

Do not memorize tool names alone.

Explain:

1. The problem.
2. The architecture.
3. What you implemented.
4. Why you selected the technologies.
5. How security was handled.
6. How you monitored the platform.
7. What failures you considered.
8. What you would improve.

Only claim implementation details that you can demonstrate
or explain accurately.
