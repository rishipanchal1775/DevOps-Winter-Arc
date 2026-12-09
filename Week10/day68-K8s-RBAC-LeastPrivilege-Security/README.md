# Day 68 — Kubernetes RBAC & Least-Privilege Security

## Assignment: ServiceAccounts, Roles, RoleBindings & Access Auditing

---

# 1. Introduction

Day 68 focuses on Kubernetes security, Role-Based Access Control (RBAC), ServiceAccounts, and least-privilege access management.

In Kubernetes, applications and users interact with the Kubernetes API server to perform operations such as:

- Reading Pods.
- Creating Deployments.
- Viewing application logs.
- Accessing Secrets.
- Modifying Kubernetes resources.
- Deleting workloads.

Not every user or application should have permission to perform all these actions.

For example, a monitoring application may only need permission to read Pods and their logs. It should not automatically receive permission to delete Pods, access Secrets, or modify Deployments.

Kubernetes RBAC provides a way to control these permissions.

The main objective of Day 68 is to create a dedicated ServiceAccount, grant it restricted permissions through a Role and RoleBinding, harden a Pod using securityContext settings, and verify permissions using `kubectl auth can-i`.

The practical lab runs on an existing local Kubernetes cluster such as kind or minikube. No AWS EKS resources or cloud charges are required.

## Objectives

By completing Day 68, we will:

- Understand Kubernetes API request flow.
- Understand Authentication, Authorization, and Admission Control.
- Learn Kubernetes RBAC.
- Understand Role, ClusterRole, RoleBinding, and ClusterRoleBinding.
- Understand RBAC rules and permissions.
- Learn the principle of least privilege.
- Create a dedicated ServiceAccount.
- Create a namespace-scoped Role.
- Connect the ServiceAccount to the Role using a RoleBinding.
- Audit permissions using `kubectl auth can-i`.
- Understand why wildcard permissions and `cluster-admin` should be avoided.
- Disable automatic ServiceAccount token mounting.
- Harden a Pod using securityContext settings.
- Run a container as a non-root user.
- Disable privilege escalation.
- Drop unnecessary Linux capabilities.
- Verify the security configuration.
- Clean up the lab namespace.

---

# 2. Understanding Kubernetes Security

## 2.1 What Is Kubernetes Security?

Kubernetes security involves protecting the cluster, workloads, applications, resources, and communication between components.

A Kubernetes cluster contains multiple resources, including:

- Pods.
- Deployments.
- Services.
- ConfigMaps.
- Secrets.
- Namespaces.
- ServiceAccounts.
- Nodes.

Different users and applications need different levels of access to these resources.

For example:

A developer may need permission to view application Pods and logs but should not necessarily be able to delete production workloads.

Similarly, an application running inside a Pod may need access to the Kubernetes API, but it should not automatically receive administrative permissions.

Kubernetes provides authentication, authorization, admission control, and security configuration mechanisms to enforce these boundaries.

## 2.2 Why Is Kubernetes RBAC Important?

Without proper access control, users or applications may receive more permissions than they actually need.

This creates security risks such as:

- Unauthorized Pod deletion.
- Unauthorized Secret access.
- Modification of Deployments.
- Access to resources in other namespaces.
- Privilege escalation.
- Lateral movement within a cluster.

RBAC helps prevent these problems by defining which identities can perform which actions on which resources.

---

# 3. Kubernetes API Request Flow

When a user or application sends a request to the Kubernetes API server, the request passes through important security stages.

The three concepts covered in Day 68 are:

1. Authentication.
2. Authorization.
3. Admission Control.

## 3.1 Authentication — Who Are You?

Authentication identifies the user or application making the request.

It verifies the identity of the requester.

Examples include:

- Kubernetes users.
- ServiceAccounts.
- Other configured authentication mechanisms.

For example, a Pod may use a ServiceAccount identity to communicate with the Kubernetes API server.

Authentication answers:

**Who is making this request?**

## 3.2 Authorization — What Are You Allowed to Do?

Authorization determines whether the authenticated identity has permission to perform the requested action.

Kubernetes RBAC is one authorization mechanism.

For example:

A ServiceAccount may be allowed to:

- Get Pods.
- List Pods.
- Watch Pods.

But it may not be allowed to:

- Delete Pods.
- Read Secrets.
- Create Deployments.

Authorization answers:

**What actions can this identity perform?**

## 3.3 Admission Control — Should This Request Be Accepted?

Admission Control validates or modifies API requests after authentication and authorization.

It can enforce additional policies before an object is stored in the cluster.

For example, an admission policy may reject a Pod that violates security requirements.

Admission Control answers:

**Does this request satisfy the cluster's admission policies?**

## 3.4 Difference Between the Three

| Security Stage | Main Question | Purpose |
|---|---|---|
| Authentication | Who are you? | Identifies the requester |
| Authorization | What can you do? | Checks permissions |
| Admission Control | Should this request be accepted? | Validates or modifies the request |

### Example

Suppose a developer attempts to create a Pod.

1. Authentication identifies the developer.
2. Authorization checks whether the developer can create Pods in the namespace.
3. Admission Control checks whether the Pod satisfies applicable security policies.
4. If the request passes the required checks, Kubernetes processes it.

