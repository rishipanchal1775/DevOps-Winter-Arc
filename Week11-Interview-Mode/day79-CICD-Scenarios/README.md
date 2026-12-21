# DevOps Winter Arc — Day 79
# CI/CD, GitOps & DevSecOps Pipeline Scenarios

**Assignment:** Secure Delivery Architecture, Rollbacks & Supply-Chain Defense  
**Focus:** GitHub Actions, CI/CD, GitOps, DevSecOps, Amazon EKS, OIDC, ArgoCD, Trivy, Gitleaks, SonarQube, SBOM, Cosign, Kyverno and Prometheus.

---

## 1. Introduction

Day 79 focuses on designing and defending secure production CI/CD and GitOps pipelines in technical interviews.

The main objectives are:

1. Audit an insecure GitHub Actions workflow.
2. Identify security and reliability flaws.
3. Create a hardened CI/CD workflow.
4. Design an end-to-end DevSecOps pipeline for 30 microservices deploying to Amazon EKS.
5. Understand pull-based GitOps using ArgoCD.
6. Explain secure authentication using GitHub Actions OIDC.
7. Understand container vulnerability scanning, SBOM generation and image signing.
8. Design automated deployment rollback strategies.
9. Practise real-world CI/CD and GitOps interview scenarios.
10. Explain the architecture confidently in under three minutes.

**Important:** This assignment is offline and architecture-focused. No AWS resources or cloud deployment are required. No cloud charges should be incurred.

---

# 2. Project Directory Structure

Create the working directory:

```bash
cd ~/DevOps-Winter-Arc/Week10

mkdir -p day79-cicd-scenarios

cd day79-cicd-scenarios

touch README.md
touch hardened-pipeline.yml
touch pipeline-design.md

mkdir -p evidence
```

Expected structure:

```text
day79-cicd-scenarios/
│
├── README.md
│
├── hardened-pipeline.yml
│
├── pipeline-design.md
│
└── evidence/
    ├── workflow-validation.png
    └── architecture-notes.png
```

The evidence folder is optional for this offline exercise. Store only safe screenshots and notes there.

---

# 3. Core Concepts: CI, CD and DevSecOps

## 3.1 What is CI?

CI stands for Continuous Integration.

It is a development practice in which developers regularly push code changes to a shared repository.

Automated checks run to verify the changes.

Typical CI activities:

- Source-code linting.
- Code formatting.
- Unit testing.
- Integration testing.
- Secret scanning.
- Static application security testing.
- Dependency checks.
- Container image building.

The objective is to detect problems early.

## 3.2 What is CD?

CD can refer to Continuous Delivery or Continuous Deployment.

**Continuous Delivery:**

The application is automatically built, tested and prepared for deployment. Production release may require approval.

**Continuous Deployment:**

Every change that passes all required checks can automatically reach production.

## 3.3 What is DevSecOps?

DevSecOps integrates security into the entire development and deployment lifecycle.

Instead of checking security only after development, automated security controls are introduced at different pipeline stages.

Examples:

| Stage | Security tool or control |
|---|---|
| Source code | Gitleaks |
| Code analysis | SonarQube |
| Dependencies and images | Trivy |
| Software inventory | SBOM |
| Artifact signing | Cosign |
| Deployment authentication | OIDC |
| Kubernetes admission | Kyverno |
| Continuous delivery | ArgoCD |
| Runtime monitoring | Prometheus |

The principle is:

**Automate every gate. Sign every artifact. Roll back with confidence.**

---

# 4. Core DevSecOps Pipeline Flow

The Day 79 assignment describes this pipeline:

```text
Developer
   |
   v
GitHub Pull Request
   |
   v
CI Pipeline
   |
   +---- Lint and Formatting
   |
   +---- Unit Tests
   |
   +---- Gitleaks Secret Scan
   |
   +---- SonarQube SAST
   |
   v
Build Container Image
   |
   v
Tag with Git Commit SHA
   |
   v
Trivy Vulnerability Scan
   |
   v
Generate SBOM
   |
   v
Cosign Image Signature
   |
   v
Push Image to Amazon ECR
   |
   | GitHub Actions OIDC
   v
Update GitOps Repository
   |
   v
ArgoCD Syncs Amazon EKS
   |
   v
Kyverno Verifies Image Signature
   |
   v
Development Environment
   |
   v
Staging Promotion PR
   |
   v
Production Approval
   |
   v
Production Deployment
   |
   v
Prometheus SLO Monitoring
```

## Explanation

