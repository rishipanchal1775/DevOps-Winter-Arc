# Day 84/90 – Kubernetes Interview Sprint & Troubleshooting Playbooks ☸️🚀

**DevOps Winter Arc | Interview Sprint | Kubernetes | Troubleshooting | Break-and-Fix Labs**

## 🎯 Objective

Strengthen Kubernetes technical interview preparation through structured architecture revision, hands-on troubleshooting and real-world production incident simulations.

The focus of Day 84 is to understand Kubernetes internals, diagnose common application and infrastructure failures, and develop a systematic troubleshooting approach that can be confidently explained during technical interviews.

This practical session covers:

- Kubernetes Control Plane and Worker Node Architecture.
- Workloads, Scheduling and Resource Management.
- Kubernetes Networking, Services and DNS.
- Persistent Storage and Security.
- Live Break-and-Fix Troubleshooting.
- Six Essential Kubernetes Production Incident Playbooks.
- 10 High-Yield Kubernetes Interview Questions.

**Environment:** Local Kubernetes cluster using Minikube or Kind.

**Cloud Cost:** Zero AWS EKS resources or cloud charges required.

---

# 1. Kubernetes Core Revision

Before starting the practical lab, revise the following Kubernetes architecture and operational concepts.

## 1.1 Kubernetes Control Plane Architecture

The Kubernetes Control Plane manages the overall state of the cluster and ensures that the desired state matches the actual state.

### Key Control Plane Components

| Component | Responsibility |
|---|---|
| kube-apiserver | Entry point for Kubernetes API requests and cluster operations. |
| etcd | Distributed key-value store that maintains cluster state and configuration. |
| kube-scheduler | Assigns newly created Pods to suitable worker nodes. |
| kube-controller-manager | Runs controllers that continuously reconcile desired and actual states. |

### Worker Node Components

| Component | Responsibility |
|---|---|
| kubelet | Ensures containers described in Pod specifications are running on the node. |
| kube-proxy | Maintains network rules that support Kubernetes Service traffic routing, depending on the cluster networking implementation. |
| containerd | Container runtime responsible for pulling images and managing containers. |

### Kubernetes Request Flow

When a developer executes:

```bash
kubectl apply -f deployment.yaml
```

The following sequence takes place:

1. kubectl sends the manifest to kube-apiserver.
2. API Server authenticates, authorizes and validates the request.
3. The desired configuration is stored in etcd.
4. Deployment Controller creates a ReplicaSet.
5. ReplicaSet Controller creates the required Pods.
6. kube-scheduler selects suitable worker nodes.
7. kubelet receives the Pod specification.
8. Container runtime pulls the image and starts containers.
9. CNI configures Pod networking.
10. kubelet reports Pod status back to the API Server.

**Key Learning:** Kubernetes follows a declarative model. Users define the desired state, while Kubernetes controllers continuously work to maintain it.

## 1.2 Kubernetes Workloads

| Workload | Purpose | Production Use Case |
|---|---|---|
| Pod | Smallest deployable Kubernetes unit. | Running application containers. |
| ReplicaSet | Maintains a specified number of Pod replicas. | Ensuring desired Pod count. |
| Deployment | Manages stateless applications and rolling updates. | Web applications and APIs. |
| StatefulSet | Provides stable Pod identities and persistent storage. | Databases and distributed systems. |
| DaemonSet | Runs Pods on every eligible node. | Log collectors and monitoring agents. |
| Job | Runs a task until successful completion. | Database migrations and batch processing. |
| CronJob | Executes Jobs on a schedule. | Backups and scheduled maintenance. |

## 1.3 Scheduling and Resource Management

Kubernetes uses resource requests and limits to manage CPU and memory allocation.

### Requests vs. Limits

| Resource | Requests | Limits |
|---|---|---|
| CPU | Minimum amount used for scheduling decisions. | Maximum CPU usage enforced through throttling. |
| Memory | Memory requested for scheduling. | Maximum memory consumption before possible OOM termination. |

### Kubernetes QoS Classes

- **Guaranteed:** Every container has equal CPU and memory requests and limits, with both resources specified.
- **Burstable:** At least one container has requests or limits specified, but the Pod does not meet Guaranteed criteria.
- **BestEffort:** No CPU or memory requests or limits are specified.

