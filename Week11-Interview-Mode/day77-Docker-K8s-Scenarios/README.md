# Day 77 — Docker Security, Image Optimization & Kubernetes Troubleshooting

## 1. Overview

Day 77 focuses on strengthening Docker container security, optimizing Docker images, and developing practical Kubernetes troubleshooting skills.

The objective is to understand how to identify container configuration problems, build secure and efficient Docker images, investigate common Kubernetes incidents, and explain troubleshooting approaches confidently in technical interviews.

### Learning Objectives

By completing Day 77, I should be able to:

- Identify security and performance problems in a Dockerfile.
- Build optimized Docker images using multi-stage builds.
- Understand Docker image layers and caching.
- Use `.dockerignore` to exclude unnecessary and sensitive files.
- Run containers as non-root users.
- Understand CMD, ENTRYPOINT, and exec form.
- Explain graceful container termination using SIGTERM.
- Troubleshoot Kubernetes Pods in CrashLoopBackOff.
- Diagnose Pods stuck in Pending.
- Troubleshoot Kubernetes Service and Ingress connectivity issues.
- Understand Kubernetes control plane and worker node components.
- Explain liveness, readiness, and startup probes.
- Understand CPU and memory requests and limits.
- Troubleshoot Kubernetes DNS issues.
- Prepare structured answers for Kubernetes and Docker interviews.

---

# 2. Project Structure

Create the project directory:

```bash
cd ~/DevOps-Winter-Arc/Week10

mkdir -p day77-docker-k8s-scenarios
cd day77-docker-k8s-scenarios
```

Create the required files:

```bash
touch Dockerfile.fixed
touch .dockerignore
touch k8s-playbooks.md
touch README.md
```

Expected directory structure:

```text
day77-docker-k8s-scenarios/
│
├── Dockerfile.fixed
├── .dockerignore
├── k8s-playbooks.md
└── README.md
```

File descriptions:

| File | Purpose |
|---|---|
| Dockerfile.fixed | Secure and optimized multi-stage Dockerfile |
| .dockerignore | Excludes unnecessary and sensitive files from the build context |
| k8s-playbooks.md | Troubleshooting procedures for common Kubernetes incidents |
| README.md | Complete documentation of Day 77 |

---

# 3. Docker Fundamentals

## 3.1 What is Docker?

Docker is a containerization platform used to package applications and their dependencies into portable images.

A Docker container provides an isolated runtime environment for an application.

For example, a Node.js application may require:

- Node.js runtime.
- Application source code.
- package.json.
- package-lock.json.
- Installed npm dependencies.
- Application configuration.

Docker packages the required application files and runtime into an image so the application can run consistently across different environments.

### Why do we use Docker?

1. Consistency across development, testing, and production.
2. Application portability.
3. Faster deployment.
4. Better resource utilization than traditional virtual machines in many workloads.
5. Isolation between application environments.
6. Easier integration with CI/CD pipelines.
7. Simplified application packaging and distribution.

## 3.2 Docker Image vs Container

| Docker Image | Docker Container |
|---|---|
| Read-only application template | Running or stopped instance of an image |
| Built using a Dockerfile | Created from an image |
| Can be stored in a registry | Runs on a Docker host |
| Can create multiple containers | Represents an individual container instance |

Example:

```bash
docker build -t my-app:1.0 .
docker run -d --name my-container my-app:1.0
```

The first command builds an image. The second creates and starts a container.

## 3.3 Docker Image Layers

Docker images are built using layers.

Instructions such as FROM, RUN, and COPY contribute to the image's filesystem layers or build results.

Docker caches reusable build steps when their instructions and relevant inputs have not changed.

Example:

```dockerfile
COPY package*.json ./
RUN npm ci
COPY . .
```

If only application source code changes, Docker may reuse the dependency installation layer.

This improves build speed.

### Best practice

Copy dependency manifests first, install dependencies, and then copy application source code.

Avoid copying the entire application before installing dependencies when unnecessary.

## 3.4 What is a Multi-Stage Docker Build?

A multi-stage build uses multiple FROM instructions in one Dockerfile.

The first stage prepares the application. The final stage contains only what is required to run it.

Benefits:

- Smaller runtime images.
- Fewer unnecessary build tools.
- Reduced attack surface.
- Separation of build-time and runtime dependencies.
- Cleaner production deployments.

Example:

```dockerfile
FROM node:20.18-alpine AS build

WORKDIR /app

COPY package*.json ./
RUN npm ci

COPY . .
RUN npm prune --omit=dev

FROM node:20.18-alpine AS runtime

WORKDIR /app

ENV NODE_ENV=production

COPY --from=build --chown=node:node /app/package*.json ./
COPY --from=build --chown=node:node /app/node_modules ./node_modules
COPY --from=build --chown=node:node /app/ ./

USER node

EXPOSE 3000

CMD ["node", "server.js"]
```

