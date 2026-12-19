
# Day 78 — Multi-Account and Multi-Region Terraform Architecture

## 1. Business Requirement

Manage baseline networking, IAM and EKS clusters across 20 AWS accounts and 2 regions using Terraform.

The architecture must support:
- Centralized standards and reusable modules.
- Isolated Terraform state.
- Secure authentication.
- Drift detection.
- Controlled deployments.
- Minimal production blast radius.

## 2. State Management and Isolation

Use an S3 remote backend with encryption, versioning and state locking.

Maintain one state file per account, region and infrastructure layer.

Example:

prod-account-01/ap-south-1/network/terraform.tfstate
prod-account-01/ap-south-1/iam/terraform.tfstate
prod-account-01/ap-south-1/eks/terraform.tfstate

Repeat this structure for each account and region.

Benefits:
- Smaller blast radius.
- Faster Terraform plans.
- Independent state locking.
- Easier recovery.
- Reduced coupling between infrastructure layers.

Never commit Terraform state or secret-containing variable files to Git.

## 3. Repository and Module Structure

Maintain reusable modules for:
- VPC and networking.
- IAM roles and policies.
- EKS clusters.

Publish modules through a versioned Git repository or private Terraform registry.

Pin production configurations to tested module releases.

Example:
- Production: v1.4.0
- Sandbox testing: v1.5.0

Promote new versions only after validation and approval.

## 4. Authentication and Authorization

Use GitHub Actions OIDC instead of long-lived AWS access keys.

Authentication flow:

1. GitHub Actions requests an OIDC token.
2. AWS validates the token using the configured trust policy.
3. GitHub Actions assumes a central CI IAM role.
4. The central role assumes the Terraform execution role in the target account.
5. Terraform performs approved operations using least-privilege permissions.

Use account-specific roles and restrict trust policies to the expected repository, branch or GitHub environment.

## 5. Drift Detection

Run terraform plan during pull requests.

Schedule nightly read-only plan jobs to identify infrastructure drift.

If drift is detected:
- Investigate the actual infrastructure change.
- Determine whether it was authorized.
- Revert unauthorized changes through Terraform.
- Update HCL for approved emergency changes.
- Review access permissions to reduce unauthorized Console changes.

## 6. Safe Rollout Strategy

Use progressive rollout waves:

Wave 1: Canary account.
Wave 2: Non-production accounts.
Wave 3: Production accounts in controlled batches.

Before each rollout:
- Review Terraform plan.
- Run formatting and validation.
- Run security and policy scans.
- Confirm module version compatibility.
- Obtain manual approval for production.

Monitor results after each wave and stop further promotion if unexpected changes occur.

## 7. CI/CD Pipeline

1. Pull request created.
2. terraform fmt -check.
3. terraform validate.
4. terraform plan.
5. TFLint, Checkov and Trivy scanning.
6. Review and approval.
7. Controlled terraform apply.
8. Post-deployment verification.

## 8. Conclusion

I would use isolated remote state per account, region and infrastructure layer, versioned reusable Terraform modules, GitHub Actions OIDC authentication and least-privilege cross-account roles.

I would deploy changes through canary, non-production and production waves with approval gates and nightly drift detection.

This provides scalability, security, controlled change management and a smaller blast radius across 20 AWS accounts.
