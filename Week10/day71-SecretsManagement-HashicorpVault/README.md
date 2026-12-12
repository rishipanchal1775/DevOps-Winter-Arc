# Day 71 — Secrets Management with HashiCorp Vault

**DevOps Winter Arc | Week 10 | Day 71/90**

**Topic:** Centralized Secrets, KV v2 Versioning & Least-Privilege Policies

---

## 1. Introduction

Day 71 focuses on managing application secrets securely using **HashiCorp Vault**.

Applications need sensitive information such as:

- Database usernames and passwords.
- API keys.
- Authentication tokens.
- Cloud credentials.
- Encryption keys.

Storing these values directly in source code, `.env` files committed to Git, or plain Kubernetes YAML files creates security risks.

HashiCorp Vault provides centralized secret storage, access control, versioning, and secret-management capabilities.

In this practical lab, Vault is deployed locally using Docker Compose. We use the KV v2 secrets engine to store versioned application credentials, create an HCL policy, and generate a restricted token.

The entire lab runs locally. No AWS resources or cloud charges are required.

## 2. Objectives

The main objectives of Day 71 are:

1. Understand why application secrets must be managed securely.
2. Understand HashiCorp Vault architecture.
3. Deploy a local Vault server using Docker Compose.
4. Store application secrets using the KV v2 secrets engine.
5. Create multiple versions of a secret.
6. Inspect secret version history.
7. Create an HCL policy with least-privilege permissions.
8. Generate a short-lived scoped Vault token.
9. Verify that permitted secret access succeeds.
10. Verify that restricted secret access and writes are denied.
11. Understand static and dynamic secrets.
12. Understand how Kubernetes Pods authenticate to Vault without hardcoded Vault tokens.

## 3. Concepts Covered

### 3.1 Why Do We Need Secret Management?

Secrets are sensitive values required by applications to communicate with databases, APIs, and other services.

Examples:

```text
DB_USER=orders_svc
DB_PASSWORD=database-password
API_KEY=application-api-key
AWS_ACCESS_KEY_ID=example-access-key
```

Storing these values insecurely can expose credentials to unauthorized users.

Common insecure practices include:

- Committing passwords to GitHub.
- Hardcoding API keys in source code.
- Including secrets in Docker images.
- Sharing one credential across multiple applications.
- Using unrestricted administrator credentials.

A secrets manager centralizes storage and controls which identities can access specific secrets.

### 3.2 Problems with Plain Kubernetes Secrets

Kubernetes Secret objects are useful for storing sensitive configuration, but base64 encoding is not encryption.

For example:

```yaml
apiVersion: v1
kind: Secret
metadata:
  name: database-secret
type: Opaque
data:
  password: cGFzc3dvcmQ=
```

The value is base64-encoded, which can easily be decoded.

Kubernetes Secrets are stored in etcd, so additional security controls are important:

- Enable encryption at rest.
- Restrict access using RBAC.
- Secure the etcd datastore.
- Avoid committing Secret manifests containing real credentials.
- Use an external secrets-management solution when appropriate.

### 3.3 What Is HashiCorp Vault?

HashiCorp Vault is a centralized secrets-management system.

It provides:

- Secure secret storage.
- Authentication.
- Authorization through policies.
- Secret versioning.
- Dynamic credential generation.
- Secret leasing and revocation.
- Audit logging.

Vault allows applications and users to access only the secrets for which they have permission.

### 3.4 Vault Architecture

Important components:

| Component | Purpose |
|---|---|
| Storage Backend | Stores Vault's encrypted data. |
| Encryption Barrier | Protects access to stored data. |
| Seal/Unseal | Controls whether Vault can access protected data. |
| Authentication | Verifies the identity requesting access. |
| Policies | Define permitted operations. |
| Audit Logs | Record Vault API activity for security monitoring. |
| Secrets Engines | Store, generate, or manage secrets. |

