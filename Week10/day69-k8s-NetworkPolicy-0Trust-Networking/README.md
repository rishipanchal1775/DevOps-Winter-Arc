# Day 69 — Kubernetes NetworkPolicies & Zero-Trust Networking

## Assignment: Secure Pod Communication Using Kubernetes NetworkPolicies

---

# 1. Introduction

Day 69 focuses on Kubernetes networking security using NetworkPolicies.

In Kubernetes, Pods can generally communicate with other Pods across namespaces by default. This creates a relatively open network environment.

However, in real-world production environments, every application should not be able to communicate freely with every other application.

For example:

- A frontend application should communicate with its backend.
- A backend should not accept traffic from untrusted workloads.
- A database should accept connections only from authorized applications.
- An intruder or compromised Pod should not be able to communicate with sensitive workloads.

Kubernetes NetworkPolicies help control this communication.

The main objective of Day 69 is to implement a zero-trust networking approach by initially allowing normal Pod communication, then denying incoming traffic, and finally allowing only explicitly authorized communication.

## Objectives

By completing Day 69, we learn how to:

- Understand Kubernetes networking.
- Understand Container Network Interface (CNI).
- Understand Kubernetes NetworkPolicies.
- Understand ingress and egress traffic.
- Create a namespace for network isolation.
- Deploy frontend, backend, and intruder Pods.
- Expose the backend using a ClusterIP Service.
- Test communication between Pods.
- Apply default-deny ingress.
- Allow communication only from the frontend.
- Understand Pod selectors and namespace selectors.
- Understand AND and OR selector logic.
- Understand NetworkPolicy enforcement.
- Understand CoreDNS and DNS egress requirements.
- Troubleshoot networking problems.
- Clean up the lab resources.

---

# 2. Understanding Kubernetes Networking

## 2.1 What Is Kubernetes Networking?

Kubernetes networking allows Pods and Services to communicate with each other inside a cluster.

Every Pod receives its own IP address.

For example:

- Frontend Pod: `10.244.2.2`
- Backend Pod: `10.244.1.2`
- Intruder Pod: `10.244.1.3`

These addresses are examples from the Day 69 lab environment.

Kubernetes networking allows applications running in different Pods to communicate without manually configuring individual network connections.

## 2.2 What Is the Default Kubernetes Network Behavior?

By default, Kubernetes generally allows Pods to communicate with other Pods, including Pods in different namespaces.

This is often called a flat network model.

For example:

```text
Frontend Pod ───────> Backend Pod
Intruder Pod ───────> Backend Pod
```

Both connections are generally allowed before NetworkPolicies isolate the destination Pods.

This can create security risks when applications have different trust levels.

## 2.3 Why Is Network Isolation Important?

Imagine a production environment containing:

- Frontend application.
- Backend API.
- Database.
- Monitoring application.
- Untrusted workloads.

The frontend needs to communicate with the backend.

The backend needs to communicate with the database.

However, an unrelated workload should not automatically be able to connect to every application.

Network isolation helps prevent:

- Unauthorized communication.
- Lateral movement.
- Unnecessary access to internal applications.
- Communication from compromised workloads.
- Exposure of sensitive services.

---

# 3. Understanding Zero-Trust Networking

## 3.1 What Is Zero Trust?

Zero Trust is a security approach based on the principle:

**Never trust automatically. Always verify.**

Instead of allowing every workload to communicate freely, access is granted only when a specific communication requirement is satisfied.

In Kubernetes, NetworkPolicies help implement this approach.

For example:

A frontend Pod may be allowed to connect to a backend Pod, while an intruder Pod is blocked.

## 3.2 How Day 69 Implements Zero Trust

The lab uses three Pods:

| Pod | Role | Purpose |
|---|---|---|
| frontend | Trusted application | Allowed to communicate with backend |
| backend | Protected application | Receives authorized traffic |
| intruder | Untrusted application | Should not reach backend after isolation |

The lab has three stages.

### Stage 1 — Default Open Communication

Initially, no NetworkPolicy is applied.

```text
Frontend ───────> Backend
Intruder ───────> Backend
```

Both connections should work.

### Stage 2 — Default-Deny Ingress

A NetworkPolicy blocks incoming traffic to all selected Pods.

```text
Frontend ───────X Backend
Intruder ───────X Backend
```

Both connections should fail.

### Stage 3 — Explicitly Allow Frontend

A second policy allows traffic from the frontend to the backend.

```text
Frontend ───────> Backend
Intruder ───────X Backend
```

Only the frontend should successfully reach the backend.

This is the main goal of Day 69.

---

# 4. Understanding CNI

## 4.1 What Is CNI?

CNI stands for Container Network Interface.

It is a specification and ecosystem of plugins responsible for configuring networking for containers.

In Kubernetes, the CNI implementation provides Pod networking.

It is responsible for networking functionality such as:

- Assigning Pod IP addresses.
- Configuring network interfaces.
- Connecting Pods to the cluster network.
- Supporting network routing.
- Enforcing NetworkPolicies when the implementation supports them.

## 4.2 Examples of CNI Plugins

