# Day 78 — Terraform & Infrastructure as Code Scenarios

## Assignment: State Recovery, Drift Handling & Multi-Account Architecture

**DevOps Winter Arc — Interview Mode**

---

# 1. Introduction

Day 78 focuses on advanced Terraform and Infrastructure as Code (IaC) concepts commonly discussed in DevOps and Cloud Engineer interviews.

The main objective is to understand how to manage Terraform state safely, detect and resolve infrastructure drift, refactor infrastructure without unnecessary downtime, and design scalable Terraform architecture for organizations managing multiple AWS accounts and regions.

This assignment contains two major scenario-based exercises:

1. Fix a fragile and high-risk Terraform configuration.
2. Design a multi-account and multi-region Terraform architecture for an enterprise environment.

The assignment is architecture and code-review focused. It does not require deploying AWS resources or spending money on cloud infrastructure.

## Learning objectives

By completing this assignment, I learned:

- What Infrastructure as Code means and why Terraform is used.
- How Terraform state works.
- Why remote state is important for team collaboration.
- How S3 remote backends, encryption, versioning and state locking work.
- Why Terraform state files must never be committed to Git.
- Differences between `count` and `for_each`.
- How Terraform detects infrastructure drift.
- How to refactor resources safely using `moved` blocks.
- How to import existing AWS resources into Terraform.
- Differences between `terraform state mv`, `terraform import` and `terraform state rm`.
- How to manage Terraform modules and provider versions.
- How to isolate state across multiple AWS accounts and regions.
- How GitHub Actions OIDC provides secure AWS authentication.
- How to design safe Terraform CI/CD pipelines.
- How to perform controlled infrastructure rollouts.
- How to recover from Terraform state corruption or accidental deletion.

---

# 2. What Is Infrastructure as Code (IaC)?

Infrastructure as Code is the practice of defining and managing infrastructure through configuration files instead of creating and configuring infrastructure manually.

Traditionally, engineers might use the AWS Console to create:

- VPCs
- Subnets
- Security Groups
- EC2 instances
- IAM roles
- EKS clusters
- Load balancers
- Databases

This manual approach can become difficult to manage when infrastructure grows.

Different engineers might create resources with different configurations, making infrastructure inconsistent.

IaC solves this problem by storing infrastructure definitions in code.

For example, instead of manually creating an AWS subnet, we can define it in Terraform:

```hcl
resource "aws_subnet" "private" {
  vpc_id     = "vpc-123456"
  cidr_block = "10.0.1.0/24"

  tags = {
    Name = "private-subnet"
  }
}
```

Terraform reads the configuration and creates or manages the infrastructure to match the desired configuration.

## Benefits of IaC

### 1. Automation

Infrastructure can be created and updated automatically instead of manually configuring every resource.

### 2. Consistency

The same configuration can be reused across development, staging and production environments.

### 3. Version control

Infrastructure configuration can be stored in Git, allowing teams to review changes and track history.

### 4. Reusability

Terraform modules allow engineers to reuse common infrastructure configurations.

### 5. Collaboration

Multiple engineers can work with shared infrastructure through remote state and CI/CD pipelines.

### 6. Disaster recovery

Infrastructure can be recreated from version-controlled configuration, subject to the availability of required data, secrets and dependencies.

---

# 3. What Is Terraform?

Terraform is an Infrastructure as Code tool developed by HashiCorp.

It allows engineers to define, provision and manage infrastructure using declarative configuration files written in HashiCorp Configuration Language (HCL).

Terraform supports multiple infrastructure providers, including:

- AWS
- Azure
- Google Cloud
- Kubernetes
- GitHub
- Cloudflare

## How Terraform works

Terraform follows a declarative approach.

This means we describe the desired infrastructure state rather than writing every individual command needed to create it.

For example:

```hcl
resource "aws_s3_bucket" "example" {
  bucket = "my-example-bucket"
}
```

Terraform determines what actions are needed to make the real infrastructure match the configuration.

## Important Terraform commands

| Command | Purpose |
|---|---|
| `terraform init` | Initializes the working directory and downloads required providers and modules |
| `terraform fmt` | Formats Terraform configuration files |
| `terraform validate` | Checks configuration syntax and internal consistency |
| `terraform plan` | Shows proposed infrastructure changes |
| `terraform apply` | Applies approved changes |
| `terraform destroy` | Destroys managed infrastructure |
| `terraform state list` | Lists resources tracked in state |
| `terraform state show` | Displays details of a tracked resource |
| `terraform import` | Imports an existing resource into state |
| `terraform state mv` | Moves a resource address in state |
| `terraform state rm` | Removes a resource from state without deleting the real object |
| `terraform force-unlock` | Manually removes a state lock after verifying it is stale |

A normal Terraform workflow is:

```text
Write Terraform Configuration
          |
          v
terraform init
          |
          v
terraform fmt
          |
          v
terraform validate
          |
          v
terraform plan
          |
          v
Review Proposed Changes
          |
          v
terraform apply
          |
          v
Verify Infrastructure
```

---

# 4. Understanding Terraform State

Terraform state is one of the most important concepts in Terraform.

Terraform state is a file that records the relationship between Terraform resource addresses and actual infrastructure objects.

The default local state filename is:

```text
terraform.tfstate
```

For example, consider this configuration:

```hcl
resource "aws_subnet" "private" {
  vpc_id     = "vpc-123456"
  cidr_block = "10.0.1.0/24"
}
```

After Terraform creates the subnet, the state records information connecting:

```text
Terraform Resource Address:

aws_subnet.private

Actual AWS Resource:

subnet-123456
```

Terraform uses this information when calculating future changes.

## Why Terraform needs state

Terraform needs state to:

1. Track resources it manages.
2. Map configuration resources to real infrastructure IDs.
3. Understand dependencies between resources.
4. Detect changes.
5. Calculate the actions required during a plan.
6. Maintain resource identity across configuration updates.

Without state, Terraform may not know that an existing AWS resource is already managed by the configuration.

## Why Terraform state is sensitive