1. A developer creates a pull request.
2. GitHub Actions starts the CI pipeline.
3. Linting and unit tests validate the source code.
4. Gitleaks detects exposed credentials.
5. SonarQube analyses source code for vulnerabilities and quality issues.
6. A container image is built.
7. The image receives an immutable Git commit SHA tag.
8. Trivy scans the image and dependencies.
9. An SBOM is generated.
10. Cosign signs the image.
11. GitHub Actions authenticates to AWS using OIDC.
12. The image is pushed to Amazon ECR.
13. The GitOps repository is updated.
14. ArgoCD reconciles the desired configuration into EKS.
15. Kyverno verifies the required image signature.
16. The release is promoted through staging and production.
17. Prometheus monitors application health and SLOs.

---

# 5. Scenario Drill 1 — Audit and Harden an Insecure CI Workflow

## 5.1 Assignment Objective

Inspect the flawed GitHub Actions workflow, identify at least five security or reliability flaws, and create a hardened workflow in:

```text
hardened-pipeline.yml
```

## 5.2 Original Insecure Workflow

```yaml
name: Deploy Prod

on: [push]

jobs:
  deploy:
    runs-on: ubuntu-latest

    steps:
      - uses: actions/checkout@main

      - run: docker build -t myapp:latest .

      - run: docker login -u admin -p ${{ secrets.DOCKER_PASS }}

      - run: docker push myapp:latest

      - run: kubectl apply -f k8s/ --kubeconfig=${{ secrets.PROD_KUBECONFIG }}
```

## 5.3 Identify the Five Security Flaws

### Flaw 1 — Workflow triggers on every push

Original:

```yaml
on: [push]
```

Problem:

The workflow can run on every branch push.

A feature branch or unreviewed change could trigger an unintended deployment.

Solution:

Restrict the workflow to protected branches and use pull-request checks.

Example:

```yaml
on:
  pull_request:
    branches:
      - main

  push:
    branches:
      - main
```

Production deployment should also use protected environments and approval gates.

### Flaw 2 — Missing least-privilege permissions

Problem:

The workflow does not explicitly restrict GitHub token permissions.

A workflow may receive broader access than necessary.

Solution:

```yaml
permissions:
  contents: read
```

Grant additional permissions only to jobs that require them.

For AWS OIDC authentication:

```yaml
permissions:
  contents: read
  id-token: write
```

### Flaw 3 — Unpinned GitHub Action

Original:

```yaml
uses: actions/checkout@main
```

Problem:

The `main` branch is mutable. Its contents can change.

A compromised or malicious update could affect the workflow.

Solution:

Pin the Action to a verified immutable full commit SHA.

```yaml
uses: actions/checkout@VERIFIED_FULL_COMMIT_SHA
```

Do not leave this placeholder in an executable workflow.

### Flaw 4 — Mutable latest image tag

Original:

```bash
docker build -t myapp:latest .
```

Problem:

The latest tag is mutable and may refer to different image contents over time.

This creates problems with:

- Deployment traceability.
- Reproducibility.
- Rollbacks.
- Incident investigations.

Solution:

Use a Git commit SHA.

```yaml
env:
  IMAGE_TAG: ${{ github.sha }}
```

Example image:

```text
myapp:8f31a2c...
```

For stronger identity, deploy using an immutable image digest:

```text
myapp@sha256:IMAGE_DIGEST
```

### Flaw 5 — No security scanning and direct Kubernetes deployment

Original:

```bash
kubectl apply -f k8s/ --kubeconfig=${{ secrets.PROD_KUBECONFIG }}
```

Problems:

- No secret scanning.
- No source-code security quality gate.
- No image vulnerability scanning.
- No SBOM generation.
- No image signature verification.
- CI has direct access to the production cluster through a static kubeconfig secret.

Solution:

Introduce Gitleaks, SonarQube, Trivy, SBOM and Cosign.

Use OIDC for AWS authentication.

Update the GitOps repository and let ArgoCD deploy the approved configuration.

---

# 6. Hardened GitHub Actions Workflow

File:

```text
hardened-pipeline.yml
```

The following is an assignment architecture template.

It includes clearly identified placeholders for verified Action SHAs, application-specific commands, repository details and external service configuration.

