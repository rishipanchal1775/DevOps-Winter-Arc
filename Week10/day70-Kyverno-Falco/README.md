# Day 70 — Policy-as-Code with Kyverno & Runtime Security with Falco

## 1. Introduction

Day 70 of the DevOps Winter Arc focuses on Kubernetes security through two important technologies:

- **Kyverno:** A Kubernetes policy engine used to enforce security and configuration requirements at admission time.
- **Falco:** A runtime security tool used to detect suspicious activities inside containers and Kubernetes environments.

The main objective of this assignment is to understand how to prevent insecure Kubernetes workloads from being deployed and how to detect suspicious behavior after workloads are running.

This lab was performed locally using Kubernetes and Helm. No AWS resources or cloud infrastructure were required.

## 2. Objectives

The objectives of Day 70 were:

1. Understand Policy-as-Code in Kubernetes.
2. Understand Kubernetes admission control.
3. Install Kyverno in a local Kubernetes cluster.
4. Create a policy requiring containers to run as non-root.
5. Require CPU and memory limits on containers.
6. Test a non-compliant Pod and confirm that it is rejected.
7. Test a compliant Pod and confirm that it is accepted.
8. Understand Kyverno's Validate, Mutate, Generate, and Verify Images capabilities.
9. Understand Falco's runtime threat detection architecture.
10. Understand how preventive and detective security controls work together.

## 3. Topics Covered

### 3.1 Policy-as-Code

Policy-as-Code means defining security and configuration requirements in machine-readable files instead of relying entirely on manual checks.

In Kubernetes, policies can enforce requirements such as:

- Containers must not run as root.
- Containers must have CPU and memory limits.
- Only trusted container images may be deployed.
- Required labels must be present.
- Workloads must follow security standards.

Benefits:

- Consistent security enforcement.
- Automated policy validation.
- Reduced configuration mistakes.
- Easier auditing and compliance.
- Reusable policies across environments.

### 3.2 Kubernetes Admission Control

Admission control is part of the Kubernetes API request process.

When a user executes:

```bash
kubectl apply -f pod.yaml
```

Kubernetes processes the request and runs the configured admission controls before persisting the resource.

Admission controllers can validate or modify incoming resources.

There are two important webhook types:

**Validating Admission Webhook**

- Checks incoming resources.
- Accepts or rejects requests.
- Does not modify the resource.

**Mutating Admission Webhook**

- Can modify incoming resources.
- Can add labels, defaults, or other configuration.
- Runs before the final validation stage.

Kyverno integrates with Kubernetes admission control to enforce policies.

### 3.3 Kyverno

Kyverno is a Kubernetes-native policy engine.

It allows administrators to define policies using Kubernetes-style YAML rather than requiring a separate policy language such as Rego.

Its major capabilities include:

| Capability | Purpose |
|---|---|
| Validate | Checks whether resources satisfy requirements. |
| Mutate | Modifies resources to apply desired configuration. |
| Generate | Creates related resources automatically. |
| Verify Images | Verifies container image signatures and requirements. |

### 3.4 Falco

Falco is a runtime security tool that monitors activity in Linux environments.

It observes system activity, including Linux kernel system calls, and evaluates events against security rules.

Falco can detect suspicious activities such as:

- Interactive shells started inside containers.
- Unexpected process execution.
- Sensitive file access, such as reading `/etc/shadow`.
- Unexpected outbound network connections.
- Suspicious processes such as possible crypto-miners.

Falco helps detect threats after an application or container has started running.

## 4. Preventive vs Detective Security

| Feature | Kyverno | Falco |
|---|---|---|
| Security type | Preventive | Detective |
| Main purpose | Enforce admission policies | Detect runtime threats |
| When it operates | During resource admission | While workloads are running |
| Example | Reject a Pod running as root | Detect an interactive shell |
| Main benefit | Prevents non-compliant deployment | Identifies suspicious runtime activity |

Both tools are important because a Pod can be compliant when deployed but become compromised later.

## 5. Project Structure

The project directory is:

```text
day70-Kyverno-Falco/
│
├── require-non-root.yaml
├── require-non-root-legacy.yaml
├── bad-pod.yaml
└── good-pod.yaml
```

File descriptions:

| File | Description |
|---|---|
| `require-non-root.yaml` | Updated Kyverno ValidatingPolicy used with Kyverno v1.20. |
| `require-non-root-legacy.yaml` | Original ClusterPolicy from the assignment, retained as a backup. |
| `bad-pod.yaml` | Non-compliant Pod used to test policy rejection. |
| `good-pod.yaml` | Compliant Pod used to test successful admission. |

## 6. Environment and Installation

### 6.1 Environment

The lab was performed using:

- Local Kubernetes cluster.
- kubectl.
- Helm.
- Kyverno.
- YAML manifests.

### 6.2 Add the Kyverno Helm Repository

Command:

```bash
helm repo add kyverno https://kyverno.github.io/kyverno/
```

Purpose:

Adds the official Kyverno Helm chart repository.

### 6.3 Update Helm Repositories

Command:

```bash
helm repo update
```

Purpose:

Downloads the latest repository metadata so Helm can locate available charts.

### 6.4 Install Kyverno

Command used:

```bash
helm install kyverno kyverno/kyverno \
  --version 3.10.0 \
  -n kyverno \
  --create-namespace
```

Explanation:

- `helm install`: Installs a Helm release.
- `kyverno`: Name of the Helm release.
- `kyverno/kyverno`: Chart name.
- `--version 3.10.0`: Selected Helm chart version.
- `-n kyverno`: Installs into the kyverno namespace.
- `--create-namespace`: Creates the namespace if it does not exist.

The installation completed successfully.

Observed versions:

```text
Chart version: 3.10.0
Kyverno version: v1.20.0
```

### 6.5 Verify Kyverno Components

Command:

```bash
kubectl get pods -n kyverno
```

Observed components:

```text
kyverno-admission-controller
kyverno-background-controller
kyverno-cleanup-controller
kyverno-reports-controller
```

All four components reached the `Running` state.

Their purposes:

| Component | Purpose |
|---|---|
| Admission Controller | Handles admission requests and policy enforcement. |
| Background Controller | Processes applicable background policy checks. |
| Cleanup Controller | Handles cleanup-related policy operations. |
| Reports Controller | Generates policy reports. |

### 6.6 Kyverno CLI vs Kyverno in Kubernetes

The following command was attempted:

```bash
kyverno version
```

Output:

```text
kyverno: command not found
```

This happened because the standalone Kyverno CLI was not installed on the local machine.

It did not indicate that the Kubernetes Kyverno installation had failed.

The assignment offers two testing methods:

1. Offline testing using the Kyverno CLI.
2. Cluster-based testing using kubectl and the Kyverno admission controller.

The cluster-based method was used for this lab.

## 7. Important Compatibility Issue: Legacy ClusterPolicy

The original Day 70 assignment uses:

```yaml
apiVersion: kyverno.io/v1
kind: ClusterPolicy
```

However, the installed Kyverno version was v1.20.0.

When the original policy was applied, Kubernetes returned an error explaining that Kyverno v1.20 no longer accepts create or update requests for legacy `ClusterPolicy` resources.

The error indicated that legacy policy execution had been removed and that users should migrate to newer policy types.

This was a version compatibility issue, not a problem with the Kubernetes cluster.

### 7.1 Verify New Policy APIs

Commands:

```bash
kubectl get crd | grep -i validatingpolic
```

```bash
kubectl api-resources | grep -i validatingpolic
```

The cluster confirmed that the following resources were available:

```text
validatingpolicies
namespacedvalidatingpolicies
imagevalidatingpolicies
namespacedimagevalidatingpolicies
```

### 7.2 Solution

The original assignment policy was preserved:

```bash
cp require-non-root.yaml require-non-root-legacy.yaml
```

The working policy was then migrated to the newer `ValidatingPolicy` API.

This allowed the lab to continue without reinstalling or downgrading Kyverno.

## 8. Create the Kyverno ValidatingPolicy