These stages work together to secure Kubernetes API operations.

---

# 4. Understanding RBAC

## 4.1 What Is RBAC?

RBAC stands for Role-Based Access Control.

It controls who can perform which actions on Kubernetes resources.

RBAC uses identities, permissions, and bindings.

For example:

A monitoring application needs read-only access to Pods.

Instead of giving it administrator access, we create a Role that allows only:

- `get`
- `list`
- `watch`

We then connect that Role to a dedicated ServiceAccount using a RoleBinding.

This follows the principle of least privilege.

## 4.2 The Four Core RBAC Objects

Kubernetes RBAC has four important objects:

1. Role.
2. ClusterRole.
3. RoleBinding.
4. ClusterRoleBinding.

### A. Role

A Role defines permissions within one namespace.

Example:

```yaml
apiVersion: rbac.authorization.k8s.io/v1
kind: Role
metadata:
  name: pod-reader-role
  namespace: dev-secure
rules:
  - apiGroups: [""]
    resources: ["pods"]
    verbs: ["get", "list", "watch"]
```

This Role allows the specified actions on Pods inside `dev-secure`.

It does not automatically grant permissions in other namespaces.

### B. ClusterRole

A ClusterRole defines permissions that can be used at cluster scope or reused across namespaces.

It can define permissions for cluster-scoped resources such as:

- Nodes.
- PersistentVolumes.

It can also define reusable permissions for namespaced resources.

ClusterRoles are useful when multiple namespaces need the same permission rules.

### C. RoleBinding

A RoleBinding grants a Role or ClusterRole to a subject within one namespace.

Subjects can include:

- Users.
- Groups.
- ServiceAccounts.

For example, a RoleBinding can grant `pod-reader-role` to `pod-reader-sa` inside `dev-secure`.

### D. ClusterRoleBinding

A ClusterRoleBinding grants a ClusterRole across the entire cluster.

It can provide access across namespaces.

Because its scope is broad, it should be used carefully.

## 4.3 RBAC Comparison Table

| Object | Scope | Main Purpose |
|---|---|---|
| Role | Single namespace | Defines namespace-level permissions |
| ClusterRole | Cluster-wide or reusable | Defines cluster-scoped or reusable permissions |
| RoleBinding | Single namespace | Grants a Role or ClusterRole within one namespace |
| ClusterRoleBinding | Cluster-wide | Grants a ClusterRole across the cluster |

## 4.4 Important Difference: RoleBinding vs ClusterRoleBinding

A RoleBinding grants permissions only inside the namespace where the RoleBinding exists.

A ClusterRoleBinding grants the referenced ClusterRole throughout the cluster.

A useful Kubernetes security practice is to bind a reusable ClusterRole using a namespace-scoped RoleBinding when an application needs access to only one namespace.

For example, the built-in `view` ClusterRole can be granted in one namespace using a RoleBinding.

This avoids duplicating Role definitions while keeping access restricted to that namespace.

---

# 5. Understanding RBAC Rules

An RBAC Role contains rules.

Each rule uses three important fields:

- apiGroups.
- resources.
- verbs.

Example:

```yaml
rules:
  - apiGroups: [""]
    resources: ["pods", "pods/log"]
    verbs: ["get", "list", "watch"]
```

## 5.1 apiGroups

Specifies the Kubernetes API group containing the resource.

The empty string:

```yaml
apiGroups: [""]
```

represents the core Kubernetes API group.

Resources such as Pods, Services, and Secrets belong to this core API group.

## 5.2 resources

Specifies the Kubernetes resources to which the rule applies.

Examples:

```yaml
resources: ["pods"]
```

```yaml
resources: ["pods", "pods/log"]
```

Other resources include:

- `secrets`
- `configmaps`
- `services`
- `deployments`

Subresources such as `pods/log` represent additional operations associated with a resource.

## 5.3 verbs

Verbs define the permitted actions.

| Verb | Meaning |
|---|---|
| get | Read a specific resource |
| list | List resources |
| watch | Watch for resource changes |
| create | Create resources |
| update | Update resources |
| patch | Partially modify resources |
| delete | Delete resources |

The Day 68 Role uses only:

```yaml
verbs: ["get", "list", "watch"]
```

This creates read-only access to the specified resources.

## 5.4 Why Avoid Wildcard Permissions?

Avoid rules such as:

```yaml
resources: ["*"]
verbs: ["*"]
```

These permissions are extremely broad.

They may allow an identity to perform many actions on many resources.

Broad permissions increase the impact of a compromised account or workload.

Similarly, avoid granting `cluster-admin` to ordinary applications or CI/CD pipelines.

Grant only the permissions required for the workload.

---

# 6. Understanding the Principle of Least Privilege

## 6.1 What Is Least Privilege?

Least privilege means giving users and applications only the minimum permissions needed to perform their tasks.

For example:

A monitoring application needs to view Pods and their logs.

It does not necessarily need permission to:

- Delete Pods.
- Create Deployments.
- Read Secrets.
- Modify Services.
- Access other namespaces.

Instead of granting broad access, we create a dedicated ServiceAccount and a restricted Role.

