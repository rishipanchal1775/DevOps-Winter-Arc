# Day 73 — Progressive Delivery: Blue/Green & Canary Deployments

**DevOps Winter Arc | Week 10 | Day 73**

**Topics:** Kubernetes Deployments, Blue/Green Releases, Canary Releases, Traffic Switching, Rollback, Argo Rollouts, Prometheus and Database Migration Strategies.

---

# 1. Introduction

Day 73 introduced me to Progressive Delivery, an important concept in modern DevOps and Kubernetes.

In previous Kubernetes assignments, I learned how to create Pods, Deployments, and Services and how to expose applications inside a cluster.

However, deploying an application is not just about making it run. In real-world production environments, we also need to consider:

- How can we release a new application version safely?
- How can we avoid affecting all users if a release fails?
- How can we test a new version before making it available to everyone?
- How can we switch back to the previous version quickly?
- How can we monitor application health during a release?

These problems are addressed by Progressive Delivery.

In this assignment, I practiced:

1. Understanding Rolling Updates.
2. Implementing Blue/Green deployment.
3. Switching traffic between Blue and Green versions.
4. Performing a rollback.
5. Simulating Canary traffic distribution.
6. Understanding Argo Rollouts.
7. Understanding Prometheus-based release analysis.
8. Understanding database compatibility during application releases.

The practical uses a local Kubernetes cluster and does not require AWS infrastructure.

# 2. What is Progressive Delivery?

Progressive Delivery is a software release approach in which a new application version is introduced gradually and evaluated before being made available to all users.

Instead of deploying a new version to everyone immediately, we control how the new version receives traffic.

For example, imagine an application currently running Version 1.0.

The development team has released Version 2.0, which contains new features and bug fixes.

Deploying Version 2.0 directly to every user could be risky. If it contains a bug, all users might be affected.

Progressive Delivery reduces this risk by controlling the release.

A possible process:

1. Deploy Version 2.0 alongside Version 1.0.
2. Test the new version.
3. Send a small portion of traffic to Version 2.0.
4. Monitor errors and performance.
5. Increase traffic if the release is healthy.
6. Complete the rollout.
7. Roll back if problems are detected.

The main objective is to make software releases safer, more controlled, and easier to recover from.

# 3. Why do we need Progressive Delivery?

Consider an e-commerce application.

Version 1.0 is currently serving customers. Version 2.0 introduces a new checkout feature.

If Version 2.0 has a payment-processing bug, deploying it directly to every customer could affect the entire business.

Progressive Delivery helps reduce this risk.

Important benefits:

**1. Reduced blast radius**

A failure initially affects a smaller portion of users when a Canary strategy is used.

**2. Safer releases**

The new version can be tested before receiving all production traffic.

**3. Faster rollback**

The previous working version can remain available during the release.

**4. Better monitoring**

Metrics can be evaluated before promoting the new version.

**5. Controlled traffic**

Traffic can be switched or gradually shifted between application versions.

# 4. Understanding the three deployment strategies

There are three important deployment strategies covered in this assignment.

## 4.1 Rolling Update

A Rolling Update gradually replaces old application Pods with new Pods.

For example, suppose an application has three replicas running Version 1.0.

During an update, Kubernetes gradually creates Version 2.0 Pods and terminates old Pods.

The transition looks like this:

```text
Before:
BLUE  BLUE  BLUE

During:
BLUE  BLUE  GREEN
BLUE  GREEN GREEN

After:
GREEN GREEN GREEN
```

Kubernetes Deployments use RollingUpdate as their default deployment strategy unless configured otherwise.

Two important configuration options are:

**maxSurge**

Defines the maximum number of extra Pods that can be created above the desired replica count during an update.

**maxUnavailable**

Defines the maximum number of desired Pods that can be unavailable during an update.

Example:

```yaml
strategy:
  type: RollingUpdate
  rollingUpdate:
    maxSurge: 1
    maxUnavailable: 0
```

This configuration allows Kubernetes to create one extra Pod while keeping the desired number of available replicas.

## 4.2 Blue/Green Deployment

Blue/Green deployment maintains two application environments.

- Blue represents the current stable version.
- Green represents the new version.

Both versions can run simultaneously.

Initially, all traffic goes to Blue.

After testing Green, we switch traffic to Green.

If something goes wrong, we switch traffic back to Blue.

Example:

```text
                 CLIENT
                    |
                    v
              KUBERNETES
                SERVICE
                    |
             Initially BLUE
                    |
          ---------------------
          |                   |
          v                   v
      BLUE v1.0            GREEN v2.0
      3 Pods                1 Pod
      Stable                New
```

The important point is that both versions are already running.

We only change the Service selector to switch traffic.

**Advantages:**

- Simple traffic switching.
- Fast rollback.
- New version can be tested before cutover.
- Previous version remains available.

**Disadvantages:**

- Requires resources for both versions.
- Database compatibility must be considered.
- Switching traffic does not guarantee that existing client connections move instantly.

## 4.3 Canary Deployment

Canary deployment introduces a new version to a smaller portion of traffic before promoting it to all users.

For example:

```text
Stage 1: 90% old version / 10% new version

Stage 2: 75% old version / 25% new version

Stage 3: 50% old version / 50% new version

Stage 4: 100% new version
```

The exact percentages depend on the traffic-management system.

The objective is to monitor the new version under real traffic while limiting the initial impact of a failure.

**Advantages:**

- Smaller initial blast radius.
- Real-world validation.
- Gradual release.
- Opportunity to detect performance problems.

**Disadvantages:**

- Requires traffic management.
- Requires monitoring and analysis.
- Can be more complex to configure.
- Old and new application versions may need to work with the same database.

# 5. Difference Between Rolling Update, Blue/Green and Canary

| Factor | Rolling Update | Blue/Green | Canary |
|---|---|---|---|
| Release method | Gradually replaces Pods | Switches between two versions | Gradually exposes new version |
| Traffic control | Based on Pod availability | Service selector switch in this lab | Traffic weights or endpoint distribution |
| Rollback | Deployment rollback or another update | Switch Service back | Withdraw Canary traffic |
| Blast radius | Depends on rollout configuration | Can affect all users after cutover | Initially smaller |
| Resource usage | Usually lower | Both versions run simultaneously | Depends on deployment and routing |
| Complexity | Low | Medium | Medium to high |

# 6. Understanding the Kubernetes Architecture Used in This Lab

The practical uses Kubernetes resources inside a namespace named:

```text
delivery-lab
```

The architecture contains:

- One Namespace.
- One Blue Deployment.
- One Green Deployment.
- One Kubernetes Service.
- Temporary curl tester Pods.

The Blue Deployment has three replicas.

The Green Deployment has one replica.

The Service initially selects only Blue Pods.

## 6.1 What is a Namespace?

A Namespace provides logical separation for Kubernetes resources.

For this assignment:

```yaml
apiVersion: v1
kind: Namespace
metadata:
  name: delivery-lab
```

All lab resources are created inside this namespace.

## 6.2 What is a Deployment?

A Deployment manages application Pods and maintains the requested number of replicas.

For example:

```yaml
replicas: 3
```

means Kubernetes should maintain three Pods for that Deployment.

## 6.3 What is a Service?

A Kubernetes Service provides a stable network endpoint for accessing a group of Pods.

Pods can be replaced, and their IP addresses can change.

A Service provides a stable way to reach the selected Pods.

## 6.4 What are Labels and Selectors?

Labels are key-value pairs attached to Kubernetes resources.

Example Blue Pod labels:

```yaml
labels:
  app: demo
  version: blue
```

Example Green Pod labels:

```yaml
labels:
  app: demo
  version: green
```

A Service uses selectors to identify which Pods should receive traffic.

Example:

```yaml
selector:
  app: demo
  version: blue
```

This selects only Blue Pods.

# 7. Prerequisites

The practical requires:

- Linux terminal.
- Docker.
- kubectl.
- A running local Kubernetes cluster.
- kind or Minikube.

Check the Kubernetes CLI:

```bash
kubectl version --client
```

Check the current context:

```bash
kubectl config current-context
```

Check cluster connectivity:

```bash
kubectl cluster-info
```

Check nodes:

```bash
kubectl get nodes
```

The node should show:

```text
STATUS: Ready
```

If a local kind cluster is required:

```bash
kind create cluster --name day73-lab
```

Verify:

```bash
kubectl get nodes
```

If using Minikube:

```bash
minikube start
kubectl get nodes
```

**Important:** Use an existing working cluster if possible. Do not recreate a cluster unnecessarily.

# 8. Create the Day 73 Project

Navigate to the Week 10 directory:

```bash
cd ~/DevOps-Winter-Arc/Week10
```