```yaml
name: Secure CI Pipeline

on:
  pull_request:
    branches:
      - main

  push:
    branches:
      - main

permissions:
  contents: read

env:
  AWS_REGION: us-east-1
  ECR_REPOSITORY: myapp
  IMAGE_TAG: ${{ github.sha }}

jobs:

  security-and-test:

    name: Test and Scan Source Code

    runs-on: ubuntu-latest

    steps:

      - name: Checkout Source
        uses: actions/checkout@REPLACE_WITH_VERIFIED_FULL_COMMIT_SHA

      - name: Set Up Runtime
        run: |
          echo "Install the application's required runtime here"

      - name: Lint Source Code
        run: |
          echo "Replace with the project lint command"

      - name: Run Unit Tests
        run: |
          echo "Replace with the project test command"

      - name: Scan Repository for Secrets
        uses: gitleaks/gitleaks-action@REPLACE_WITH_VERIFIED_FULL_COMMIT_SHA
        env:
          GITHUB_TOKEN: ${{ secrets.GITHUB_TOKEN }}

      - name: Run SonarQube Analysis
        run: |
          echo "Configure SonarScanner and quality gate here"

  build-scan-sign-push:

    name: Build and Publish Verified Image

    needs: security-and-test

    if: github.event_name == 'push' && github.ref == 'refs/heads/main'

    runs-on: ubuntu-latest

    permissions:
      contents: read
      id-token: write

    steps:

      - name: Checkout Source
        uses: actions/checkout@REPLACE_WITH_VERIFIED_FULL_COMMIT_SHA

      - name: Configure AWS Credentials Using OIDC
        uses: aws-actions/configure-aws-credentials@REPLACE_WITH_VERIFIED_FULL_COMMIT_SHA

        with:
          role-to-assume: ${{ vars.AWS_ROLE_ARN }}
          aws-region: ${{ env.AWS_REGION }}

      - name: Login to Amazon ECR
        id: ecr

        uses: aws-actions/amazon-ecr-login@REPLACE_WITH_VERIFIED_FULL_COMMIT_SHA

      - name: Set Up Docker Buildx
        uses: docker/setup-buildx-action@REPLACE_WITH_VERIFIED_FULL_COMMIT_SHA

      - name: Build Image
        run: |
          docker build \
            -t "${{ steps.ecr.outputs.registry }}/${{ env.ECR_REPOSITORY }}:${{ env.IMAGE_TAG }}" \
            .

      - name: Scan Image With Trivy
        uses: aquasecurity/trivy-action@REPLACE_WITH_VERIFIED_FULL_COMMIT_SHA

        with:
          image-ref: ${{ steps.ecr.outputs.registry }}/${{ env.ECR_REPOSITORY }}:${{ env.IMAGE_TAG }}
          format: table
          exit-code: "1"
          severity: CRITICAL,HIGH

      - name: Generate SBOM
        uses: anchore/sbom-action@REPLACE_WITH_VERIFIED_FULL_COMMIT_SHA

        with:
          image: ${{ steps.ecr.outputs.registry }}/${{ env.ECR_REPOSITORY }}:${{ env.IMAGE_TAG }}
          format: spdx-json
          output-file: sbom.spdx.json

      - name: Push Image to ECR
        run: |
          docker push \
            "${{ steps.ecr.outputs.registry }}/${{ env.ECR_REPOSITORY }}:${{ env.IMAGE_TAG }}"

      - name: Sign Image With Cosign
        run: |
          echo "Configure Cosign keyless signing using GitHub OIDC"
          echo "Sign the pushed image by digest"

      - name: Upload SBOM
        uses: actions/upload-artifact@REPLACE_WITH_VERIFIED_FULL_COMMIT_SHA

        with:
          name: image-sbom
          path: sbom.spdx.json

  update-gitops:

    name: Propose GitOps Image Update

    needs: build-scan-sign-push

    runs-on: ubuntu-latest

    permissions:
      contents: read

    steps:

      - name: Checkout GitOps Repository
        uses: actions/checkout@REPLACE_WITH_VERIFIED_FULL_COMMIT_SHA

        with:
          repository: YOUR_ORGANIZATION/YOUR_GITOPS_REPOSITORY
          ref: main
          token: ${{ secrets.GITOPS_REPOSITORY_TOKEN }}
          path: gitops

      - name: Update Development Image Tag
        working-directory: gitops

        run: |
          echo "Update dev image tag to ${IMAGE_TAG}"
          echo "Use yq or deployment tooling to update the manifest"

      - name: Create GitOps Pull Request
        run: |
          echo "Create a pull request for the GitOps change"
```

## 6.1 Important Implementation Notes

This workflow demonstrates the intended security architecture. It is not a fully executable production workflow until all placeholders are replaced and external services are configured.

Required configuration:

- Verified immutable full commit SHAs for all GitHub Actions.
- Actual runtime, lint and unit-test commands.
- SonarQube scanner configuration and quality-gate enforcement.
- AWS IAM OIDC provider and role trust policy.
- Restricted ECR permissions.
- Real ECR repository and AWS region.
- Trivy scanning configuration.
- SBOM generation.
- Cosign signing configuration.
- GitOps repository details.
- A narrowly scoped GitHub App or equivalent GitOps write credential.
- GitOps PR creation automation.

Production image signing should use the image digest rather than only a mutable tag.

Do not expose privileged secrets to untrusted pull-request code.

---

# 7. Validate the Workflow

## 7.1 Check project directory

```bash
cd ~/DevOps-Winter-Arc/Week10/day79-cicd-scenarios

pwd

ls -la
```