Common Kubernetes networking implementations include:

- Calico.
- Cilium.
- Flannel.
- kindnet.

Not every CNI implementation supports Kubernetes NetworkPolicy enforcement.

## 4.3 Why Is CNI Important for Day 69?

Creating a NetworkPolicy object does not automatically mean that traffic will be blocked.

The networking implementation must enforce the policy.

A CNI that does not support NetworkPolicies may allow Pods to continue communicating even when a default-deny policy exists.

This is an important troubleshooting concept.

## 4.4 kindnet Limitation

The local kind cluster used in this lab has the `kindnet` DaemonSet.

The command:

```bash
kubectl get daemonsets -A
```

showed:

```text
NAMESPACE     NAME       DESIRED   CURRENT   READY
kube-system   kindnet    3         3         3
```

kindnet provides basic networking for kind but does not enforce Kubernetes NetworkPolicies.

Therefore, the Day 69 NetworkPolicy tests cannot be considered successful on this cluster merely because Kubernetes accepted the YAML manifests.

A NetworkPolicy-capable CNI, such as Calico or Cilium, is required for the expected isolation behavior.

---

# 5. Understanding NetworkPolicies

## 5.1 What Is a NetworkPolicy?

A NetworkPolicy is a Kubernetes resource that controls network communication to and from selected Pods.

It defines which network traffic is allowed.

NetworkPolicies use:

- Pod selectors.
- Namespace selectors.
- IP blocks.
- Ports.
- Protocols.
- Ingress rules.
- Egress rules.

Example:

```yaml
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: example-policy
spec:
  podSelector:
    matchLabels:
      role: backend
  policyTypes:
    - Ingress
```

This policy selects Pods labeled `role=backend` and applies ingress isolation to them.

## 5.2 Ingress

Ingress means incoming network traffic.

For example:

```text
Frontend Pod ───────> Backend Pod
```

The traffic entering the backend is ingress traffic.

An ingress NetworkPolicy determines which sources are allowed to connect to the selected Pods.

## 5.3 Egress

Egress means outgoing network traffic.

For example:

```text
Backend Pod ───────> Database Pod
```

The traffic leaving the backend is egress traffic.

An egress NetworkPolicy controls outgoing connections from selected Pods.

## 5.4 policyTypes

The `policyTypes` field tells Kubernetes which direction of traffic the policy applies to.

Example:

```yaml
policyTypes:
  - Ingress
```

Applies ingress isolation.

Example:

```yaml
policyTypes:
  - Egress
```

Applies egress isolation.

Example:

```yaml
policyTypes:
  - Ingress
  - Egress
```

Applies both ingress and egress isolation.

## 5.5 podSelector

A Pod selector identifies the Pods affected by a NetworkPolicy.

Example:

```yaml
podSelector:
  matchLabels:
    role: backend
```

This selects Pods with the label:

```text
role=backend
```

An empty selector:

```yaml
podSelector: {}
```

selects all Pods in the NetworkPolicy's namespace.

## 5.6 ports

A NetworkPolicy can restrict communication to specific ports.

Example:

```yaml
ports:
  - protocol: TCP
    port: 8080
```

This allows TCP traffic on destination port 8080.

Common protocols:

- TCP.
- UDP.
- SCTP.

## 5.7 from and to

The `from` field identifies permitted incoming traffic sources.

The `to` field identifies permitted outgoing traffic destinations.

Example:

```yaml
ingress:
  - from:
      - podSelector:
          matchLabels:
            role: frontend
```

This allows traffic from Pods labeled `role=frontend`, within the policy's namespace.

---

# 6. Understanding Kubernetes Services

The Day 69 lab uses a ClusterIP Service to expose the backend.

## 6.1 What Is a Service?

A Kubernetes Service provides a stable network endpoint for accessing a group of Pods.

Pod IP addresses can change when Pods are recreated.

A Service provides a stable address and DNS name so clients do not need to track individual Pod IPs.

## 6.2 What Is ClusterIP?

ClusterIP is the default Kubernetes Service type.

It exposes a Service using an internal virtual IP address that is reachable from within the cluster.

Example:

```yaml
apiVersion: v1
kind: Service
metadata:
  name: backend-svc
spec:
  selector:
    role: backend
  ports:
    - port: 80
      targetPort: 8080
```

The frontend can access the backend through:

```text
http://backend-svc
```

## 6.3 Difference Between port and targetPort

This is especially important in Day 69.

```yaml
ports:
  - port: 80
    targetPort: 8080
```

| Field | Meaning |
|---|---|
| port | Service-facing port |
| targetPort | Port on the backend Pod |

The client connects to Service port 80.

The Service forwards traffic to the backend container on port 8080.

Therefore, the NetworkPolicy allows destination port 8080, not Service port 80.

---

# 7. Understanding CoreDNS

## 7.1 What Is CoreDNS?

CoreDNS is the DNS service commonly used by Kubernetes clusters.

It resolves Kubernetes Service names into their corresponding ClusterIP addresses.

For example:

```text
backend-svc.netpol-lab.svc.cluster.local
```