Terraform state can contain:

- Resource IDs.
- IP addresses.
- Infrastructure configuration.
- Database connection information.
- Passwords and credentials.
- Other sensitive attributes returned by providers.

Even when a Terraform variable is marked as `sensitive`, the value can still be stored in state.

For this reason:

- Never commit `terraform.tfstate` to Git.
- Never commit state backup files.
- Restrict state bucket access using IAM.
- Enable encryption.
- Enable versioning.
- Protect state files with appropriate access controls.
- Avoid passing unnecessary secrets through Terraform.

## What happens if Terraform state is deleted?

The real infrastructure normally remains in AWS.

However, Terraform loses the mapping between its configuration and the actual infrastructure.

For example:

```text
Before state deletion:

Terraform Configuration
          |
          v
Terraform State
          |
          v
Existing AWS Subnet
```

After state deletion:

```text
Terraform Configuration

Existing AWS Subnet

Terraform has lost the mapping.
```

Terraform might interpret the declared resource as something that needs to be created.

If an engineer runs `terraform apply` without recovering or rebuilding the state, Terraform could attempt to create duplicate infrastructure or encounter resource conflicts.

The correct response is to stop infrastructure-changing operations and recover the state.

---

# 5. Remote State and S3 Backend

## What is remote state?

Remote state means storing Terraform state in a shared backend instead of keeping it only on an engineer's local computer.

For an AWS environment, Amazon S3 is commonly used as the remote state storage backend.

Example:

```text
AWS Account
    |
    v
S3 State Bucket
    |
    v
Terraform State Object
```

A remote backend makes it easier for multiple authorized engineers and CI/CD systems to work with the same infrastructure state.

## Why use an S3 backend?

### 1. Centralized storage

The state file is stored in a shared location instead of being scattered across engineers' computers.

### 2. Encryption

S3 server-side encryption protects state data at rest.

### 3. Versioning

S3 versioning preserves earlier versions of the state object and can help recover from accidental overwrites or deletions.

### 4. State locking

State locking prevents multiple Terraform operations from modifying the same state simultaneously.

### 5. Access control

IAM policies and bucket policies can restrict who is allowed to read or modify state.

## Example S3 backend configuration

```hcl
terraform {
  backend "s3" {
    bucket       = "company-terraform-state"
    key          = "production/network/terraform.tfstate"
    region       = "ap-south-1"
    encrypt      = true
    use_lockfile = true
  }
}
```

Important:

- The S3 bucket must already exist.
- Bucket versioning and appropriate encryption should be configured on the bucket.
- The example uses native S3 lock files through `use_lockfile = true`.
- The execution role needs the necessary S3 permissions, including the appropriate lock-file permissions.
- The bucket should be protected against accidental deletion and unauthorized access.

Older Terraform S3 backend configurations commonly used DynamoDB for state locking. The native S3 lock-file mechanism is supported by modern Terraform versions. Follow the backend locking method supported by your selected Terraform version.

## What is Terraform state locking?

State locking prevents multiple Terraform operations from modifying the same state at the same time.

Example:

```text
Engineer A                    Engineer B
    |                             |
    v                             v
terraform apply              terraform apply
    |                             |
    v                             v
Acquires State Lock          Attempts State Lock
    |                             |
    v                             v
Operation Allowed            Operation Waits or Fails
    |
    v
State Updated
    |
    v
Lock Released
```

Without locking, two engineers could modify state concurrently and create inconsistent infrastructure tracking.

## What is a stale state lock?

A stale lock can remain if a Terraform process or CI job crashes before releasing its lock.

Before removing a lock:

1. Check whether another Terraform process is running.
2. Check whether a CI/CD pipeline is still active.
3. Confirm the lock belongs to the correct backend and state.
4. Verify that the operation has actually stopped.
5. Only then consider force-unlocking.

Example:

```bash
terraform force-unlock LOCK_ID
```

Never force-unlock an active Terraform operation.

---

# 6. Terraform State Recovery

State recovery is important because Terraform state is essential for managing infrastructure.

## Recovery from accidental deletion

If a state file is accidentally deleted from an S3 bucket:

1. Stop all Terraform apply operations.
2. Check the S3 bucket's object versions.
3. Identify the last known-good state version.
4. Restore the correct version.
5. Confirm the restored object and backend configuration.
6. Run `terraform state list`.
7. Run `terraform plan` to inspect the result.
8. Investigate unexpected changes before applying anything.

Example:

```bash
terraform state list
terraform plan
```

## What if state versioning is not enabled?

Recovery becomes more difficult.

Possible recovery approaches include:

- Restoring a separately protected state backup.
- Reconstructing state through Terraform import operations.
- Carefully importing existing resources into a newly initialized state.

Importing infrastructure requires matching Terraform configuration and careful resource-by-resource verification.

## Important safety principle

Never immediately run `terraform apply` after discovering that state has disappeared.

First restore or reconstruct state and verify that the resulting plan is safe.

---

# 7. Terraform Drift Detection and Resolution

## What is infrastructure drift?

Infrastructure drift happens when the actual infrastructure differs from the Terraform configuration and the last recorded state.

Example:

Terraform originally creates a Security Group that permits HTTPS traffic.

Later, an engineer manually modifies the Security Group through the AWS Console and allows SSH traffic.

The actual AWS configuration now differs from the expected Terraform configuration.

This is called drift.

## How to detect drift

Use:

```bash
terraform plan
```

Terraform refreshes information about managed resources and compares the observed infrastructure with the desired configuration.

A plan can show changes that would bring infrastructure back into alignment.

For a refresh-only view of detected changes, use:

```bash
terraform plan -refresh-only
```

## How to handle drift

### Case 1: Unauthorized change

If someone made an unauthorized modification:

1. Investigate the change.
2. Confirm that it was not an approved emergency change.
3. Keep the Terraform configuration unchanged.
4. Run a normal Terraform plan.
5. Review the proposed correction.
6. Apply the approved correction.

Terraform will attempt to restore the real infrastructure to the configuration.

### Case 2: Authorized emergency change