### Autoscaling

| Component | Responsibility |
|---|---|
| HPA | Automatically scales Pod replicas based on metrics. |
| Cluster Autoscaler | Adjusts the number of worker nodes in supported node groups. |
| Karpenter | Provisions and manages suitable nodes based on pending Pod scheduling requirements. |

Other important scheduling concepts:

- Node Affinity
- Pod Affinity and Anti-Affinity
- Taints and Tolerations
- ResourceQuota
- LimitRange

## 1.4 Kubernetes Networking

| Component | Purpose |
|---|---|
| ClusterIP | Exposes a Service internally within the cluster. |
| NodePort | Exposes a Service through a port on each node. |
| LoadBalancer | Exposes a Service through an external load balancer when supported by the environment. |
| Headless Service | Provides direct DNS discovery of selected Pods without a virtual Service IP. |
| Endpoints | Represent backend addresses associated with a Service; EndpointSlices are the scalable modern representation. |
| CoreDNS | Provides internal Kubernetes DNS resolution. |
| Ingress | Provides HTTP/HTTPS Layer 7 routing through an Ingress Controller. |
| NetworkPolicy | Controls allowed Pod network traffic when supported by the CNI plugin. |

### Kubernetes DNS Example

A Service can be accessed using:

```text
service-name.namespace.svc.cluster.local
```

Example:

```text
web-api-svc.sprint-debug.svc.cluster.local
```

## 1.5 Storage and Security

### Kubernetes Storage

| Component | Responsibility |
|---|---|
| PV | Represents persistent storage available to the cluster. |
| PVC | Represents an application's request for persistent storage. |
| StorageClass | Defines storage provisioning and configuration. |
| Dynamic Provisioning | Automatically creates storage when a PVC requests it. |

### Kubernetes Security

Important security concepts include:

- RBAC using Roles, ClusterRoles and RoleBindings.
- ServiceAccounts for workload identities.
- IRSA for associating IAM permissions with EKS workloads.
- Pod Security Context for controlling container privileges.
- NetworkPolicies for restricting Pod communication.
- Secrets for storing sensitive application configuration.

---

# 2. Practical Lab – Live Kubernetes Break-and-Fix Troubleshooting

## Objective

Create a local Kubernetes environment with intentionally broken resources, identify two production-style failures and apply the necessary corrections.

The lab introduces:

1. OOMKilled / CrashLoopBackOff container.
2. Kubernetes Service with zero endpoints due to an incorrect selector.

## 2.1 Project Structure

Create a project directory:

```bash
mkdir day84-k8s-sprint
cd day84-k8s-sprint
```

Recommended structure:

```text
day84-k8s-sprint/
│
├── README.md
├── broken-stack.yaml
├── corrected-service.yaml
└── notes.md
```

## 2.2 Start the Local Kubernetes Cluster

Using Minikube:

```bash
minikube start --cpus=2 --memory=4096
```

Verify the cluster:

```bash
kubectl get nodes
kubectl config current-context
```

The node should report `Ready` status.

Alternatively, an existing Kind or Docker Desktop Kubernetes cluster can be used.

## 2.3 Create the Intentionally Broken Kubernetes Manifest

Create `broken-stack.yaml`.

The manifest contains:

- A Namespace named `sprint-debug`.
- A Deployment named `web-api` with two replicas.
- A Service named `web-api-svc` with an incorrect selector.
- A Pod named `crash-demo` that intentionally exceeds its memory limit.

### Deployment Configuration

The application uses:

```yaml
image: nginxinc/nginx-unprivileged:1.27-alpine
```

The resource configuration is:

```yaml
resources:
  requests:
    cpu: "50m"
    memory: "32Mi"
  limits:
    cpu: "100m"
    memory: "64Mi"
```

The Deployment creates two application Pods with the label:

```yaml
app: web-api
```

### Service Configuration – Intentional Bug

The Service uses:

```yaml
selector:
  app: web-api-wrong-label
```

However, the Deployment creates Pods with:

```yaml
app: web-api
```

Because the labels do not match, the Service cannot discover its backend Pods and initially has zero endpoints.

### Crash Demo Pod – Intentional Bug

The crash-demo Pod runs a Python process that attempts to allocate more memory than its configured limit.