Create the project:

```bash
mkdir -p day73-progressive-delivery
cd day73-progressive-delivery
```

Check the directory:

```bash
pwd
```

Expected:

```text
~/DevOps-Winter-Arc/Week10/day73-progressive-delivery
```

The project structure:

```text
day73-progressive-delivery/
├── blue-green.yaml
├── README.md
└── evidence/
    ├── 01-initial-blue.png
    ├── 02-green-cutover.png
    ├── 03-blue-rollback.png
    └── 04-canary-test.png
```

The `evidence/` directory is where I can store screenshots of the practical results.

# 9. Create the Kubernetes Manifest

Create:

```bash
nano blue-green.yaml
```

Paste:

```yaml
apiVersion: v1
kind: Namespace
metadata:
  name: delivery-lab

---
apiVersion: apps/v1
kind: Deployment
metadata:
  name: app-blue
  namespace: delivery-lab
spec:
  replicas: 3
  selector:
    matchLabels:
      app: demo
      version: blue
  template:
    metadata:
      labels:
        app: demo
        version: blue
    spec:
      containers:
        - name: echo
          image: hashicorp/http-echo:1.0
          args:
            - "-text=Version BLUE (v1.0)"
          ports:
            - containerPort: 5678

---
apiVersion: apps/v1
kind: Deployment
metadata:
  name: app-green
  namespace: delivery-lab
spec:
  replicas: 1
  selector:
    matchLabels:
      app: demo
      version: green
  template:
    metadata:
      labels:
        app: demo
        version: green
    spec:
      containers:
        - name: echo
          image: hashicorp/http-echo:1.0
          args:
            - "-text=Version GREEN (v2.0)"
          ports:
            - containerPort: 5678

---
apiVersion: v1
kind: Service
metadata:
  name: web-svc
  namespace: delivery-lab
spec:
  type: ClusterIP
  selector:
    app: demo
    version: blue
  ports:
    - protocol: TCP
      port: 80
      targetPort: 5678
```

Save the file.

**Important note:** The assignment's Blue/Green manifest does not define the Service used by the later traffic-testing commands. I included `web-svc` as an additional resource so the practical can work from a clean environment.

# 10. Understand the Manifest

## 10.1 Namespace

```yaml
kind: Namespace
metadata:
  name: delivery-lab
```

Creates a separate namespace for this practical.

## 10.2 Blue Deployment

```yaml
metadata:
  name: app-blue
```

This Deployment manages the stable version.

```yaml
replicas: 3
```

Three Blue Pods should run.

```yaml
args:
  - "-text=Version BLUE (v1.0)"
```

The application responds with:

```text
Version BLUE (v1.0)
```

## 10.3 Green Deployment

```yaml
metadata:
  name: app-green
```

This Deployment manages the new version.

```yaml
replicas: 1
```

One Green Pod should run.

Its response is:

```text
Version GREEN (v2.0)
```

## 10.4 Service

```yaml
kind: Service
metadata:
  name: web-svc
```

Creates a ClusterIP Service named `web-svc`.

Initially, its selector is:

```yaml
selector:
  app: demo
  version: blue
```

Therefore, the Service routes traffic only to Blue Pods.

The Service listens on port 80 and forwards requests to container port 5678.

# 11. Validate and Apply the Manifest

Validate the YAML:

```bash
kubectl apply --dry-run=client -f blue-green.yaml
```

Apply:

```bash
kubectl apply -f blue-green.yaml
```

Wait for the Pods:

```bash
kubectl wait \
  --for=condition=ready \
  pod \
  -l app=demo \
  -n delivery-lab \
  --timeout=120s
```

Check Deployments:

```bash
kubectl get deployments -n delivery-lab
```

Expected:

```text
NAME       READY   UP-TO-DATE   AVAILABLE
app-blue   3/3     3            3
app-green  1/1     1            1
```

Check Pods:

```bash
kubectl get pods -n delivery-lab --show-labels
```

Check Service:

```bash
kubectl get svc -n delivery-lab
```

Check endpoints:

```bash
kubectl get endpoints web-svc -n delivery-lab
```

Initially, the Service should have three Blue endpoints.

# 12. Understand the Traffic Testing Command

The practical uses a temporary Pod containing curl to send requests to the Service.

Why?

Because `web-svc` is a ClusterIP Service and is accessible inside the cluster.