If the change was intentional and approved:

1. Review the emergency change.
2. Update Terraform HCL to reflect the approved infrastructure.
3. Run Terraform plan.
4. Confirm that no unintended changes are proposed.
5. Commit the updated configuration.
6. Apply through the normal approval process if required.

### Preventing future drift

- Restrict manual Console write permissions.
- Use IAM least privilege.
- Make infrastructure changes through Terraform.
- Run scheduled plans.
- Review CloudTrail events.
- Use CI/CD approval gates.

---

# 8. `count` vs `for_each`

Both `count` and `for_each` allow Terraform to create multiple instances of a resource.

However, they identify resources differently.

## Using count

Example:

```hcl
variable "subnets" {
  default = [
    "10.0.1.0/24",
    "10.0.2.0/24",
    "10.0.3.0/24"
  ]
}

resource "aws_subnet" "private" {
  count      = length(var.subnets)
  vpc_id     = "vpc-123456"
  cidr_block = var.subnets[count.index]
}
```

Terraform creates resources with numeric indexes:

```text
aws_subnet.private[0]
aws_subnet.private[1]
aws_subnet.private[2]
```

Suppose the first subnet CIDR is removed.

The list becomes:

```hcl
[
  "10.0.2.0/24",
  "10.0.3.0/24"
]
```

Terraform now sees:

```text
Index 0: 10.0.2.0/24
Index 1: 10.0.3.0/24
```

Previously, index 0 referred to `10.0.1.0/24`.

This can cause Terraform to propose replacement of resources at shifted indexes.

## Using for_each

Example:

```hcl
variable "subnets" {
  type = set(string)

  default = [
    "10.0.1.0/24",
    "10.0.2.0/24",
    "10.0.3.0/24"
  ]
}

resource "aws_subnet" "private" {
  for_each   = var.subnets
  vpc_id     = "vpc-123456"
  cidr_block = each.value
}
```

Terraform creates resources using stable keys:

```text
aws_subnet.private["10.0.1.0/24"]
aws_subnet.private["10.0.2.0/24"]
aws_subnet.private["10.0.3.0/24"]
```

Removing one CIDR does not change the identity of the remaining subnet resources.

## Comparison

| Feature | count | for_each |
|---|---|---|
| Resource identity | Numeric index | Map key or set value |
| Best suited for | Similar interchangeable instances | Resources with stable identities |
| List removal | Can shift indexes | Does not shift other keys |
| Resource references | `count.index` | `each.key`, `each.value` |
| Readability | Less descriptive for named resources | More descriptive |
| Common use | Fixed number of identical resources | Subnets, IAM users, named resources |

## Why is for_each safer?

Because Terraform identifies resources using stable keys instead of list positions.

It reduces unnecessary resource replacement when elements are removed or reordered.

For resources with meaningful names, a map keyed by availability-zone name or another stable identifier is often even clearer than using CIDR blocks as keys.

---

# 9. Terraform Refactoring Without Downtime

Terraform resource addresses can change when configurations are reorganized.

For example, a resource might initially be defined directly in the root module and later moved inside a child module.

Without telling Terraform about the move, it may interpret the change as removing one resource and creating another.

This can cause unnecessary destruction and recreation.

Terraform provides several state management mechanisms.

## 9.1 Moved blocks

A `moved` block tells Terraform that a resource has changed its Terraform address but represents the same managed object.

Original address:

```text
aws_subnet.private
```

New address:

```text
module.network.aws_subnet.private
```

Example:

```hcl
moved {
  from = aws_subnet.private
  to   = module.network.aws_subnet.private
}
```

The destination module and resource must exist in the configuration.

### Why use moved blocks?

- Declarative migration.
- Version controlled in Git.
- Visible during code review.
- Reusable by team members and CI/CD.
- Avoids relying on every engineer to remember a manual state operation.

A moved block does not itself create the destination module or modify the actual AWS resource.

## 9.2 terraform state mv

This command manually changes a resource's address in state.

Example:

```bash
terraform state mv \
  aws_subnet.private \
  module.network.aws_subnet.private
```

It changes Terraform's tracking address without deleting the real infrastructure resource.

It is useful for controlled state migrations, but it must be coordinated carefully in a team environment.

## 9.3 Import blocks

Import blocks allow existing infrastructure to be adopted declaratively by Terraform.

Example:

```hcl
import {
  to = aws_s3_bucket.existing
  id = "company-existing-bucket"
}
```

The corresponding resource configuration must also be written.

Then:

```bash
terraform plan
```

Review the proposed import and any changes Terraform wants to make to the existing object.

After approval:

```bash
terraform apply
```

## 9.4 terraform import

The CLI alternative is:

```bash
terraform import aws_s3_bucket.existing company-existing-bucket
```

This imports the existing resource into state.

It does not automatically generate a complete, correct resource configuration. The engineer must write matching HCL and verify the plan.

## 9.5 terraform state rm

Example:

```bash
terraform state rm aws_s3_bucket.example
```

This removes the resource from Terraform state but does not delete the real AWS bucket.

If the resource remains declared in the Terraform configuration, Terraform may propose creating a new one because it is no longer tracked.

Use it carefully.

## Comparison

| Feature | Purpose |
|---|---|
| moved block | Declaratively changes a resource address |
| state mv | Manually changes a resource address in state |
| import block | Declaratively imports an existing object |
| terraform import | CLI import of an existing object |
| state rm | Stops tracking an object without deleting it |

---

# 10. Terraform Lifecycle Meta-Arguments

Terraform lifecycle rules control how Terraform handles resource changes.

## 10.1 create_before_destroy

Example:

```hcl
lifecycle {
  create_before_destroy = true
}
```

Terraform attempts to create a replacement resource before destroying the old one.

This can reduce downtime when the replacement can coexist with the old resource.

Important: It does not guarantee zero downtime. Resource naming constraints, dependencies, provider behavior and service architecture still matter.

## 10.2 prevent_destroy

Example:

```hcl
lifecycle {
  prevent_destroy = true
}
```