resolves to the backend Service's ClusterIP.

## 7.2 Why Use Service DNS Instead of Pod IP?

Pod IPs may change when Pods are recreated.

A Service provides a stable name and address.

Therefore, applications should generally communicate using Service DNS names instead of hard-coded Pod IPs.

## 7.3 DNS Traffic

DNS generally uses:

- UDP port 53.
- TCP port 53.

If a default-deny Egress policy is introduced, DNS traffic may be blocked.

A specific Egress allow rule may be required to permit DNS requests to CoreDNS.

---

# 8. Understanding NetworkPolicy Selectors — AND and OR

This is an important concept for Kubernetes security.

## 8.1 AND Logic — Same List Item

Example:

```yaml
ingress:
  - from:
      - namespaceSelector:
          matchLabels:
            env: prod
        podSelector:
          matchLabels:
            app: api
```

Both conditions must match:

1. The Pod must belong to a namespace labeled `env=prod`.
2. The Pod must have the label `app=api`.

This is AND logic.

## 8.2 OR Logic — Separate List Items

Example:

```yaml
ingress:
  - from:
      - namespaceSelector:
          matchLabels:
            env: prod
      - podSelector:
          matchLabels:
            app: api
```

Either condition can match:

- A Pod in a namespace labeled `env=prod`.
- A Pod labeled `app=api` in the policy's own namespace.

This is OR logic.

## 8.3 Remember

| Selector placement | Logic |
|---|---|
| Same list item | AND |
| Separate list items | OR |

YAML indentation and dash placement are important because they change the meaning of the policy.

---

# 9. Understanding Additive NetworkPolicies

Kubernetes NetworkPolicies are additive.

They do not behave like priority-based firewall rules with explicit deny rules.

When multiple policies select the same Pod, their permitted traffic is combined.

For example:

Policy 1:

- Selects all Pods.
- Provides no ingress allow rules.
- Establishes default-deny ingress.

Policy 2:

- Selects backend Pods.
- Allows ingress from frontend Pods on TCP 8080.

The combined result is:

- Frontend can access backend.
- Intruder cannot access backend.

The second policy does not remove the default-deny policy. It adds an explicitly allowed path.

---

# 10. Day 69 Practical Lab

## 10.1 Prerequisites

Required tools:

- Linux terminal.
- kubectl.
- kind or minikube.
- Kubernetes cluster.
- NetworkPolicy-capable CNI.

The assignment uses a local Kubernetes cluster.

No AWS EKS resources are required.

## 10.2 Check kubectl

```bash
kubectl version --client
```

This verifies that kubectl is installed.

## 10.3 Check the current context

```bash
kubectl config current-context
```

This identifies the Kubernetes cluster currently selected.

## 10.4 Check cluster nodes

```bash
kubectl get nodes
```

All expected nodes should be in the `Ready` state.

## 10.5 Inspect networking components

```bash
kubectl get pods -n kube-system -o wide
```

```bash
kubectl get daemonsets -A
```

Look for the installed CNI implementation.

Do not assume that a NetworkPolicy will be enforced simply because the YAML can be applied.

---

# 11. Create the Project Directory

Create the Day 69 project folder:

```bash
mkdir -p day69-k8s-NetworkPolicy-0Trust-Networking
cd day69-k8s-NetworkPolicy-0Trust-Networking
```

Create the three required files:

```bash
touch workloads.yaml
touch default-deny.yaml
touch allow-frontend-to-backend.yaml
```

Project structure:

```text
day69-k8s-NetworkPolicy-0Trust-Networking/
│
├── workloads.yaml
├── default-deny.yaml
└── allow-frontend-to-backend.yaml
```

---

# 12. Create workloads.yaml

Open:

```bash
nano workloads.yaml
```

Paste:

```yaml
apiVersion: v1
kind: Namespace
metadata:
  name: netpol-lab
---
apiVersion: v1
kind: Pod
metadata:
  name: backend
  namespace: netpol-lab
  labels:
    role: backend
spec:
  containers:
    - name: nginx
      image: nginxinc/nginx-unprivileged:1.27-alpine
      ports:
        - containerPort: 8080
---
apiVersion: v1
kind: Service
metadata:
  name: backend-svc
  namespace: netpol-lab
spec:
  selector:
    role: backend
  ports:
    - port: 80
      targetPort: 8080
---
apiVersion: v1
kind: Pod
metadata:
  name: frontend
  namespace: netpol-lab
  labels:
    role: frontend
spec:
  containers:
    - name: client
      image: busybox:1.36
      command: ["sleep", "3600"]
---
apiVersion: v1
kind: Pod
metadata:
  name: intruder
  namespace: netpol-lab
  labels:
    role: untrusted
spec:
  containers:
    - name: client
      image: busybox:1.36
      command: ["sleep", "3600"]
```

Save the file.

## 12.1 Explanation of workloads.yaml

### Resource 1 — Namespace

```yaml
apiVersion: v1
kind: Namespace
metadata:
  name: netpol-lab
```

Creates a namespace called `netpol-lab`.

A namespace logically separates Kubernetes resources.