Example container configuration:

```yaml
containers:
  - name: bad-cmd
    image: python:3.12-alpine
    command: ["python", "-c"]
    args:
      - "x = bytearray(128 * 1024 * 1024); import time; time.sleep(3600)"
    resources:
      requests:
        memory: "16Mi"
      limits:
        memory: "64Mi"
```

The process attempts to allocate approximately 128 MiB while its container memory limit is only 64 MiB.

This can trigger an OOMKilled event and repeated container restarts.

## 2.4 Deploy the Broken Stack

Apply the manifest:

```bash
kubectl apply -f broken-stack.yaml
```

Check the resources:

```bash
kubectl get all -n sprint-debug
```

Monitor Pod status:

```bash
kubectl get pods -n sprint-debug -w
```

Expected failure:

```text
crash-demo   0/1   CrashLoopBackOff
```

The exact restart timing depends on the local cluster.

## 2.5 Troubleshoot the CrashLoopBackOff Pod

First, inspect the Pod:

```bash
kubectl describe pod crash-demo -n sprint-debug
```

Look for:

```text
Last State: Terminated
Reason: OOMKilled
Exit Code: 137
```

Retrieve logs from the previous container:

```bash
kubectl logs crash-demo -n sprint-debug --previous
```

### Root Cause

The container attempts to consume more memory than its configured memory limit.

The Linux OOM Killer terminates the process, resulting in an OOMKilled container state.

Exit Code 137 generally indicates termination through SIGKILL.

### Resolution

In a real application, investigate memory usage, optimize the application and adjust memory requests and limits based on actual workload requirements.

Increasing the memory limit alone is not always the correct solution.

## 2.6 Troubleshoot the Service with Zero Endpoints

Check the Service:

```bash
kubectl get endpoints web-api-svc -n sprint-debug
```

Initially, the result should show:

```text
NAME          ENDPOINTS
web-api-svc   <none>
```

Inspect Pod labels:

```bash
kubectl get pods -n sprint-debug --show-labels
```

You will identify the mismatch:

```text
Pod label:
app=web-api

Service selector:
app=web-api-wrong-label
```

### Root Cause

Kubernetes Services use label selectors to discover backend Pods.

Since the Service selector does not match the Deployment Pod labels, no backend endpoints are registered.

## 2.7 Fix the Service

Create `corrected-service.yaml`:

```yaml
apiVersion: v1
kind: Service
metadata:
  name: web-api-svc
  namespace: sprint-debug
spec:
  selector:
    app: web-api
  ports:
    - port: 80
      targetPort: 8080
      protocol: TCP
  type: ClusterIP
```

Apply the correction:

```bash
kubectl apply -f corrected-service.yaml
```

Verify endpoints:

```bash
kubectl get endpoints web-api-svc -n sprint-debug
```

The Service should now discover the two ready Deployment Pods.

Verify the Service and Pods:

```bash
kubectl get svc -n sprint-debug

kubectl get pods -n sprint-debug

kubectl get endpoints web-api-svc -n sprint-debug
```

Test application connectivity:

```bash
kubectl run tester \
  --image=curlimages/curl:8.10.1 \
  -n sprint-debug \
  --restart=Never \
  --rm -it \
  -- curl -sS http://web-api-svc
```

Expected application response:

```text
Welcome to nginx!
```

### Practical Lab Takeaway

This exercise demonstrates two different Kubernetes troubleshooting scenarios:

- Application/container failure caused by memory exhaustion.
- Service discovery failure caused by incorrect label selectors.

The important lesson is to investigate events, container states, previous logs, Pod labels and Service endpoints before changing configurations.

---

# 3. Six Essential Kubernetes Incident Playbooks

Production Kubernetes troubleshooting requires a structured investigation process.

## 3.1 CrashLoopBackOff

**Symptoms:** A Pod repeatedly starts and terminates.

First commands:

```bash
kubectl describe pod POD_NAME -n NAMESPACE

kubectl logs POD_NAME -n NAMESPACE --previous
```

Common causes:

- Application exceptions.
- OOMKilled containers.
- Missing environment variables.
- Incorrect ConfigMaps or Secrets.
- Aggressive liveness probes.
- Invalid startup commands.

Possible fixes:

- Correct application configuration.
- Investigate memory consumption.
- Adjust resource limits where justified.
- Fix application startup commands.
- Tune health probes.

## 3.2 Pod Pending

**Symptoms:** A Pod remains in Pending status and is not scheduled.

Commands:

```bash
kubectl describe pod POD_NAME -n NAMESPACE

kubectl get nodes

kubectl describe nodes
```

Common causes:

- Insufficient CPU or memory.
- Unbound PersistentVolumeClaims.
- Taints without matching tolerations.
- Node affinity mismatch.
- Namespace ResourceQuota exhaustion.

Possible fixes:

- Adjust resource requests.
- Increase cluster capacity.
- Correct node selectors and tolerations.
- Resolve PVC provisioning problems.
- Review namespace quotas.

## 3.3 ImagePullBackOff

**Symptoms:** Kubernetes cannot pull the required container image.

Command:

```bash
kubectl describe pod POD_NAME -n NAMESPACE
```

Common causes:

- Incorrect image name or tag.
- Missing imagePullSecrets.
- Invalid registry credentials.
- EKS node IAM role missing ECR permissions.
- Network connectivity or NAT/VPC endpoint problems.

Possible fixes:

- Verify image repository and tag.
- Correct registry authentication.
- Configure required IAM permissions.
- Verify connectivity to the container registry.

## 3.4 Service Not Working

**Symptoms:** Pods appear healthy, but application traffic cannot reach the Service.

Commands:

```bash
kubectl get svc -n NAMESPACE

kubectl get endpoints SERVICE_NAME -n NAMESPACE

kubectl get pods -n NAMESPACE --show-labels

kubectl describe svc SERVICE_NAME -n NAMESPACE
```

Common causes:

- Incorrect Service selector.
- Failing readinessProbe.
- Incorrect port or targetPort.
- NetworkPolicy blocking communication.
- Application not listening on the expected port.

Possible fixes:

- Correct Service selectors.
- Verify Pod readiness.
- Match Service targetPort with the application port.
- Review NetworkPolicy rules.

## 3.5 DNS Failure

**Symptoms:** Pods cannot resolve internal Kubernetes Service names.

Commands:

```bash
kubectl get pods -n kube-system

kubectl get svc -n kube-system

kubectl exec -it POD_NAME -n NAMESPACE -- nslookup kubernetes.default
```

Common causes:

- CoreDNS Pods unhealthy.
- Incorrect `/etc/resolv.conf`.
- DNS Service unavailable.
- NetworkPolicy blocking UDP/TCP port 53.

Possible fixes:

- Restore CoreDNS availability.
- Verify DNS configuration.
- Check network policies.
- Investigate CoreDNS logs.

## 3.6 Node NotReady

**Symptoms:** A worker node reports NotReady status.

Commands:

```bash
kubectl get nodes

kubectl describe node NODE_NAME
```

On the affected node, when access is available:

```bash
sudo systemctl status kubelet

sudo journalctl -u kubelet -n 50
```

Common causes:

- DiskPressure.
- MemoryPressure.
- kubelet failure.
- CNI plugin problems.
- Underlying infrastructure failure.

Possible fixes:

- Investigate node resource pressure.
- Restore kubelet functionality.
- Repair networking components.
- Cordon and drain the node when appropriate.
- Replace unhealthy nodes if necessary.

---

# 4. High-Yield Kubernetes Interview Questions & Answers

The following questions are designed for a spoken interview sprint.

**Target:** Maximum 90 seconds per answer.

## Q1. Explain what happens from `kubectl apply` until a container starts on a worker node.

**Answer:**

When I execute `kubectl apply`, kubectl sends the desired configuration to the Kubernetes API Server.

The API Server authenticates, authorizes and validates the request before storing the desired state in etcd.

The Deployment Controller creates a ReplicaSet, and the ReplicaSet Controller creates the required Pods.

The scheduler assigns each Pod to a suitable worker node.

The kubelet on the selected node receives the Pod specification and instructs the container runtime to pull the image and start the containers.

The CNI plugin configures Pod networking, and kubelet continuously reports Pod status back to the API Server.

This entire process follows Kubernetes' declarative reconciliation model.

## Q2. What is the difference between Deployment, StatefulSet and DaemonSet?