This causes Terraform to reject plans that would destroy the resource while this lifecycle rule is present in the resource configuration.

It is useful for protecting critical resources such as production databases.

It is not a complete security control, and removing the resource configuration or lifecycle rule requires careful review.

## 10.3 ignore_changes

Example:

```hcl
lifecycle {
  ignore_changes = [
    tags
  ]
}
```

This tells Terraform to ignore changes to specified resource attributes during normal update planning.

It can be useful when another approved system manages certain attributes.

However, it can also hide unwanted drift. Only ignore attributes when ownership and update responsibilities are clearly understood.

---

# 11. Terraform Version and Provider Pinning

Terraform configurations should declare supported Terraform and provider versions.

Example:

```hcl
terraform {
  required_version = ">= 1.9.0, < 2.0.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}
```

## Why pin versions?

Provider upgrades can introduce:

- New behavior.
- Breaking changes.
- Deprecated arguments.
- Changed resource defaults.
- Different planning behavior.

Version constraints help control which versions are acceptable.

The dependency lock file:

```text
.terraform.lock.hcl
```

records the selected provider versions and checksums.

Commit this lock file to Git so team members and CI/CD use consistent provider selections.

A constraint such as `~> 5.0` allows compatible updates within the 5.x version family; it does not mean exactly version 5.0.0.

For sensitive production upgrades, test the new provider version and update the lock file through a reviewed change.

---

# 12. Terraform Workspaces vs Separate Environment Directories

Terraform supports multiple workspaces for a configuration.

Each workspace has a separate state.

For example:

```text
default
dev
staging
production
```

However, workspaces share the same configuration directory.

## Workspaces

Advantages:

- Simple state separation for similar environments.
- Useful when infrastructure structure is largely the same.
- Easy to switch between states.

Disadvantages:

- Environments share configuration.
- Different permissions and provider settings can be harder to manage.
- It can be easy to operate on the wrong workspace.
- They do not provide complete account or security isolation by themselves.

## Separate directories

Example:

```text
terraform/
├── dev/
│   ├── main.tf
│   └── backend.tf
├── staging/
│   ├── main.tf
│   └── backend.tf
└── production/
    ├── main.tf
    └── backend.tf
```

Advantages:

- Clear separation.
- Different account and region settings.
- Independent backend configurations.
- Easier environment-specific permissions and reviews.

Disadvantages:

- More directory and configuration management.
- Risk of duplicated code if modules are not used properly.

## Which should be selected?

For enterprise multi-account architecture, separate environment and account configurations are often preferable because they make infrastructure ownership, access control and state isolation clearer.

Workspaces can still be useful for simpler environments that share the same architecture and operational boundaries.

---

# 13. Scenario Drill 1 — Fix a Fragile Terraform Configuration

## Original flawed configuration

The assignment provides:

```hcl
provider "aws" {
  region = "ap-south-1"
}

variable "subnets" {
  default = [
    "10.0.1.0/24",
    "10.0.2.0/24",
    "10.0.3.0/24"
  ]
}

resource "aws_subnet" "private" {
  count      = length(var.subnets)
  vpc_id     = aws_vpc.main.id
  cidr_block = var.subnets[count.index]
}
```

## Risks identified

### Risk 1: Missing Terraform version constraint

Without a supported Terraform version range, engineers might use different CLI versions.

### Risk 2: Missing provider version constraint

An unexpected provider upgrade could change behavior or introduce breaking changes.

### Risk 3: Missing remote backend

The default backend is local state, which makes shared team operations more difficult and risks state divergence.

### Risk 4: Using count with list indexes

Removing the first CIDR shifts resource indexes and may trigger unnecessary replacements.

### Risk 5: Missing variable type constraints

The subnet variable should explicitly declare the expected data type.

### Risk 6: Missing input validation

Invalid CIDR values should be rejected before resource creation.

## Corrected configuration: fixed-main.tf

```hcl
terraform {
  required_version = ">= 1.9.0, < 2.0.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }

  backend "s3" {
    bucket       = "REPLACE-WITH-YOUR-TERRAFORM-STATE-BUCKET"
    key          = "day78/network/terraform.tfstate"
    region       = "ap-south-1"
    encrypt      = true
    use_lockfile = true
  }
}

provider "aws" {
  region = "ap-south-1"
}

variable "vpc_id" {
  description = "ID of the VPC in which private subnets will be created."
  type        = string

  validation {
    condition     = can(regex("^vpc-[0-9a-f]+$", var.vpc_id))
    error_message = "Provide a valid VPC ID."
  }
}

variable "subnets" {
  description = "Unique IPv4 CIDR blocks for private subnets."
  type        = set(string)

  default = [
    "10.0.1.0/24",
    "10.0.2.0/24",
    "10.0.3.0/24"
  ]

  validation {
    condition = alltrue([
      for cidr in var.subnets : can(cidrhost(cidr, 0))
    ])
    error_message = "Every subnet entry must be a valid IPv4 CIDR block."
  }
}

resource "aws_subnet" "private" {
  for_each = var.subnets

  vpc_id                  = var.vpc_id
  cidr_block              = each.value
  map_public_ip_on_launch = false

  tags = {
    Name        = "private-${replace(each.value, "/", "-")}"
    Environment = "dev"
    ManagedBy   = "Terraform"
  }
}
```

## Explanation of improvements

- `required_version` defines the supported Terraform CLI version range.
- `required_providers` declares the AWS provider and version constraint.
- S3 backend centralizes state storage.
- Encryption protects the state object at rest.
- S3 lock files support state locking.
- `type = set(string)` ensures unique subnet values.
- Validation checks that entries are valid CIDR addresses.
- `for_each` provides stable resource identity.
- `map_public_ip_on_launch = false` avoids automatically assigning public IPs to these subnets.

**Important:** The backend bucket is a placeholder and must already exist. This assignment is offline, so do not run `terraform init` against the placeholder or apply this configuration to AWS.

---

# 14. Scenario Drill 2 — Multi-Account and Multi-Region Architecture

## Interview question