### 3.5 Seal and Unseal

Vault uses a seal mechanism to protect its encrypted storage.

**Sealed state:**
- Vault cannot access protected secret data.
- Requests requiring access to protected data cannot be served normally.

**Unsealed state:**
- Vault can access its protected storage.
- Authenticated users can perform permitted operations.

Production Vault deployments must have a secure unseal strategy, such as key shares or auto-unseal.

### 3.6 Secrets Engines

Vault supports different secrets engines.

| Engine | Purpose |
|---|---|
| KV v2 | Stores static secrets and maintains versions. |
| Dynamic Secrets | Generates temporary credentials on demand. |

KV v2 is used in this lab.

## 4. Static Secrets vs Dynamic Secrets

### Static Secrets — KV v2

Static secrets are stored values that remain available until they are updated, deleted, or otherwise managed.

Example:

```text
db_user = orders_svc
db_pass = temp-v1-pass
```

When the password changes, KV v2 can retain the previous version.

Advantages:

- Easy to understand and manage.
- Supports secret version history.
- Useful for application configuration and manually managed credentials.

Limitation:

- Credentials remain valid until changed or revoked through the relevant system.
- Periodic rotation is still necessary.

### Dynamic Secrets

Dynamic secrets are generated on demand.

For example, Vault can generate temporary database credentials for an application.

```text
username = generated-user
password = temporary-password
TTL = 1 hour
```

Advantages:

- Unique credentials can be generated for individual consumers.
- Credentials have limited lifetimes.
- Leases can be revoked.
- Reduces dependence on long-lived shared passwords.

### Comparison

| Feature | KV v2 Static Secrets | Dynamic Secrets |
|---|---|---|
| Generation | Stored manually or by an application | Generated on demand |
| Versioning | Supports versions | Uses leases for issued credentials |
| Lifetime | Remain until changed or deleted | Have a configured TTL |
| Revocation | Change or delete the stored secret | Lease can be revoked |
| Example | Application database password | Temporary database credentials |

Dynamic secrets are particularly useful for database access because they reduce exposure from long-lived shared credentials.

## 5. Vault Authentication Methods

Vault supports multiple authentication methods.

| Method | Description |
|---|---|
| Tokens | Authenticates using Vault tokens. |
| AppRole | Machine-oriented authentication commonly used by applications and automation. |
| OIDC | Integrates with identity providers for user authentication. |
| Kubernetes Auth | Uses Kubernetes ServiceAccount JWTs to authenticate Pods. |

The practical exercise uses a Vault token.

Kubernetes Auth is covered conceptually in the assignment.

## 6. HCL Policies and Least Privilege

HCL stands for HashiCorp Configuration Language.

Vault policies use HCL to define which paths an identity can access and which operations it can perform.

Common capabilities:

| Capability | Meaning |
|---|---|
| read | Read secret data. |
| create | Create data at a path. |
| update | Update data. |
| delete | Delete data. |
| list | List available paths. |
| deny | Explicitly deny access. |

Vault follows a default-deny authorization model: access is not granted unless a policy permits it.

The principle of least privilege means giving an application only the permissions it needs.

For example, an application that only reads database credentials should not receive permission to modify or delete them.

---

# 7. Practical Lab — Local Vault Server

## 7.1 Prerequisites

Required tools:

- Linux or Ubuntu terminal.
- Docker.
- Docker Compose.

Check Docker:

```bash
docker --version
```

Check Docker Compose:

```bash
docker compose version
```

Verify Docker is running:

```bash
docker ps
```

## 7.2 Create the Project Directory

Commands:

```bash
cd ~/DevOps-Winter-Arc/Week10

mkdir -p day71-vault-secrets

cd day71-vault-secrets
```

Verify:

```bash
pwd
ls -la
```

## 7.3 Create docker-compose.yml

Create the file:

```bash
nano docker-compose.yml
```

Configuration:

```yaml
services:
  vault:
    image: hashicorp/vault:1.17
    container_name: day71-vault
    ports:
      - "8200:8200"
    environment:
      - VAULT_DEV_ROOT_TOKEN_ID=root-dev-token
      - VAULT_DEV_LISTEN_ADDRESS=0.0.0.0:8200
    cap_add:
      - IPC_LOCK
```

Save the file using:

- Ctrl + O
- Enter
- Ctrl + X

### Explanation

| Configuration | Explanation |
|---|---|
| `services` | Defines services managed by Docker Compose. |
| `vault` | Name of the Vault service. |
| `image` | Uses the HashiCorp Vault 1.17 image. |
| `container_name` | Names the container `day71-vault`. |
| `8200:8200` | Maps host port 8200 to container port 8200. |
| `VAULT_DEV_ROOT_TOKEN_ID` | Sets the development root token. |
| `VAULT_DEV_LISTEN_ADDRESS` | Makes Vault listen on port 8200. |
| `IPC_LOCK` | Allows Vault to use memory-locking functionality. |

**Security warning:** This configuration uses development mode, an easy-to-use root token, and no production TLS configuration. It is strictly for local learning.

## 7.4 Validate Docker Compose

Run:

```bash
docker compose config
```

This checks the Compose configuration and displays the rendered configuration.

## 7.5 Start Vault

Run:

```bash
docker compose up -d
```

Verify:

```bash
docker ps
```

The container should be visible:

```text
day71-vault
```

Check logs:

```bash
docker logs day71-vault
```

Vault should start successfully.

Vault's local address:

```text
http://localhost:8200
```

## 8. Verify Vault Status

Run:

```bash
docker exec \
  -e VAULT_ADDR=http://127.0.0.1:8200 \
  day71-vault \
  vault status
```

Expected important values:

```text
Initialized: true
Sealed: false
Storage Type: inmem
```

### Explanation

- `Initialized: true` means Vault has been initialized.
- `Sealed: false` means Vault is unsealed.
- `Storage Type: inmem` means the development server uses in-memory storage.

The development server automatically initializes and unseals Vault.

## 9. Store and Version Secrets Using KV v2

KV v2 stores key-value secrets and maintains their version history.

We will create two versions of the same application secret.

### 9.1 Store Version 1

Run:

```bash
docker exec \
  -e VAULT_ADDR=http://127.0.0.1:8200 \
  -e VAULT_TOKEN=root-dev-token \
  day71-vault \
  vault kv put secret/orders-app \
  db_user=orders_svc \
  db_pass=temp-v1-pass
```

Expected result:

```text
======= Secret Path =======
secret/data/orders-app

======= Metadata =======
Version    1
```

This creates the first version.

### Explanation

- `VAULT_ADDR` specifies the Vault server address.
- `VAULT_TOKEN` provides authentication.
- `vault kv put` writes a secret.
- `secret/orders-app` is the secret path.
- `db_user` and `db_pass` are the stored values.

### 9.2 Store Version 2

Update the password:

```bash
docker exec \
  -e VAULT_ADDR=http://127.0.0.1:8200 \
  -e VAULT_TOKEN=root-dev-token \
  day71-vault \
  vault kv put secret/orders-app \
  db_user=orders_svc \
  db_pass=temp-v2-pass
```

Expected result:

```text
======= Metadata =======
Version    2
```

Vault now has two versions of the application secret.

Version 1:

```text
db_pass = temp-v1-pass
```

Version 2:

```text
db_pass = temp-v2-pass
```

### 9.3 Store the Restricted Admin Secret

Run:

```bash
docker exec \
  -e VAULT_ADDR=http://127.0.0.1:8200 \
  -e VAULT_TOKEN=root-dev-token \
  day71-vault \
  vault kv put secret/admin/billing \
  api_key=restricted-demo-key
```

This creates a separate secret:

```text
secret/admin/billing
```