We therefore create a temporary tester Pod.

Command:

```bash
kubectl run tester \
  -n delivery-lab \
  --rm -i \
  --restart=Never \
  --image=curlimages/curl:8.10.1 \
  -- sh -c 'for i in 1 2 3 4; do curl -s http://web-svc; done'
```

Explanation:

| Argument | Meaning |
|---|---|
| `kubectl run tester` | Creates a Pod named tester |
| `-n delivery-lab` | Uses the lab namespace |
| `--rm` | Removes the temporary Pod after execution |
| `-i` | Keeps input attached |
| `--restart=Never` | Creates a standalone Pod |
| `--image` | Specifies the curl image |
| `curl -s http://web-svc` | Sends an HTTP request to the Service |

# 13. Lab 1 — Verify 100% Blue Traffic

Initially, the Service selector is:

```yaml
selector:
  app: demo
  version: blue
```

Execute:

```bash
kubectl run tester \
  -n delivery-lab \
  --rm -i \
  --restart=Never \
  --image=curlimages/curl:8.10.1 \
  -- sh -c 'for i in 1 2 3 4; do curl -s http://web-svc; done'
```

Expected:

```text
Version BLUE (v1.0)
Version BLUE (v1.0)
Version BLUE (v1.0)
Version BLUE (v1.0)
```

Explanation:

- The Service selects Blue Pods.
- All three Blue replicas are eligible.
- Green is running but is not selected.
- All requests go to Blue.

This demonstrates the initial stable production environment.

**Evidence:** Save a screenshot showing all four Blue responses.

# 14. Lab 2 — Blue/Green Cutover to Green

Now we are ready to switch traffic to the new version.

Change the Service selector:

```bash
kubectl patch service web-svc \
  -n delivery-lab \
  -p '{"spec":{"selector":{"app":"demo","version":"green"}}}'
```

Expected:

```text
service/web-svc patched
```

The Service now selects:

```yaml
selector:
  app: demo
  version: green
```

Test traffic:

```bash
kubectl run tester \
  -n delivery-lab \
  --rm -i \
  --restart=Never \
  --image=curlimages/curl:8.10.1 \
  -- sh -c 'for i in 1 2 3 4; do curl -s http://web-svc; done'
```

Expected:

```text
Version GREEN (v2.0)
Version GREEN (v2.0)
Version GREEN (v2.0)
Version GREEN (v2.0)
```

Explanation:

- The Service selector was changed.
- Green Pods now match the selector.
- Blue Pods are still running.
- All new requests through the Service are directed to Green endpoints.

This demonstrates Blue/Green traffic cutover.

**Evidence:** Save a screenshot showing Green responses.

# 15. Lab 3 — Rollback to Blue

Suppose Version 2.0 has a problem after release.

We want to restore traffic to the previous working version.

Execute:

```bash
kubectl patch service web-svc \
  -n delivery-lab \
  -p '{"spec":{"selector":{"app":"demo","version":"blue"}}}'
```

Expected:

```text
service/web-svc patched
```

Test:

```bash
kubectl run tester \
  -n delivery-lab \
  --rm -i \
  --restart=Never \
  --image=curlimages/curl:8.10.1 \
  -- sh -c 'for i in 1 2 3 4; do curl -s http://web-svc; done'
```

Expected:

```text
Version BLUE (v1.0)
Version BLUE (v1.0)
Version BLUE (v1.0)
Version BLUE (v1.0)
```

Explanation:

- Blue is still running.
- Green is still running.
- The Service selector is changed back to Blue.
- New requests are directed to Blue endpoints.

This demonstrates a fast traffic rollback.

**Important:** This is a Service traffic rollback, not a Deployment revision rollback. The Green Deployment remains deployed. Existing connections are not necessarily moved instantly.

**Evidence:** Save a screenshot showing Blue responses after rollback.

# 16. Lab 4 — Canary Traffic Split (75% Blue / 25% Green Approximation)

Now we will demonstrate Canary-style traffic distribution.

Current replicas:

| Version | Replicas |
|---|---:|
| Blue | 3 |
| Green | 1 |
| Total | 4 |

The Service currently selects only Blue.

To allow both versions to receive traffic, remove the version selector.

Execute:

```bash
kubectl patch service web-svc \
  -n delivery-lab \
  --type=json \
  -p '[{"op":"remove","path":"/spec/selector/version"}]'
```

Expected:

```text
service/web-svc patched
```

The Service selector becomes:

```yaml
selector:
  app: demo
```

Now both Blue and Green Pods match.

## 16.1 Verify the Service selector

```bash
kubectl get svc web-svc -n delivery-lab -o yaml
```

Expected selector:

```yaml
selector:
  app: demo
```

## 16.2 Verify endpoints

```bash
kubectl get endpoints web-svc -n delivery-lab
```

There should be four eligible Pod IP addresses on port 5678.

## 16.3 Send eight requests

```bash
kubectl run tester \
  -n delivery-lab \
  --rm -i \
  --restart=Never \
  --image=curlimages/curl:8.10.1 \
  -- sh -c 'for i in $(seq 1 8); do curl -s http://web-svc; done'
```

Expected output should contain a mixture of:

```text
Version BLUE (v1.0)
Version GREEN (v2.0)
Version BLUE (v1.0)
Version BLUE (v1.0)
Version GREEN (v2.0)
Version BLUE (v1.0)
Version BLUE (v1.0)
Version BLUE (v1.0)
```

The exact order and number of each response can vary.

## 16.4 Why is this approximately 75/25?

There are four matching Pods:

- Three Blue Pods.
- One Green Pod.

The approximate endpoint ratio is:

\[
\text{Blue} = \frac{3}{4}\times100 = 75\%
\]

\[
\text{Green} = \frac{1}{4}\times100 = 25\%
\]

**Important limitation:** Native Kubernetes Services do not guarantee exact weighted traffic percentages. Replica counts create an approximate distribution across eligible endpoints. Eight requests are not guaranteed to produce exactly six Blue and two Green responses.

For precise weighted traffic routing, production systems can use a service mesh, an appropriate Ingress or Gateway implementation, or Argo Rollouts integrated with a traffic-management provider.

**Evidence:** Save a screenshot showing both Blue and Green responses.

# 17. Understanding Argo Rollouts

Argo Rollouts is a Kubernetes progressive delivery controller.

It extends the capabilities of standard Kubernetes Deployments and supports advanced release strategies.

In our practical, we manually switched traffic using:

```bash
kubectl patch service
```

In production, manual traffic changes are difficult to maintain and automate.

Argo Rollouts helps automate:

- Canary releases.
- Blue/Green releases.
- Traffic shifting.
- Release promotion.
- Metric-based analysis.
- Rollback and abort operations.

## 17.1 Rollout Custom Resource

Argo Rollouts introduces a Kubernetes custom resource called `Rollout`.

It provides more advanced release controls than a standard Deployment.

## 17.2 Traffic weights

Argo Rollouts can work with supported traffic-management providers to progressively shift traffic.

Example:

```text
10% → 25% → 50% → 100%
```

## 17.3 AnalysisTemplate

An AnalysisTemplate defines the metrics and conditions used to evaluate a release.

Examples:

- HTTP 5xx error rate.
- p95 response latency.
- Application success rate.
- Availability.

## 17.4 Automatic promotion

If analysis results satisfy the configured conditions, a rollout can continue to the next step or be promoted.

## 17.5 Automatic rollback or abort

If the new version fails the defined analysis, Argo Rollouts can abort the rollout and restore the stable traffic configuration, depending on the rollout strategy and integration.

### Example production flow

```text
Deploy new version
        |
        v
Send 10% traffic to Canary
        |
        v
Evaluate Prometheus metrics
        |
        v
Are metrics healthy?
      /       \
    YES        NO
     |          |
     v          v
 Increase     Abort
 traffic      rollout
     |          |
     v          v
 25%, 50%     Restore
     |        stable
     v
 100% traffic
```

Argo Rollouts and Prometheus integration are learning topics in this practical. The manual Kubernetes lab does not install or configure them.

# 18. Understanding Prometheus and Release Analysis

Prometheus is an open-source monitoring and metrics collection system.

It can collect metrics from applications and infrastructure.

During a progressive release, monitoring helps determine whether the new version is healthy.

Important metrics:

| Metric | Meaning |
|---|---|
| 5xx error rate | Percentage of server error responses |
| p95 latency | Response time within which 95% of requests complete |
| Success rate | Percentage of successful requests |
| Availability | Whether the application is available |
| CPU usage | Processor utilization |
| Memory usage | Memory consumption |

Example release policy:

- Promote when the error rate stays below the agreed threshold.
- Promote when latency remains within the service objective.
- Abort when application failures increase significantly.