The runtime stage does not automatically inherit all files from the build stage. Only explicitly copied files are included.

## 3.5 CMD vs ENTRYPOINT

CMD provides the default command or arguments for a container.

ENTRYPOINT defines the executable that runs when the container starts.

Example:

```dockerfile
CMD ["node", "server.js"]
```

Exec form is preferred for application processes because it avoids introducing a shell as the normal command wrapper.

Example ENTRYPOINT:

```dockerfile
ENTRYPOINT ["node"]
CMD ["server.js"]
```

This starts Node with `server.js` as its default argument.

## 3.6 Docker Bridge vs Host Networking

### Bridge networking

- Common default for standalone Docker containers.
- Containers use an isolated Docker network.
- Containers can communicate through that network.
- Ports can be published to the host.

### Host networking

- Container shares the host's network namespace.
- Normal separate container IP isolation is not provided.
- Port publishing behaves differently and is generally unnecessary.

## 3.7 Docker Volumes vs Bind Mounts

### Docker Volume

Docker manages the storage location.

```bash
docker volume create app-data
```

### Bind Mount

A specific host directory or file is mounted into the container.

```bash
docker run -v "$PWD":/app node:20-alpine
```

Volumes are useful for persistent application data. Bind mounts are commonly useful during development.

---

# 4. Scenario Drill 1 — Dockerfile Security and Optimization

## 4.1 Original Insecure Dockerfile

The original Dockerfile:

```dockerfile
FROM node:latest
WORKDIR /app
COPY . .
RUN npm install
EXPOSE 3000
CMD npm start
```

This Dockerfile contains several security and optimization problems.

## 4.2 Problems Identified

| Problem | Explanation | Recommended solution |
|---|---|---|
| Using node:latest | Image version can change unexpectedly | Pin a specific supported version |
| Copying everything first | Reduces the benefit of dependency-layer caching | Copy package files first |
| Using npm install | Does not enforce lockfile installation as strictly as npm ci | Use npm ci |
| Running as root | Gives the application unnecessary privileges | Use USER node |
| Shell-form CMD | Can complicate signal handling | Use exec form |
| No .dockerignore | Unnecessary or sensitive files may enter the build context | Create .dockerignore |

## 4.3 Create the Fixed Dockerfile

Open the file:

```bash
nano Dockerfile.fixed
```

Add:

```dockerfile
# Stage 1: Build and prepare application
FROM node:20.18-alpine AS build

WORKDIR /app

# Copy dependency manifests first
COPY package*.json ./

# Install dependencies from lockfile
RUN npm ci

# Copy application source
COPY . .

# Remove development dependencies
RUN npm prune --omit=dev


# Stage 2: Production runtime
FROM node:20.18-alpine AS runtime

WORKDIR /app

ENV NODE_ENV=production

# Copy required application files
COPY --from=build --chown=node:node /app/package*.json ./
COPY --from=build --chown=node:node /app/node_modules ./node_modules
COPY --from=build --chown=node:node /app/ ./

# Run as non-root user
USER node

# Application port
EXPOSE 3000

# Start application using exec form
CMD ["node", "server.js"]
```

Save and exit:

- Press CTRL + O.
- Press ENTER.
- Press CTRL + X.

### Important assumptions

This example assumes:

- package.json exists.
- package-lock.json exists.
- The application entry point is server.js.
- The application listens on port 3000.
- The application can run using production dependencies only.

If the application uses `npm start`, use:

```dockerfile
CMD ["npm", "start"]
```

If the application requires a compilation step, add it to the build stage and copy the resulting build directory into the runtime stage.

For stricter image reproducibility, pin the image digest in addition to its version tag.

## 4.4 Explanation of the Improved Dockerfile

### Build Stage

```dockerfile
FROM node:20.18-alpine AS build
```

Creates the build stage using a specific Node.js Alpine image.

```dockerfile
COPY package*.json ./
RUN npm ci
```

Copies dependency manifests and installs dependencies from the lockfile.

```dockerfile
COPY . .
```

Copies application source after dependency installation, improving layer caching.

```dockerfile
RUN npm prune --omit=dev
```

Removes development dependencies from the prepared dependency tree.

### Runtime Stage

```dockerfile
FROM node:20.18-alpine AS runtime
```

Starts a fresh runtime stage.

```dockerfile
ENV NODE_ENV=production
```

Sets the Node.js application environment to production.

```dockerfile
COPY --from=build ...
```

Copies application files and dependencies from the build stage.

```dockerfile
USER node
```

Runs the application as a non-root user.

```dockerfile
CMD ["node", "server.js"]
```

Starts Node directly using exec form.

---

# 5. Create the .dockerignore File

## 5.1 What is .dockerignore?

The `.dockerignore` file tells Docker which files and directories to exclude from the build context.

Without it, unnecessary files may be transferred to the builder and accidentally included in the image.

It helps:

- Reduce build context size.
- Improve build performance.
- Avoid copying local dependencies.
- Reduce accidental exposure of sensitive files.
- Keep images cleaner.

## 5.2 Create .dockerignore

```bash
nano .dockerignore
```

Add:

```dockerignore
# Dependencies
node_modules
npm-debug.log
yarn-error.log

# Git
.git
.gitignore

# Environment and secrets
.env
.env.*
!.env.example

# Logs
*.log
logs/

# Test and coverage output
coverage/
.nyc_output/

# Local build output
dist/
build/

# Editors and operating system
.vscode/
.idea/
.DS_Store

# Docker configuration files
Dockerfile*
docker-compose*.yml
```

Do not place real credentials in `.env.example`.

A `.dockerignore` file reduces accidental inclusion but is not a substitute for secure secret management.

---

# 6. Docker Validation and Testing

## 6.1 Check Docker Installation

```bash
docker --version
docker info
```

If `docker info` fails, check whether the Docker daemon is running and whether your user has permission to access it.

## 6.2 Check Application Files

```bash
ls -la
```

A successful application build requires the expected Node.js project files.

## 6.3 Build the Image

```bash
docker build -f Dockerfile.fixed -t day77-node-app:1.0 .
```

## 6.4 List Images

```bash
docker images
```

## 6.5 Verify Container User

```bash
docker image inspect day77-node-app:1.0 \
  --format '{{.Config.User}}'
```

Expected:

```text
node
```

## 6.6 Run the Container

```bash
docker run -d \
  --name day77-node-container \
  -p 3000:3000 \
  day77-node-app:1.0
```

## 6.7 Check Container Status

```bash
docker ps
```

## 6.8 Check Application Logs

```bash
docker logs day77-node-container
```

## 6.9 Test the Application

```bash
curl http://localhost:3000
```

This assumes the application has an HTTP endpoint listening on port 3000.

## 6.10 Cleanup

```bash
docker stop day77-node-container
docker rm day77-node-container
docker rmi day77-node-app:1.0
```

If no Node.js application source exists, the Dockerfile can still be completed as an assignment artifact, but a real image build should wait until the required application files are available.

---

# 7. Graceful Container and Kubernetes Pod Termination

## 7.1 What is Graceful Shutdown?

Graceful shutdown means an application receives a termination signal and gets an opportunity to finish its work before being stopped.

This is important in Kubernetes because Pods are frequently terminated during:

- Deployment updates.
- Scaling operations.
- Node maintenance.
- Pod eviction.
- Application replacement.

## 7.2 SIGTERM

SIGTERM is a termination signal sent to a process to request that it stop.

A well-designed application should handle SIGTERM by:

1. Stopping acceptance of new requests.
2. Finishing in-flight requests where possible.
3. Closing database connections.
4. Releasing resources.
5. Exiting cleanly.

## 7.3 Kubernetes Termination Sequence

1. Kubernetes begins Pod termination.
2. The Pod enters its terminating state.
3. The container runtime sends SIGTERM to the container's main process.
4. The application begins graceful shutdown.
5. Kubernetes waits for the termination grace period.
6. If the application has not exited by the deadline, it can be forcefully killed with SIGKILL.

Example:

```yaml
spec:
  terminationGracePeriodSeconds: 30
```

This gives the application up to 30 seconds to shut down gracefully.

### Why is exec form important?

Preferred:

```dockerfile
CMD ["node", "server.js"]
```

Less desirable for signal handling:

```dockerfile
CMD npm start
```

Exec form runs Node directly as the container's main process, making signal delivery and graceful shutdown easier to manage.

A shell-form command can still be made to work correctly with appropriate signal forwarding, but exec form is the simpler default.

---

# 8. Kubernetes Fundamentals

## 8.1 What is Kubernetes?

Kubernetes is a container orchestration platform used to deploy, scale, manage, and recover containerised applications.

It manages desired application state across a cluster of worker machines.

Benefits include:

- Automated scheduling.
- Application scaling.
- Self-healing.
- Service discovery.
- Load distribution.
- Rolling updates.
- Configuration and secret management.

## 8.2 Kubernetes Control Plane Components

| Component | Responsibility |
|---|---|
| kube-apiserver | Main API entry point |
| etcd | Stores cluster state |
| kube-scheduler | Selects worker nodes for Pods |
| kube-controller-manager | Runs control loops that reconcile desired state |

## 8.3 Kubernetes Worker Node Components

| Component | Responsibility |
|---|---|
| kubelet | Ensures assigned Pods are running |
| kube-proxy | Implements Service networking rules where used |
| Container runtime | Runs containers, such as containerd |

## 8.4 What Happens When kubectl apply Runs?

Example:

```bash
kubectl apply -f deployment.yaml
```

Sequence:

1. kubectl sends the manifest to the API server.
2. API server authenticates, authorises, and validates the request.
3. Desired state is persisted in etcd.
4. Deployment controller creates or updates a ReplicaSet.
5. ReplicaSet controller creates Pods.
6. Scheduler selects appropriate worker nodes.
7. Kubelet observes the Pod assignment.
8. Container runtime pulls images if needed and starts containers.
9. Probes and controllers help determine application health and readiness.
10. Service traffic can reach ready Pod endpoints.

Kubernetes continuously reconciles actual state with desired state.

---

# 9. Kubernetes Scenario A — CrashLoopBackOff

## 9.1 What is CrashLoopBackOff?

CrashLoopBackOff means a container repeatedly starts, exits, and Kubernetes waits before attempting another restart.

Common causes:

- Application startup failure.
- Incorrect startup command.
- Missing environment variable.
- Missing ConfigMap or Secret.
- Database connection failure.
- Incorrect permissions.
- Out Of Memory termination.
- Incorrect liveness probe.

## 9.2 Troubleshooting Steps

### Step 1 — Find the Pod

```bash
kubectl get pods -A
```

Or:

```bash
kubectl get pods -n <namespace>
```

### Step 2 — Describe the Pod

```bash
kubectl describe pod <pod-name> -n <namespace>
```

Inspect:

- Events.
- Container state.
- Last State.
- Exit Code.
- Restart Count.
- Probe failures.

### Step 3 — Read Current Logs

```bash
kubectl logs <pod-name> -n <namespace>
```

For a specific container:

```bash
kubectl logs <pod-name> -c <container-name> -n <namespace>
```

### Step 4 — Read Previous Logs

```bash
kubectl logs <pod-name> -n <namespace> --previous
```

Previous logs are particularly useful after a container restart.

### Step 5 — Check Resource Usage

```bash
kubectl top pod <pod-name> -n <namespace>
```

This requires metrics-server or another compatible metrics source.

### Step 6 — Check Resource Requests and Limits

```bash
kubectl get pod <pod-name> -n <namespace> -o yaml
```

Example:

```yaml
resources:
  requests:
    cpu: "100m"
    memory: "128Mi"
  limits:
    cpu: "500m"
    memory: "256Mi"
```

### Step 7 — Check Configuration

```bash
kubectl get configmaps -n <namespace>
kubectl get secrets -n <namespace>
```

Inspect references through:

```bash
kubectl describe pod <pod-name> -n <namespace>
```

Do not expose actual Secret values.

### Step 8 — Check Probes

Inspect:

- livenessProbe.
- readinessProbe.
- startupProbe.

A liveness probe that is too aggressive may repeatedly restart an application that needs more time to initialise.

## 9.3 Common Fixes

- Correct application startup command.
- Add missing environment variables.
- Correct ConfigMap and Secret references.
- Fix application startup errors.
- Increase memory limits when justified.
- Investigate application memory leaks.
- Correct probe settings.
- Fix database connection configuration.

Do not blindly delete or restart Pods without first collecting diagnostic evidence.

## 9.4 Important Exit Codes

| Exit Code | Meaning |
|---|---|
| 0 | Process exited successfully |
| 1 | General application or command error |
| 137 | Process was killed with SIGKILL; investigate OOM |
| 143 | Process received SIGTERM |

Exit code 137 alone does not prove an OOM kill. Confirm whether the container's last termination reason is `OOMKilled`.

---

# 10. Kubernetes Scenario B — Pod Stuck in Pending

## 10.1 What is Pending?

Pending means the Pod has been accepted by Kubernetes but has not reached the stage where all its containers are running.

A common reason is that the scheduler cannot find a suitable worker node.

Other possibilities include storage provisioning and image preparation after scheduling.

## 10.2 Common Causes

1. Insufficient CPU.
2. Insufficient memory.
3. Unbound PersistentVolumeClaim.
4. Node taints without matching tolerations.
5. Node selector mismatch.
6. Node affinity mismatch.
7. Namespace ResourceQuota exhausted.

## 10.3 Troubleshooting Steps

### Step 1 — Find Pending Pods

```bash
kubectl get pods -A
```

### Step 2 — Describe the Pod

```bash
kubectl describe pod <pod-name> -n <namespace>
```

Inspect the Events section for FailedScheduling messages.

### Step 3 — Check Nodes

```bash
kubectl get nodes
kubectl describe nodes
```

Inspect:

- Allocatable CPU.
- Allocatable memory.
- Resource requests already assigned.
- Node conditions.
- Node taints.

### Step 4 — Check Resource Usage

```bash
kubectl top nodes
```

Requires metrics-server.

Remember that scheduling primarily uses resource requests and allocatable capacity, not simply instantaneous resource usage.

### Step 5 — Check PVCs

```bash
kubectl get pvc -n <namespace>
```

Describe a claim:

```bash
kubectl describe pvc <pvc-name> -n <namespace>
```

Check storage class, capacity, access mode, and provisioning events.

### Step 6 — Check Taints

```bash
kubectl describe nodes
```

Example taint:

```text
dedicated=database:NoSchedule
```