**Answer:**

A Deployment manages stateless applications and supports rolling updates and replica management. A typical example is a frontend application or REST API.

A StatefulSet manages applications that require stable network identities and persistent storage. A common example is a database or distributed messaging system.

A DaemonSet ensures that a Pod runs on every eligible node. It is commonly used for log collectors, monitoring agents and node-level security tools.

I choose the workload based on application state, storage requirements and scheduling needs.

## Q3. A Pod is in CrashLoopBackOff with Exit Code 137. What happened?

**Answer:**

Exit Code 137 generally indicates that the process received SIGKILL.

A common Kubernetes scenario is an OOMKilled container that exceeds its configured memory limit.

I first inspect:

```bash
kubectl describe pod POD_NAME

kubectl logs POD_NAME --previous
```

I check the last termination reason, memory limits and application logs.

CPU limits behave differently. CPU consumption is throttled when the container exceeds its quota, whereas exceeding the memory limit can cause the container to be terminated.

I would investigate the application's memory consumption before deciding whether to optimize the application or increase its memory allocation.

## Q4. Explain livenessProbe, readinessProbe and startupProbe.

**Answer:**

LivenessProbe checks whether the application is still functioning. If it repeatedly fails, Kubernetes can restart the container.

ReadinessProbe checks whether the application can receive traffic. If readiness fails, the Pod is removed from the ready Service endpoints.

StartupProbe is useful for applications that take longer to initialize. It delays liveness and readiness checks until startup succeeds.

These probes help Kubernetes distinguish between an application that needs restarting, one that is not ready for traffic and one that simply needs more initialization time.

## Q5. A Deployment has three healthy Pods, but Ingress returns 502. How do you troubleshoot?

**Answer:**

I follow the request path from the Ingress controller to the backend Pods.

First, I inspect the Ingress configuration and controller logs.

Then I verify:

```bash
kubectl get svc -n NAMESPACE

kubectl get endpoints SERVICE_NAME -n NAMESPACE

kubectl get pods -n NAMESPACE --show-labels
```

I check Service selectors, readiness probes, port and targetPort configuration.

Next, I test connectivity directly from inside the cluster.

Finally, I investigate NetworkPolicies, backend protocol configuration and application logs.

This approach helps isolate whether the failure is in Ingress routing, Service discovery, network connectivity or the application itself.

## Q6. How does Kubernetes DNS resolution work?

**Answer:**

Kubernetes uses CoreDNS to provide internal service discovery.

Each Service can be resolved using its DNS name:

```text
service-name.namespace.svc.cluster.local
```

When a Pod makes a DNS request, the configured DNS resolver forwards the request to the cluster DNS Service.

CoreDNS resolves internal Kubernetes Service records and returns the corresponding Service address.

For troubleshooting, I inspect CoreDNS Pods, its Service, DNS configuration and NetworkPolicies.

I also test:

```bash
nslookup kubernetes.default
```

## Q7. Explain PV, PVC and StorageClass.

**Answer:**

A PersistentVolume represents storage available to the Kubernetes cluster.

A PersistentVolumeClaim is a request made by an application for storage with specific capacity and access requirements.

A StorageClass defines the provisioner and storage parameters used for dynamic provisioning.

When an application creates a PVC referencing a StorageClass, Kubernetes can automatically provision a suitable PersistentVolume.

The Pod then mounts the claimed storage and can retain data beyond the lifetime of an individual container.

## Q8. What happens during graceful Pod termination?

**Answer:**

When a Pod is deleted, Kubernetes begins its termination process.

The Pod enters a terminating state, and its endpoint is marked for removal from normal traffic routing.

If configured, the preStop hook executes before the container receives SIGTERM.

The application gets time to finish active requests and shut down gracefully.

The terminationGracePeriodSeconds value controls the available shutdown period.

If the container does not terminate before the grace period expires, Kubernetes can force termination using SIGKILL.

This is important for zero-downtime deployments and reliable application shutdown.

## Q9. How do PDB and topologySpreadConstraints protect application availability?

**Answer:**

PodDisruptionBudget controls the number of Pods that can be voluntarily disrupted during maintenance and other supported voluntary disruption operations.

It can define minimum available Pods or maximum unavailable Pods.