## 7.2 Validate YAML syntax

If PyYAML is installed:

```bash
python3 - <<'PY'
import yaml

with open("hardened-pipeline.yml", encoding="utf-8") as f:
    workflow = yaml.safe_load(f)

print("YAML syntax is valid")
print("Workflow name:", workflow.get("name"))
print("Jobs:", list(workflow.get("jobs", {}).keys()))
PY
```

If PyYAML is missing:

```bash
python3 -m pip install --user PyYAML
```

Run the validation again.

Expected output:

```text
YAML syntax is valid
Workflow name: Secure CI Pipeline
Jobs: ['security-and-test', 'build-scan-sign-push', 'update-gitops']
```

This confirms YAML parsing only. It does not confirm that GitHub Actions, AWS, ECR or the external scanning tools will execute successfully.

## 7.3 Check for remaining placeholders

```bash
grep -n "REPLACE_WITH\|YOUR_ORGANIZATION\|echo \"" hardened-pipeline.yml
```

Review every result.

The command intentionally identifies unfinished implementation details.

## 7.4 Inspect the pipeline

```bash
cat hardened-pipeline.yml
```

---

# 8. Scenario Drill 2 — Enterprise CI/CD + GitOps Architecture

## 8.1 Assignment Prompt

Design a secure CI/CD pipeline for 30 microservices deploying to Amazon EKS.

Explain:

- How vulnerable code is prevented from shipping.
- How deployment is promoted from development to staging to production.
- How a bad release can be rolled back in under two minutes.

Create:

```text
pipeline-design.md
```

## 8.2 Enterprise Architecture

```text
                 GitHub Organization
                         |
        +----------------+----------------+
        |                |                |
     Service 1        Service 2        Service 30
        |                |                |
        +----------------+----------------+
                         |
                  Reusable CI Pipeline
                         |
                 Automated Security Gates
                         |
                  Container Build
                         |
                  Amazon ECR
                         |
                    GitOps Repo
                         |
                      ArgoCD
                         |
                   Amazon EKS
                         |
        +----------------+----------------+
        |                |                |
       DEV             STAGING           PROD
        |                |                |
        +----------------+----------------+
                         |
                 Prometheus Monitoring
```

## 8.3 Application Repository vs GitOps Repository

### Application Repository

Contains:

- Application source code.
- Dockerfile.
- Tests.
- CI workflow.
- Application dependencies.
- Documentation.

### GitOps Repository

Contains:

- Kubernetes manifests.
- Helm charts or values.
- Kustomize overlays.
- Image tags or digests.
- Environment-specific configuration.

Keeping these repositories separate allows application build and environment deployment to follow different controls.

## 8.4 Security Gates

### Gitleaks

Scans for exposed:

- Passwords.
- API keys.
- Tokens.
- Private keys.

If a secret is discovered:

1. Fail the pipeline.
2. Revoke or rotate the exposed credential.
3. Audit access logs.
4. Remove the secret from source and history where appropriate.
5. Add pre-commit hooks.

Deleting a secret from Git does not invalidate the leaked credential.

### SonarQube

Performs source-code analysis.

Checks:

- Security vulnerabilities.
- Security hotspots.
- Bugs.
- Code smells.
- Maintainability.

The quality gate should block a release when required thresholds are not met.

### Trivy

Scans:

- Container images.
- OS packages.
- Application dependencies.
- Known vulnerabilities.

Example:

```bash
trivy image \
  --exit-code 1 \
  --severity CRITICAL,HIGH \
  myapp:COMMIT_SHA
```

If the configured vulnerability threshold is exceeded, the CI gate fails.

### SBOM

SBOM stands for Software Bill of Materials.

It records the components and dependencies included in the software artifact.

Benefits:

- Supply-chain transparency.
- Vulnerability investigation.
- Compliance.
- Dependency tracking.

### Cosign

Cosign signs container images and other artifacts.

The signature helps verify artifact integrity and origin.

The cluster can verify the signature before permitting the image to run.

### Amazon ECR

Amazon Elastic Container Registry stores container images.

GitHub Actions uses OIDC federation to authenticate to AWS and push authorised images.

---

# 9. GitHub Actions OIDC Authentication

## 9.1 What is OIDC?

OIDC stands for OpenID Connect.

It allows GitHub Actions to obtain temporary AWS credentials without storing permanent AWS access keys in GitHub secrets.

## 9.2 Traditional Authentication

```text
GitHub Actions
      |
      v
Long-lived AWS Access Key
      |
      v
AWS Account
```

Problem:

If the access key leaks, an attacker may use it until it is revoked or expires.

## 9.3 OIDC Authentication

```text
GitHub Actions
      |
      v
GitHub OIDC Token
      |
      v
AWS IAM OIDC Provider
      |
      v
IAM Role Trust Policy
      |
      v
Temporary AWS Credentials
      |
      v
Amazon ECR
```