A Pod needs a matching toleration to be eligible for scheduling on a node with this taint.

### Step 7 — Check Node Labels

```bash
kubectl get nodes --show-labels
```

Compare available labels with the Pod's nodeSelector and affinity requirements.

### Step 8 — Check ResourceQuota

```bash
kubectl get resourcequota -n <namespace>
kubectl describe resourcequota -n <namespace>
```

## 10.4 Common Fixes

- Reduce excessive resource requests when appropriate.
- Add worker-node capacity.
- Fix PVC and StorageClass configuration.
- Add required tolerations.
- Correct node selectors and affinity rules.
- Adjust ResourceQuota through the appropriate administrator.

A toleration permits scheduling past a matching taint but does not force placement on that node.

---

# 11. Kubernetes Scenario C — Service Returns 502 or Connection Refused via Ingress

## 11.1 Understand the Traffic Flow

```text
Client
   |
   v
Ingress Controller
   |
   v
Kubernetes Service
   |
   v
Service Endpoints
   |
   v
Ready Application Pod
   |
   v
Container Port
```

A problem at any layer can prevent successful traffic delivery.

## 11.2 Common Causes

- Incorrect Service selector.
- Pods are not Ready.
- Incorrect Service port.
- Incorrect targetPort.
- Application listening on another port.
- Incorrect Ingress class.
- Incorrect host/path rule.
- Missing or invalid TLS Secret.
- Ingress controller connectivity problem.

## 11.3 Troubleshooting Steps

### Step 1 — Check Pods

```bash
kubectl get pods -n <namespace> -o wide
```

### Step 2 — Check Service

```bash
kubectl get svc -n <namespace>
```

### Step 3 — Describe Service

```bash
kubectl describe svc <service-name> -n <namespace>
```

### Step 4 — Check Endpoints

```bash
kubectl get endpoints <service-name> -n <namespace>
```

If the endpoint list is empty, investigate Pod readiness and selector matching.

### Step 5 — Check EndpointSlices

```bash
kubectl get endpointslices -n <namespace> \
  -l kubernetes.io/service-name=<service-name>
```

### Step 6 — Compare Service Selectors and Pod Labels

```bash
kubectl get svc <service-name> -n <namespace> -o yaml
kubectl get pods -n <namespace> --show-labels
```

Example Service selector:

```yaml
selector:
  app: web
```

Matching Pod label:

```yaml
labels:
  app: web
```

The labels must match.

### Step 7 — Check Service Port and targetPort

Example:

```yaml
ports:
  - port: 80
    targetPort: 3000
```

This means Service port 80 forwards traffic to port 3000 on the selected Pod.

The application must actually listen on port 3000.

### Step 8 — Test Service Internally

```bash
kubectl run curl-test \
  -n <namespace> \
  --rm -it \
  --restart=Never \
  --image=curlimages/curl:8.10.1 \
  -- sh
```

Inside the temporary shell:

```bash
curl -v http://<service-name>:<service-port>
```

Exit:

```bash
exit
```

### Step 9 — Check Ingress

```bash
kubectl get ingress -n <namespace>
kubectl describe ingress <ingress-name> -n <namespace>
```

Check:

- Ingress class.
- Host.
- Path.
- Backend Service.
- Backend port.
- TLS configuration.

### Step 10 — Check Ingress Controller Logs

```bash
kubectl get pods -A
```

Then:

```bash
kubectl logs <ingress-controller-pod> \
  -n <ingress-controller-namespace>
```

### Step 11 — Check TLS Secret

```bash
kubectl get secrets -n <namespace>
kubectl describe secret <tls-secret-name> -n <namespace>
```

Do not print private key contents.

## 11.4 Common Fixes

- Correct Service selector.
- Fix Pod labels.
- Fix targetPort.
- Correct application listening port.
- Fix readiness probe.
- Correct Ingress class and routing rules.
- Configure the appropriate TLS Secret.
- Fix controller connectivity.

---

# 12. Kubernetes Health Probes

## 12.1 Liveness Probe

Checks whether the application is alive.

If repeated liveness checks fail, Kubernetes restarts the container.

Example:

```yaml
livenessProbe:
  httpGet:
    path: /health
    port: 3000
  initialDelaySeconds: 10
  periodSeconds: 10
```

## 12.2 Readiness Probe

Checks whether the application can receive traffic.

If readiness fails, the Pod becomes unready and is removed from normal Service traffic endpoints.

Example:

```yaml
readinessProbe:
  httpGet:
    path: /ready
    port: 3000
  initialDelaySeconds: 5
  periodSeconds: 5
```

A readiness failure does not normally restart the container.

## 12.3 Startup Probe

Checks whether a slow-starting application has completed its initial startup.

Example:

```yaml
startupProbe:
  httpGet:
    path: /health
    port: 3000
  failureThreshold: 30
  periodSeconds: 10
```

## 12.4 Comparison