File: `require-non-root.yaml`

```yaml
apiVersion: policies.kyverno.io/v1
kind: ValidatingPolicy
metadata:
  name: require-non-root-and-limits
spec:
  evaluation:
    mode: KUBERNETES
  validationActions:
    - Deny
  matchConstraints:
    resourceRules:
      - apiGroups: [""]
        apiVersions: ["v1"]
        operations: ["CREATE", "UPDATE"]
        resources: ["pods"]
  validations:
    - expression: "object.spec.containers.all(container, has(container.securityContext) && has(container.securityContext.runAsNonRoot) && container.securityContext.runAsNonRoot == true)"
      message: "Containers must set securityContext.runAsNonRoot to true."
    - expression: "object.spec.containers.all(container, has(container.resources) && has(container.resources.limits) && has(container.resources.limits.cpu) && has(container.resources.limits.memory))"
      message: "CPU and memory limits are required on all containers."
```

### 8.1 Explanation of the Policy

**API version**

```yaml
apiVersion: policies.kyverno.io/v1
```

Uses the newer Kyverno policy API.

**Kind**

```yaml
kind: ValidatingPolicy
```

Defines a policy that validates resources.

**Policy name**

```yaml
metadata:
  name: require-non-root-and-limits
```

Identifies the policy.

**Evaluation mode**

```yaml
evaluation:
  mode: KUBERNETES
```

Specifies Kubernetes resource evaluation.

**Validation action**

```yaml
validationActions:
  - Deny
```

Rejects resources that fail validation.

**Match constraints**

```yaml
matchConstraints:
  resourceRules:
    - apiGroups: [""]
      apiVersions: ["v1"]
      operations: ["CREATE", "UPDATE"]
      resources: ["pods"]
```

The policy applies to Pod creation and update operations.

### 8.2 Rule 1: Require Non-Root Containers

```yaml
- expression: "object.spec.containers.all(container, has(container.securityContext) && has(container.securityContext.runAsNonRoot) && container.securityContext.runAsNonRoot == true)"
  message: "Containers must set securityContext.runAsNonRoot to true."
```

This expression checks all containers in the Pod.

Every container must:

- Have a security context.
- Define `runAsNonRoot`.
- Set its value to `true`.

If a container does not meet these conditions, the Pod is rejected.

### 8.3 Rule 2: Require CPU and Memory Limits

```yaml
- expression: "object.spec.containers.all(container, has(container.resources) && has(container.resources.limits) && has(container.resources.limits.cpu) && has(container.resources.limits.memory))"
  message: "CPU and memory limits are required on all containers."
```

This expression verifies that every container has:

- Resource configuration.
- A limits section.
- A CPU limit.
- A memory limit.

A Pod missing either limit fails validation.

### 8.4 Why use `all()`?

The `all()` function checks every item in a collection.

For example, a Pod may have three containers.

If two containers have correct security settings but one does not, the expression evaluates to false.

This ensures that all containers must follow the policy.

## 9. Create the Non-Compliant Pod

File: `bad-pod.yaml`

```yaml
apiVersion: v1
kind: Pod
metadata:
  name: insecure-pod
spec:
  containers:
    - name: app
      image: nginx:1.27-alpine
```

### Why is this Pod insecure?

It violates both policy requirements.

**Violation 1: Missing non-root configuration**

The container does not define:

```yaml
securityContext:
  runAsNonRoot: true
```

**Violation 2: Missing resource limits**

The container does not define CPU or memory limits.

Therefore, Kyverno should reject this Pod.

## 10. Create the Compliant Pod

File: `good-pod.yaml`

```yaml
apiVersion: v1
kind: Pod
metadata:
  name: compliant-pod
spec:
  containers:
    - name: app
      image: nginxinc/nginx-unprivileged:1.27-alpine
      securityContext:
        runAsNonRoot: true
      resources:
        limits:
          cpu: "200m"
          memory: "128Mi"
```

### Explanation

**Image**

```yaml
image: nginxinc/nginx-unprivileged:1.27-alpine
```

Uses the unprivileged Nginx image.