"Your company needs to manage baseline networking, IAM and EKS clusters across 20 AWS accounts and 2 regions using Terraform. How do you structure state, repositories, authentication and safe rollouts?"

## Proposed architecture

The architecture should use:

1. Isolated remote state.
2. Reusable and versioned modules.
3. Secure authentication.
4. Least-privilege IAM.
5. Automated drift detection.
6. Controlled rollout waves.
7. CI/CD approval gates.

## 14.1 State isolation

Use one remote state file per:

- AWS account.
- AWS region.
- Infrastructure layer.

Example:

```text
terraform-state/
├── prod-account-01/
│   ├── ap-south-1/
│   │   ├── network/terraform.tfstate
│   │   ├── iam/terraform.tfstate
│   │   └── eks/terraform.tfstate
│   └── ap-southeast-1/
│       ├── network/terraform.tfstate
│       ├── iam/terraform.tfstate
│       └── eks/terraform.tfstate
├── prod-account-02/
│   ├── ap-south-1/
│   └── ap-southeast-1/
└── ...
```

This keeps infrastructure layers independent.

For example, changing an EKS cluster in one account will not require locking the network state of every other account.

### Benefits

- Smaller blast radius.
- Faster plans.
- Independent state locking.
- Easier troubleshooting.
- Easier access control.
- Better team ownership.

## 14.2 Module versioning

Create reusable modules:

```text
terraform-modules/
├── vpc/
├── iam/
└── eks/
```

Publish them through a versioned Git repository or private Terraform registry.

Example:

```text
VPC Module
IAM Module
EKS Module
```

Use tested versions in production.

Example:

```text
Production accounts: v1.4.0
Sandbox testing:     v1.5.0
```

When upgrading:

1. Test the new module in sandbox.
2. Review its Terraform plan.
3. Test compatibility.
4. Upgrade non-production accounts.
5. Obtain production approval.
6. Roll out production changes in batches.

Never automatically promote an untested module release to all production accounts.

## 14.3 Authentication using GitHub Actions OIDC

Use GitHub Actions OpenID Connect rather than storing long-lived AWS access keys in GitHub secrets.

Authentication flow:

```text
GitHub Actions
      |
      v
GitHub OIDC Token
      |
      v
Central AWS CI Role
      |
      v
STS AssumeRole
      |
      v
Target Account Terraform Role
      |
      v
Terraform Operations
```

Explanation:

1. GitHub Actions starts the workflow.
2. GitHub provides an OIDC identity token.
3. AWS validates the token through the configured OIDC trust relationship.
4. The workflow assumes a central CI IAM role.
5. The central role assumes a Terraform execution role in the target account.
6. Terraform uses temporary credentials to perform approved operations.

### Benefits

- No long-lived access keys stored in GitHub.
- Temporary credentials.
- Centralized authentication.
- Cross-account role assumption.
- Better auditing.
- Least-privilege access.

Trust policies should restrict which GitHub repository, branch or protected environment can assume the role.

Target roles should have only the permissions needed for their infrastructure layer.

## 14.4 Drift detection

Run:

```bash
terraform plan
```

during pull requests.

Schedule nightly read-only plans to identify unexpected changes.

When drift appears:

1. Investigate the difference.
2. Identify who made the change.
3. Determine whether it was authorized.
4. Revert unauthorized changes.
5. Update HCL for approved changes.
6. Restrict unnecessary Console write permissions.

## 14.5 Safe rollout strategy

Use three main rollout waves.

### Wave 1 — Canary account

Deploy the change to one selected account.

Observe:

- Terraform plan.
- Resource changes.
- Deployment errors.
- Application health.
- Infrastructure behavior.

### Wave 2 — Non-production accounts

Promote the tested version to development and staging accounts.

Verify compatibility and correct operation.

### Wave 3 — Production accounts

Deploy to production in controlled batches.

Use approval gates and monitor every rollout.

If unexpected changes appear, stop promotion and investigate.

## 14.6 CI/CD pipeline

Example:

```text
Developer Creates Pull Request
              |
              v
       terraform fmt -check
              |
              v
       terraform validate
              |
              v
        terraform plan
              |
              v
   TFLint / Checkov / Trivy
              |
              v
       Code Review
              |
              v
     Manual Approval
              |
              v
       terraform apply
              |
              v
     Verify Infrastructure
```

### Tool explanations

**TFLint:** Checks Terraform code for common issues and provider-specific best practices.

**Checkov:** Scans IaC for security and compliance misconfigurations.

**Trivy:** Scans infrastructure configuration and other supported artifacts for security issues.

**terraform fmt -check:** Checks whether configuration files are correctly formatted.

**terraform validate:** Checks configuration validity.

**terraform plan:** Shows proposed changes before deployment.

---

# 15. Why a Single Giant State File Is an Anti-Pattern

Imagine managing 20 accounts and 2 regions in one Terraform state file.

That one state could contain networking, IAM and EKS resources across the entire company.

This creates several operational problems.

## 1. Large blast radius

An incorrect change could affect a large amount of unrelated infrastructure.

## 2. State locking contention

When one engineer is modifying the state, other engineers may have to wait even if they are working on unrelated infrastructure.

## 3. Slower plans

Terraform must process a much larger state and dependency graph.

## 4. Difficult troubleshooting

It becomes harder to understand which resources and teams are responsible for a problem.

## 5. Complex permissions

Teams may need access to a state file containing resources they should not manage.

## 6. Difficult recovery

A state corruption or mistake could affect a large part of the infrastructure estate.

## Better approach

Separate state by account, region and infrastructure layer.

This reduces coupling and makes infrastructure changes easier to review and recover.

---

# 16. Terraform Lifecycle and Blast Radius

Terraform changes can have different impacts depending on resource configuration and lifecycle behavior.

## create_before_destroy

```hcl
lifecycle {
  create_before_destroy = true
}
```

Attempts to create a replacement before destroying the old resource.

Useful when both versions can exist simultaneously.

## prevent_destroy

```hcl
lifecycle {
  prevent_destroy = true
}
```