| Probe | Purpose | Failure behaviour |
|---|---|---|
| Startup | Has the application started? | Container may be restarted after failure threshold |
| Liveness | Is the application alive? | Container restarted after failure threshold |
| Readiness | Can the application receive traffic? | Pod becomes unready |

---

# 13. CPU and Memory Requests and Limits

## 13.1 Requests

Requests specify the resources a container needs for scheduling.

Example:

```yaml
resources:
  requests:
    cpu: "250m"
    memory: "256Mi"
```

The scheduler uses these requests when deciding whether a node has sufficient allocatable capacity.

## 13.2 Limits

Limits specify maximum CPU and memory resources available to a container.

```yaml
resources:
  limits:
    cpu: "500m"
    memory: "512Mi"
```

## 13.3 CPU vs Memory Limit Behaviour

### CPU

CPU is compressible.

When a container exceeds its CPU limit, it is generally throttled.

### Memory

Memory is non-compressible.

If a container exceeds its memory limit, it may be terminated through the OOM mechanism.

In short:

- CPU limit exceeded: throttling.
- Memory limit exceeded: possible OOM kill.

## 13.4 Kubernetes QoS Classes

| Class | General rule |
|---|---|
| Guaranteed | Every container has CPU and memory requests equal to their respective limits |
| Burstable | Pod does not qualify as Guaranteed, but at least one container has a CPU or memory request or limit |
| BestEffort | No container has CPU or memory requests or limits |

QoS class can influence eviction priority during node resource pressure. Guaranteed does not mean a Pod can never be terminated.

---

# 14. Taints, Tolerations, and Node Affinity

## 14.1 Taints

A taint is applied to a node to restrict which Pods can be scheduled there.

Example:

```bash
kubectl taint nodes worker-1 dedicated=database:NoSchedule
```

## 14.2 Tolerations

A toleration allows a Pod to be scheduled onto a node with a matching taint.

Example:

```yaml
tolerations:
  - key: "dedicated"
    operator: "Equal"
    value: "database"
    effect: "NoSchedule"
```

## 14.3 Node Affinity

Node affinity specifies rules about the nodes where a Pod can or should run.

Example:

```yaml
affinity:
  nodeAffinity:
    requiredDuringSchedulingIgnoredDuringExecution:
      nodeSelectorTerms:
        - matchExpressions:
            - key: disktype
              operator: In
              values:
                - ssd
```

This requires the Pod to be scheduled on a node with the label:

```text
disktype=ssd
```

---

# 15. Kubernetes DNS Troubleshooting

## 15.1 What is CoreDNS?

CoreDNS provides DNS-based service discovery inside Kubernetes clusters.

It allows Pods to locate Services using internal DNS names.

Example:

```text
api-svc.default.svc.cluster.local
```

This represents:

- Service name: api-svc
- Namespace: default
- Service domain: svc.cluster.local

## 15.2 DNS Troubleshooting

### Step 1 — Check Service

```bash
kubectl get svc api-svc -n default
```

### Step 2 — Check CoreDNS Pods

```bash
kubectl get pods -n kube-system
```

### Step 3 — Check CoreDNS Logs

```bash
kubectl logs -n kube-system -l k8s-app=kube-dns
```

The label may vary by cluster.

### Step 4 — Check DNS Service

```bash
kubectl get svc -n kube-system
```

Look for kube-dns.

### Step 5 — Inspect Pod DNS Configuration

```bash
kubectl exec -n <namespace> <pod-name> -- cat /etc/resolv.conf
```

### Step 6 — Test DNS

```bash
kubectl run dns-test \
  -n default \
  --rm -it \
  --restart=Never \
  --image=busybox:1.36 \
  -- nslookup api-svc.default.svc.cluster.local
```

### Step 7 — Investigate Networking

If DNS still fails, investigate:

- CoreDNS health.
- Pod-to-CoreDNS connectivity.
- NetworkPolicy.
- CNI health.
- Node networking.
- CoreDNS configuration.
- Upstream DNS.

---

# 16. Kubernetes Troubleshooting Command Reference

| Problem | First command | What to inspect |
|---|---|---|
| CrashLoopBackOff | `kubectl logs <pod> --previous` | Previous logs and exit reason |
| ImagePullBackOff | `kubectl describe pod <pod>` | Image name, tag, registry access |
| Pending Pod | `kubectl describe pod <pod>` | FailedScheduling events |
| Service unreachable | `kubectl get endpoints <svc>` | Endpoints and selectors |
| Node NotReady | `kubectl describe node <node>` | Node conditions and kubelet |
| DNS failure | `kubectl get pods -n kube-system` | CoreDNS availability |
| Ingress failure | `kubectl describe ingress <name>` | Class, host/path and backend |

### Useful General Commands