## 6.2 Why Is Least Privilege Important?

It reduces the potential damage caused by:

- Compromised applications.
- Stolen credentials.
- Unauthorized users.
- Misconfigured workloads.
- Accidental administrative actions.

It also improves security auditing because each workload has a clear identity and defined permissions.

## 6.3 Example

| Application Requirement | Required Permission |
|---|---|
| View Pods | get, list, watch on Pods |
| Read Pod logs | get on pods/log |
| Delete Pods | Not required |
| Read Secrets | Not required |
| Access another namespace | Not required |

This is the exact security approach implemented in Day 68.

---

# 7. Understanding ServiceAccounts

## 7.1 What Is a ServiceAccount?

A ServiceAccount is a Kubernetes identity used by applications, Pods, and workloads.

When a Pod needs to communicate with the Kubernetes API, it can use a ServiceAccount.

Example:

```yaml
apiVersion: v1
kind: ServiceAccount
metadata:
  name: pod-reader-sa
  namespace: dev-secure
```

This creates a ServiceAccount named `pod-reader-sa` inside the `dev-secure` namespace.

## 7.2 Why Use a Dedicated ServiceAccount?

Every application should use an appropriate identity rather than unnecessarily sharing the namespace's default ServiceAccount.

Benefits include:

1. Better workload isolation.
2. Individual permission management.
3. Easier auditing.
4. Reduced blast radius.
5. More precise least-privilege access.

If one application is compromised, its identity should not automatically provide access to unrelated applications.

## 7.3 Default ServiceAccount vs Dedicated ServiceAccount

A namespace has a default ServiceAccount.

However, using a dedicated ServiceAccount for an application makes its identity and permissions explicit.

For example:

```yaml
spec:
  serviceAccountName: pod-reader-sa
```

This associates the Pod with the dedicated ServiceAccount.

---

# 8. Understanding automountServiceAccountToken

Kubernetes can automatically mount a ServiceAccount token inside a Pod.

The token can be used by the application to authenticate with the Kubernetes API server.

The Day 68 assignment uses:

```yaml
automountServiceAccountToken: false
```

## 8.1 Why Disable Automatic Token Mounting?

Not every application needs to communicate with the Kubernetes API.

If an application does not need API access, automatically mounting a token creates unnecessary exposure.

If the container is compromised, an attacker may attempt to use credentials available inside the container.

Disabling automatic token mounting removes that automatically mounted API credential from the standard location.

## 8.2 Benefits

- Reduces credential exposure.
- Reduces the potential blast radius of a compromised container.
- Prevents unnecessary API credentials from being available inside the application.
- Encourages least-privilege workload design.

## 8.3 When Should It Be Enabled?

If an application genuinely needs to communicate with the Kubernetes API, it requires an appropriate authentication mechanism.

Token mounting or another supported credential mechanism should be configured deliberately and securely.

---

# 9. Understanding Pod SecurityContext

A securityContext defines security settings for a Pod or its containers.

Day 68 uses three important container security controls:

1. runAsNonRoot.
2. allowPrivilegeEscalation.
3. capabilities.drop.

It also specifies the container user ID.

## 9.1 runAsNonRoot

```yaml
runAsNonRoot: true
```

This tells Kubernetes that the container must run as a non-root user.

Running as root can provide unnecessary privileges.

Non-root execution reduces the privileges available to the application.

## 9.2 runAsUser

```yaml
runAsUser: 10001
```

Specifies the Linux user ID under which the container process runs.

The assignment uses UID 10001.

UID 0 represents root. UID 10001 is a non-root identity.

## 9.3 allowPrivilegeEscalation

```yaml
allowPrivilegeEscalation: false
```

Prevents a process from gaining additional privileges through mechanisms such as setuid or setgid executables.

This reduces the possibility of privilege escalation inside the container.

## 9.4 capabilities.drop

```yaml
capabilities:
  drop: ["ALL"]
```

Linux capabilities divide traditional root privileges into smaller units.

Dropping all capabilities removes unnecessary Linux capabilities from the container.

This helps reduce the container's available privileges.

## 9.5 readOnlyRootFilesystem

The Day 68 PDF includes:

```yaml
readOnlyRootFilesystem: false
```

This setting leaves the container's root filesystem writable.

A value of `true` would make the root filesystem read-only, requiring writable paths to be provided through appropriate volumes.

The assignment explicitly specifies `false`, so the practical manifest retains that value.

---

# 10. Day 68 Practical Lab

## 10.1 Prerequisites

Required tools:

- Kubernetes cluster.
- kubectl.
- Terminal.
- Existing kind or minikube cluster.

The PDF specifically instructs us to use the existing local cluster.

Do not recreate the cluster unnecessarily.

No AWS EKS resources or cloud charges are required.

## 10.2 Check Kubernetes Client

Run:

```bash
kubectl version --client
```

This verifies that kubectl is installed.

## 10.3 Check Current Context

Run:

```bash
kubectl config current-context
```

For a kind cluster, the context may look like:

```text
kind-kind
```

## 10.4 Check Cluster Nodes

Run:

```bash
kubectl get nodes
```

The node should show:

```text
STATUS: Ready
```

## 10.5 Check Existing Namespaces

