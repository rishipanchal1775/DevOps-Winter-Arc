# Day 81 — Architecture Trade-Offs and Small-Team Design

## 1. EKS vs ECS

### EKS Advantages
- Kubernetes ecosystem.
- Advanced workload scheduling.
- GitOps integration.
- Flexible deployment strategies.

### EKS Disadvantages
- More operational complexity.
- Kubernetes expertise required.
- Additional platform maintenance.

### ECS Advantages
- Simpler AWS-native container orchestration.
- Less Kubernetes operational overhead.
- Suitable for teams focused on application delivery.

### Decision
Choose EKS for a large Kubernetes-oriented platform.
Choose ECS when operational simplicity is more important.

---

## 2. Multi-AZ Availability vs Cost

### Advantages
- Better resilience against AZ failure.
- Reduced dependence on a single infrastructure zone.
- Better workload distribution.

### Disadvantages
- Additional networking and compute costs.
- More complex capacity management.
- Possible cross-AZ data transfer costs.

### Decision
Use Multi-AZ for critical production services.
Right-size non-critical environments.

---

## 3. Redis Cache vs Direct Database Reads

### Redis Advantages
- Low-latency access.
- Reduced database load.
- Improved read scalability.

### Redis Disadvantages
- Cache invalidation complexity.
- Additional infrastructure.
- Possible stale data.

### Decision
Cache frequently accessed data.
Use the database as the source of truth.

---

## 4. Shared Cluster vs Separate Clusters

### Shared Cluster Advantages
- Lower infrastructure cost.
- Better resource utilization.
- Centralized platform management.

### Shared Cluster Disadvantages
- Requires strong namespace isolation.
- Noisy-neighbor risks.
- Shared failure domain.

### Decision
Use namespace-per-team with quotas, RBAC and NetworkPolicies
when the risk profile permits. Use separate clusters or accounts
when stronger isolation is required.

---

## 5. ArgoCD vs Push-Based Deployment

### ArgoCD Advantages
- Git is the desired-state source.
- Drift detection and reconciliation.
- Clear separation between build and deployment.

### ArgoCD Disadvantages
- Additional component to maintain.
- Reconciliation delays and operational complexity.

### Decision
Use ArgoCD for a standardized multi-team GitOps platform.
A simpler pipeline may be sufficient for a small application.

---

## 6. Simplifying Design 2 for Three Engineers

A three-engineer company should not immediately build
a large internal platform.

Recommended approach:

1. Consider ECS Fargate if Kubernetes is not a firm requirement.
2. If EKS is required, start with one well-managed cluster.
3. Use managed AWS services.
4. Use GitHub Actions for build and testing.
5. Use a simple ArgoCD deployment workflow.
6. Use a small number of reusable Helm charts.
7. Apply essential RBAC and namespace quotas.
8. Start with a limited set of Kyverno policies.
9. Use managed or lightweight observability.
10. Automate backups and Terraform provisioning.

The goal is to maintain security and reliability without
creating unnecessary operational work.

---

## Final Principle

Choose technology based on requirements, team capability,
failure impact and total cost—not because a tool is popular.