```bash
# Cluster information
kubectl cluster-info

# Nodes
kubectl get nodes -o wide

# All resources in a namespace
kubectl get all -n <namespace>

# Recent events
kubectl get events -n <namespace> \
  --sort-by=.metadata.creationTimestamp

# Pod details
kubectl describe pod <pod-name> -n <namespace>

# Current logs
kubectl logs <pod-name> -n <namespace>

# Previous logs
kubectl logs <pod-name> -n <namespace> --previous

# Resource usage
kubectl top nodes
kubectl top pods -A

# Services
kubectl get svc -A

# Endpoints
kubectl get endpoints -A

# Deployments
kubectl get deployments -A
```

---

# 17. Interview Questions and Detailed Answers

## Q1. A Pod is in CrashLoopBackOff with Exit Code 137. What happened, and how do you diagnose and fix it?

**Answer:**

Exit code 137 indicates the process was killed with SIGKILL. One common reason is an Out Of Memory kill.

First, I run:

```bash
kubectl describe pod <pod-name> -n <namespace>
```

I inspect the container's Last State and verify whether the reason is OOMKilled.

Then I check:

```bash
kubectl logs <pod-name> -n <namespace> --previous
kubectl top pod <pod-name> -n <namespace>
kubectl get pod <pod-name> -n <namespace> -o yaml
```

Possible fixes include:

- Finding and fixing application memory leaks.
- Increasing the memory limit if justified.
- Adjusting requests and limits.
- Reducing memory-intensive operations.
- Investigating application startup behaviour.

I verify that the restart count stops increasing and the Pod becomes Ready.

Exit code 137 alone does not prove OOMKilled, so I confirm the termination reason.

## Q2. What is the difference between livenessProbe, readinessProbe, and startupProbe? What happens if readinessProbe fails?

**Answer:**

- Liveness checks whether the application is alive. Repeated failures can restart the container.
- Readiness checks whether the application can receive traffic. Failure marks the Pod unready.
- Startup checks whether a slow-starting application has completed initial startup.

When readiness fails, the Pod is removed from normal Service traffic endpoints. The container normally continues running.

## Q3. A Deployment has three running Pods, but curling the Service returns connection refused. How do you troubleshoot?

**Answer:**

First, I verify Pod readiness:

```bash
kubectl get pods -n <namespace>
```

Then inspect the Service:

```bash
kubectl get svc <service-name> -n <namespace> -o yaml
```

Check endpoints:

```bash
kubectl get endpoints <service-name> -n <namespace>
```

Then:

1. Compare Service selectors with Pod labels.
2. Verify Service port and targetPort.
3. Check whether the application is listening on the expected port.
4. Test the Pod directly.
5. Test the Service from inside the cluster.
6. Inspect application logs and readiness probes.
7. If Ingress is involved, inspect its rules and controller logs.

Running Pods are not necessarily Ready or reachable.

## Q4. How do CPU limits differ from Memory limits in Kubernetes when a container exceeds them?

**Answer:**

CPU is compressible. A container exceeding its CPU limit is generally throttled.

Memory is non-compressible. A container exceeding its memory limit may be terminated through the OOM mechanism.

Therefore:

- CPU over limit: throttling.
- Memory over limit: possible OOM kill.

## Q5. How does Docker layer caching work, and how do multi-stage builds reduce image size and attack surface?

**Answer:**

Docker caches reusable build results when instructions and relevant inputs have not changed.

By copying dependency manifests first and installing dependencies before application source code, Docker can reuse dependency layers when source files change.

Multi-stage builds separate the build environment from the runtime environment. The runtime image includes only required application files and production dependencies.

This reduces unnecessary files, tools, and potential attack surface.

## Q6. What happens when you run kubectl apply -f deployment.yaml?

**Answer:**

1. kubectl sends the manifest to the API server.
2. API server authenticates, authorises, and validates it.
3. Desired state is persisted in etcd.
4. Deployment controller creates or updates a ReplicaSet.
5. ReplicaSet controller creates Pods.
6. Scheduler selects worker nodes.
7. Kubelet receives Pod assignments.
8. Container runtime pulls images and starts containers.
9. Probes and controllers determine application health.
10. Services can route traffic to ready endpoints.

Kubernetes continuously reconciles actual state with desired state.

## Q7. A Pod cannot resolve internal Service names such as api-svc.default.svc.cluster.local. How do you debug DNS?

**Answer:**

I first confirm that the Service exists:

```bash
kubectl get svc api-svc -n default
```

Then check CoreDNS:

```bash
kubectl get pods -n kube-system
kubectl get svc -n kube-system
```

Inspect CoreDNS logs:

```bash
kubectl logs -n kube-system -l k8s-app=kube-dns
```

Check the affected Pod's resolver configuration:

```bash
kubectl exec -n <namespace> <pod-name> -- cat /etc/resolv.conf
```

Finally, test DNS from a temporary Pod and investigate NetworkPolicy, CNI, and node networking if the DNS service itself is healthy.

---

# 18. Three-Minute Kubernetes Project Explanation