Run:

```bash
kubectl get namespaces
```

This confirms that the cluster is reachable.

If the correct context is not selected, inspect available contexts:

```bash
kubectl config get-contexts
```

For an existing kind context, switch to it only if it is listed:

```bash
kubectl config use-context kind-kind
```

---

# 11. Create the Project Folder

Create the directory:

```bash
mkdir -p day68-k8s-rbac
cd day68-k8s-rbac
```

Create the two manifest files:

```bash
touch rbac.yaml hardened-pod.yaml
```

The project structure should be:

```text
day68-k8s-rbac/
│
├── rbac.yaml
│
└── hardened-pod.yaml
```

The two files contain the RBAC resources and hardened Pod configuration.

---

# 12. Create rbac.yaml

Open the file:

```bash
nano rbac.yaml
```

Paste the complete configuration from the Day 68 PDF:

```yaml
apiVersion: v1
kind: Namespace
metadata:
  name: dev-secure
---
apiVersion: v1
kind: ServiceAccount
metadata:
  name: pod-reader-sa
  namespace: dev-secure
---
apiVersion: rbac.authorization.k8s.io/v1
kind: Role
metadata:
  name: pod-reader-role
  namespace: dev-secure
rules:
  - apiGroups: [""]
    resources: ["pods", "pods/log"]
    verbs: ["get", "list", "watch"]
---
apiVersion: rbac.authorization.k8s.io/v1
kind: RoleBinding
metadata:
  name: read-pods-binding
  namespace: dev-secure
subjects:
  - kind: ServiceAccount
    name: pod-reader-sa
    namespace: dev-secure
roleRef:
  kind: Role
  name: pod-reader-role
  apiGroup: rbac.authorization.k8s.io
```

Save and exit.

## 12.1 Explanation of rbac.yaml

This file contains four Kubernetes resources.

### Resource 1 — Namespace

```yaml
apiVersion: v1
kind: Namespace
metadata:
  name: dev-secure
```

Creates a namespace called `dev-secure`.

Namespaces separate resources within a Kubernetes cluster.

### Resource 2 — ServiceAccount

```yaml
apiVersion: v1
kind: ServiceAccount
metadata:
  name: pod-reader-sa
  namespace: dev-secure
```

Creates a dedicated identity called `pod-reader-sa`.

This identity will be used by the hardened application Pod.

### Resource 3 — Role

```yaml
apiVersion: rbac.authorization.k8s.io/v1
kind: Role
metadata:
  name: pod-reader-role
  namespace: dev-secure
rules:
  - apiGroups: [""]
    resources: ["pods", "pods/log"]
    verbs: ["get", "list", "watch"]
```

Creates a namespace-scoped Role.

The permissions allow:

- Reading Pods.
- Listing Pods.
- Watching Pod changes.
- Reading Pod logs through the `pods/log` subresource.

The Role does not allow:

- Deleting Pods.
- Creating Pods.
- Reading Secrets.
- Accessing resources in another namespace through this RoleBinding.

### Resource 4 — RoleBinding

```yaml
apiVersion: rbac.authorization.k8s.io/v1
kind: RoleBinding
metadata:
  name: read-pods-binding
  namespace: dev-secure
subjects:
  - kind: ServiceAccount
    name: pod-reader-sa
    namespace: dev-secure
roleRef:
  kind: Role
  name: pod-reader-role
  apiGroup: rbac.authorization.k8s.io
```

Creates the connection between the ServiceAccount and the Role.

The `subjects` section identifies the ServiceAccount receiving the permissions.

The `roleRef` section identifies the Role being granted.

The result is that `pod-reader-sa` receives the permissions defined by `pod-reader-role` within `dev-secure`.

---

# 13. Create hardened-pod.yaml

Open:

```bash
nano hardened-pod.yaml
```

Paste the complete configuration from the PDF:

```yaml
apiVersion: v1
kind: Pod
metadata:
  name: secure-app
  namespace: dev-secure
spec:
  serviceAccountName: pod-reader-sa
  automountServiceAccountToken: false
  securityContext:
    runAsNonRoot: true
    runAsUser: 10001
  containers:
    - name: app
      image: nginxinc/nginx-unprivileged:1.27-alpine
      securityContext:
        allowPrivilegeEscalation: false
        readOnlyRootFilesystem: false
        capabilities:
          drop: ["ALL"]
```

Save and exit.

## 13.1 Explanation of hardened-pod.yaml

### apiVersion and kind

```yaml
apiVersion: v1
kind: Pod
```

Defines a Kubernetes Pod resource.

### Pod Name and Namespace

```yaml
metadata:
  name: secure-app
  namespace: dev-secure
```

Creates a Pod called `secure-app` inside `dev-secure`.

### Dedicated ServiceAccount

```yaml
serviceAccountName: pod-reader-sa
```

Associates the Pod with the dedicated ServiceAccount.

### Disable Automatic Token Mounting

```yaml
automountServiceAccountToken: false
```

Prevents automatic mounting of the ServiceAccount API token.

### Run as Non-Root

```yaml
securityContext:
  runAsNonRoot: true
  runAsUser: 10001
```

Enforces non-root execution and specifies UID 10001.