topologySpreadConstraints distributes Pods across topology domains such as nodes and Availability Zones.

For example, if an application has six replicas, I can distribute them across multiple nodes and zones to reduce the impact of individual infrastructure failures.

Together, they improve availability during maintenance and infrastructure changes, although neither prevents all involuntary failures.

## Q10. Explain HPA vs. Cluster Autoscaler vs. Karpenter.

**Answer:**

HPA scales application Pod replicas based on metrics such as CPU and memory utilization.

Cluster Autoscaler adjusts the number of worker nodes in supported node groups when additional capacity is required.

Karpenter dynamically provisions suitable nodes based on unschedulable Pod requirements and configured constraints.

For example, when application traffic increases, HPA creates additional Pods. If existing nodes do not have sufficient resources, Cluster Autoscaler or Karpenter can provision additional worker capacity.

Therefore, HPA manages application-level scaling, while Cluster Autoscaler and Karpenter manage infrastructure capacity.

---

# 5. Key Technical Learnings

The major concepts covered during Day 84:

1. **Kubernetes Architecture:** Understand the responsibilities of the Control Plane and Worker Node components.

2. **Workload Management:** Choose between Deployments, StatefulSets, DaemonSets, Jobs and CronJobs.

3. **Resource Management:** Understand requests, limits, QoS classes and OOMKilled behavior.

4. **Autoscaling:** Differentiate between Pod-level scaling and node-level scaling.

5. **Networking:** Troubleshoot Services, Endpoints, CoreDNS and Ingress.

6. **Persistent Storage:** Understand PV, PVC, StorageClass and dynamic provisioning.

7. **Security:** Apply RBAC, ServiceAccounts, IRSA, NetworkPolicies and security contexts.

8. **Production Troubleshooting:** Follow a structured debugging sequence instead of randomly changing configurations.

---

# 6. Important Kubernetes Troubleshooting Commands

| Command | Purpose |
|---|---|
| `kubectl get pods -A` | List Pods across namespaces. |
| `kubectl get nodes` | Check worker node health. |
| `kubectl describe pod POD_NAME` | Inspect Pod events and configuration. |
| `kubectl logs POD_NAME` | Retrieve current container logs. |
| `kubectl logs POD_NAME --previous` | Retrieve previous container logs. |
| `kubectl get svc` | List Services. |
| `kubectl get endpoints SERVICE_NAME` | Inspect Service backend endpoints. |
| `kubectl get pods --show-labels` | Inspect Pod labels. |
| `kubectl top pods` | Check Pod resource usage when Metrics Server is available. |
| `kubectl top nodes` | Check node resource usage when Metrics Server is available. |
| `kubectl get events --sort-by=.metadata.creationTimestamp` | Investigate recent cluster events. |
| `kubectl get pvc` | Inspect PersistentVolumeClaims. |
| `kubectl get networkpolicies` | Inspect NetworkPolicies. |
| `kubectl get pods -n kube-system` | Inspect system components such as CoreDNS. |

---

# 7. Cleanup

After completing the practical lab, remove the test namespace:

```bash
kubectl config current-context

kubectl delete namespace sprint-debug
```

This removes the lab resources created inside the namespace.

Always verify the current Kubernetes context before executing destructive commands.

---

# 8. Final Takeaway

Kubernetes troubleshooting is not about memorizing commands. It is about understanding how different components interact and following a structured investigation process.

A strong Kubernetes engineer should be able to:

- Understand the complete Kubernetes request flow.
- Diagnose application and container failures.
- Identify scheduling and resource-related problems.
- Troubleshoot Services, Endpoints and DNS.
- Understand storage and workload behavior.
- Restore application availability safely.
- Explain technical decisions clearly during interviews.

**Remember: Check events first. Read previous logs. Isolate the failing layer. Fix the root cause. Verify the recovery.**

---

**DevOps Winter Arc – Day 84/90** ❄️

Mentor: **Jadeja Rajpal Sinh**

Community: **DevOps Universe**

#DevOps #Kubernetes #KubernetesTroubleshooting #CKA #CKAD #DevOpsInterview #Docker #Containerization #CloudNative #PlatformEngineering #SRE #KubernetesArchitecture #DevOpsWinterArc #100DaysOfDevOps