A structured project explanation helps during interviews.

### First 30 Seconds — Business Goal

"My project focuses on deploying and managing a containerised application using Kubernetes. The objective is to make the application scalable, reliable, and easier to operate."

### Next 60 Seconds — Architecture

"I containerise the application using Docker and build an image. The image is stored in a container registry. Kubernetes Deployments manage the desired number of application Pods. A Service provides stable internal connectivity, and Ingress handles external HTTP/HTTPS routing when configured."

### Next 45 Seconds — Reliability and Security

"I use resource requests and limits to manage CPU and memory. Readiness probes prevent traffic from reaching unready Pods, while liveness probes help recover from unhealthy containers. I also use non-root containers, Secrets, ConfigMaps, and appropriate network access controls."

### Final 45 Seconds — Troubleshooting

"For incidents, I start with kubectl get, kubectl describe, events, and application logs. For CrashLoopBackOff, I inspect previous logs and exit reasons. For Pending Pods, I inspect scheduling events, resources, PVCs, and node constraints. For Service issues, I check endpoints, selectors, ports, readiness, and Ingress configuration."

Finish by describing one real issue you personally investigated and the evidence that helped identify its root cause. Do not claim production deployment experience unless you have actually performed it.

---

# 19. Interview Mode — Daily Revision Routine

Use this 45-minute revision routine to reinforce Day 77 concepts.

| Time | Topic | Revision target |
|---|---|---|
| 0–10 min | Docker internals | Layers, caching, multi-stage builds, CMD and ENTRYPOINT |
| 10–20 min | Kubernetes architecture | API server, etcd, scheduler, controllers, kubelet |
| 20–30 min | Scheduling and resources | Requests, limits, QoS, OOMKilled, taints, affinity |
| 30–40 min | Health and traffic | Probes, Services, endpoints, CoreDNS, Ingress |
| 40–45 min | Interview practice | Explain one incident aloud |

### Practice Method

1. Read the topic.
2. Close your notes.
3. Explain it in your own words.
4. Give a practical example.
5. Explain one possible failure.
6. State the first command you would run to troubleshoot it.

---

# 20. Final Submission Checklist

- [ ] Created the Day 77 project directory.
- [ ] Identified at least five problems in the original Dockerfile.
- [ ] Created Dockerfile.fixed.
- [ ] Used a pinned Node.js image version.
- [ ] Improved Docker layer caching.
- [ ] Used npm ci with a lockfile.
- [ ] Implemented a multi-stage Docker build.
- [ ] Removed development dependencies from the runtime image.
- [ ] Added USER node.
- [ ] Used exec-form CMD.
- [ ] Created .dockerignore.
- [ ] Documented CrashLoopBackOff troubleshooting.
- [ ] Documented Pending Pod troubleshooting.
- [ ] Documented Service and Ingress troubleshooting.
- [ ] Explained graceful shutdown and SIGTERM.
- [ ] Explained liveness, readiness, and startup probes.
- [ ] Explained resource requests and limits.
- [ ] Explained taints, tolerations, and node affinity.
- [ ] Practised all seven interview questions.
- [ ] Prepared a three-minute Kubernetes project explanation.

---

# 21. Git Commit

After reviewing the files:

```bash
git add Dockerfile.fixed .dockerignore k8s-playbooks.md README.md

git commit -m "docs: complete day 77 Docker and Kubernetes troubleshooting"
```

Git commit is optional if the lab is not maintained in a Git repository.

---

# 22. Cleanup and Cost Safety

This assignment can be completed locally without deploying AWS resources.

If a temporary container was created:

```bash
docker stop day77-node-container
docker rm day77-node-container
```

Remove the test image:

```bash
docker rmi day77-node-app:1.0
```

Only remove resources created specifically for Day 77. Do not delete shared Kubernetes clusters, namespaces, or workloads used by other labs.

---

# 23. Day 77 Learning Summary

Day 77 strengthened my understanding of Docker security, image optimization, and Kubernetes troubleshooting.

I learned how to:

1. Identify insecure Dockerfile practices.
2. Build optimized multi-stage Docker images.
3. Use Docker layer caching effectively.
4. Exclude unnecessary files using .dockerignore.
5. Run containers with non-root privileges.
6. Understand CMD, ENTRYPOINT, and exec form.
7. Explain SIGTERM and graceful Pod termination.
8. Diagnose CrashLoopBackOff using logs and events.
9. Troubleshoot Pending Pods using scheduler events and resource constraints.
10. Trace Kubernetes Service and Ingress traffic.
11. Understand Kubernetes probes and resource management.
12. Troubleshoot CoreDNS and internal Service discovery.
13. Explain Docker and Kubernetes concepts in technical interviews.

## Key Troubleshooting Principle

**Inspect events first. Read previous logs. Isolate the failing layer. Fix the root cause and verify the result.**

This is the core operational mindset I want to develop as a DevOps Engineer.