**Non-root security**

```yaml
securityContext:
  runAsNonRoot: true
```

Requires the container to run as a non-root user.

**CPU limit**

```yaml
cpu: "200m"
```

Sets a CPU limit of 0.2 CPU.

**Memory limit**

```yaml
memory: "128Mi"
```

Sets a memory limit of 128 mebibytes.

The Pod satisfies both policy rules and should be admitted.

## 11. Apply the Kyverno Policy

Command:

```bash
kubectl apply -f require-non-root.yaml
```

Observed output:

```text
validatingpolicy.policies.kyverno.io/require-non-root-and-limits created
```

Verify:

```bash
kubectl get validatingpolicies
```

Observed output:

```text
NAME                          AGE   READY
require-non-root-and-limits   8s    true
```

The `READY` value was `true`.

This confirmed that the ValidatingPolicy was accepted and ready for evaluation.

## 12. Test the Non-Compliant Pod

Command:

```bash
kubectl apply -f bad-pod.yaml
```

Expected behavior:

Kyverno should reject the request because the Pod violates both rules.

Expected policy messages:

```text
Containers must set securityContext.runAsNonRoot to true.
```

```text
CPU and memory limits are required on all containers.
```

A rejected Pod demonstrates that the admission policy is preventing a non-compliant workload from being created.

## 13. Test the Compliant Pod

Command:

```bash
kubectl apply -f good-pod.yaml
```

Expected behavior:

The compliant Pod should be accepted because it:

- Sets `runAsNonRoot: true`.
- Defines CPU limits.
- Defines memory limits.

Verify:

```bash
kubectl get pods
```

The Pod may initially show `ContainerCreating` before reaching `Running`.

## 14. Kyverno Audit vs Enforce

The original assignment introduces two rollout modes:

| Mode | Behavior |
|---|---|
| Audit | Reports policy violations without blocking resources. |
| Enforce | Blocks non-compliant resources. |

The legacy ClusterPolicy example uses:

```yaml
validationFailureAction: Enforce
```

The newer ValidatingPolicy used in this lab uses:

```yaml
validationActions:
  - Deny
```

These settings belong to different policy APIs, so they should not be mixed.

### Why start with Audit?

Imagine a company has 100 Kubernetes applications.

A new policy requires every container to have resource limits.

If the policy is immediately enforced, existing applications without limits may fail to deploy.

A safer rollout is:

1. Start in Audit mode.
2. Identify non-compliant workloads.
3. Review policy reports.
4. Fix the affected applications.
5. Test the policy.
6. Switch to enforcement.

This reduces the risk of breaking production workloads.

## 15. Kyverno Policy Capabilities

### Validate

Checks whether a resource follows defined rules.

Example:

Reject Pods that run as root.

### Mutate

Changes a resource to apply desired configuration.

Example:

Automatically add a required label to a Pod.

### Generate

Creates related resources automatically.

Example:

Generate a NetworkPolicy when a namespace is created.

### Verify Images

Checks image signatures and other configured image requirements.

Example:

Verify that a container image was signed by an approved identity using Cosign.

## 16. Falco Runtime Security

Falco monitors Linux runtime activity and detects suspicious behavior.

Unlike admission policies, Falco focuses on what happens after workloads start running.

### 16.1 Falco Reference Rule

The assignment provides the following example:

```yaml
- rule: Terminal shell in container
  desc: A shell was used as the entrypoint/exec point into a container.
  condition: >
    spawned_process and container
    and shell_procs and proc.tty != 0
  output: >
    Shell spawned in container (user=%user.name container=%container.name
    image=%container.image.repository cmd=%proc.cmdline)
  priority: NOTICE
```

### 16.2 Explanation

| Field | Meaning |
|---|---|
| rule | Name of the detection rule. |
| desc | Description of the activity. |
| condition | Conditions that must match. |
| spawned_process | A new process was started. |
| container | The event is associated with a container. |
| shell_procs | The process is recognized as a shell. |
| proc.tty != 0 | A terminal is associated with the process. |
| output | Details included in the alert. |
| priority | Alert priority. |