### Resource 2 — Backend Pod

```yaml
apiVersion: v1
kind: Pod
metadata:
  name: backend
  namespace: netpol-lab
  labels:
    role: backend
```

Creates the backend Pod.

The label:

```yaml
role: backend
```

is important because the NetworkPolicy uses it to identify the protected backend.

The container uses:

```yaml
image: nginxinc/nginx-unprivileged:1.27-alpine
```

This runs Nginx using an unprivileged configuration.

The backend listens on port 8080.

### Resource 3 — Backend Service

```yaml
apiVersion: v1
kind: Service
metadata:
  name: backend-svc
  namespace: netpol-lab
spec:
  selector:
    role: backend
  ports:
    - port: 80
      targetPort: 8080
```

Creates a ClusterIP Service.

The selector:

```yaml
selector:
  role: backend
```

matches the backend Pod.

The Service exposes port 80 and forwards traffic to port 8080.

### Resource 4 — Frontend Pod

```yaml
apiVersion: v1
kind: Pod
metadata:
  name: frontend
  namespace: netpol-lab
  labels:
    role: frontend
spec:
  containers:
    - name: client
      image: busybox:1.36
      command: ["sleep", "3600"]
```

Creates a trusted client Pod.

It uses BusyBox and remains running for 3600 seconds.

Its label is:

```text
role=frontend
```

### Resource 5 — Intruder Pod

```yaml
apiVersion: v1
kind: Pod
metadata:
  name: intruder
  namespace: netpol-lab
  labels:
    role: untrusted
spec:
  containers:
    - name: client
      image: busybox:1.36
      command: ["sleep", "3600"]
```

Creates an untrusted client Pod.

Its label is:

```text
role=untrusted
```

This Pod will be used to verify that unauthorized communication is blocked.

---

# 13. Create default-deny.yaml

Open:

```bash
nano default-deny.yaml
```

Paste:

```yaml
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: default-deny-ingress
  namespace: netpol-lab
spec:
  podSelector: {}
  policyTypes:
    - Ingress
```

Save the file.

## 13.1 Explanation

### kind

```yaml
kind: NetworkPolicy
```

Creates a Kubernetes NetworkPolicy.

### Namespace

```yaml
namespace: netpol-lab
```

The policy applies within `netpol-lab`.

### podSelector

```yaml
podSelector: {}
```

An empty selector matches all Pods in the namespace.

Therefore, the policy selects:

- Backend.
- Frontend.
- Intruder.

### policyTypes

```yaml
policyTypes:
  - Ingress
```

Applies ingress isolation.

Because there are no ingress allow rules, incoming traffic to selected Pods is denied unless another applicable policy allows it.

This creates default-deny ingress behavior.

Important: This policy does not deny outgoing traffic.

---

# 14. Create allow-frontend-to-backend.yaml

Open:

```bash
nano allow-frontend-to-backend.yaml
```

Paste:

```yaml
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: allow-frontend-to-backend
  namespace: netpol-lab
spec:
  podSelector:
    matchLabels:
      role: backend
  policyTypes:
    - Ingress
  ingress:
    - from:
        - podSelector:
            matchLabels:
              role: frontend
      ports:
        - protocol: TCP
          port: 8080
```

Save the file.

## 14.1 Explanation

### Select backend Pods

```yaml
podSelector:
  matchLabels:
    role: backend
```

Selects only Pods labeled `role=backend`.

### Ingress policy

```yaml
policyTypes:
  - Ingress
```

Controls incoming traffic to the selected backend Pods.

### Allow frontend traffic

```yaml
ingress:
  - from:
      - podSelector:
          matchLabels:
            role: frontend
```

Allows traffic from Pods labeled `role=frontend` in the same namespace.

### Allow TCP port 8080

```yaml
ports:
  - protocol: TCP
    port: 8080
```

Allows TCP communication to the backend on port 8080.

The intruder has the label `role=untrusted`, so it does not match the allowed source selector.

---

# 15. Validate the YAML Files

Before applying the manifests, inspect them:

```bash
cat workloads.yaml
cat default-deny.yaml
cat allow-frontend-to-backend.yaml
```

Run:

```bash
kubectl apply --dry-run=client -f workloads.yaml
```

```bash
kubectl apply --dry-run=client -f default-deny.yaml
```

```bash
kubectl apply --dry-run=client -f allow-frontend-to-backend.yaml
```

These commands check whether kubectl can parse the manifests.

They do not prove that the CNI enforces the policies.

---

# 16. Stage 1 — Deploy Workloads

Apply:

```bash
kubectl apply -f workloads.yaml
```

Expected output:

```text
namespace/netpol-lab created
pod/backend created
service/backend-svc created
pod/frontend created
pod/intruder created
```

If resources already exist, Kubernetes may report `unchanged` or `configured`.

## 16.1 Check Pods

```bash
kubectl get pods -n netpol-lab -o wide
```

Expected final state:

```text
NAME       READY   STATUS    RESTARTS
backend    1/1     Running   0
frontend   1/1     Running   0
intruder   1/1     Running   0
```

