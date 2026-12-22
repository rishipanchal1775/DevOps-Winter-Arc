
# Design 1 — Highly Available Global E-commerce Web Application

## Problem Statement

Design a highly available AWS e-commerce application supporting:

- 5,000 requests per second.
- 99.95% availability SLO.
- Zero-downtime deployments.
- Strict PCI-style network isolation.
- Global users.
- Secure payment processing.

This is a conceptual architecture design. No AWS resources are deployed.

---

## 1. Requirements

### Functional Requirements

- Users can browse products.
- Users can search the product catalog.
- Users can add products to a cart.
- Users can place orders.
- Users can make payments through a payment provider.
- Administrators can manage products and orders.

### Non-Functional Requirements

- Target traffic: 5,000 requests/second.
- Availability objective: 99.95%.
- Low latency for customer-facing APIs.
- Multi-AZ resilience.
- Secure payment processing.
- Zero-downtime application deployments.
- Automated scaling.
- Centralized monitoring and logging.

### Clarifying Assumptions

- The application is deployed primarily in one AWS region across multiple AZs.
- Static content is distributed globally using CloudFront.
- Payment processing is isolated from general application workloads.
- Payment card data is tokenized and handled by a compliant payment provider where possible.
- Exact RTO and RPO values must be agreed with the business.

---

## 2. High-Level Architecture

```text
                         GLOBAL USERS
                              |
                              v
                         Route 53
                              |
                              v
                       CloudFront + WAF
                              |
                              v
                   Public Application Load Balancer
                              |
                 +------------+------------+
                 |                         |
                 v                         v
              AZ-1                       AZ-2
          Private Subnets             Private Subnets
                 |                         |
          Amazon EKS                 Amazon EKS
          Checkout Pods              Checkout Pods
          Product Pods               Product Pods
          Payment Pods               Payment Pods
                 |                         |
                 +------------+------------+
                              |
                 +------------+------------+
                 |                         |
                 v                         v
           ElastiCache Redis        RDS PostgreSQL
             Multi-AZ                Multi-AZ
                                      |
                                 Read Replicas

                 S3 Static Assets
                        |
                  CloudFront CDN

Monitoring:
Prometheus + Grafana + Loki + OpenTelemetry

Security:
IAM/IRSA + KMS + Secrets Manager + NetworkPolicies
```

### Request Flow

1. User requests the application.
2. Route 53 resolves the domain.
3. CloudFront serves cached content when possible.
4. AWS WAF evaluates incoming web requests.
5. ALB distributes dynamic requests.
6. EKS application Pods process requests.
7. Redis serves frequently accessed data.
8. RDS handles transactional database operations.
9. S3 stores static assets.

---

## 3. Technology Choices and Trade-Offs

### EKS vs ECS

Choose EKS when the organization needs Kubernetes portability,
advanced orchestration, a large microservices ecosystem and
Kubernetes-based GitOps.

ECS is simpler to operate and may be a better choice when the
team wants AWS-native container orchestration without managing
Kubernetes complexity.

For this design, choose EKS because the platform is expected
to support multiple services and advanced deployment controls.

### RDS PostgreSQL vs DynamoDB

Choose RDS PostgreSQL for relational transactions, SQL queries,
joins and established relational data models.

Choose DynamoDB for predictable key-value access patterns,
high-scale managed NoSQL workloads and serverless scaling.

Use PostgreSQL for transactional order data in this design.

### ArgoCD vs Push-Based Deployment

ArgoCD continuously reconciles the desired Kubernetes state
stored in Git.

Push-based CI/CD deploys directly from the pipeline.

Choose ArgoCD to separate build permissions from deployment
permissions and use Git as the source of deployment truth.

---

## 4. Scalability

### Application Scaling

- Keep application Pods stateless.
- Store session state outside Pods.
- Use Kubernetes HPA to scale replicas.
- Use Cluster Autoscaler or Karpenter to scale worker capacity.
- Configure resource requests and limits.
- Distribute replicas across AZs.

### Database Scaling

- Use read replicas for read-heavy workloads.
- Optimize indexes and queries.
- Use connection pooling.
- Monitor active connections and database CPU.
- Cache frequently accessed catalog data in Redis.

### Caching

Use Redis for:

- Product catalog caching.
- Frequently accessed metadata.
- Short-lived application data.

Use CloudFront for:

- Images.
- CSS and JavaScript.
- Public static content.

Do not cache sensitive payment or customer-specific data
without an explicit security and cache-isolation design.

---

## 5. High Availability

- Deploy application workloads across at least two AZs.
- Spread critical Pods across AZs using topology spread constraints.
- Use PodDisruptionBudgets.
- Configure readiness, liveness and startup probes.
- Use Multi-AZ database deployment.
- Use health checks on the ALB.
- Use rolling, blue/green or canary deployment strategies.
- Keep sufficient capacity to handle the loss of one AZ.

### Preventing a Single AZ Outage

If one AZ fails:

1. Load balancer health checks stop routing traffic to unhealthy targets.
2. Pods in the surviving AZs continue serving requests.
3. Kubernetes reschedules workloads where capacity is available.
4. HPA and node autoscaling can add capacity.
5. The database uses its Multi-AZ failover capability where applicable.

The surviving AZs must have enough reserved or scalable capacity
to handle the additional traffic.

---

## 6. Security and PCI-Style Isolation

### Network Architecture