### 16.3 How Falco Works

The basic detection flow:

```text
Application or Container
        |
        v
Linux Kernel System Calls
        |
        v
Falco Event Capture
        |
        v
Falco Detection Engine
        |
        v
Rule Evaluation
        |
        v
Security Alert
```

Falco can use supported kernel event-capture mechanisms such as eBPF.

eBPF allows programs to run in the Linux kernel under verification and execution constraints. Falco uses supported event-capture mechanisms to observe system activity.

### 16.4 Examples of Runtime Threats

**Interactive shell**

Someone opens a shell inside a running container.

Example:

```bash
kubectl exec -it compliant-pod -- sh
```

The assignment's reference rule is designed to detect interactive shell activity.

**Sensitive file access**

A process unexpectedly reads:

```text
/etc/shadow
```

This file contains sensitive account authentication information.

**Unexpected network connections**

A container begins communicating with an unexpected external destination.

**Suspicious processes**

A process starts consuming resources in a way consistent with possible crypto-mining activity.

### 16.5 Why can a compliant Pod trigger a Falco alert later?

Kyverno validates the Pod during admission.

Suppose a Pod passes all admission requirements:

- It runs as non-root.
- It has CPU limits.
- It has memory limits.

Hours later, an attacker exploits an application vulnerability and executes a shell inside the running container.

The Pod was compliant when it was deployed, but its runtime behavior is now suspicious.

Kyverno's admission checks do not continuously monitor every process running inside the container.

Falco can detect the suspicious runtime activity and generate an alert.

This explains why preventive and detective controls must work together.

**Note:** The Falco rule in this assignment was studied as a reference. The practical work completed here focused on Kyverno admission policies; Falco was not installed or deployed as part of the recorded lab steps.

## 17. Defense-in-Depth Security

The assignment describes three major security layers.

| Layer | Example tools | Purpose |
|---|---|---|
| CI Pipeline | Gitleaks, Trivy | Detect leaked secrets, vulnerable images, and IaC misconfigurations. |
| Admission Control | Kyverno, OPA Gatekeeper | Prevent insecure Kubernetes resources from being admitted. |
| Runtime Security | Falco | Detect suspicious activity in running workloads. |

Other Kubernetes security controls complement these layers:

**RBAC**

Controls who can perform operations against Kubernetes resources.

**NetworkPolicies**

Restrict network communication between Pods and other permitted destinations.

**Kyverno**

Enforces resource configuration requirements during admission.

**Falco**

Monitors runtime events and detects suspicious behavior.

Together, these tools provide defense-in-depth.

## 18. Troubleshooting

### Problem 1: Kyverno command not found

Error:

```text
kyverno: command not found
```

Reason:

The standalone Kyverno CLI is not installed.

Solution:

Use the Kubernetes-based admission testing method if Kyverno is already installed in the cluster.

Verify:

```bash
kubectl get pods -n kyverno
```

### Problem 2: Legacy ClusterPolicy rejected

Error:

```text
Kyverno v1.20 removed execution of legacy kyverno.io policy types
```

Reason:

The assignment's original policy uses the legacy `ClusterPolicy` API, while the installed Kyverno v1.20 requires the newer policy APIs for execution.

Solution:

Check available resources:

```bash
kubectl get crd | grep -i validatingpolic
```

```bash
kubectl api-resources | grep -i validatingpolic
```

Migrate the policy to:

```yaml
apiVersion: policies.kyverno.io/v1
kind: ValidatingPolicy
```

Use CEL expressions for validation.

### Problem 3: Policy not ready

Check:

```bash
kubectl get validatingpolicies
```

Inspect:

```bash
kubectl describe validatingpolicy require-non-root-and-limits
```

Also inspect Kyverno Pods:

```bash
kubectl get pods -n kyverno
```

### Problem 4: Pod unexpectedly rejected

Check:

- Whether `runAsNonRoot` is set to `true`.
- Whether every container has CPU limits.
- Whether every container has memory limits.
- Whether the policy applies to the resource.
- Whether the policy is ready.