If the backend is initially in `ContainerCreating`, wait a few seconds.

Watch the Pods:

```bash
kubectl get pods -n netpol-lab -w
```

Press `Ctrl+C` once they are running.

## 16.2 Check the Service

```bash
kubectl get svc -n netpol-lab
```

Expected Service:

```text
NAME          TYPE        CLUSTER-IP      PORT(S)
backend-svc   ClusterIP   <CLUSTER-IP>    80/TCP
```

## 16.3 Check Service Endpoints

```bash
kubectl get endpoints backend-svc -n netpol-lab
```

Expected:

```text
backend-svc   <BACKEND-POD-IP>:8080
```

The endpoint should point to the backend Pod on port 8080.

---

# 17. Stage 1 — Test Initial Connectivity

Before applying NetworkPolicies, both frontend and intruder should reach the backend.

## 17.1 Frontend to Backend

Run:

```bash
kubectl exec -n netpol-lab frontend -- \
  wget -qO- --timeout=2 http://backend-svc
```

Expected:

Nginx HTML output:

```html
<!DOCTYPE html>
<html>
<head>
<title>Welcome to nginx!</title>
```

This proves frontend can access the backend Service.

## 17.2 Intruder to Backend

Run:

```bash
kubectl exec -n netpol-lab intruder -- \
  wget -qO- --timeout=2 http://backend-svc
```

Expected:

Nginx HTML output again.

This proves intruder can initially reach the backend.

## 17.3 Why Are Both Connections Allowed?

At this stage, no ingress NetworkPolicy has been applied.

The cluster is using its normal networking behavior.

The initial result should be:

| Connection | Result |
|---|---|
| Frontend → Backend | Allowed |
| Intruder → Backend | Allowed |

---

# 18. Stage 2 — Apply Default-Deny Ingress

Apply:

```bash
kubectl apply -f default-deny.yaml
```

Expected:

```text
networkpolicy.networking.k8s.io/default-deny-ingress created
```

Check:

```bash
kubectl get networkpolicy -n netpol-lab
```

Expected:

```text
NAME                   POD-SELECTOR
default-deny-ingress   <none>
```

The empty selector is displayed as `<none>` in this output.

Inspect:

```bash
kubectl describe networkpolicy default-deny-ingress -n netpol-lab
```

You should see:

- Policy Type: Ingress.
- Pod selector: empty.
- No ingress allow rules.

## 18.1 Test Frontend Again

```bash
kubectl exec -n netpol-lab frontend -- \
  wget -qO- --timeout=2 http://backend-svc
```

Expected:

Timeout or connection failure.

## 18.2 Test Intruder Again

```bash
kubectl exec -n netpol-lab intruder -- \
  wget -qO- --timeout=2 http://backend-svc
```

Expected:

Timeout or connection failure.

## 18.3 Why Are Both Connections Blocked?

The default-deny policy selects every Pod in `netpol-lab`.

No ingress allow rules have been defined.

Therefore, incoming traffic to the isolated Pods is denied.

Expected result:

| Connection | Result |
|---|---|
| Frontend → Backend | Blocked |
| Intruder → Backend | Blocked |

Important: This expected behavior requires a NetworkPolicy-capable CNI.

---

# 19. Stage 3 — Allow Frontend to Backend

Now we create a specific communication path.

Apply:

```bash
kubectl apply -f allow-frontend-to-backend.yaml
```

Expected:

```text
networkpolicy.networking.k8s.io/allow-frontend-to-backend created
```

Check:

```bash
kubectl get networkpolicy -n netpol-lab
```

Expected:

```text
NAME                        POD-SELECTOR
allow-frontend-to-backend   role=backend
default-deny-ingress        <none>
```

Inspect:

```bash
kubectl describe networkpolicy allow-frontend-to-backend -n netpol-lab
```

Verify that:

- Destination is backend Pods.
- Source is frontend Pods.
- Protocol is TCP.
- Destination port is 8080.

## 19.1 Test Frontend → Backend

Run:

```bash
kubectl exec -n netpol-lab frontend -- \
  wget -qO- --timeout=2 http://backend-svc
```

Expected:

Nginx HTML output.

Frontend should now be allowed.

## 19.2 Test Intruder → Backend

Run:

```bash
kubectl exec -n netpol-lab intruder -- \
  wget -qO- --timeout=2 http://backend-svc
```

Expected:

Timeout or connection failure.

Intruder remains blocked.

## 19.3 Why Does This Work?

The default-deny policy still isolates all Pods.

The second policy adds an allowed ingress path for backend Pods.

Only frontend Pods match the source selector.

The intruder label does not match.

Final expected result:

| Connection | Result |
|---|---|
| Frontend → Backend | Allowed |
| Intruder → Backend | Blocked |

---

# 20. Understanding DNS Egress Requirements

The PDF discusses DNS behavior when default-deny Egress is introduced.

If outgoing traffic is isolated, DNS requests may be blocked.

DNS uses:

- UDP port 53.
- TCP port 53.

CoreDNS commonly runs in the `kube-system` namespace.

## 20.1 Inspect CoreDNS

Run:

```bash
kubectl get pods -n kube-system -o wide
```

```bash
kubectl get svc -n kube-system
```

```bash
kubectl get endpoints kube-dns -n kube-system
```

Inspect CoreDNS labels:

```bash
kubectl get pods -n kube-system --show-labels
```

A common CoreDNS label is:

```text
k8s-app=kube-dns
```

## 20.2 Reference DNS Egress Policy

This is an additional reference example, not one of the three primary Day 69 manifests.

Create:

```bash
nano allow-dns-egress.yaml
```

Use:

```yaml
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: allow-dns-egress
  namespace: netpol-lab
spec:
  podSelector: {}
  policyTypes:
    - Egress
  egress:
    - to:
        - namespaceSelector:
            matchLabels:
              kubernetes.io/metadata.name: kube-system
          podSelector:
            matchLabels:
              k8s-app: kube-dns
      ports:
        - protocol: UDP
          port: 53
        - protocol: TCP
          port: 53
```

Explanation:

- `podSelector: {}` selects all Pods in `netpol-lab`.
- `policyTypes: Egress` enables outgoing traffic isolation.
- `namespaceSelector` selects the `kube-system` namespace.
- `podSelector` selects the CoreDNS Pods.
- UDP and TCP port 53 permit DNS communication.

The namespace and Pod selectors are in the same list item, so both conditions must match.

Important: This DNS rule alone does not create a complete egress policy. If Egress isolation is enabled, all other required outgoing destinations must also be explicitly allowed.

The actual CoreDNS labels and network routing should be inspected before applying the policy.

---

# 21. Troubleshooting Day 69

## Problem 1: NetworkPolicy Is Created but Traffic Is Still Allowed

Run:

```bash
kubectl get networkpolicy -n netpol-lab
```

```bash
kubectl describe networkpolicy default-deny-ingress -n netpol-lab
```

Check the CNI:

```bash
kubectl get pods -n kube-system -o wide
kubectl get daemonsets -A
```

Possible cause:

The CNI does not enforce NetworkPolicies.

Creating the Kubernetes resource alone does not guarantee enforcement.

## Problem 2: Frontend Cannot Reach Backend Before Applying Policies

Check:

```bash
kubectl get pods -n netpol-lab
```

Check Service:

```bash
kubectl get svc -n netpol-lab
```

Check endpoints:

```bash
kubectl get endpoints backend-svc -n netpol-lab
```

Check backend labels:

```bash
kubectl get pods -n netpol-lab --show-labels
```

The backend should have:

```text
role=backend
```

## Problem 3: Frontend Is Blocked After Applying the Allow Policy

Check:

```bash
kubectl describe networkpolicy allow-frontend-to-backend -n netpol-lab
```

Verify:

- Correct backend selector.
- Correct frontend source selector.
- Correct namespace.
- TCP protocol.
- Port 8080.

## Problem 4: Intruder Can Still Reach Backend

Check:

```bash
kubectl get networkpolicy -n netpol-lab -o yaml
```

Check that:

- Default-deny ingress exists.
- The allow policy selects only backend Pods.
- The source selector is `role=frontend`.
- No other applicable policy permits intruder traffic.

Also verify that your CNI enforces policies.

## Problem 5: DNS Resolution Fails

Check frontend DNS configuration:

```bash
kubectl exec -n netpol-lab frontend -- cat /etc/resolv.conf
```

Check CoreDNS:

```bash
kubectl get pods -n kube-system
```

Check DNS Service:

```bash
kubectl get svc kube-dns -n kube-system
```

Check endpoints:

```bash
kubectl get endpoints kube-dns -n kube-system
```

Test DNS:

```bash
kubectl exec -n netpol-lab frontend -- \
  nslookup backend-svc.netpol-lab.svc.cluster.local
```

If default-deny Egress is active, verify that DNS traffic is allowed.

## Problem 6: Service IP Is Also Unreachable

Test direct backend Pod IP connectivity:

```bash
kubectl exec -n netpol-lab frontend -- \
  wget -qO- --timeout=3 http://<BACKEND-POD-IP>:8080
```

If direct Pod-IP access fails too, investigate Pod-to-Pod networking, backend health, and CNI enforcement rather than assuming the problem is DNS.

## Problem 7: Backend Has No Service Endpoints

Run:

```bash
kubectl get pods -n netpol-lab --show-labels
```

```bash
kubectl get svc backend-svc -n netpol-lab
```

```bash
kubectl get endpoints backend-svc -n netpol-lab
```

The Service selector must match the backend Pod label:

```text
role=backend
```

## Problem 8: Pod Is Stuck in ImagePullBackOff

Run:

```bash
kubectl describe pod backend -n netpol-lab
```

Check the Events section.

The images used are:

```text
nginxinc/nginx-unprivileged:1.27-alpine
busybox:1.36
```

Check registry connectivity and image availability.

---

# 22. Actual Day 69 Lab Results and Troubleshooting Notes

The practical was initially deployed successfully on the existing three-node kind cluster.

## 22.1 Workload Deployment

Command:

```bash
kubectl apply -f workloads.yaml
```

