
# Day 84 - Kubernetes Interview Sprint

## 1. Practical Lab Results

### CrashLoopBackOff
- Cause: Container exceeded memory limit.
- Exit Code: 137
- Reason: OOMKilled
- Investigation: describe pod + logs --previous
- Fix: Optimize memory usage / increase memory limit.

### Service Zero Endpoints
- Cause: Service selector mismatch.
- Incorrect: app=web-api-wrong-label
- Correct: app=web-api
- Fix: Updated Service selector.
- Verification: Endpoints populated successfully.

## 2. Six Incident Playbooks

1. CrashLoopBackOff
2. Pod Pending
3. ImagePullBackOff
4. Service Not Working
5. DNS Failure
6. Node NotReady

## 3. Interview Questions

Q1. kubectl apply request flow:
Answer:
1. kubectl sends the manifest to kube-apiserver.
2. API Server authenticates, authorizes and validates the request.
3. The desired state is stored in etcd.
4. Deployment Controller creates a ReplicaSet.
5. ReplicaSet Controller creates Pods.
6. Scheduler selects a suitable worker node.
7. Kubelet receives the Pod specification.
8. Container runtime (containerd) pulls the image and starts the container.
9. CNI configures networking.
10. Kubelet reports Pod status back to the API Server.

Q2. Deployment vs StatefulSet vs DaemonSet:
- Deployment: Manages stateless applications. Example: frontend web servers.
- StatefulSet: Maintains stable Pod identities and persistent storage. Example: PostgreSQL or Kafka.
- DaemonSet: Runs a Pod on every eligible node. Example: Fluent Bit or node monitoring agents.

Q3. Exit Code 137:
Exit Code 137 generally indicates SIGKILL. When a container exceeds its memory limit, it can be terminated by the OOM Killer and marked OOMKilled.

CPU limits behave differently: the container is throttled when it tries to exceed its allocated CPU quota. CPU exhaustion does not normally cause an OOMKill.

Q4. Kubernetes probes:
- LivenessProbe: Checks whether the application is alive. Failure can cause a container restart.
- ReadinessProbe: Checks whether the application can receive traffic. Failure removes the Pod from ready Service endpoints.
- StartupProbe: Gives slow-starting applications time to initialize before liveness and readiness checks take effect.

Q5. Ingress 502:
My debugging sequence:
1. Check Ingress configuration and controller logs.
2. Check Service selector and endpoints.
3. Verify Service port and targetPort.
4. Check Pod readiness and application logs.
5. Test connectivity from inside the cluster.
6. Verify NetworkPolicies and backend protocol configuration.
A 502 generally indicates that the proxy or Ingress controller received an invalid or unusable response from its upstream.

Q6. Kubernetes DNS:
Kubernetes uses CoreDNS for internal service discovery.

A Service can be resolved using:
service-name.namespace.svc.cluster.local


For troubleshooting, I check:
kubectl get pods -n kube-system
kubectl get svc -n kube-system
nslookup kubernetes.default


I also verify /etc/resolv.conf, CoreDNS logs and NetworkPolicy rules.

Q7. PV, PVC and StorageClass:
- PV: Represents available persistent storage.
- PVC: Represents an application's request for storage.
- StorageClass: Defines how storage should be dynamically provisioned.
When a Pod requests a PVC, Kubernetes can use the StorageClass provisioner to create a suitable PV automatically.

Q8. Graceful Pod termination:
1. Pod deletion is requested.
2. The Pod enters termination.
3. Its endpoint is marked for removal from normal traffic routing.
4. The preStop hook runs, if configured.
5. The container receives SIGTERM.
6. The application gets time to finish active requests.
7. After terminationGracePeriodSeconds, remaining processes can receive SIGKILL.
The application should stop accepting new traffic and complete existing requests safely

Q9. PDB and topology spread:
- PodDisruptionBudget (PDB): Limits voluntary disruptions by maintaining a minimum available or maximum unavailable Pod count.
- topologySpreadConstraints: Distributes Pods across nodes, zones or other topology domains.
Together, they help maintain application availability during node maintenance and infrastructure changes. PDBs do not prevent involuntary failures such as sudden node crashes.

Q10. HPA vs Cluster Autoscaler vs Karpenter:
Component -> Responsibility
HPA -> Increases or decreases Pod replicas
Cluster Autoscaler -> Adjusts node group size
Karpenter -> Provisions and terminates suitable nodes based on scheduling demand
Example: Traffic increases, HPA creates additional Pods. If the cluster lacks capacity, Cluster Autoscaler or Karpenter provisions additional nodes.

## 4. Final Learning
- Practised live Kubernetes troubleshooting.
- Identified OOMKilled containers.
- Fixed Service selector mismatch.
- Revised Kubernetes architecture.
- Prepared production incident playbooks.