Rejects plans that would destroy a resource while this lifecycle protection is configured.

Useful for critical resources.

## ignore_changes

```hcl
lifecycle {
  ignore_changes = [
    tags
  ]
}
```

Ignores specified attribute changes during normal update planning.

Useful when another system intentionally owns certain attributes.

## Why lifecycle rules matter

They help control how Terraform responds to changes, but they do not eliminate all risks.

Engineers must still review plans, understand dependencies and verify resource replacement behavior.

---

# 17. Terraform Secrets Management

Terraform configurations sometimes need sensitive information such as:

- RDS passwords.
- API tokens.
- Database credentials.
- Application secrets.

Storing secrets directly in Git is dangerous.

Example of what not to do:

```hcl
variable "db_password" {
  default = "MyRealPassword123"
}
```

Problems:

- Secret is visible in source code.
- Git history can retain the secret.
- State may also contain the value.
- Other repository users may gain access.

## Better approach

Use AWS Secrets Manager or another dedicated secrets management system.

A secure design should:

1. Store secrets in a dedicated secrets manager.
2. Give applications or approved deployment identities permission to retrieve them.
3. Use IAM roles rather than hardcoded credentials.
4. Restrict Terraform state access.
5. Enable state encryption.
6. Avoid unnecessary exposure of secrets in Terraform outputs and plans.

For example, an application can retrieve its database password at runtime through its IAM role rather than having Terraform store the password as a resource attribute.

**Important:** Marking a Terraform variable as `sensitive` hides it in some CLI output, but it does not automatically prevent storage in state.

Use ephemeral values and write-only resource arguments when supported and appropriate.

---

# 18. Incident and State Scenarios

## Scenario 1: Someone edited a Security Group in the AWS Console

**Problem:**

An engineer manually adds an SSH ingress rule.

**Solution:**

1. Run `terraform plan`.
2. Inspect the difference.
3. Investigate whether the change was approved.
4. If unauthorized, restore the configuration through Terraform.
5. If approved, update HCL to match the intended infrastructure.
6. Restrict unnecessary Console write access.

## Scenario 2: Two engineers run Terraform apply simultaneously

**Problem:**

Both engineers attempt to modify the same Terraform state.

**Solution:**

Remote state locking prevents concurrent operations on that state.

The second operation should wait or fail depending on the backend and locking behavior.

## Scenario 3: A CI job crashes and leaves a stale lock

**Solution:**

1. Check the CI pipeline.
2. Confirm that no Terraform operation remains active.
3. Verify the lock ID and backend.
4. Use `terraform force-unlock LOCK_ID` only if the lock is genuinely stale.

## Scenario 4: A resource must be moved into a module

**Solution:**

Use a declarative `moved` block.

```hcl
moved {
  from = aws_subnet.private
  to   = module.network.aws_subnet.private
}
```

This tells Terraform that the resource address changed, preventing it from interpreting the refactor as an unrelated deletion and creation.

## Scenario 5: An existing AWS resource must be managed by Terraform

**Solution:**

Use an import block or `terraform import`.

Then:

1. Write matching Terraform resource configuration.
2. Import the resource.
3. Run `terraform plan`.
4. Investigate unintended modifications.
5. Apply only after reviewing the result.

---

# 19. Detailed Interview Questions and Answers

## Q1. Why is for_each generally preferred over count when provisioning multiple similar resources like subnets or IAM users?

**Answer:**

Both `count` and `for_each` allow Terraform to create multiple resource instances.

However, `count` identifies resources by numeric index, whereas `for_each` identifies them using stable keys.

For example, using `count`:

```hcl
resource "aws_subnet" "private" {
  count = length(var.subnets)

  cidr_block = var.subnets[count.index]
}
```

Resources are addressed as:

```text
aws_subnet.private[0]
aws_subnet.private[1]
aws_subnet.private[2]
```

If an item is removed from the middle or beginning of a list, indexes may shift and Terraform can propose unnecessary replacements.

Using `for_each`:

```hcl
resource "aws_subnet" "private" {
  for_each = var.subnets

  cidr_block = each.value
}
```

Resources are addressed using their stable keys.

This makes `for_each` safer for resources with meaningful identities, such as subnets, IAM users and named infrastructure components.

**Interview summary:** I prefer `for_each` because it provides stable resource identity and reduces unnecessary changes when elements are added or removed.

## Q2. What happens if a Terraform state file is accidentally deleted or corrupted, and how do you recover?

**Answer:**

When Terraform state is deleted, the actual infrastructure normally remains in AWS. However, Terraform loses the mapping between resource addresses and real infrastructure objects.

Terraform might then treat existing resources as unmanaged and attempt to create replacements or encounter conflicts.

My recovery process would be:

1. Stop Terraform apply operations.
2. Inspect S3 object versions if remote state versioning is enabled.
3. Identify the last known-good state version.
4. Restore that version.
5. Verify the backend and restored state.
6. Run `terraform state list`.
7. Run `terraform plan`.
8. Review all proposed changes.

If no usable backup exists, I would carefully import existing infrastructure into a new state.

I would never immediately apply a configuration after state deletion because Terraform could attempt to recreate existing infrastructure.

**Interview summary:** State recovery starts with stopping changes, restoring a known-good version and verifying the plan before any apply.

## Q3. How does Terraform state locking work, and what should you check before running terraform force-unlock?

**Answer:**

Terraform state locking prevents multiple Terraform operations from modifying the same state at the same time.

When an operation starts, Terraform acquires a lock through the backend. Other operations against the same state cannot safely proceed until the lock is released.

For example:

- Engineer A starts `terraform apply`.
- Engineer A acquires the state lock.
- Engineer B attempts another apply.
- Engineer B must wait or receives a lock error.
- After Engineer A completes, the lock is released.

Sometimes a crashed process or failed CI job can leave a stale lock.

Before using `terraform force-unlock`, I would check:

1. Whether another engineer is running Terraform.
2. Whether a CI/CD job is still active.
3. Whether the lock belongs to the correct backend.
4. Whether the operation has actually stopped.
5. Whether the lock ID is correct.