- Public subnets contain internet-facing load balancers.
- Application Pods run in private subnets.
- Database resources run in isolated private subnets.
- Payment workloads use dedicated namespaces and stricter policies.
- Restrict ingress and egress using security groups and NetworkPolicies.
- Encrypt traffic using TLS.
- Encrypt stored data using AWS KMS.

### Identity and Access Management

- Use IAM roles instead of long-lived AWS access keys.
- Use IRSA or EKS Pod Identity for workload permissions.
- Apply least-privilege IAM policies.
- Restrict Kubernetes RBAC access.
- Separate application, platform and security permissions.

### Secrets Management

- Store credentials in AWS Secrets Manager or Vault.
- Encrypt secrets using KMS.
- Grant each workload access only to the secrets it requires.
- Retrieve secrets at runtime through an approved workload identity.
- Rotate credentials regularly.
- Never hardcode credentials in images, manifests or Git repositories.

### Payment Isolation

- Isolate payment workloads from general application workloads.
- Use separate namespaces and restrictive NetworkPolicies.
- Restrict access to payment services and sensitive data.
- Tokenize card information through a compliant payment provider.
- Do not store raw card data unless the organization has the required compliance controls.

This is a PCI-style architecture proposal, not proof of PCI DSS compliance.

---

## 7. Monitoring and Observability

Use the three pillars:

### Metrics

Prometheus collects:

- Request rate.
- Error rate.
- p95 and p99 latency.
- CPU and memory usage.
- Pod restarts.
- Database connections.

### Dashboards

Grafana visualizes application and infrastructure health.

### Logs

Loki collects application and infrastructure logs.

### Traces

OpenTelemetry instruments service requests and exports traces
to Jaeger or Tempo.

### Alerting

Configure alerts for:

- High 5xx error ratio.
- p99 latency SLO breach.
- Database connection exhaustion.
- Pod restart spikes.
- Node unavailability.
- Error-budget burn rate.

Use Alertmanager grouping and inhibition to reduce alert noise.

---

## 8. Failure Scenarios

### Pod Failure

- Kubernetes detects the failed container.
- The workload controller creates a replacement Pod.
- Readiness checks prevent unhealthy Pods from receiving traffic.

### Node Failure

- Kubernetes marks the node unhealthy.
- Pods are rescheduled when capacity is available.
- Cluster autoscaling adds replacement capacity if required.

### AZ Failure

- ALB stops routing traffic to unhealthy targets.
- Workloads in surviving AZs continue serving traffic.
- Database Multi-AZ failover handles database availability.
- Surviving capacity must be sufficient.

### NAT Gateway Failure

- If one NAT Gateway is used, private subnet internet access can be disrupted.
- Use a NAT Gateway per AZ for better AZ isolation.
- Use VPC Endpoints for supported AWS services to avoid unnecessary NAT traffic.

### CI/CD Runner Failure

- Existing running application workloads continue serving traffic.
- Pipeline jobs can be retried on healthy runners.
- Keep deployment artifacts in a durable registry.
- Use deployment reconciliation through ArgoCD.

---

## 9. Disaster Recovery

Define targets with business stakeholders.

Example design targets:

- RTO: 30 minutes.
- RPO: 5 minutes.

These are proposed targets, not guaranteed performance.

### Backup Strategy

- Automated RDS backups.
- RDS snapshots.
- Point-in-time recovery where supported.
- S3 versioning.
- Cross-region backup copies where required.
- Velero for Kubernetes resource backup.
- Backup encryption and restricted access.

### Cross-Region Recovery

1. Maintain infrastructure definitions using Terraform.
2. Replicate required application artifacts and data.
3. Maintain a tested recovery environment.
4. Use Route 53 failover or an approved global routing strategy.
5. Validate database recovery and data consistency.
6. Switch traffic after recovery checks pass.

Test disaster recovery regularly.

---

## 10. Cost Optimization

### Compute

- Right-size CPU and memory requests.
- Use HPA based on suitable metrics.
- Use Spot capacity for interruption-tolerant workloads.
- Use Savings Plans for predictable baseline compute usage.
- Avoid unnecessary always-on worker capacity.

### Networking

- Use S3 and other suitable VPC Endpoints.
- Deploy NAT Gateways per AZ where resilience requires it.
- Review NAT data-processing and cross-AZ transfer costs.
- Use CloudFront caching to reduce origin traffic.

### Storage and Monitoring

- Configure log retention.
- Avoid high-cardinality metrics.
- Review unused storage and snapshots.
- Apply lifecycle policies to S3 objects.
- Monitor Redis and database sizing.

---

## Explicit Architecture Trade-Offs

1. EKS provides Kubernetes flexibility and ecosystem support,
   but has higher operational complexity than ECS.

2. Multi-AZ NAT Gateways improve availability and reduce
   AZ-level dependencies, but increase fixed networking costs.

3. Redis improves read latency and reduces database load,
   but introduces cache invalidation and consistency challenges.

4. Cross-region disaster recovery improves resilience,
   but increases replication, infrastructure and operational costs.

5. RDS read replicas improve read capacity,
   but introduce replication lag and read-after-write considerations.

## Final Design Summary

This architecture uses Route 53, CloudFront, WAF, ALB,
private EKS workloads, Redis, Multi-AZ RDS and S3.

The design emphasizes availability, horizontal scalability,
security isolation, observable operations, disaster recovery
and cost awareness.

The final implementation must validate capacity, failure behavior,
security controls and business-approved SLOs through testing.