We will use this secret to test access restrictions.

### 9.4 Inspect Secret Version History

Run:

```bash
docker exec \
  -e VAULT_ADDR=http://127.0.0.1:8200 \
  -e VAULT_TOKEN=root-dev-token \
  day71-vault \
  vault kv metadata get secret/orders-app
```

Verify that the metadata shows:

- Version 1.
- Version 2.
- Current version 2.

This proves that KV v2 has maintained the secret history.

### 9.5 Read the Latest Secret

Run:

```bash
docker exec \
  -e VAULT_ADDR=http://127.0.0.1:8200 \
  -e VAULT_TOKEN=root-dev-token \
  day71-vault \
  vault kv get secret/orders-app
```

The latest secret should contain:

```text
db_user = orders_svc
db_pass = temp-v2-pass
```

### 9.6 Read the Previous Version

Run:

```bash
docker exec \
  -e VAULT_ADDR=http://127.0.0.1:8200 \
  -e VAULT_TOKEN=root-dev-token \
  day71-vault \
  vault kv get -version=1 secret/orders-app
```

The previous password should be:

```text
temp-v1-pass
```

This demonstrates KV v2 version retrieval.

---

# 10. Create the HCL Least-Privilege Policy

## 10.1 Create app-read-policy.hcl

Run:

```bash
nano app-read-policy.hcl
```

Paste:

```hcl
# Allow read-only access ONLY to the orders-app secret in KV v2
path "secret/data/orders-app" {
  capabilities = ["read"]
}

# Explicitly deny access to admin secrets
path "secret/data/admin/*" {
  capabilities = ["deny"]
}
```

Save and exit.

## 10.2 Understand the Policy

### First rule

```hcl
path "secret/data/orders-app" {
  capabilities = ["read"]
}
```

This grants read-only access to the `orders-app` secret.

The path contains `data` because KV v2 uses a data API path for reading and writing secret values.

The token can read the secret but does not receive write or delete permission from this rule.

### Second rule

```hcl
path "secret/data/admin/*" {
  capabilities = ["deny"]
}
```

This explicitly denies access to admin secrets under the specified path.

The asterisk represents paths below `admin/`.

### Policy behavior

| Operation | Expected behavior |
|---|---|
| Read `secret/orders-app` | Allowed |
| Read `secret/admin/billing` | Denied |
| Write `secret/orders-app` | Denied |

## 11. Load the Policy into Vault

First, copy the HCL file into the container:

```bash
docker cp app-read-policy.hcl day71-vault:/tmp/app-read-policy.hcl
```

Then upload the policy:

```bash
docker exec \
  -e VAULT_ADDR=http://127.0.0.1:8200 \
  -e VAULT_TOKEN=root-dev-token \
  day71-vault \
  vault policy write app-read /tmp/app-read-policy.hcl
```

Expected result:

```text
Success! Uploaded policy: app-read
```

Verify:

```bash
docker exec \
  -e VAULT_ADDR=http://127.0.0.1:8200 \
  -e VAULT_TOKEN=root-dev-token \
  day71-vault \
  vault policy read app-read
```

The policy should display the two path rules.

## 12. Generate a Scoped Vault Token

We now create a short-lived token attached to the `app-read` policy.

Run:

```bash
docker exec \
  -e VAULT_ADDR=http://127.0.0.1:8200 \
  -e VAULT_TOKEN=root-dev-token \
  day71-vault \
  vault token create -policy=app-read -ttl=15m
```

Vault generates a token.

The output includes:

- Token value.
- Token accessor.
- Token duration.
- Attached policies.

The token should have a TTL of 15 minutes.

**Important:** Copy the generated token securely. Never publish its actual value in GitHub, screenshots, or public documentation.

### Why use a scoped token?

The root token has broad administrative privileges.

Applications should not use root tokens because a leaked root token could expose the entire Vault environment.