### Container Image

```yaml
image: nginxinc/nginx-unprivileged:1.27-alpine
```

Uses the Nginx unprivileged image based on Alpine Linux.

### Prevent Privilege Escalation

```yaml
allowPrivilegeEscalation: false
```

Prevents processes from gaining additional privileges.

### Filesystem Setting

```yaml
readOnlyRootFilesystem: false
```

Keeps the root filesystem writable, as specified in the assignment.

### Drop Linux Capabilities

```yaml
capabilities:
  drop: ["ALL"]
```

Removes all Linux capabilities from the container.

---

# 14. Validate the YAML Files

Before applying the manifests, inspect them:

```bash
cat rbac.yaml
cat hardened-pod.yaml
```

Run client-side dry-run validation:

```bash
kubectl apply --dry-run=client -f rbac.yaml
```

```bash
kubectl apply --dry-run=client -f hardened-pod.yaml
```

This checks whether kubectl can parse the manifests.

A successful dry run should report that the resources are configured or would be created.

YAML indentation is important. Use spaces rather than tabs.

---

# 15. Apply the RBAC Configuration

Run:

```bash
kubectl apply -f rbac.yaml
```

Expected output for a fresh lab:

```text
namespace/dev-secure created
serviceaccount/pod-reader-sa created
role.rbac.authorization.k8s.io/pod-reader-role created
rolebinding.rbac.authorization.k8s.io/read-pods-binding created
```

If the resources already exist, Kubernetes may report `unchanged` or `configured`.

## 15.1 Verify Namespace

```bash
kubectl get namespace dev-secure
```

## 15.2 Verify ServiceAccount

```bash
kubectl get serviceaccount -n dev-secure
```

Expected resource:

```text
pod-reader-sa
```

## 15.3 Verify Role

```bash
kubectl get role -n dev-secure
```

Expected:

```text
pod-reader-role
```

## 15.4 Verify RoleBinding

```bash
kubectl get rolebinding -n dev-secure
```

Expected:

```text
read-pods-binding
```

At this point, the namespace, identity, permissions, and binding have been created.

---

# 16. Apply the Hardened Pod

Run:

```bash
kubectl apply -f hardened-pod.yaml
```

Expected:

```text
pod/secure-app created
```

Check the Pod:

```bash
kubectl get pods -n dev-secure
```

The expected final state is:

```text
NAME         READY   STATUS    RESTARTS
secure-app   1/1     Running   0
```

The Pod may initially show:

- Pending.
- ContainerCreating.

Wait for the image to download and the container to start.

Watch the Pod:

```bash
kubectl get pods -n dev-secure -w
```

Press `Ctrl+C` when the Pod reaches Running.

## 16.1 Troubleshooting

If the Pod does not start, run:

```bash
kubectl describe pod secure-app -n dev-secure
```

Inspect the Events section.

Also check:

```bash
kubectl logs secure-app -n dev-secure
```

Look for image pull failures, scheduling issues, or container startup errors.

---

# 17. Audit Permissions Using kubectl auth can-i

This is the most important verification stage of Day 68.

The command:

```bash
kubectl auth can-i
```

checks whether a particular identity is authorized to perform an action.

The assignment uses the `--as` option to impersonate the ServiceAccount for authorization testing.

The identity format is:

```text
system:serviceaccount:<namespace>:<serviceaccount-name>
```

For this assignment:

```text
system:serviceaccount:dev-secure:pod-reader-sa
```

## 17.1 Test 1 — Get Pods

Run:

```bash
kubectl auth can-i get pods -n dev-secure \
  --as=system:serviceaccount:dev-secure:pod-reader-sa
```

Expected:

```text
yes
```

Explanation:

The Role grants the `get` verb on Pods in `dev-secure`.

## 17.2 Test 2 — Get Pod Logs

Run:

```bash
kubectl auth can-i get pods/log -n dev-secure \
  --as=system:serviceaccount:dev-secure:pod-reader-sa
```

Expected:

```text
yes
```

Explanation:

The Role includes the `pods/log` subresource and grants the `get` verb.

## 17.3 Test 3 — Delete Pods

Run:

```bash
kubectl auth can-i delete pods -n dev-secure \
  --as=system:serviceaccount:dev-secure:pod-reader-sa
```

Expected:

```text
no
```

Explanation:

The Role does not include the `delete` verb.

The ServiceAccount cannot delete Pods through the permissions granted by this RoleBinding.

## 17.4 Test 4 — Get Secrets

Run:

```bash
kubectl auth can-i get secrets -n dev-secure \
  --as=system:serviceaccount:dev-secure:pod-reader-sa
```

Expected:

```text
no
```

Explanation:

The Role grants access only to Pods and Pod logs.

It does not grant access to Secrets.

## 17.5 Test 5 — Get Pods in the Default Namespace

Run:

```bash
kubectl auth can-i get pods -n default \
  --as=system:serviceaccount:dev-secure:pod-reader-sa
```

Expected:

```text
no
```

Explanation:

The RoleBinding is created in `dev-secure`.

It does not grant this ServiceAccount access to Pods in `default`.

## 17.6 Summary of the Five Permission Tests