## 9.4 How It Works

1. GitHub Actions requests an OIDC token.
2. GitHub provides a signed identity token.
3. The token contains claims identifying the repository and workflow context.
4. AWS IAM validates the token through the configured identity provider.
5. AWS evaluates the IAM role trust policy.
6. If the claims are authorised, AWS issues temporary role credentials.
7. GitHub Actions uses these credentials for permitted AWS operations.
8. Temporary credentials expire.

## 9.5 Benefits

- Avoids long-lived AWS access keys.
- Uses short-lived credentials.
- Allows least-privilege IAM roles.
- Supports repository and branch restrictions.
- Reduces credential-management overhead.

OIDC does not replace IAM permissions. The trust policy and role permissions must still be configured correctly.

---

# 10. GitOps with ArgoCD

## 10.1 What is GitOps?

GitOps is a deployment approach in which Git stores the desired state of infrastructure and applications.

The cluster is continuously reconciled against that desired state.

## 10.2 What is ArgoCD?

ArgoCD is a Kubernetes GitOps continuous-delivery tool.

It monitors the GitOps repository and synchronises approved configuration changes into Kubernetes.

## 10.3 How ArgoCD Works

1. Deployment configuration is stored in Git.
2. ArgoCD monitors the repository.
3. It compares the Git desired state with the live Kubernetes state.
4. It detects differences.
5. It applies approved changes.
6. It monitors application health and synchronisation status.

## 10.4 What is Drift Detection?

Drift means the live Kubernetes configuration differs from the desired configuration stored in Git.

Example:

Git says:

```yaml
replicas: 3
```

An engineer manually changes the deployment:

```bash
kubectl scale deployment myapp --replicas=1
```

Now the cluster and Git are different.

ArgoCD detects the drift.

With self-healing enabled, ArgoCD reconciles the cluster to the Git-declared desired state.

## 10.5 Why Pull-Based GitOps Is More Secure

Push-based CI/CD:

- CI connects directly to Kubernetes.
- CI needs cluster credentials.
- CI can have direct deployment permissions.

Pull-based GitOps:

- ArgoCD pulls desired configuration.
- CI does not need production kubeconfig.
- Git provides an auditable change history.
- ArgoCD detects drift.
- Production access can be restricted using RBAC.

---

# 11. Environment Promotion

## 11.1 Development

- Deploy a new image.
- Run smoke tests.
- Run integration tests.
- Check application health.

## 11.2 Staging

- Create a promotion pull request.
- Update the staging image digest.
- Require approval.
- Run end-to-end and performance testing.
- Verify monitoring and logs.

## 11.3 Production

- Create a production promotion pull request.
- Require production approval.
- Promote the same verified artifact.
- Monitor service-level objectives.
- Roll back if the release is unhealthy.

The same tested image should be promoted between environments rather than rebuilt separately for production.

---

# 12. Kubernetes Image Verification with Kyverno

Kyverno is a Kubernetes policy engine.

It can enforce policies such as:

- Approved image registries.
- Required image signatures.
- Trusted image provenance.
- Restrictions on unsigned images.

Expected supply-chain flow:

```text
CI builds image
      |
      v
Trivy scans image
      |
      v
SBOM generated
      |
      v
Cosign signs image
      |
      v
Image pushed to ECR
      |
      v
ArgoCD deploys image
      |
      v
Kyverno verifies signature
      |
      v
Trusted image allowed
```

If the signature is missing or invalid, the configured admission policy can reject the workload.

---

# 13. Prometheus and SLO Monitoring

Prometheus collects application and infrastructure metrics.

Examples:

- HTTP 5xx error rate.
- Request success rate.
- p95 latency.
- p99 latency.
- Pod restarts.
- Application availability.
- CPU saturation.
- Memory saturation.

These metrics help determine whether a deployment is healthy.

If a rollout causes a significant SLO regression, the release should be stopped or rolled back.

---

# 14. Rollback Strategy — Under Two Minutes

A rollback is the process of restoring a previously healthy application version after a bad release.

## 14.1 GitOps Rollback

Suppose the GitOps repository contains:

```yaml
image: myapp:version-1
```

A new release changes it to:

```yaml
image: myapp:version-2
```

Version 2 causes production errors.

Rollback:

1. Identify the last known-good image digest or GitOps commit.
2. Revert the bad GitOps change.
3. Merge through the emergency rollback process.
4. ArgoCD detects the new desired state.
5. ArgoCD reconciles the cluster.
6. Verify Pod readiness and application health.
7. Confirm that SLOs have recovered.

Git remains the source of truth.

## 14.2 Blue/Green Rollback

Blue/Green uses two application environments.