Only after confirming that the lock is stale would I run:

```bash
terraform force-unlock LOCK_ID
```

**Interview summary:** State locking prevents concurrent state modification. Force-unlock should only be used after verifying that no active Terraform operation owns the lock.

## Q4. How do you detect and handle infrastructure drift in a production AWS environment?

**Answer:**

Infrastructure drift occurs when actual AWS infrastructure differs from the desired Terraform configuration.

For example, someone might manually modify a production Security Group through the AWS Console.

I would detect this through scheduled Terraform plans and pull-request plans.

My process would be:

1. Run `terraform plan`.
2. Inspect the reported differences.
3. Investigate who made the change and why.
4. Determine whether it was authorized.
5. If unauthorized, revert the change through Terraform.
6. If authorized, update HCL to reflect the approved configuration.
7. Review the plan again.
8. Apply changes through the approved deployment pipeline.

I would also reduce future drift by restricting Console write permissions and auditing changes using CloudTrail.

**Interview summary:** Detect drift using Terraform plan, investigate its origin, then either revert unauthorized changes or update configuration for approved changes.

## Q5. Compare Terraform Workspaces with separate environment directories. When do you choose one over the other?

**Answer:**

Terraform workspaces provide multiple state files for a single configuration directory.

They are useful when multiple environments have almost identical infrastructure configurations.

For example:

```text
default
dev
staging
production
```

Separate environment directories allow each environment to have its own configuration and backend settings.

For example:

```text
terraform/
├── dev/
├── staging/
└── production/
```

I would choose workspaces when environments share the same configuration and have similar operational requirements.

I would choose separate directories when environments need different accounts, regions, permissions, backend settings or infrastructure architectures.

For a large enterprise with multiple AWS accounts, separate account and environment configurations usually provide clearer operational boundaries.

**Interview summary:** Workspaces are useful for similar environments sharing one configuration; separate directories are preferable when environments require distinct configuration and operational isolation.

## Q6. How do you manage secrets in Terraform, such as RDS passwords, without exposing them in Git or leaving them unprotected in state?

**Answer:**

I would never hardcode production credentials in Terraform files or commit secret-containing variable files to Git.

I would use AWS Secrets Manager or an equivalent secret-management solution.

My approach would be:

1. Store sensitive credentials in Secrets Manager.
2. Restrict secret access using IAM.
3. Give applications access through IAM roles.
4. Retrieve credentials at runtime where possible.
5. Encrypt remote Terraform state.
6. Restrict state bucket access.
7. Avoid exposing secrets through outputs or logs.

I would also remember that marking a variable as `sensitive` does not automatically prevent its value from being stored in Terraform state.

Where supported, I would consider ephemeral values and write-only resource arguments.

**Interview summary:** Use a dedicated secrets manager, IAM roles and protected state. Never assume that the sensitive flag alone removes secrets from state.

## Q7. How would you safely roll out a Terraform module upgrade across 20 AWS accounts?

**Answer:**

I would use versioned Terraform modules and a progressive rollout strategy.

For example, production accounts might currently use module `v1.4.0`, while `v1.5.0` is being tested.

My rollout would be:

**Step 1 — Sandbox**

Test the new module version in a sandbox account.

**Step 2 — Review**

Run formatting, validation, security scans and Terraform plans.

Review any resource replacements, deletions or other unexpected changes.

**Step 3 — Canary account**

Deploy the module to one selected account and monitor the result.

**Step 4 — Non-production accounts**

Promote the tested version to development and staging accounts.

**Step 5 — Production rollout**

Obtain manual approval and deploy in controlled production batches.

**Step 6 — Monitoring**

Verify infrastructure health after every batch.

Stop the rollout if unexpected behavior occurs.

I would also maintain the previous tested module version so that future plans can be reviewed against the known-good configuration.

**Interview summary:** Test first, roll out to a canary, promote to non-production and then production in controlled batches with approval and monitoring.

---

# 20. Additional Important Terraform Interview Concepts

## Q1. What is the difference between terraform plan and terraform apply?

`terraform plan` previews the proposed changes.

`terraform apply` executes the changes after approval.

I use plan to review the impact before applying infrastructure modifications.

## Q2. What is a Terraform module?

A module is a collection of Terraform configuration files organized to manage a group of related resources.

Modules help with:

- Code reuse.
- Standardization.
- Maintainability.
- Version management.
- Consistent infrastructure deployments.

## Q3. What is a root module?

The root module is the Terraform configuration in the working directory where Terraform is executed.

It can call child modules.

## Q4. What is a child module?

A child module is a reusable module called by another Terraform module.

Example:

```hcl
module "network" {
  source = "./modules/vpc"
}
```

## Q5. What is the difference between a resource and a data source?

A resource is used to manage infrastructure.

A data source reads information about existing infrastructure.

Example:

```hcl
data "aws_vpc" "existing" {
  id = "vpc-123456"
}
```

The data source reads an existing VPC instead of creating one.

## Q6. What is a Terraform provider?

A provider is a plugin that allows Terraform to interact with a platform or service.

For example, the AWS provider allows Terraform to manage AWS resources.

## Q7. Why should provider versions be pinned?

Version constraints reduce unexpected changes caused by provider upgrades.

The dependency lock file records the selected provider version and checksums.

## Q8. What is the difference between a public and private Terraform module registry?

A public registry provides modules that can be accessed publicly.

A private registry allows an organization to publish and manage internal modules with controlled access.

## Q9. Why is a Terraform plan important in production?

A plan helps identify:

- Resources to create.
- Resources to update.
- Resources to destroy.
- Potential replacements.
- Unexpected changes.

It provides a review opportunity before infrastructure is modified.

## Q10. How do you reduce Terraform deployment risk?

I would:

- Separate state.
- Use reusable modules.
- Pin provider and module versions.
- Review Terraform plans.
- Use least-privilege IAM.
- Detect drift.
- Use remote state locking.
- Add policy scanning.
- Require approval for production.
- Deploy in controlled rollout waves.