| Test | Action | Namespace | Expected |
|---|---|---|---|
| 1 | get pods | dev-secure | yes |
| 2 | get pods/log | dev-secure | yes |
| 3 | delete pods | dev-secure | no |
| 4 | get secrets | dev-secure | no |
| 5 | get pods | default | no |

These results demonstrate that the ServiceAccount has only the intended permissions.

## 17.7 Run All Five Checks Together

```bash
kubectl auth can-i get pods -n dev-secure \
  --as=system:serviceaccount:dev-secure:pod-reader-sa

kubectl auth can-i get pods/log -n dev-secure \
  --as=system:serviceaccount:dev-secure:pod-reader-sa

kubectl auth can-i delete pods -n dev-secure \
  --as=system:serviceaccount:dev-secure:pod-reader-sa

kubectl auth can-i get secrets -n dev-secure \
  --as=system:serviceaccount:dev-secure:pod-reader-sa

kubectl auth can-i get pods -n default \
  --as=system:serviceaccount:dev-secure:pod-reader-sa
```

Expected output:

```text
yes
yes
no
no
no
```

### Important Note About Impersonation

The `--as` option requires the current Kubernetes identity to have permission to impersonate the target identity.

If you receive an impersonation error, use the administrator context of your local lab cluster.

Do not give additional permissions to the application ServiceAccount just to fix an administrator impersonation issue.

---

# 18. Verify Non-Root Execution

The PDF asks us to verify that the Pod runs as UID 10001.

Run:

```bash
kubectl exec -n dev-secure secure-app -- id
```

Expected output should contain:

```text
uid=10001
```

Example:

```text
uid=10001 gid=...
```

The group ID may differ.

The important value is UID 10001.

## Why Is This Important?

UID 0 represents the root user.

Running as UID 10001 means the application runs with a non-root identity.

This reduces the privileges available to the application and helps limit the impact of a compromised container.

---

# 19. Verify That the ServiceAccount Token Is Not Mounted

The Pod manifest contains:

```yaml
automountServiceAccountToken: false
```

Now verify that the standard ServiceAccount token directory is absent.

Run:

```bash
kubectl exec -n dev-secure secure-app -- \
  ls /var/run/secrets/kubernetes.io/serviceaccount
```

Expected result:

```text
ls: /var/run/secrets/kubernetes.io/serviceaccount: No such file or directory
```

This is expected.

## Why Is This Important?

Kubernetes normally makes ServiceAccount credentials available to Pods when automatic token mounting is enabled.

If a container is compromised, an attacker may attempt to obtain and use those credentials.

Disabling automatic token mounting prevents that automatically mounted API token from being available at the standard location.

The Pod still has the ServiceAccount identity assigned, but it does not receive the automatic API token mount.

---

# 20. Understanding the RBAC Scope Reference

The Day 68 PDF provides the following reference.

| Object | Scope | Primary Use Case |
|---|---|---|
| Role | Single namespace | Defines permissions for resources inside one namespace |
| ClusterRole | Cluster-wide or reusable | Defines permissions for cluster-scoped resources or reusable templates |
| RoleBinding | Single namespace | Grants a Role or ClusterRole within one namespace |
| ClusterRoleBinding | Cluster-wide | Grants a ClusterRole across all namespaces |

## Important Security Tip

A reusable ClusterRole, such as the built-in `view` role, can be granted through a namespace-scoped RoleBinding.

This allows an administrator to reuse existing permission rules while restricting access to one namespace.

This is often preferable to granting broad cluster-wide access.

---

# 21. Written Assignment Questions and Answers

The Day 68 PDF includes three explanatory questions in its submission section.

## Question 1: Why does `automountServiceAccountToken: false` reduce blast radius if a container is compromised?

**Answer:**

Kubernetes can automatically mount a ServiceAccount token inside a Pod.

This token can be used by applications to authenticate with the Kubernetes API server.

If a container is compromised and the token is available, an attacker may attempt to use it to access Kubernetes resources according to the ServiceAccount's permissions.

Setting:

```yaml
automountServiceAccountToken: false
```

prevents automatic mounting of the ServiceAccount API token.

This reduces the chance that an attacker can obtain API credentials directly from the container's standard ServiceAccount token directory.

It is particularly useful for applications that do not need to communicate with the Kubernetes API.

## Question 2: Explain the difference between binding a ClusterRole with a RoleBinding versus a ClusterRoleBinding.

**Answer:**

A RoleBinding grants the referenced Role or ClusterRole within one namespace.

A ClusterRoleBinding grants the referenced ClusterRole across the entire Kubernetes cluster.

For example:

- A RoleBinding can grant the built-in `view` ClusterRole only in `dev-secure`.
- A ClusterRoleBinding can grant that ClusterRole across all namespaces.

RoleBinding is preferable when an application needs access to only one namespace.

ClusterRoleBinding should be used carefully because it grants much broader access.

## Question 3: Why is granting `get secrets` or `pods/exec` broadly a major privilege-escalation risk?

**Answer:**

Kubernetes Secrets can contain sensitive information such as:

- Database passwords.
- API tokens.
- Application credentials.
- TLS private keys.
- Other authentication data.