Inspect the Pod manifest:

```bash
cat good-pod.yaml
```

## 19. Interview Questions and Answers

### Q1. What is Policy-as-Code in Kubernetes?

Policy-as-Code means defining security and configuration requirements in machine-readable policies. Admission controllers evaluate resource requests against these policies and can reject non-compliant resources.

### Q2. What is the difference between Validating and Mutating Admission Webhooks?

A Validating Admission Webhook checks a resource and can accept or reject it.

A Mutating Admission Webhook modifies a resource before it is stored.

### Q3. Why deploy a new Kyverno policy in Audit mode before Enforce mode?

Audit mode identifies existing violations without blocking deployments. Teams can fix workloads before enforcement, reducing deployment disruption.

### Q4. How does Kyverno close the software supply-chain loop with Cosign?

Cosign signs container images. Kyverno's Verify Images capability can verify image signatures against configured trust requirements before allowing images to be admitted.

### Q5. What is Falco?

Falco is a runtime security tool that observes Linux system activity and evaluates events against security rules to detect suspicious behavior.

### Q6. How does Falco detect suspicious activity without modifying application code?

Falco observes operating-system activity, including kernel system calls, through supported event-capture mechanisms. It does not need application source-code changes to detect these events.

### Q7. Give two runtime events Falco can detect that admission control cannot prevent.

1. An interactive shell started inside a running container.
2. A process unexpectedly reading a sensitive file such as `/etc/shadow`.

### Q8. How do RBAC, NetworkPolicies, Kyverno, and Falco work together?

- RBAC controls permissions.
- NetworkPolicies restrict network traffic.
- Kyverno validates resources at admission.
- Falco detects suspicious runtime behavior.

Together, they provide multiple security layers.

## 20. Cleanup

### 20.1 Delete the Test Pods

```bash
kubectl delete -f good-pod.yaml --ignore-not-found
kubectl delete -f bad-pod.yaml --ignore-not-found
```

The bad Pod should not exist if Kyverno correctly rejected it. The `--ignore-not-found` flag avoids an error if the resource is absent.

### 20.2 Delete the ValidatingPolicy

```bash
kubectl delete -f require-non-root.yaml
```

### 20.3 Verify Cleanup

```bash
kubectl get pods
kubectl get validatingpolicies
```

The Day 70 test Pod and ValidatingPolicy should no longer appear.

### 20.4 Optional: Uninstall Kyverno

Only do this if Kyverno is no longer needed for other labs.

```bash
helm uninstall kyverno -n kyverno
```

Then, if the namespace remains:

```bash
kubectl delete namespace kyverno
```

Keep the local YAML files for assignment submission.

## 21. Key Learnings

Through Day 70, I learned:

1. Policy-as-Code allows Kubernetes security requirements to be automated.
2. Kyverno can enforce admission-time security rules.
3. `runAsNonRoot: true` helps prevent containers from running as root.
4. CPU and memory limits help control container resource consumption.
5. Admission controllers can validate or mutate Kubernetes resources.
6. Audit mode helps identify violations before enforcement.
7. Kyverno supports Validate, Mutate, Generate, and Verify Images capabilities.
8. Kyverno policy APIs can change between versions, so compatibility matters.
9. Falco monitors runtime activity and can detect suspicious behavior.
10. eBPF is one supported technology for observing kernel activity.
11. Preventive and detective controls complement each other.
12. RBAC, NetworkPolicies, Kyverno, and Falco contribute to Kubernetes defense-in-depth.

## 22. Conclusion

Day 70 demonstrated how to strengthen Kubernetes security through admission control and runtime threat detection.

Kyverno provides preventive security by checking Kubernetes resources before they are admitted. Falco provides detective security by monitoring runtime activity and reporting suspicious behavior.

During the practical lab, Kyverno was installed using Helm, a policy was migrated to the newer `ValidatingPolicy` API to support Kyverno v1.20, and compliant and non-compliant Pod manifests were prepared for admission testing.

The key security principle is:

**Enforce at admission. Detect at runtime. Defend in depth.**