Observed:

```text
namespace/netpol-lab created
pod/backend created
service/backend-svc created
pod/frontend created
pod/intruder created
```

All three Pods eventually reached Running:

```text
NAME       READY   STATUS
backend    1/1     Running
frontend   1/1     Running
intruder   1/1     Running
```

The backend Service was created successfully:

```text
backend-svc   ClusterIP   10.96.122.199   80/TCP
```

The backend endpoint was:

```text
10.244.1.2:8080
```

## 22.2 Initial Connectivity

Frontend successfully received Nginx HTML.

Intruder also successfully received Nginx HTML.

This matched the expected initial open-network behavior.

## 22.3 Default-Deny Test

The default-deny NetworkPolicy was created successfully.

However, both frontend and intruder continued receiving Nginx HTML.

This did not match the expected isolation result.

## 22.4 CNI Diagnosis

The following command was executed:

```bash
kubectl get daemonsets -A
```

Observed:

```text
NAMESPACE     NAME       DESIRED   CURRENT   READY
kube-system   kindnet    3         3         3
```

The cluster was using kindnet.

kindnet does not enforce Kubernetes NetworkPolicies.

Therefore, the policy objects were accepted, but the intended network isolation was not enforced.

## 22.5 DNS Diagnosis

The frontend had:

```text
nameserver 10.96.0.10
```

The CoreDNS Service and endpoints existed.

However, DNS resolution later timed out:

```text
;; connection timed out; no servers could be reached
```

Direct access to the backend ClusterIP also timed out:

```text
wget: download timed out
```

This indicates a connectivity problem beyond DNS resolution alone.

The frontend's failure to resolve the Service name should not be mistaken for proof that the allow policy is correct.

## 22.6 Recommended Resolution

Use a NetworkPolicy-capable CNI such as Calico or Cilium.

For the existing kind cluster, avoid blindly installing a second CNI over kindnet.

A separate local kind cluster configured for a supported CNI is a safer and more predictable way to finish the lab while preserving the existing cluster.

After the new cluster is ready:

1. Confirm the CNI is installed and healthy.
2. Confirm CoreDNS works.
3. Reapply `workloads.yaml`.
4. Test initial connectivity.
5. Apply `default-deny.yaml`.
6. Test that both clients are blocked.
7. Apply `allow-frontend-to-backend.yaml`.
8. Confirm frontend succeeds and intruder fails.

**Important:** The current kindnet lab demonstrates manifest creation and troubleshooting, but it does not yet demonstrate successful NetworkPolicy enforcement. Do not record the final isolation tests as passed until they work on a NetworkPolicy-capable cluster.

---

# 23. Assignment Questions and Answers

## Question 1: Why does `allow-frontend-to-backend.yaml` specify port 8080 instead of the Service port 80?

**Answer:**

The Service exposes port 80 to clients and forwards the traffic to the backend container's targetPort 8080.

NetworkPolicy rules apply to traffic at the Pod network level.

Therefore, the policy must allow the backend container's destination port, which is 8080, rather than the Service's exposed port 80.

## Question 2: Write a reference YAML snippet that allows egress DNS traffic (UDP/TCP 53) to CoreDNS.

**Answer:**

```yaml
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: allow-dns-egress
  namespace: netpol-lab
spec:
  podSelector: {}
  policyTypes:
    - Egress
  egress:
    - to:
        - namespaceSelector:
            matchLabels:
              kubernetes.io/metadata.name: kube-system
          podSelector:
            matchLabels:
              k8s-app: kube-dns
      ports:
        - protocol: UDP
          port: 53
        - protocol: TCP
          port: 53
```

This permits selected Pods to send DNS traffic to CoreDNS on UDP and TCP port 53, assuming the namespace and Pod labels match the cluster.

## Question 3: What happens if you apply a NetworkPolicy to a cluster whose CNI does not support NetworkPolicies?

**Answer:**

Kubernetes may accept and store the NetworkPolicy resource, but the networking plugin does not enforce its rules.

As a result, Pods may continue communicating even though the NetworkPolicy exists.

A NetworkPolicy-capable CNI, such as Calico or Cilium, is required for enforcement.

---

# 24. Interview Questions and Answers

## Question 1: What is the default network behavior between Pods in different Kubernetes namespaces?

**Answer:**

By default, Kubernetes generally allows Pods to communicate with other Pods across namespaces.

This is part of the default flat networking model.

NetworkPolicies can restrict this communication by selecting Pods and defining permitted ingress and egress traffic.

## Question 2: Why might a correctly written NetworkPolicy appear to do nothing in a cluster?

**Answer:**

The cluster's CNI plugin may not support or enforce Kubernetes NetworkPolicies.

Kubernetes can accept the policy object without the networking implementation enforcing it.

A NetworkPolicy-capable CNI such as Calico or Cilium is required.

## Question 3: What happens to DNS resolution when you apply a default-deny Egress NetworkPolicy, and how do you fix it?

**Answer:**

A default-deny Egress policy blocks outgoing DNS requests unless they are explicitly allowed.