```text
             Traffic
                |
                v
            Kubernetes
                |
       +--------+--------+
       |                 |
     BLUE              GREEN
    Version 1          Version 2
       |                 |
     Stable             New
```

If Green is unhealthy, traffic can be switched back to Blue.

## 14.3 Canary Rollback

Canary releases expose the new version to a small portion of traffic.

Example:

```text
95% traffic -> Stable Version
 5% traffic -> Canary Version
```

If metrics show a failure:

- Stop the rollout.
- Abort the Canary.
- Return traffic to the stable version.

Argo Rollouts can automate progressive delivery and analysis.

## 14.4 Rollback Timing

The assignment asks for a rollback under two minutes.

This is a target, not a guaranteed property of GitOps.

Measure:

- Detection time.
- Approval or emergency-change time.
- Git revert time.
- ArgoCD reconciliation time.
- Pod startup and readiness time.
- Time until SLO recovery.

Practise the rollback and record the actual result.

## 14.5 Avoid GitOps Drift

Do not perform an unrecorded permanent production change using kubectl.

Make the rollback through Git so the desired state remains consistent.

---

# 15. Why `:latest` Is an Anti-Pattern

The latest tag is mutable.

It may point to different image contents at different times.

Problems:

1. Difficult to identify the deployed version.
2. Unreliable rollback.
3. Deployment reproducibility problems.
4. Cached images can complicate behaviour.
5. Audit and incident investigations become harder.

Use Git SHA tags:

```text
myapp:8f31a2c...
```

Or immutable digests:

```text
myapp@sha256:IMAGE_DIGEST
```

The full image digest provides stronger artifact identity than a mutable tag.

---

# 16. Blue/Green vs Canary

| Feature | Blue/Green | Canary |
|---|---|---|
| Deployment model | Two environments | Gradual exposure |
| Traffic movement | Switch traffic | Gradually increase traffic |
| Rollback | Switch back | Abort rollout |
| Monitoring | Verify new environment | Monitor each rollout stage |
| Resource requirement | May need both environments | Depends on rollout strategy |
| Main advantage | Fast traffic switching | Limits exposure of new release |

Blue/Green is useful when a fast environment switch is desired.

Canary is useful when gradual exposure and metric-based validation are required.

---

# 17. CI/CD Failure Scenarios

The following scenarios are from the Day 79 assignment.

## Scenario 1 — Bad Release Breaks Production

Problem:

A new release causes application failures after merge.

Response:

1. Stop further rollout.
2. Trigger immediate rollback.
3. Revert GitOps change or switch Blue/Green traffic.
4. Abort Canary if progressive delivery is in progress.
5. Verify service recovery.
6. Check Prometheus metrics.
7. Investigate root cause.
8. Document the incident.

## Scenario 2 — Secret Leaked in Pull Request

Problem:

A developer accidentally commits a password or API key.

Response:

1. Gitleaks blocks the PR.
2. Immediately revoke or rotate the credential.
3. Audit access logs.
4. Remove the secret from source and history where appropriate.
5. Add pre-commit hooks.
6. Improve developer security training.

Deleting the Git commit alone is insufficient.

## Scenario 3 — Trivy Finds a Critical CVE

Problem:

Trivy detects a critical vulnerability in the container base image.

Response:

1. Fail the CI security gate.
2. Identify the vulnerable package.
3. Upgrade the base image or patch the dependency.
4. Rebuild the image.
5. Run Trivy again.
6. Generate a new SBOM.
7. Sign and publish the corrected artifact.

If no upstream fix exists, use a documented, time-bound exception with compensating runtime controls.

## Scenario 4 — Engineer Manually Edits Production

Problem:

An engineer runs:

```bash
kubectl edit deployment myapp
```

Response:

1. ArgoCD detects the out-of-sync state.
2. With `selfHeal: true`, ArgoCD restores the Git-declared configuration.
3. Review the manual change.
4. Restrict unnecessary human write permissions in production namespaces.
5. Make approved changes through Git.

---

# 18. Important Interview Questions and Answers

## Q1. Why is pull-based GitOps more secure than push-based CI/CD?

**Answer:**

In push-based deployment, GitHub Actions directly connects to Kubernetes and needs cluster credentials.

In pull-based GitOps, ArgoCD monitors the GitOps repository and applies approved configuration changes.

This reduces the need for production cluster credentials in CI, improves auditability and allows drift detection.

## Q2. Explain every security gate between Git push and production.

**Answer:**

1. Branch protection.
2. Pull request review.
3. Lint and formatting.
4. Unit and integration tests.
5. Gitleaks secret scanning.
6. SonarQube SAST.
7. Container image build.
8. Git SHA tagging.
9. Trivy vulnerability scanning.
10. SBOM generation.
11. Cosign image signing.
12. OIDC authentication.
13. ECR image publishing.
14. GitOps pull request.
15. ArgoCD deployment.
16. Kyverno signature verification.
17. Prometheus monitoring.
18. Production approval.