These are illustrative release criteria. Actual thresholds should be based on the application's service-level objectives.

# 19. Database Migration During Progressive Delivery

This is an important production concept.

During Blue/Green and Canary releases, old and new application versions may run simultaneously.

Both versions might communicate with the same database.

This can create compatibility problems if database schema changes are destructive.

## 19.1 Example problem

Suppose Version 1.0 uses a database column:

```text
email
```

Version 2.0 introduces:

```text
email_address
```

If we immediately delete the old `email` column, Version 1.0 may stop working.

If Version 2.0 then fails and we roll back the application, Version 1.0 cannot operate correctly because its required column has been removed.

This shows why application rollback alone is not enough.

## 19.2 Expand-and-Contract pattern

A safer migration strategy is Expand-and-Contract.

**Stage 1: Expand**

1. Add the new database column.
2. Keep the old column.
3. Make the application compatible with both.
4. Deploy the new version.
5. Migrate data if necessary.

**Stage 2: Contract**

1. Confirm the old version is no longer needed.
2. Confirm data migration is complete.
3. Remove the old column in a later release.

Example:

```text
Before:
email

Expand:
email + email_address

Migrate:
Both columns supported

Contract:
email_address
```

The key lesson is that database changes should remain backward-compatible while multiple application versions are running.

# 20. Important Kubernetes Commands

| Command | Purpose |
|---|---|
| `kubectl get nodes` | Check cluster nodes |
| `kubectl get namespaces` | List namespaces |
| `kubectl apply -f blue-green.yaml` | Apply lab resources |
| `kubectl get deployments -n delivery-lab` | Check Deployments |
| `kubectl get pods -n delivery-lab --show-labels` | Check Pods and labels |
| `kubectl get svc -n delivery-lab` | Check Services |
| `kubectl get endpoints web-svc -n delivery-lab` | Check Service endpoints |
| `kubectl patch service web-svc ...` | Change Service selectors |
| `kubectl get svc web-svc -o yaml` | Inspect Service configuration |
| `kubectl describe pod POD_NAME -n delivery-lab` | Troubleshoot a Pod |
| `kubectl get events -n delivery-lab` | Inspect namespace events |
| `kubectl delete namespace delivery-lab` | Remove lab resources |

# 21. Troubleshooting

## Problem 1: Kubernetes node is NotReady

Check:

```bash
kubectl get nodes
kubectl cluster-info
```

Make sure the local cluster is running.

## Problem 2: Pods show ImagePullBackOff

Check:

```bash
kubectl get pods -n delivery-lab
```

Describe the affected Pod:

```bash
kubectl describe pod POD_NAME -n delivery-lab
```

Inspect events:

```bash
kubectl get events -n delivery-lab --sort-by=.lastTimestamp
```

Possible causes include image-pull errors and registry connectivity issues.

## Problem 3: Service not found

Check:

```bash
kubectl get svc -n delivery-lab
```

If missing, verify the Service resource exists in `blue-green.yaml` and apply it again:

```bash
kubectl apply -f blue-green.yaml
```

## Problem 4: Service has no endpoints

Check:

```bash
kubectl get pods -n delivery-lab --show-labels
kubectl get svc web-svc -n delivery-lab -o yaml
kubectl get endpoints web-svc -n delivery-lab
```

Make sure:

- Pods are Ready.
- Service selectors match Pod labels.
- All resources are in the same namespace.

## Problem 5: Green does not receive traffic

Inspect the Service selector:

```bash
kubectl get svc web-svc -n delivery-lab -o yaml
```

For Green-only traffic, it should be:

```yaml
selector:
  app: demo
  version: green
```

## Problem 6: Canary does not show an exact 75/25 split

This is expected.

Native Kubernetes Services do not guarantee exact weighted traffic percentages.

Check whether all four Pods are endpoints:

```bash
kubectl get endpoints web-svc -n delivery-lab
```

The replica ratio is an approximation, not a strict traffic guarantee.

# 22. Submission Checklist

The assignment deliverables are:

- [ ] Submit `blue-green.yaml`.
- [ ] Attach terminal output showing 100% Blue responses before cutover.
- [ ] Attach terminal output showing 100% Green responses after cutover.
- [ ] Attach terminal output showing mixed Blue and Green responses during the eight-request Canary test.
- [ ] Compare Rolling Update, Blue/Green, and Canary in terms of blast radius, rollback speed, and compute cost.
- [ ] Explain why destructive database schema changes can break rollback.

