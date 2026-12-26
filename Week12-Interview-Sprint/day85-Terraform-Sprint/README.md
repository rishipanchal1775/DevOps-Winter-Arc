# DAY 85 — TERRAFORM & IaC INTERVIEW SPRINT

## State, Drift Detection, Safe Refactoring & Multi-Account Architecture

**DevOps Winter Arc — Day 85/90**

![Terraform](https://img.shields.io/badge/IaC-Terraform-7B42BC?style=flat-square)
![Lab](https://img.shields.io/badge/Lab-Local%20Provider-success?style=flat-square)
![Cloud Cost](https://img.shields.io/badge/Cloud%20Cost-Zero-brightgreen?style=flat-square)
![Focus](https://img.shields.io/badge/Focus-Interview%20Sprint-blue?style=flat-square)

---

# 1. Objective

Day 85 focuses on improving Terraform and Infrastructure as Code (IaC) interview readiness.

The objective is to understand Terraform state management, detect infrastructure drift, perform safe resource refactoring, troubleshoot production Terraform incidents and explain multi-account infrastructure architecture.

This assignment combines:

- Terraform architecture revision.
- Hands-on local drift detection.
- Safe resource renaming using `moved` blocks.
- Six production incident playbooks.
- Ten timed Terraform interview questions.
- Multi-account and multi-region architecture.
- CI/CD and remote state management.

**Execution environment:** Terraform Local Provider.

**Cloud cost:** Zero AWS resources are required.

## Learning Outcomes

By completing Day 85, I should be able to:

1. Explain why Terraform requires state.
2. Understand local and remote backends.
3. Explain state locking and concurrent operations.
4. Detect manual infrastructure drift.
5. Use `terraform plan -detailed-exitcode`.
6. Safely rename Terraform resources using `moved` blocks.
7. Understand `count` versus `for_each`.
8. Explain Terraform modules and lifecycle rules.
9. Understand Terraform import and state recovery.
10. Design multi-account and multi-region Terraform architecture.
11. Secure Terraform state and sensitive information.
12. Explain a Terraform CI/CD pipeline.
13. Troubleshoot common production Terraform incidents.

---

# 2. Project Structure

Create the working directory:

```bash
mkdir -p ~/DevOps-Winter-Arc/Week10/day85-terraform-sprint
cd ~/DevOps-Winter-Arc/Week10/day85-terraform-sprint
```

Recommended project structure:

```text
day85-terraform-sprint/
│
├── README.md
├── main.tf
├── notes.md
├── prod-config.txt
│
├── evidence/
│   ├── initial-apply.txt
│   ├── manual-drift.txt
│   ├── drift-plan.txt
│   ├── drift-exit-code.txt
│   ├── reconciliation-plan.txt
│   ├── moved-block-plan.txt
│   └── state-list.txt
│
├── .terraform/
├── .terraform.lock.hcl
└── terraform.tfstate
```

**Important:** `.terraform/` and `terraform.tfstate` are generated working files. Do not commit them to Git.

The `evidence/` folder contains actual terminal outputs collected during the practical lab.

---

# 3. Terraform and IaC Fundamentals

## 3.1 What is Infrastructure as Code?

Infrastructure as Code means managing infrastructure through machine-readable configuration files rather than manually creating and modifying resources.

Terraform allows engineers to describe the desired infrastructure state using HashiCorp Configuration Language (HCL).

Example:

```hcl
resource "local_file" "app_config" {
  filename = "${path.module}/prod-config.txt"
  content  = "env=prod;version=1.0"
}
```

This configuration tells Terraform to create a local file with specified content.

### Benefits of IaC

- Repeatable infrastructure.
- Version-controlled configuration.
- Reduced manual errors.
- Consistent environments.
- Easier collaboration.
- Automated infrastructure deployment.
- Infrastructure change reviews.
- Improved disaster recovery.

---

## 3.2 Terraform Workflow

The standard Terraform workflow is:

```text
Write HCL Configuration
          |
          v
    terraform init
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
  Infrastructure Created
          |
          v
   Terraform State Updated
```

Important commands:

| Command | Purpose |
|---|---|
| `terraform init` | Initializes working directory and downloads providers/modules |
| `terraform fmt` | Formats Terraform configuration |
| `terraform validate` | Checks configuration validity |
| `terraform plan` | Shows proposed changes |
| `terraform apply` | Applies approved changes |
| `terraform destroy` | Destroys managed infrastructure |
| `terraform state list` | Lists resources tracked in state |
| `terraform state show` | Displays a resource from state |
| `terraform output` | Displays Terraform outputs |
| `terraform import` | Imports an existing object into state |
| `terraform force-unlock` | Releases a confirmed stale state lock |

---

# 4. Terraform State Management

## 4.1 What is Terraform State?

Terraform state is a record used to associate Terraform configuration addresses with the real objects Terraform manages.

Example configuration address:

```text
local_file.app_config
```

Terraform records the resource and its relevant attributes in the state file.

State allows Terraform to:

- Identify managed resources.
- Track resource attributes.
- Compare desired and existing configuration.
- Calculate required changes.
- Track dependencies.
- Manage resource lifecycle.

### Why is state important?

Without state, Terraform cannot reliably determine which real objects correspond to its configuration.

This can cause:

- Unexpected resource creation.
- Incorrect resource changes.
- Resource duplication.
- Difficult recovery.
- Unsafe infrastructure operations.

## 4.2 Local State vs Remote State

| Local State | Remote State |
|---|---|
| Stored locally | Stored in a shared backend |
| Suitable for simple learning labs | Suitable for team environments |
| Difficult to collaborate safely | Supports centralized collaboration |
| Requires local backup discipline | Can use backend versioning and locking |
| Risk of loss if workstation is lost | Can use centralized recovery controls |

## 4.3 Remote S3 Backend

A production Terraform backend can use Amazon S3 to store state centrally.

Example:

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

Important considerations:

- Enable S3 bucket versioning.
- Enable encryption.
- Restrict access through IAM.
- Use secure transport.
- Enable audit logging.
- Use supported state locking.
- Separate state by environment and infrastructure layer.
- Protect state backups.

The example is illustrative. The bucket must exist before backend initialization, and the backend locking option must be supported by the selected Terraform version.

## 4.4 Why State Locking Matters

Suppose two engineers run `terraform apply` simultaneously against the same state.

Without locking:

1. Engineer A reads the state.
2. Engineer B reads the same state.
3. Both calculate changes.
4. Both attempt to update infrastructure.
5. State updates can conflict or become inconsistent.

State locking coordinates access and helps prevent concurrent state modifications.

Never force-unlock a state while another Terraform operation is active.

---

# 5. Terraform Modules and Reusability

## 5.1 Root Module vs Child Module

**Root Module:**

The main Terraform working directory containing the configuration used to execute Terraform commands.

**Child Module:**

A reusable Terraform configuration called by another module.

Example structure:

```text
terraform-project/
│
├── main.tf
├── variables.tf
├── outputs.tf
│
└── modules/
    └── network/
        ├── main.tf
        ├── variables.tf
        └── outputs.tf
```

Example module call:

```hcl
module "network" {
  source = "./modules/network"

  vpc_cidr = "10.0.0.0/16"
}
```

## 5.2 Module Version Pinning

Version pinning ensures that a project uses a predictable module version.

Example:

```hcl
module "network" {
  source  = "example/network/aws"
  version = "2.1.0"
}
```

This improves reproducibility and reduces unexpected changes from module updates.

## 5.3 Input Validation

Example:

```hcl
variable "environment" {
  type = string

  validation {
    condition = contains(
      ["dev", "staging", "production"],
      var.environment
    )

    error_message = "Environment must be dev, staging or production."
  }
}
```

Validation prevents invalid inputs from being used.

## 5.4 Preconditions and Postconditions

Preconditions validate assumptions before a resource or data source operation.

Postconditions validate results after the operation.

Example:

```hcl
resource "local_file" "config" {
  filename = "${path.module}/config.txt"
  content  = "environment=production"

  lifecycle {
    precondition {
      condition     = length("production") > 0
      error_message = "Environment must not be empty."
    }

    postcondition {
      condition     = self.content != ""
      error_message = "Generated configuration must not be empty."
    }
  }
}
```

---

# 6. Terraform Expressions and Lifecycle

## 6.1 count vs for_each

### Using count

```hcl
variable "users" {
  default = ["alice", "bob", "charlie"]
}

resource "local_file" "user" {
  count = length(var.users)

  filename = "${path.module}/${var.users[count.index]}.txt"
  content  = var.users[count.index]
}
```

Terraform addresses resources by numerical indexes:

```text
local_file.user[0]
local_file.user[1]
local_file.user[2]
```

### Using for_each

```hcl
variable "users" {
  default = {
    alice   = "Alice"
    bob     = "Bob"
    charlie = "Charlie"
  }
}

resource "local_file" "user" {
  for_each = var.users

  filename = "${path.module}/${each.key}.txt"
  content  = each.value
}
```

Terraform addresses resources by stable keys:

```text
local_file.user["alice"]
local_file.user["bob"]
local_file.user["charlie"]
```

### Comparison

| count | for_each |
|---|---|
| Uses numerical indexes | Uses stable keys |
| Best for identical instances | Best for individually named resources |
| Index shifting can cause unwanted changes | More stable identity |
| Uses `count.index` | Uses `each.key` and `each.value` |

For independently managed resources such as subnets, IAM users and EC2 instances, `for_each` is generally easier to maintain.

## 6.2 Dynamic Blocks

Dynamic blocks generate repeated nested configuration blocks.

They are useful when a provider resource contains repeatable nested settings.

Example:

```hcl
dynamic "ingress" {
  for_each = var.ingress_rules

  content {
    from_port = ingress.value.from_port
    to_port   = ingress.value.to_port
    protocol  = ingress.value.protocol
  }
}
```

## 6.3 Lifecycle Rules

### create_before_destroy

Creates a replacement resource before destroying the old resource, where the provider and infrastructure support this sequence.

```hcl
lifecycle {
  create_before_destroy = true
}
```

### prevent_destroy

Blocks a plan that would destroy a resource while this lifecycle rule remains in configuration.

```hcl
lifecycle {
  prevent_destroy = true
}
```

### ignore_changes

Ignores changes to selected attributes during planning.

```hcl
lifecycle {
  ignore_changes = [
    tags
  ]
}
```

**Warning:** `ignore_changes` can conceal drift and should be used only when there is a clear ownership reason.

---

# 7. Safe Refactoring and Drift Detection

## 7.1 What is Infrastructure Drift?

Drift occurs when actual infrastructure differs from Terraform's declared configuration.

Example:

Terraform configuration:

```hcl
content = "env=prod;version=1.0"
```

Manual change:

```text
env=prod;version=manual-hotfix
```

Terraform detects the difference through a plan.

## 7.2 terraform plan -detailed-exitcode

This command returns three important exit codes.

| Exit code | Meaning |
|---|---|
| 0 | No changes detected |
| 1 | Error occurred |
| 2 | Changes detected |

It is useful for scheduled drift-detection jobs.

Example:

```bash
terraform plan -detailed-exitcode
result=$?

if [ "$result" -eq 0 ]; then
  echo "No drift detected"
elif [ "$result" -eq 2 ]; then
  echo "Changes detected. Investigation required."
elif [ "$result" -eq 1 ]; then
  echo "Terraform execution failed."
  exit 1
fi
```

The exit code indicates that Terraform found planned changes. It does not by itself prove that every difference is unauthorized manual drift; configuration changes can also produce a non-empty plan.

## 7.3 moved Blocks

A `moved` block changes a resource's Terraform address without requiring the underlying resource to be destroyed and recreated.

Example:

```hcl
moved {
  from = local_file.app_config
  to   = local_file.service_config
}
```

This is useful when:

- Renaming a resource.
- Moving a resource into a child module.
- Reorganizing Terraform configuration.
- Refactoring large Terraform repositories.

## 7.4 Import Blocks

Import blocks allow existing infrastructure to be associated with Terraform configuration declaratively.

Example:

```hcl
import {
  to = aws_instance.web
  id = "i-0123456789abcdef0"
}
```

An import operation does not automatically guarantee complete or correct HCL configuration. Review the generated or written resource configuration and plan carefully.

## 7.5 terraform state rm

This removes a resource association from Terraform state without destroying the actual infrastructure object.

Example:

```bash
terraform state rm local_file.app_config
```

Use it only when deliberately removing Terraform management of the object or performing a controlled migration.

If the resource remains in configuration but is no longer tracked, a later plan may propose creating another object.

## 7.6 terraform apply -replace

Example:

```bash
terraform apply -replace=aws_instance.web
```

This explicitly requests replacement of a resource.

Always inspect the plan first because replacement can cause downtime or data loss.

---

# 8. Hands-On Lab — Live Drift Detection and Zero-Destroy Refactoring

## Step 1: Create the project directory

```bash
mkdir -p ~/DevOps-Winter-Arc/Week10/day85-terraform-sprint
cd ~/DevOps-Winter-Arc/Week10/day85-terraform-sprint
```

## Step 2: Create main.tf

```hcl
terraform {
  required_providers {
    local = {
      source  = "hashicorp/local"
      version = "~> 2.5"
    }
  }
}

resource "local_file" "app_config" {
  filename = "${path.module}/prod-config.txt"
  content  = "env=prod;version=1.0"
}
```

## Step 3: Initialize Terraform

```bash
terraform init
```

Expected:

```text
Terraform has been successfully initialized!
```

## Step 4: Apply the initial configuration

```bash
terraform apply -auto-approve
```

Expected:

```text
Apply complete! Resources: 1 added, 0 changed, 0 destroyed.
```

Verify:

```bash
cat prod-config.txt
```

Expected:

```text
env=prod;version=1.0
```

## Step 5: Simulate manual drift

```bash
echo "env=prod;version=manual-hotfix" > prod-config.txt
```

Verify:

```bash
cat prod-config.txt
```

Expected:

```text
env=prod;version=manual-hotfix
```

## Step 6: Detect drift

```bash
terraform plan -detailed-exitcode
```

Immediately capture the result:

```bash
echo "Plan exit code: $?"
```

Expected:

```text
Plan exit code: 2
```

This proves Terraform found changes.

## Step 7: Reconcile the drift

```bash
terraform apply -auto-approve
```

Verify:

```bash
cat prod-config.txt
```

Expected:

```text
env=prod;version=1.0
```

Run another plan:

```bash
terraform plan -detailed-exitcode
echo "Plan exit code: $?"
```

Expected:

```text
Plan exit code: 0
```

## Step 8: Rename the Terraform resource

Replace the original resource block with:

```hcl
resource "local_file" "service_config" {
  filename = "${path.module}/prod-config.txt"
  content  = "env=prod;version=1.0"
}

moved {
  from = local_file.app_config
  to   = local_file.service_config
}
```

Keep the existing `terraform` provider configuration.

## Step 9: Verify safe refactoring

```bash
terraform plan
```

Expected message:

```text
local_file.app_config has moved to local_file.service_config
```

Expected plan:

```text
Plan: 0 to add, 0 to change, 0 to destroy.
```

Verify the new address:

```bash
terraform state list
```

Expected:

```text
local_file.service_config
```

Verify the file:

```bash
cat prod-config.txt
```

Expected:

```text
env=prod;version=1.0
```

## Step 10: Capture evidence

```bash
mkdir -p evidence
```

Capture the drift plan and exit code at the time of drift:

```bash
terraform plan -detailed-exitcode \
  > evidence/drift-plan.txt 2>&1
echo "Exit code: $?" | tee evidence/drift-exit-code.txt
```

**Important:** Run this capture during the drift stage, before reconciliation, to record exit code 2. Running it after reconciliation will normally produce exit code 0.

Capture the moved-block plan:

```bash
terraform plan | tee evidence/moved-block-plan.txt
```

Capture state:

```bash
terraform state list | tee evidence/state-list.txt
```

Capture the final file:

```bash
cat prod-config.txt | tee evidence/final-config.txt
```

---

# 9. Six Essential Terraform Production Incident Playbooks

## Scenario 1 — Stuck State Lock

### Problem

Terraform reports that the state is locked.

### Investigation

- Check CI/CD logs.
- Confirm whether another engineer is applying.
- Check for an unfinished Terraform process.
- Inspect backend locking information.

### Resolution

Use:

```bash
terraform force-unlock LOCK_ID
```

Only after verifying no active Terraform operation exists.

Never force-unlock a valid active lock.

## Scenario 2 — Manual Console Drift

### Problem

An engineer changes infrastructure manually outside Terraform.

### Investigation

```bash
terraform plan -detailed-exitcode
```

### Resolution

Two options:

1. Update HCL to adopt the approved manual change.
2. Run Terraform apply to restore the declared configuration.

Review the plan before applying.

## Scenario 3 — Rename Without Destroy

### Problem

A Terraform resource must be renamed or moved into a child module.

### Resolution

Use a `moved` block:

```hcl
moved {
  from = aws_instance.old_name
  to   = aws_instance.new_name
}
```

For a module migration:

```hcl
moved {
  from = aws_instance.web
  to   = module.application.aws_instance.web
}
```

Verify that the plan contains no unintended destruction or replacement.

## Scenario 4 — Corrupted or Lost State

### Problem

Terraform state is missing or corrupted.

### Investigation

- Stop concurrent Terraform operations.
- Check backend availability.
- Inspect S3 versioning.
- Locate the last known good state.
- Preserve a copy of the current state if possible.

### Resolution

Restore the correct state version using the backend recovery process.

If no usable backup exists, reconstruct the state by importing existing infrastructure and validating configuration.

Never overwrite state blindly.

## Scenario 5 — Index Shift with count

### Problem

Removing an item from a list changes resource indexes and causes unwanted recreation.

### Resolution

Migrate to stable `for_each` keys and use explicit `moved` blocks for existing resources where needed.

Review the migration plan before applying.

## Scenario 6 — Secret Leaked in Terraform State

### Problem

A sensitive value appears in Terraform state.

### Resolution

1. Treat the secret as compromised.
2. Rotate or revoke it immediately.
3. Restrict state backend access.
4. Enable encryption and secure transport.
5. Review audit logs.
6. Use Vault or AWS Secrets Manager for runtime secrets.
7. Avoid exposing secrets through outputs and logs.

Remember:

`sensitive = true` does not remove a value from Terraform state.

---

# 10. Multi-Account and Multi-Region Architecture

The assignment includes a scenario involving 20 AWS accounts across two regions.

## Recommended architecture

```text
                 Developer Pull Request
                           |
                           v
                    GitHub Actions
                           |
                +----------+----------+
                |                     |
            fmt/validate          terraform plan
                |                     |
                +----------+----------+
                           |
                    Review / Approval
                           |
                           v
                     OIDC Federation
                           |
                           v
                        AWS STS
                           |
                    IAM AssumeRole
                           |
             +-------------+-------------+
             |                           |
          Account A                   Account B
          /       \                   /       \
      Region 1  Region 2          Region 1  Region 2
          |         |                 |         |
        State A1  State A2          State B1  State B2
```

## Repository structure

```text
terraform-platform/
│
├── modules/
│   ├── network/
│   ├── compute/
│   └── security/
│
├── environments/
│   ├── dev/
│   │   ├── account-a/
│   │   │   ├── ap-south-1/
│   │   │   └── us-east-1/
│   │   └── account-b/
│   │       ├── ap-south-1/
│   │       └── us-east-1/
│   │
│   ├── staging/
│   └── production/
│
└── .github/
    └── workflows/
```

## Design principles

- Separate state by account, region and infrastructure layer.
- Use reusable versioned modules.
- Use S3 remote state with versioning and encryption.
- Enable supported state locking.
- Use GitHub Actions OIDC instead of long-lived AWS access keys.
- Use least-privilege IAM AssumeRole permissions.
- Run Terraform plan on pull requests.
- Require approval before production apply.
- Schedule drift-detection jobs.
- Keep separate environments isolated.

## Provider aliases

Example:

```hcl
provider "aws" {
  region = "ap-south-1"
}

provider "aws" {
  alias  = "dr"
  region = "us-east-1"
}
```

Use the alias when configuring resources for the DR region:

```hcl
resource "aws_s3_bucket" "dr_backup" {
  provider = aws.dr
  bucket   = "company-dr-backup-example"
}
```

The example is illustrative and does not create resources unless applied with suitable credentials and configuration.

---

# 11. Terraform CI/CD Best Practices

A production Terraform pipeline should follow a controlled sequence.

```text
Pull Request
     |
     v
terraform fmt -check
     |
     v
terraform init -backend=false
     |
     v
terraform validate
     |
     v
Security / Policy Checks
     |
     v
Full Backend Initialization
     |
     v
terraform plan
     |
     v
Plan Review
     |
     v
Approval
     |
     v
terraform apply
     |
     v
Audit and Drift Monitoring
```

Important practices:

- Never expose backend credentials.
- Use OIDC authentication.
- Pin provider versions.
- Commit `.terraform.lock.hcl`.
- Use scoped IAM roles.
- Separate plan and apply permissions where appropriate.
- Require human approval for production changes.
- Protect state files.
- Run periodic drift checks.
- Store plan artifacts securely.

`terraform init -backend=false` is useful for validation that does not need remote state. It is not a substitute for full backend initialization in a deployment workflow.

---

# 12. Ten High-Yield Terraform Interview Questions

## Q1. Why does Terraform require a state file?

State maps Terraform resource addresses to real infrastructure objects. It enables Terraform to track resources and calculate changes. Concurrent applies without locking can create conflicting updates and inconsistent state.

## Q2. Why is for_each safer than count?

`count` uses numeric indexes, which can shift when list items are removed. `for_each` uses stable keys, making individual resources easier to manage.

## Q3. How do you rename a resource without destruction?

Use a `moved` block to map the old resource address to the new address, then verify the plan shows no unwanted replacement.

## Q4. Workspaces vs separate environment directories?

Workspaces share configuration across multiple state instances. Separate directories are generally clearer when environments differ significantly in architecture, permissions or lifecycle.

## Q5. How would you manage 20 AWS accounts across two regions?

Use reusable modules, isolated state per account/region/layer, provider configurations, OIDC authentication, scoped IAM roles, plan-on-PR and gated production applies.

## Q6. What does detailed-exitcode return?

- 0: no changes.
- 1: error.
- 2: changes detected.

It can support automated drift detection.

## Q7. Does sensitive=true hide secrets from state?

No. It primarily controls display behavior. Protect state using encryption, restricted IAM access and secure backend configuration. Use an external secrets manager for runtime secrets.

## Q8. Backend=false vs full terraform init?

`terraform init -backend=false` initializes providers and modules without initializing the configured backend. Full initialization connects Terraform to its configured state backend.

## Q9. How do you deploy across two AWS regions?

Use provider aliases or separate root modules and state. Assign regional resources to the correct provider configuration.

## Q10. What are the risks of ignore_changes and state rm?

`ignore_changes` can hide drift. `terraform state rm` removes Terraform's association without destroying the actual object, potentially leaving it unmanaged.

---

# 13. Validation Commands

Navigate to the project:

```bash
cd ~/DevOps-Winter-Arc/Week10/day85-terraform-sprint
```

Check Terraform version:

```bash
terraform version
```

Format:

```bash
terraform fmt -recursive
```

Validate:

```bash
terraform validate
```

Inspect plan:

```bash
terraform plan
```

Check state:

```bash
terraform state list
```

Inspect resource:

```bash
terraform state show local_file.service_config
```

Inspect project files:

```bash
ls -lh
ls -lh evidence/
```

Count documentation lines:

```bash
wc -l *.md
```

---

# 14. Day 85 Submission Checklist

## Practical Lab

- [ ] Created `day85-terraform-sprint`.
- [ ] Created initial `main.tf`.
- [ ] Ran `terraform init`.
- [ ] Applied initial configuration.
- [ ] Verified `prod-config.txt`.
- [ ] Simulated manual drift.
- [ ] Ran `terraform plan -detailed-exitcode`.
- [ ] Captured actual exit code 2.
- [ ] Reconciled drift.
- [ ] Verified exit code 0 after reconciliation.
- [ ] Renamed the resource using `moved`.
- [ ] Verified `has moved to`.
- [ ] Verified 0 additions and 0 destructions.
- [ ] Verified the new state address.

## Documentation and Interview Practice

- [ ] Created `README.md`.
- [ ] Created `notes.md`.
- [ ] Reviewed state and backend concepts.
- [ ] Reviewed modules and lifecycle.
- [ ] Reviewed `count` vs `for_each`.
- [ ] Reviewed drift and safe refactoring.
- [ ] Reviewed multi-account architecture.
- [ ] Rehearsed six production playbooks.
- [ ] Answered all ten interview questions aloud.
- [ ] Recorded weak answers.

## Cleanup

- [ ] Captured all evidence.
- [ ] Ran `terraform destroy -auto-approve`.
- [ ] Verified `prod-config.txt` was removed.
- [ ] Kept evidence files.
- [ ] Did not commit Terraform state.
- [ ] Did not commit secret `.tfvars` files.

---

# 15. Cost and Safety Notes

Day 85 uses only Terraform's Local Provider.

No AWS infrastructure is required.

Do not create:

- EC2 instances.
- VPCs.
- S3 buckets.
- NAT Gateways.
- RDS databases.
- EKS clusters.

The lab can be completed locally without cloud charges.

**Important security practices:**

- Never commit `terraform.tfstate`.
- Never commit state backups.
- Never commit secret `.tfvars` files.
- Protect remote state with encryption and restricted access.
- Do not force-unlock active Terraform operations.
- Always inspect plans before applying.
- Capture evidence before cleanup.

---

# 16. Final Learning Summary

Day 85 develops practical Terraform and IaC interview skills.

The most important concepts are:

1. Terraform state and remote backends.
2. State locking and collaboration.
3. Infrastructure drift.
4. `terraform plan -detailed-exitcode`.
5. Safe refactoring with `moved`.
6. `count` vs `for_each`.
7. Terraform modules and versioning.
8. Lifecycle rules.
9. Import and state recovery.
10. Multi-account and multi-region architecture.
11. OIDC and IAM AssumeRole.
12. CI/CD plan and apply workflows.
13. Sensitive state protection.
14. Production Terraform incident response.

## Final Takeaway

**Plan every change. Protect the state. Refactor without fear.**

A strong Terraform engineer does not simply know how to run `terraform apply`.

A strong engineer understands:

- How state tracks infrastructure.
- How to detect and handle drift.
- How to prevent concurrent state operations.
- How to refactor without destroying resources.
- How to recover from state failures.
- How to protect sensitive data.
- How to scale Terraform across multiple accounts and regions.
- How to build safe and auditable CI/CD pipelines.

---

<div align="center">

**DEVOPS WINTER ARC — DAY 85/90**

*TERRAFORM & IaC INTERVIEW SPRINT*

**Plan every change. Protect the state. Refactor without fear.**

</div>