A scoped token receives only the permissions required by its attached policies.

---

# 13. Test Scoped Token Access

This is the most important practical section of Day 71.

We will verify three conditions using the same generated scoped token.

Replace `YOUR_SCOPED_TOKEN` with the token generated in the previous step.

Do not use the root token for these tests.

## 13.1 Test 1 — Read the Application Secret

Command:

```bash
docker exec \
  -e VAULT_ADDR=http://127.0.0.1:8200 \
  -e VAULT_TOKEN=YOUR_SCOPED_TOKEN \
  day71-vault \
  vault kv get secret/orders-app
```

Expected result:

```text
====== Secret Path ======
secret/data/orders-app

Data
----
db_pass    temp-v2-pass
db_user    orders_svc
```

<badge color="success">Expected: Access allowed</badge>

Explanation:

The token has read permission for `secret/data/orders-app`, so Vault allows the operation.

## 13.2 Test 2 — Read the Restricted Admin Secret

Command:

```bash
docker exec \
  -e VAULT_ADDR=http://127.0.0.1:8200 \
  -e VAULT_TOKEN=YOUR_SCOPED_TOKEN \
  day71-vault \
  vault kv get secret/admin/billing
```

Expected result:

```text
Error reading secret/data/admin/billing:
Code: 403
Errors:
* permission denied
```

<badge color="success">Expected: Access denied</badge>

Explanation:

The HCL policy explicitly denies access to admin secrets.

Vault returns HTTP 403 because the token is not authorized to read that path.

## 13.3 Test 3 — Attempt to Write the Application Secret

Command:

```bash
docker exec \
  -e VAULT_ADDR=http://127.0.0.1:8200 \
  -e VAULT_TOKEN=YOUR_SCOPED_TOKEN \
  day71-vault \
  vault kv put secret/orders-app \
  db_user=orders_svc \
  db_pass=unauthorized-change
```

Expected result:

```text
Error writing data to secret/data/orders-app:
Code: 403
Errors:
* permission denied
```

<badge color="success">Expected: Write denied</badge>

Explanation:

The policy grants only `read` permission for the application secret.

It does not grant `create` or `update` permission.

Vault therefore rejects the write request.

### Final Access Verification

| Test | Expected result |
|---|---|
| Read application secret | Allowed |
| Read admin secret | Denied |
| Write application secret | Denied |

These tests demonstrate least-privilege access control.

---

# 14. Delivering Vault Secrets to Kubernetes Pods

Applications running in Kubernetes need a secure way to authenticate to Vault and retrieve their secrets.

A Vault token should not be hardcoded into a Docker image.

The assignment covers Kubernetes Auth.

## 14.1 Kubernetes Auth Workflow

The authentication process:

1. A Kubernetes Pod runs using a ServiceAccount.
2. Kubernetes provides a ServiceAccount JWT.
3. The Pod presents the JWT to Vault.
4. Vault validates the JWT using Kubernetes authentication configuration.
5. Vault maps the authenticated identity to a configured role.
6. The role associates the identity with Vault policies.
7. Vault issues a restricted Vault token.
8. The application retrieves the secrets allowed by its policies.

This avoids hardcoding a long-lived Vault root token inside an application image.

## 14.2 Vault Agent Sidecar Injector

Vault Agent Sidecar Injector adds a Vault Agent sidecar to a Kubernetes Pod.

The agent:

- Authenticates with Vault.
- Retrieves permitted secrets.
- Can render secrets into files.
- Helps applications consume secrets without embedding credentials in images.

## 14.3 External Secrets Operator (ESO)

External Secrets Operator retrieves secrets from an external secrets provider such as Vault and synchronizes them into Kubernetes Secret objects.

Applications can then consume those Kubernetes Secrets through environment variables or mounted volumes.

### Vault Agent vs ESO