As a result, Pods may be unable to resolve Service names or other DNS records.

To fix this, create an Egress allow rule permitting UDP and TCP traffic on port 53 to the CoreDNS Pods in the `kube-system` namespace.

## Question 4: Are Kubernetes NetworkPolicies evaluated in priority order with explicit deny rules, or are they additive?

**Answer:**

Kubernetes NetworkPolicies are additive.

They do not use priority ordering or explicit deny rules like some traditional firewalls.

When multiple policies select a Pod, their allowed traffic is combined.

A default-deny policy can isolate a Pod, while another applicable policy adds specific permitted traffic.

## Question 5: How do you allow traffic only from Pods with label `app=api` inside a specific namespace labeled `env=prod`?

**Answer:**

Use `namespaceSelector` and `podSelector` in the same `from` list item:

```yaml
ingress:
  - from:
      - namespaceSelector:
          matchLabels:
            env: prod
        podSelector:
          matchLabels:
            app: api
```

Because both selectors are in the same list item, both conditions must match.

This is AND logic.

## Question 6: Does a NetworkPolicy evaluate the Service port or the Pod's targetPort?

**Answer:**

NetworkPolicy evaluates traffic at the Pod network level, using the destination port on the Pod.

For this assignment, the Service port is 80 and the backend targetPort is 8080.

Therefore, the NetworkPolicy must allow port 8080.

## Question 7: What OSI layer do standard Kubernetes NetworkPolicies operate on (L3/L4 vs L7)?

**Answer:**

Standard Kubernetes NetworkPolicies operate primarily at:

- Layer 3 — Network layer, for IP addresses and CIDR ranges.
- Layer 4 — Transport layer, for TCP, UDP, SCTP, and ports.

Standard NetworkPolicies do not provide application-layer Layer 7 filtering such as HTTP URL or method-based rules.

Some networking platforms provide additional Layer 7 policy capabilities, but those are extensions beyond standard Kubernetes NetworkPolicy behavior.

---

# 25. Cleanup

After completing the practical, delete the lab namespace:

```bash
kubectl delete namespace netpol-lab
```

Expected:

```text
namespace "netpol-lab" deleted
```

Verify:

```bash
kubectl get namespaces
```

The `netpol-lab` namespace should no longer appear.

Deleting the namespace removes its namespaced resources, including:

- Backend Pod.
- Frontend Pod.
- Intruder Pod.
- Backend Service.
- Default-deny NetworkPolicy.
- Frontend-to-backend NetworkPolicy.
- Any additional lab policies created in that namespace.

Your YAML files remain in your local project folder.

Do not delete your kind or minikube cluster if you still need it for other DevOps assignments.

---

# 26. Cost and Safety Notes

This lab is designed to run locally.

- No AWS EKS resources are required.
- No AWS infrastructure is created.
- No cloud charges are planned.

Keep your existing local cluster if it is being used for other assignments.

When configuring a new CNI, avoid overwriting an existing cluster's networking configuration without a backup and a clear recovery plan.

---

# 27. Key Takeaways

After completing Day 69, the most important concepts are:

1. Kubernetes networking allows Pods to communicate within a cluster.
2. NetworkPolicies control incoming and outgoing Pod traffic.
3. CNI provides Pod networking and may enforce NetworkPolicies.
4. Not every CNI supports NetworkPolicy enforcement.
5. Ingress means incoming traffic.
6. Egress means outgoing traffic.
7. Default-deny ingress blocks incoming traffic unless explicitly allowed.
8. Pod selectors identify the workloads protected by a policy.
9. Namespace selectors identify permitted namespaces.
10. NetworkPolicies are additive.
11. Selectors in the same list item use AND logic.
12. Separate selector list items use OR logic.
13. Services provide stable network endpoints.
14. Service port and targetPort are different.
15. NetworkPolicy uses the destination Pod port.
16. CoreDNS resolves Kubernetes Service names.
17. Default-deny Egress can block DNS.
18. DNS generally uses UDP and TCP port 53.
19. A correctly written NetworkPolicy still requires a supporting CNI.
20. Troubleshooting should verify the CNI, Pods, Services, endpoints, and DNS separately.

---

# 28. Final Conclusion

Day 69 introduces Kubernetes NetworkPolicies and zero-trust networking.

The practical begins by creating a namespace named `netpol-lab`, deploying a frontend Pod, a backend Pod, an intruder Pod, and a backend ClusterIP Service.

Initially, both frontend and intruder can reach the backend.

Next, a default-deny ingress NetworkPolicy is applied to all Pods in the namespace. This should block incoming traffic.

Finally, a specific allow policy is created to permit frontend traffic to the backend on TCP port 8080.

The intended result is that the frontend can communicate with the backend while the intruder remains blocked.

The assignment also teaches CNI enforcement, DNS egress, selector logic, additive policies, and the importance of using Service DNS names instead of hard-coded Pod IP addresses.

The key lesson is:

**Deny by default. Allow by intent. Contain lateral movement.**

A NetworkPolicy is not effective merely because it exists in Kubernetes. Always verify that the cluster's networking implementation actually enforces it.