## Q3. How does GitHub Actions OIDC authentication to AWS work?

**Answer:**

GitHub Actions requests an OIDC token. AWS IAM validates the token using its configured identity provider and evaluates the IAM role trust policy. If authorised, AWS issues temporary credentials. The workflow uses those credentials to perform permitted AWS operations.

## Q4. Why should you never use `:latest` in production?

**Answer:**

Because the latest tag is mutable. It can refer to different image versions at different times. This creates traceability and rollback problems. Git SHA tags and immutable image digests provide reliable artifact identity.

## Q5. How do you roll back a bad GitOps deployment without causing drift?

**Answer:**

Revert the bad GitOps change and restore the previous known-good image digest. ArgoCD detects the updated desired state and reconciles the cluster. Verify Pod readiness and production SLO recovery.

## Q6. Difference between SAST, SCA/container scanning and secret scanning?

**Answer:**

- SAST: SonarQube analyses source code for vulnerabilities and code-quality issues.
- SCA/container scanning: Trivy checks dependencies, packages and container images for known vulnerabilities.
- Secret scanning: Gitleaks detects exposed credentials, passwords and API keys.

## Q7. How do you prevent a compromised third-party GitHub Action from stealing CI secrets?

**Answer:**

Pin Actions to immutable full commit SHAs, review Action source code, use trusted Actions, minimise permissions, isolate untrusted pull-request workflows, limit secret exposure, protect production environments and restrict OIDC trust conditions.

Avoid executing untrusted pull-request code in privileged workflows.

---

# 19. Additional Important Interview Concepts

## 19.1 What is GitHub Actions?

GitHub Actions is GitHub's automation and CI/CD platform.

It uses workflow YAML files stored under:

```text
.github/workflows/
```

## 19.2 What is Amazon ECR?

Amazon Elastic Container Registry is a managed container image registry.

It stores and distributes Docker and OCI container images.

## 19.3 What is Amazon EKS?

Amazon Elastic Kubernetes Service is AWS's managed Kubernetes service.

It provides a managed Kubernetes control plane and integrates with AWS infrastructure.

## 19.4 What is Argo Rollouts?

Argo Rollouts extends Kubernetes deployment capabilities with progressive delivery strategies.

It supports:

- Blue/Green deployments.
- Canary deployments.
- Automated promotion.
- Rollback.
- Analysis using metrics providers.

## 19.5 What is Prometheus?

Prometheus is an open-source monitoring and metrics collection system.

It can collect time-series metrics and evaluate alerting rules.

## 19.6 What is Kyverno?

Kyverno is a Kubernetes policy engine used to validate, mutate, generate and verify resource configurations.

It can enforce image-signature and registry policies.

## 19.7 What is Cosign?

Cosign is a tool from the Sigstore ecosystem used to sign and verify software artifacts such as container images.

## 19.8 What is an immutable image?

An immutable image is identified by a specific digest representing its contents.

It cannot silently refer to different image contents in the way a mutable tag can.

---

# 20. Three-Minute Project Explanation

Practise the following answer aloud.

**Sample answer:**

I designed a secure CI/CD and GitOps architecture for deploying microservices to Amazon EKS.

The pipeline starts when a developer creates a pull request in GitHub. GitHub Actions performs linting, unit testing, Gitleaks secret scanning and SonarQube static analysis.

After the checks pass, the application is packaged into a Docker image tagged with its Git commit SHA. Trivy scans the image for vulnerabilities. The pipeline generates an SBOM and signs the image using Cosign.

GitHub Actions authenticates to AWS using OIDC federation, avoiding long-lived AWS access keys. The verified image is pushed to Amazon ECR.

Instead of directly deploying to Kubernetes using kubectl, the pipeline updates a separate GitOps repository. ArgoCD monitors this repository and reconciles the desired state into Amazon EKS.

Kyverno verifies the image signature before allowing the workload to run. The release is promoted from development to staging and then production through reviewed pull requests and approval gates.

Prometheus monitors production metrics such as error rate, latency and availability. If a deployment causes an SLO regression, we revert the GitOps change or abort the progressive rollout to restore the previous known-good version.

This architecture improves security, traceability, automation and rollback reliability.

---

# 21. 45-Minute Revision Schedule

| Time | Topic | Revision |
|---|---|---|
| 0–10 minutes | CI Pipeline | Lint, tests, Gitleaks, SonarQube and Trivy |
| 10–20 minutes | Authentication | OIDC, IAM roles, least privilege and pinned Actions |
| 20–30 minutes | GitOps | ArgoCD, application repo, GitOps repo and environment promotion |
| 30–40 minutes | Rollbacks | Git revert, Blue/Green, Canary and Prometheus |
| 40–45 minutes | Interview practice | Explain the architecture aloud |