Recommended evidence:

| Screenshot | What it proves |
|---|---|
| 01 — Initial resources | Blue and Green Deployments are running |
| 02 — Initial Blue traffic | Service sends traffic to Blue |
| 03 — Green cutover | Service sends traffic to Green |
| 04 — Blue rollback | Service returns traffic to Blue |
| 05 — Canary traffic | Both versions receive requests |

Never create fake screenshots or report expected output as actual observed output.

# 23. Interview Questions and Answers

**Q1. What is Progressive Delivery?**

Progressive Delivery is a release approach in which a new application version is introduced gradually, monitored, and promoted when it meets defined health conditions.

**Q2. What is Blue/Green deployment?**

Blue/Green deployment maintains two application versions simultaneously and switches traffic from the old version to the new version after validation.

**Q3. Why is Blue/Green rollback fast?**

Because the previous version remains deployed. We can switch the Service selector back to the old version without recreating its Pods.

**Q4. What is Canary deployment?**

Canary deployment sends a smaller portion of traffic to a new version before gradually exposing it to more users.

**Q5. What is blast radius?**

Blast radius is the extent of impact caused by a failure.

Canary deployment helps reduce the initial blast radius.

**Q6. Can a Kubernetes Service guarantee a 75/25 traffic split?**

No. A native Kubernetes Service does not support exact weighted traffic routing. Replica counts can approximate a distribution across endpoints.

**Q7. What is Argo Rollouts?**

Argo Rollouts is a Kubernetes progressive delivery controller that supports advanced deployment strategies, traffic shifting, analysis, promotion, and rollback.

**Q8. What is an AnalysisTemplate?**

It defines the metrics and conditions that Argo Rollouts evaluates to determine whether a release should continue or abort.

**Q9. How does Prometheus help Canary deployments?**

Prometheus collects application and infrastructure metrics that can be evaluated during a Canary release to determine whether the new version is healthy.

**Q10. What is p95 latency?**

It is the response time within which 95% of requests complete. It helps measure slow application behavior.

**Q11. Why can a database schema change break rollback?**

The previous application version may depend on a database column that the new release has removed.

**Q12. What is Expand-and-Contract?**

It is a database migration strategy that adds new structures while keeping old ones compatible, migrates applications and data, and removes obsolete structures only after the old version is no longer required.

**Q13. When should we use Blue/Green?**

When we want two versions running side by side, a simple traffic switch, and a fast way to return to the previous version.

**Q14. When should we use Canary?**

When we want to expose a new version to a small portion of real traffic and evaluate its health before full promotion.

# 24. Cleanup

After collecting screenshots and evidence, delete the lab namespace:

```bash
kubectl delete namespace delivery-lab
```

Verify:

```bash
kubectl get namespaces
```

The namespace should disappear after deletion completes.

This removes the lab Deployments, Pods, Service, and other resources in that namespace.

No AWS resources were created, so there are no AWS resources to clean up.

# 25. Final Learning Summary

Day 73 introduced me to Progressive Delivery and how modern DevOps teams release application versions safely.

Through this assignment, I learned:

1. What Progressive Delivery means.
2. How Rolling Updates work.
3. What Blue/Green deployment is.
4. How Kubernetes Services use labels and selectors.
5. How to switch traffic from Blue to Green.
6. How to perform a fast traffic rollback.
7. What Canary deployment is.
8. How replica counts can approximate Canary traffic distribution.
9. Why native Kubernetes Services cannot guarantee exact traffic weights.
10. How Argo Rollouts automates progressive delivery.
11. How Prometheus metrics help evaluate application health.
12. Why database migrations must remain backward-compatible.
13. How Expand-and-Contract reduces database rollback risks.
14. The differences between Rolling Update, Blue/Green, and Canary deployments.

## Most Important Takeaway

A successful deployment is not just about making a new application version run.

It is about controlling how the new version reaches users, monitoring its behavior, and having a reliable recovery strategy if something goes wrong.

**Shift traffic gradually. Monitor every release. Keep rollback ready.**

---

**Assignment:** DevOps Winter Arc — Day 73  
**Topic:** Progressive Delivery — Blue/Green & Canary  
**Environment:** Local Kubernetes cluster using kind or Minikube  
**Cloud resources:** Not required