| Feature | Vault Agent Sidecar Injector | External Secrets Operator |
|---|---|---|
| Main function | Retrieves and renders secrets in a Pod | Synchronizes external secrets into Kubernetes Secrets |
| Delivery | Files or rendered templates | Kubernetes Secret objects |
| Authentication | Can use Kubernetes Auth | Uses configured provider authentication |
| Application integration | Application reads rendered files | Application consumes Kubernetes Secrets |

Both approaches can be useful, depending on application requirements and security architecture.

---

# 15. Secrets Management Approaches

The assignment compares three approaches.

| Approach | How Secrets Are Handled | Security Posture and Trade-Off |
|---|---|---|
| Plain Kubernetes Secrets | Base64-encoded YAML stored in etcd | Easy to use, but base64 is not encryption and committing secrets to Git is risky. |
| Vault KV v2 (Static) | Encrypted at rest, versioned, policy-gated, and audited | Strong centralized governance, but credentials still require periodic rotation. |
| Vault Dynamic Secrets | Generated on demand per Pod with short TTL and auto-revocation | Stronger security because there are no shared static passwords and leaked credentials expire quickly. |

---

# 16. Interview Questions and Answers

### Q1. Why are default Kubernetes Secret objects not considered secure on their own?

Kubernetes Secret values are base64-encoded, not encrypted by base64 itself.

Secret objects are stored in etcd, so encryption at rest, RBAC, and secure etcd access are necessary.

### Q2. What is the difference between Vault dev mode and a production Vault cluster?

Vault dev mode is intended for learning and testing.

| Dev Mode | Production |
|---|---|
| In-memory storage | Persistent storage |
| Simple development root token | Secure authentication and restricted policies |
| No TLS by default | TLS configured |
| Automatically initialized and unsealed | Secure initialization and unsealing strategy |
| Temporary data | Persistent data with backups |
| Not production safe | Designed for operational use |

### Q3. What is the Vault seal/unseal process, and how does auto-unseal with AWS KMS work?

Sealing locks Vault's encryption barrier and prevents access to protected data.

Unsealing allows Vault to access its protected storage.

With AWS KMS auto-unseal, Vault uses AWS KMS to protect and unwrap seal key material, enabling Vault to unseal without manually entering key shares.

### Q4. Explain the difference between static secrets and dynamic secrets in Vault. Why are dynamic secrets preferred for databases?

Static secrets are stored values that remain available until changed or deleted.

Dynamic secrets are generated when requested and have limited lifetimes through leases and TTLs.

Dynamic secrets are useful for databases because they reduce the use of long-lived shared credentials and can be revoked when no longer required.

### Q5. Why should the Vault root token never be used by applications or CI/CD pipelines?

The root token has extremely broad privileges.

If compromised, it could expose sensitive secrets and allow unauthorized administrative operations.

Applications and automation should use restricted policies and short-lived tokens.

### Q6. How does Kubernetes Auth in Vault allow a Pod to retrieve secrets securely using its ServiceAccount?

Vault validates the Pod's ServiceAccount JWT, identifies its configured role, associates the role with policies, and issues a restricted Vault token.

The Pod then uses that token to retrieve authorized secrets.

### Q7. Compare Vault Agent Sidecar Injector with External Secrets Operator.

Vault Agent Sidecar Injector retrieves secrets and can render them into files inside the Pod.

External Secrets Operator retrieves secrets from Vault and synchronizes them into Kubernetes Secret objects.

The choice depends on how applications are designed to consume credentials.

---

# 17. Troubleshooting

### Problem 1: Docker is not running

Check:

```bash
docker ps
```

If Docker is unavailable, start the Docker service on your Linux system and retry.

### Problem 2: Docker Compose configuration error

Run:

```bash
docker compose config
```

Check:

- YAML indentation.
- Correct spaces.
- Service names.
- Port mappings.
- Environment variable formatting.

### Problem 3: Vault container is not running

Check:

```bash
docker ps -a
```

Inspect logs:

```bash
docker logs day71-vault
```

### Problem 4: Vault status command fails

Check the container:

```bash
docker ps
```

Verify the address:

```text
http://127.0.0.1:8200
```

Run the status command again:

```bash
docker exec \
  -e VAULT_ADDR=http://127.0.0.1:8200 \
  day71-vault \
  vault status
```

### Problem 5: Permission denied when reading a secret

Check:

- Whether the correct scoped token is being used.
- Whether the token has the `app-read` policy.
- Whether the secret path is correct.
- Whether the token has expired.
- Whether the HCL policy was uploaded successfully.

### Problem 6: Permission denied when writing a secret

This is expected when using the restricted token.

The policy grants only read access to the application secret.

A write attempt should return HTTP 403.

---

# 18. Submission Checklist

The Day 71 assignment requires the following deliverables:

- [ ] `docker-compose.yml`
- [ ] `app-read-policy.hcl`
- [ ] Output of `vault kv metadata get secret/orders-app` showing versions 1 and 2.
- [ ] Terminal output showing the scoped token successfully reading `secret/orders-app`.
- [ ] Terminal output showing the same scoped token receiving permission denied on `secret/admin/billing`.
- [ ] Explanation of static secrets vs dynamic secrets with leases and TTLs.
- [ ] Explanation of how Kubernetes Pods authenticate to Vault without hardcoding a Vault token in the container image.

Suggested project structure:

```text
day71-vault-secrets/
│
├── docker-compose.yml
├── app-read-policy.hcl
├── README.md
│
└── evidence/
    ├── vault-status.png
    ├── secret-version-history.png
    ├── scoped-token-read.png
    ├── admin-access-denied.png
    └── write-access-denied.png
```

Do not include real credentials, the root token, or the generated scoped token in your GitHub repository.

The sample values used in this lab are demonstration credentials only.

---

# 19. Cleanup

After collecting all required evidence, stop and remove the local Vault environment.

Run:

```bash
docker compose down -v
```

This removes:

- The Vault container.
- The Compose-managed network.
- Compose-managed volumes.

Verify:

```bash
docker ps -a
```

The `day71-vault` container should no longer be present.

Keep your local project files:

```text
docker-compose.yml
app-read-policy.hcl
README.md
```

**Important:** Vault development mode stores data in memory. Stopping and removing the container destroys the lab's secret data. Do not run cleanup before collecting your evidence.

This lab uses local Docker resources only. No AWS resources or cloud charges are involved.

---

# 20. Key Learnings

Through Day 71, I learned:

1. Why secrets should not be committed to Git.
2. Why base64 encoding is not encryption.
3. How HashiCorp Vault centralizes secrets management.
4. How to deploy Vault locally using Docker Compose.
5. How KV v2 stores multiple versions of a secret.
6. How to inspect secret version history.
7. How to write HCL policies.
8. How Vault uses default-deny authorization.
9. How to create short-lived scoped tokens.
10. How to enforce least-privilege access.
11. How to deny unauthorized secret reads and writes.
12. How Kubernetes ServiceAccount JWTs can authenticate Pods to Vault.
13. The difference between Vault Agent Sidecar Injector and External Secrets Operator.
14. The difference between static and dynamic secrets.
15. Why dynamic secrets and automatic rotation improve security.

# 21. Conclusion

Day 71 demonstrated how to manage application secrets securely using HashiCorp Vault.

Vault was deployed locally using Docker Compose. The KV v2 secrets engine was used to store and version application credentials. An HCL policy was created to allow read-only access to a specific application secret while denying access to restricted admin secrets.

A short-lived scoped token was generated and used to demonstrate least-privilege access.

The lab also covered Kubernetes authentication, Vault Agent Sidecar Injector, External Secrets Operator, dynamic secrets, leases, and TTLs.

The key security principle is:

**Centralize secrets. Enforce least privilege. Rotate automatically.**