---

# 21. Three-Minute Terraform Project Explanation

The assignment asks us to rehearse the Terraform Modules and Remote State project from Project 8/9 in under three minutes.

Use this answer as a practice script:

"In my Terraform project, I worked on Infrastructure as Code to automate infrastructure provisioning and make it repeatable and maintainable.

I used Terraform to define infrastructure through HCL configuration files. I learned how Terraform providers communicate with cloud platforms and how Terraform state maintains the relationship between configuration resources and actual infrastructure.

I also studied Terraform modules. Modules help organize reusable infrastructure components, reducing duplication and maintaining consistent configurations across environments.

For team collaboration, remote state is important. Instead of storing state only on a local machine, I would use an encrypted and versioned S3 backend with state locking and restricted IAM access.

I understand how infrastructure drift can occur when someone manually modifies resources in the AWS Console. Terraform plan helps identify those differences so that unauthorized changes can be reverted and approved changes can be reflected in configuration.

For enterprise-scale infrastructure, I would isolate state by AWS account, region and infrastructure layer. I would use versioned modules and GitHub Actions OIDC for secure authentication.

Finally, I would use CI/CD pipelines with formatting, validation, security scanning, Terraform plan and manual approval before applying production changes.

My main focus is secure, repeatable and scalable infrastructure automation with a minimal blast radius."

---

# 22. Recommended Terraform Repository Structure

A scalable Terraform repository might look like this:

```text
terraform-infrastructure/
│
├── modules/
│   ├── vpc/
│   │   ├── main.tf
│   │   ├── variables.tf
│   │   └── outputs.tf
│   │
│   ├── iam/
│   │   ├── main.tf
│   │   ├── variables.tf
│   │   └── outputs.tf
│   │
│   └── eks/
│       ├── main.tf
│       ├── variables.tf
│       └── outputs.tf
│
├── environments/
│   ├── dev/
│   │   ├── account-01/
│   │   │   ├── ap-south-1/
│   │   │   ├── ap-southeast-1/
│   │   │   └── ...
│   │
│   ├── staging/
│   │   └── ...
│   │
│   └── production/
│       └── ...
│
├── .github/
│   └── workflows/
│       └── terraform.yml
│
├── .gitignore
└── README.md
```

This structure separates reusable modules from environment-specific configurations.

The backend key should still isolate each account, region and infrastructure layer.

---

# 23. Important Terraform Commands — Quick Reference

| Command | Explanation |
|---|---|
| `terraform init` | Initialize Terraform |
| `terraform fmt` | Format Terraform files |
| `terraform fmt -check` | Check formatting |
| `terraform validate` | Validate configuration |
| `terraform plan` | Preview changes |
| `terraform apply` | Apply changes |
| `terraform destroy` | Destroy managed resources |
| `terraform state list` | List state resources |
| `terraform state show ADDRESS` | Show a resource in state |
| `terraform state mv FROM TO` | Move a state address |
| `terraform state rm ADDRESS` | Remove a resource from state |
| `terraform import ADDRESS ID` | Import an existing resource |
| `terraform force-unlock ID` | Remove a verified stale lock |
| `terraform workspace list` | List workspaces |
| `terraform workspace select NAME` | Select a workspace |
| `terraform providers` | Show required providers |
| `terraform output` | Display outputs |

---

# 24. Submission Checklist

The Day 78 assignment requires these deliverables:

- [ ] `fixed-main.tf` refactoring the flawed Terraform configuration.
- [ ] Pinned Terraform and provider version constraints.
- [ ] Typed variables and input validation.
- [ ] `for_each` instead of fragile list indexing with `count`.
- [ ] Remote backend configuration.
- [ ] `multi-account-design.md` covering the 20-account, two-region architecture.
- [ ] State isolation by account, region and layer.
- [ ] Versioned modules.
- [ ] GitHub Actions OIDC authentication.
- [ ] Cross-account least-privilege IAM roles.
- [ ] Drift detection and safe rollout waves.
- [ ] A `moved` block example.
- [ ] Explanation of why one giant state file is an anti-pattern.
- [ ] Answers to all seven interview questions.
- [ ] Three-minute Terraform project explanation.

---

# 25. Safety and Cost Notes

This assignment is designed to be completed offline.

No AWS resources need to be created.

Do not run `terraform apply` or create real AWS infrastructure for this exercise.

Never commit:

```text
terraform.tfstate
terraform.tfstate.backup
*.tfstate
*.tfstate.*
*.tfvars
```

Secret-containing files should remain outside Git.

A `.gitignore` can include:

```gitignore
.terraform/
*.tfstate
*.tfstate.*
*.tfvars
crash.log
override.tf
override.tf.json
.terraformrc
terraform.rc
```

Do commit the dependency lock file:

```text
.terraform.lock.hcl
```

Do not confuse the lock file with Terraform state. They serve different purposes.

---

# 26. Final Learning Summary

Day 78 helped me understand that Terraform is not only about writing resource configuration and provisioning infrastructure.

In production environments, safe infrastructure management also depends on state management, version control, drift detection, authentication, permissions, module versioning and deployment strategy.

The most important lessons are:

1. Terraform state is critical and must be protected.
2. Remote state makes team collaboration safer.
3. State locking prevents concurrent modifications.
4. `for_each` provides stable resource identity for named collections.
5. Drift should be investigated instead of blindly overwritten.
6. `moved` blocks make resource refactoring safer and reviewable.
7. Existing infrastructure can be adopted through import.
8. Separate state files reduce blast radius.
9. Versioned modules improve consistency.
10. GitHub Actions OIDC avoids long-lived AWS credentials.
11. Production infrastructure should be deployed through controlled rollout waves.
12. Terraform plans and approval gates are essential before applying changes.

**Final takeaway:**

Isolate state. Minimize blast radius. Refactor without downtime. Detect drift early. Automate securely. Roll out infrastructure changes gradually.

---

**DevOps Winter Arc — Day 78 Completed as an offline Terraform and IaC architecture exercise.**