---

# 22. Validation and Final Review

Run from the project directory:

```bash
cd ~/DevOps-Winter-Arc/Week10/day79-cicd-scenarios
```

Check the files:

```bash
ls -la
```

Validate workflow YAML:

```bash
python3 - <<'PY'
import yaml

with open("hardened-pipeline.yml", encoding="utf-8") as f:
    workflow = yaml.safe_load(f)

print("YAML syntax is valid")
print("Workflow name:", workflow.get("name"))
print("Jobs:", list(workflow.get("jobs", {}).keys()))
PY
```

Check that the architecture document exists:

```bash
test -s pipeline-design.md && \
echo "Pipeline design document exists and is not empty"
```

Inspect required sections:

```bash
grep -n "^## " pipeline-design.md
```

Find remaining placeholders:

```bash
grep -n "REPLACE_WITH\|YOUR_ORGANIZATION\|echo \"" hardened-pipeline.yml
```

Review the files:

```bash
cat hardened-pipeline.yml

cat pipeline-design.md
```

**Validation limitation:** YAML parsing checks syntax, not GitHub Actions runtime behaviour. Real execution requires replacing placeholders and configuring the necessary external services and credentials.

---

# 23. Final Submission Checklist

- [ ] Created `day79-cicd-scenarios/`.
- [ ] Created `hardened-pipeline.yml`.
- [ ] Identified all five security and reliability flaws.
- [ ] Restricted workflow triggers.
- [ ] Added explicit least-privilege permissions.
- [ ] Used immutable Action SHA placeholders.
- [ ] Replaced `latest` with Git SHA image identity.
- [ ] Added Gitleaks scanning.
- [ ] Added SonarQube analysis and quality-gate design.
- [ ] Added Trivy vulnerability scanning.
- [ ] Included SBOM generation.
- [ ] Included Cosign signing.
- [ ] Designed OIDC authentication to AWS.
- [ ] Replaced direct Kubernetes deployment with GitOps.
- [ ] Created `pipeline-design.md`.
- [ ] Explained the 30-microservice EKS architecture.
- [ ] Explained development, staging and production promotion.
- [ ] Explained GitOps rollback.
- [ ] Explained Blue/Green and Canary rollbacks.
- [ ] Explained why `:latest` is an anti-pattern.
- [ ] Prepared all seven interview answers.
- [ ] Practised the three-minute project explanation.
- [ ] Completed the 45-minute revision schedule.

---

# 24. Git Commit

After reviewing the deliverables:

```bash
git status
```

If you are in the parent repository:

```bash
git add day79-cicd-scenarios/

git commit -m "Complete Day 79 CI CD GitOps DevSecOps scenarios"
```

If you are already inside the Day79 directory:

```bash
git add .

git commit -m "Complete Day 79 CI CD GitOps DevSecOps scenarios"
```

Never commit real AWS credentials, Docker passwords, production kubeconfigs or other secrets.

---

# 25. Cleanup, Cost and Safety

This assignment is entirely offline and architecture-focused.

No AWS resources, EKS cluster or cloud services need to be created.

Therefore:

- No AWS infrastructure cleanup is required.
- No cloud charges should be incurred.
- Keep the assignment files for future interview preparation.
- Do not paste real credentials into workflow files.
- Do not commit production kubeconfigs.
- Do not store real passwords or AWS access keys in public repositories.

---

# 26. Day 79 Learning Summary

By completing Day 79, the important concepts learned are:

1. How to identify security flaws in GitHub Actions.
2. How to structure a secure CI/CD workflow.
3. Why immutable Git SHA tags are better than `latest`.
4. How Gitleaks detects exposed secrets.
5. How SonarQube performs source-code security analysis.
6. How Trivy detects container vulnerabilities.
7. What an SBOM is and why it matters.
8. How Cosign signs container images.
9. How GitHub Actions OIDC authenticates to AWS.
10. How Amazon ECR stores container images.
11. How ArgoCD implements pull-based GitOps.
12. How Kyverno verifies image signatures.
13. How Prometheus supports rollout monitoring.
14. How development, staging and production promotion works.
15. How GitOps, Blue/Green and Canary rollbacks work.
16. How to prevent compromised third-party Actions from accessing unnecessary secrets.
17. How to explain an enterprise CI/CD architecture in a technical interview.

**Final takeaway:**

A secure DevSecOps pipeline should validate code, scan dependencies and images, generate an SBOM, sign artifacts, authenticate through short-lived credentials, deploy through GitOps, monitor production health and provide a reliable rollback mechanism.

**Automate every gate. Sign every artifact. Roll back with confidence.**
