# Day 79 — Enterprise CI/CD and GitOps Architecture

## 1. Problem Statement

Design a secure CI/CD pipeline for 30 microservices deployed to Amazon EKS.

The pipeline must:

- Prevent vulnerable code and images from reaching production.
- Authenticate securely without long-lived AWS access keys.
- Deploy through GitOps using ArgoCD.
- Promote releases from development to staging and production.
- Support fast, reliable rollback of bad releases.
- Maintain traceability of every deployed artifact.

This is an architecture exercise. No AWS infrastructure is created by this document.

## 2. High-Level Architecture

Developer
   |
   v
GitHub Pull Request
   |
   v
CI Pipeline
   |
   +--> Lint and formatting
   |
   +--> Unit and integration tests
   |
   +--> Gitleaks secret scanning
   |
   +--> SonarQube SAST and quality gate
   |
   v
Build Container Image
   |
   +--> Tag image with Git commit SHA
   |
   +--> Trivy vulnerability scan
   |
   +--> Generate SBOM
   |
   +--> Sign image using Cosign
   |
   v
Push Verified Image to Amazon ECR
   |
   | GitHub Actions OIDC authentication
   v
Update GitOps Repository
   |
   +--> Development overlay
   |
   v
ArgoCD Reconciles Amazon EKS
   |
   +--> Kyverno verifies image signature
   |
   v
Development Environment
   |
   v
Promotion Pull Request
   |
   v
Staging Environment
   |
   v
Production Approval
   |
   v
Production Environment
   |
   v
Prometheus SLO Monitoring

## 3. CI Pipeline Stages

### Stage 1 — Source Control and Pull Request

Developers push changes to feature branches and open pull requests.

Controls:

- Require pull request reviews.
- Protect the main branch.
- Require successful CI checks.
- Prevent direct unreviewed production changes.
- Require CODEOWNERS approval for sensitive files.

### Stage 2 — Linting and Testing

Run:

- Formatting and lint checks.
- Unit tests.
- Integration tests where applicable.
- Dependency and build checks.

A failed required test blocks the pipeline.

### Stage 3 — Secret Scanning with Gitleaks

Gitleaks searches source code and repository history for exposed credentials.

Examples:

- AWS access keys.
- API tokens.
- Database passwords.
- Private keys.

If a secret is discovered:

1. Fail the CI check.
2. Revoke or rotate the exposed credential immediately.
3. Audit access logs for misuse.
4. Remove the secret from the repository and history where appropriate.
5. Add pre-commit secret scanning to reduce recurrence.

Deleting a leaked secret from Git does not make the credential safe again.

### Stage 4 — SAST and Quality Gate with SonarQube

SonarQube analyses source code for:

- Security vulnerabilities.
- Security hotspots requiring review.
- Code smells.
- Bugs.
- Maintainability problems.

Configure a quality gate. Fail the pipeline if the agreed gate is not met.

### Stage 5 — Build Container Image

Build the application image only after the required source checks pass.

Tag it using the Git commit SHA.

Example:

myapp:8f31a2c...

The actual tag should use the complete commit SHA.

Do not use latest for production releases.

### Stage 6 — Trivy Vulnerability Scanning

Scan the container image and dependencies for known vulnerabilities.

Example:

trivy image --exit-code 1 --severity CRITICAL,HIGH myapp:COMMIT_SHA

The CI gate fails when configured severity thresholds are found.

If a critical CVE is detected:

1. Stop the pipeline.
2. Identify the affected base image or dependency.
3. Upgrade or patch it.
4. Rebuild and scan again.
5. If no fix exists, require a documented, time-bound exception and compensating controls.

### Stage 7 — SBOM Generation

Generate a Software Bill of Materials.

The SBOM records the components and dependencies included in the image.

Use it for:

- Vulnerability investigations.
- Software supply-chain visibility.
- Compliance and audit evidence.
- Identifying affected services when a dependency vulnerability is disclosed.

### Stage 8 — Image Signing with Cosign

Sign the container image using Cosign.

The signature provides evidence of the image's origin and integrity.

Sign by immutable image digest and verify the signature before deployment.

### Stage 9 — Push to Amazon ECR

Push the verified image to Amazon ECR.

GitHub Actions authenticates to AWS using OIDC federation and an IAM role.

Avoid permanent AWS access keys in GitHub secrets.

## 4. GitHub Actions OIDC Authentication

OIDC means OpenID Connect.

Instead of storing long-lived AWS access keys in GitHub Actions, GitHub issues a short-lived identity token for the workflow.

Flow:

1. A GitHub Actions workflow requests an OIDC token.
2. GitHub identifies the repository, branch, workflow and other token claims.
3. AWS IAM validates the token through the configured OIDC identity provider and role trust policy.
4. IAM checks whether the token claims satisfy the role's trust conditions.
5. The workflow receives temporary AWS credentials through role assumption.
6. The workflow uses those credentials for permitted ECR operations.
7. The temporary credentials expire.

Security benefits:

- No permanent AWS access key in GitHub secrets.
- Short-lived credentials.
- IAM role permissions can be restricted.
- Trust policy can restrict access to a particular repository and branch or environment.
- Credential exposure risk is reduced.

OIDC does not automatically make a workflow secure. The IAM trust policy, role permissions and workflow permissions must still be restricted.

## 5. GitOps Architecture with ArgoCD

Keep application source code and deployment configuration in separate repositories.

### Application repository

Contains:

- Application source code.
- Dockerfile.
- Unit and integration tests.
- CI workflow.
- Application documentation.

### GitOps repository

Contains:

- Kubernetes manifests.
- Helm values or Kustomize overlays.
- Environment-specific image tags.
- Deployment configuration for dev, staging and production.

ArgoCD continuously watches the GitOps repository.

When a reviewed configuration change is merged:

1. ArgoCD detects the desired-state change.
2. ArgoCD compares desired state with the live EKS cluster.
3. ArgoCD applies the approved changes.
4. It monitors synchronization and health.
5. It reports whether the application is healthy.

Configure selfHeal where appropriate so manual live-cluster changes are reconciled back to the Git-declared state.

Production namespaces should restrict direct human write access through Kubernetes RBAC.

## 6. Environment Promotion

### Development

- New image is first deployed to dev.
- Run smoke and integration tests.
- Verify logs, application health and basic functionality.

### Staging

- Create a promotion pull request.
- Update the staging image tag to the already tested image digest.
- Require appropriate review and automated checks.
- Run end-to-end, performance and security validation.

### Production

- Create a production promotion pull request.
- Require production approval.
- Promote the same verified artifact rather than rebuilding it.
- Monitor service-level objectives after rollout.

This provides traceability and reduces differences between the tested and production artifacts.

## 7. Kubernetes Supply-Chain Enforcement with Kyverno

Configure Kyverno policies to verify image signatures before allowing workloads to run.

Expected controls:

- Only approved registries are allowed.
- Required image signatures must be valid.
- Images must meet the organisation's provenance requirements.
- Unsigned or untrusted images are rejected.

The CI pipeline signs images; the cluster admission policy verifies those signatures.

## 8. Monitoring with Prometheus

Monitor production service-level objectives and operational signals.

Examples:

- HTTP 5xx error rate.
- Request success rate.
- p95 and p99 latency.
- Pod restarts.
- Pod availability.
- CPU and memory saturation.

If a release causes an unacceptable SLO regression, stop the rollout and initiate rollback.

## 9. Rollback Strategy — Under Two Minutes

The GitOps repository is the source of truth.

### Preferred GitOps rollback

1. Identify the last known-good image digest or GitOps commit.
2. Revert the bad GitOps change using a new Git revert commit.
3. Merge through the emergency rollback procedure.
4. ArgoCD detects the updated desired state.
5. ArgoCD reconciles EKS to the previous image.
6. Verify readiness, application health and SLO recovery.

Keep the last known-good image available in ECR and retain the relevant Git history.

A practical rollback target is under two minutes, but it must be measured and tested. Actual time depends on review/approval policy, ArgoCD reconciliation, Pod startup, readiness checks and image availability.

### Other rollback options

**Blue/Green:**

Switch Service traffic from the bad version to the known-good version. This can be fast if both environments are ready.

**Canary with Argo Rollouts:**

Abort the rollout when analysis metrics fail and return traffic to the stable ReplicaSet.

Prometheus can provide metrics for automated analysis.

### Avoid GitOps drift

Do not make an unrecorded permanent production change with kubectl.

A rollback should be reflected in Git so that ArgoCD does not later restore the unwanted configuration.

## 10. Why `:latest` Is an Anti-Pattern

The latest tag is mutable.

The same tag can point to different image contents at different times.

Problems:

- It is difficult to know which image is running.
- Deployments may not be reproducible.
- Nodes may use cached images.
- Rollbacks become ambiguous.
- Audit and incident investigations become harder.

Use immutable Git SHA tags and record image digests.

Example:

myapp:8f31a2c...

For stronger identity, deploy using:

myapp@sha256:IMAGE_DIGEST

## 11. Supply-Chain Security and Third-Party GitHub Actions

A compromised third-party Action could potentially access workflow secrets or modify build artifacts.

Controls:

- Pin Actions to verified immutable full commit SHAs.
- Prefer trusted and maintained Actions.
- Review Action source and release changes.
- Give workflows only required permissions.
- Avoid exposing secrets to untrusted pull-request code.
- Separate untrusted PR validation from privileged release jobs.
- Use GitHub environments and required reviewers for production.
- Restrict OIDC trust conditions.
- Avoid `pull_request_target` for workflows that execute untrusted PR code.
- Use dependency review and organisation-level Action allowlists where appropriate.

## 12. Conclusion

The proposed architecture uses automated CI security gates, immutable image identity, SBOM generation, Cosign signing, OIDC authentication, ECR, GitOps, ArgoCD, Kyverno and Prometheus.

It separates application building from environment deployment, promotes the same verified artifact across environments, and uses Git-based rollback to maintain consistency between desired and live state.