Granting broad `get secrets` permissions can expose these credentials to unauthorized users or compromised workloads.

The `pods/exec` permission allows someone to execute commands inside a running container.

If the container has access to sensitive files, mounted credentials, or application data, someone with `pods/exec` may be able to retrieve them.

Therefore, both permissions should be granted only when required and only to trusted identities.

---

# 22. Interview Questions and Answers

The PDF includes seven interview questions.

## Question 1: Explain the difference between Authentication, Authorization (RBAC), and Admission Control in Kubernetes.

**Answer:**

Authentication identifies who is making a Kubernetes API request.

Authorization determines whether that identity has permission to perform the requested action. Kubernetes RBAC is one authorization mechanism.

Admission Control validates or modifies API requests after authentication and authorization, before the object is persisted.

For example, a user may be authenticated and authorized to create a Pod, but an admission policy can still reject the Pod because it violates a security policy.

## Question 2: How do Role, ClusterRole, RoleBinding, and ClusterRoleBinding relate to each other?

**Answer:**

Role and ClusterRole define permissions.

- Role defines permissions within one namespace.
- ClusterRole defines cluster-scoped or reusable permissions.

RoleBinding and ClusterRoleBinding assign permissions.

- RoleBinding grants a Role or ClusterRole within one namespace.
- ClusterRoleBinding grants a ClusterRole throughout the cluster.

Together, these objects determine which identities can perform which actions on Kubernetes resources.

## Question 3: Why should every application use its own dedicated ServiceAccount instead of the namespace's default ServiceAccount?

**Answer:**

A dedicated ServiceAccount gives each application its own Kubernetes identity.

If multiple applications use the default ServiceAccount, they may share the same identity and permissions.

This can create unnecessary access and increase the impact of a compromised application.

Dedicated ServiceAccounts provide:

1. Better isolation.
2. Individual permission management.
3. Easier auditing.
4. Reduced blast radius.
5. More precise least-privilege access.

Each application should receive only the permissions it requires.

## Question 4: What does `automountServiceAccountToken: false` do, and when should you enable it?

**Answer:**

The setting:

```yaml
automountServiceAccountToken: false
```

prevents Kubernetes from automatically mounting the ServiceAccount API token into the Pod.

Without this setting, Kubernetes can make the token available inside the container so that the application can authenticate with the Kubernetes API.

It should be disabled when an application does not need Kubernetes API access.

If an application genuinely needs to communicate with the API server, token mounting or another supported credential mechanism must be configured deliberately and securely.

## Question 5: How do you test whether a specific user or ServiceAccount has permission to perform an action without logging in as them?

**Answer:**

Use:

```bash
kubectl auth can-i
```

The `--as` option allows an administrator with impersonation permission to test another identity.

Example:

```bash
kubectl auth can-i get pods -n dev-secure \
  --as=system:serviceaccount:dev-secure:pod-reader-sa
```

Kubernetes returns:

- `yes` if the identity is authorized.
- `no` if the identity is not authorized.

This helps administrators audit RBAC permissions without obtaining the identity's credentials.

## Question 6: Why is giving a developer `pods/exec` or `create pods` permission in a namespace potentially equivalent to reading Secrets in that namespace?

**Answer:**

The `pods/exec` permission allows a user to execute commands inside running containers.

If a container has mounted credentials, application configuration, or sensitive files, someone with this permission may be able to retrieve them.

The `create pods` permission can also be dangerous.

A user who can create Pods may be able to create a Pod that mounts an existing Secret or uses a ServiceAccount with more powerful permissions, depending on namespace policies and other RBAC restrictions.

Therefore, granting either permission broadly can provide indirect access to sensitive data and credentials.

These permissions must be carefully restricted.

## Question 7: What do `runAsNonRoot: true`, `allowPrivilegeEscalation: false`, and `capabilities: drop: ["ALL"]` protect against?

**Answer:**

These settings provide different layers of container security.

**`runAsNonRoot: true`**

Prevents the container from running as the root user. It reduces the privileges available to the application.

**`allowPrivilegeEscalation: false`**

Prevents the process from gaining additional privileges through mechanisms such as setuid and setgid executables.

**`capabilities: drop: ["ALL"]`**

Removes all Linux capabilities from the container, reducing unnecessary kernel-level privileges.

Together, these settings reduce the attack surface and limit what an attacker can do if the application is compromised.

---

# 23. Troubleshooting Common Problems

## Problem 1: kubectl Cannot Connect to the Cluster

Check:

```bash
kubectl config get-contexts
kubectl config current-context
kubectl get nodes
```

Make sure the correct local cluster is selected and running.

For kind:

```bash
kind get clusters
```

Do not recreate a working cluster unnecessarily.

## Problem 2: YAML Parsing Error

Check:

- Indentation.
- Spaces instead of tabs.
- Resource names.
- API versions.
- Document separators (`---`).

Validate again:

```bash
kubectl apply --dry-run=client -f rbac.yaml
kubectl apply --dry-run=client -f hardened-pod.yaml
```

## Problem 3: kubectl auth can-i Returns an Impersonation Error

Your current Kubernetes identity may not have permission to impersonate ServiceAccounts.

Check:

```bash
kubectl auth can-i impersonate serviceaccounts
```

Use the administrator context of the local lab cluster for the permission audit.

Do not grant additional permissions to the application ServiceAccount just to fix an administrator impersonation problem.

## Problem 4: Pod Is Stuck in Pending

Run:

```bash
kubectl describe pod secure-app -n dev-secure
```

Inspect the Events section.

Possible reasons:

- Scheduling problems.
- Insufficient node resources.
- Image download issues.
- Admission-policy rejection.

## Problem 5: Pod Is Stuck in ImagePullBackOff

Run:

```bash
kubectl describe pod secure-app -n dev-secure
```

Check the image name:

```text
nginxinc/nginx-unprivileged:1.27-alpine
```

Verify registry connectivity and image availability.

## Problem 6: UID Is Not 10001

Inspect the Pod:

```bash
kubectl get pod secure-app -n dev-secure -o yaml
```

Confirm:

```yaml
securityContext:
  runAsNonRoot: true
  runAsUser: 10001
```

Then verify:

```bash
kubectl exec -n dev-secure secure-app -- id
```

## Problem 7: ServiceAccount Token Directory Exists

Check the Pod configuration:

```bash
kubectl get pod secure-app -n dev-secure -o yaml
```

Confirm:

```yaml
automountServiceAccountToken: false
```

If the manifest was changed after the Pod was created, recreate the Pod:

```bash
kubectl delete pod secure-app -n dev-secure
kubectl apply -f hardened-pod.yaml
```

Wait for the Pod to become Running and repeat the token directory check.

---

# 24. Cleanup, Cost & Safety

The PDF instructs us to delete the lab namespace when finished.

Run:

```bash
kubectl delete namespace dev-secure
```

Expected:

```text
namespace "dev-secure" deleted
```

Verify:

```bash
kubectl get namespaces
```

The `dev-secure` namespace should no longer appear.

## What Gets Deleted?

Deleting the namespace removes the namespaced resources created for this lab, including:

- ServiceAccount.
- Role.
- RoleBinding.
- Pod.

The local Kubernetes cluster remains intact.

The local YAML files remain in the project directory and can be reused later.

**Important:** Do not delete the shared kind or minikube cluster if you still need it for other DevOps Winter Arc assignments.

## Cost

This lab runs on a local Kubernetes cluster.

- No AWS EKS resources are created.
- No cloud infrastructure is required.
- No AWS charges are generated.

## Production Security Reminders

1. Never grant `cluster-admin` to ordinary applications.
2. Avoid broad wildcard permissions.
3. Use dedicated ServiceAccounts.
4. Grant only required permissions.
5. Disable automatic ServiceAccount token mounting when API access is unnecessary.
6. Audit RBAC bindings regularly.
7. Restrict access to Secrets.
8. Treat `pods/exec` and `create pods` as sensitive permissions.
9. Harden containers using securityContext settings.

---

# 25. Key Takeaways

After completing Day 68, the important concepts are:

1. Authentication identifies the requester.
2. Authorization determines which actions the requester can perform.
3. Admission Control validates or modifies API requests.
4. RBAC controls access to Kubernetes resources.
5. Role defines permissions within one namespace.
6. ClusterRole defines cluster-scoped or reusable permissions.
7. RoleBinding grants permissions within one namespace.
8. ClusterRoleBinding grants permissions across the cluster.
9. ServiceAccounts provide identities for applications and Pods.
10. Dedicated ServiceAccounts improve workload isolation.
11. Least privilege means granting only the required permissions.
12. `kubectl auth can-i` audits authorization decisions.
13. `automountServiceAccountToken: false` prevents automatic API token mounting.
14. `runAsNonRoot: true` enforces non-root execution.
15. `runAsUser: 10001` specifies the container user.
16. `allowPrivilegeEscalation: false` restricts privilege escalation.
17. `capabilities.drop: ["ALL"]` removes unnecessary Linux capabilities.
18. Broad access to Secrets and `pods/exec` can create serious security risks.
19. Namespace-scoped RoleBindings help restrict reusable ClusterRoles.
20. Regular RBAC audits help maintain Kubernetes security.

---

# 26. Final Conclusion

Day 68 introduces Kubernetes RBAC and least-privilege security through a practical local Kubernetes lab.

The assignment begins by creating a dedicated namespace called `dev-secure` and a ServiceAccount named `pod-reader-sa`.

A namespace-scoped Role grants only read permissions for Pods and Pod logs. A RoleBinding connects the ServiceAccount to that Role.

The hardened Pod uses the dedicated ServiceAccount while disabling automatic ServiceAccount token mounting.

Its securityContext ensures non-root execution using UID 10001, prevents privilege escalation, and drops all Linux capabilities.

The `kubectl auth can-i` commands verify that the ServiceAccount can read Pods and Pod logs but cannot delete Pods, access Secrets, or read Pods in another namespace.

Finally, the Pod is inspected to verify its non-root identity and the absence of the automatically mounted ServiceAccount token.

The most important lesson is that Kubernetes security is not just about creating permissions. It is about creating the correct permissions, restricting unnecessary access, and verifying every security boundary.

**Grant the minimum. Verify every boundary. Assume breach.**
