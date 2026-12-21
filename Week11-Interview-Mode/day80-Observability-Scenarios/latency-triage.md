
# Day 80 — High-Latency Incident Triage

## Scenario

At 2:00 PM, Checkout API p99 latency increases from 180 ms to
4.2 seconds. Customer support reports checkout timeouts.

## Objective

Restore service reliability quickly, investigate using metrics,
logs and traces, and identify the root cause after mitigation.

## Step 1 — Check the Golden Signals in Grafana

Check the following:

- Latency: Did p95 or p99 latency increase?
- Traffic: Did incoming request volume suddenly increase?
- Errors: Did HTTP 5xx responses increase?
- Saturation: Are CPU, memory, database connections or worker
  pools reaching their limits?

Use Grafana dashboards backed by Prometheus.

Example PromQL:

```promql
histogram_quantile(
  0.99,
  sum by (le) (
    rate(http_request_duration_seconds_bucket[5m])
  )
)
```

Check the request error ratio:

```promql
sum(rate(http_requests_total{status=~"5.."}[5m]))
/
sum(rate(http_requests_total[5m]))
```

Interpretation:

- High traffic may indicate a flash sale or unexpected load.
- High 5xx errors indicate failed requests.
- High CPU throttling or database connection usage may
  indicate resource saturation.

## Step 2 — Check Recent Changes

Inspect changes made during the last 30–60 minutes.

Check:

- ArgoCD application sync history.
- GitHub Actions deployment history.
- New application releases.
- Configuration changes.
- Database migrations.
- Infrastructure changes.

If the incident began immediately after a deployment,
compare the current version with the previous healthy version.

Do not assume the latest deployment is the cause until
the evidence supports it.

## Step 3 — Isolate the Hot Layer Using Metrics and Traces

Check Kubernetes resource usage:

```bash
kubectl top pods -A
kubectl top nodes
```

Identify whether the delay is inside:

- Checkout API application processing.
- A downstream microservice.
- Database queries.
- External APIs.
- Network communication.

OpenTelemetry traces in Jaeger or Tempo help identify
which span is consuming the most time.

Example:

Checkout API: 4.2 seconds
  Payment Service: 100 ms
  Inventory Service: 200 ms
  Database query: 3.7 seconds
  Other processing: 200 ms

The database span is the main latency contributor
in this hypothetical example.

## Step 4 — Inspect Matching Logs in Loki

Take the trace_id from the slow trace.

Search Loki for logs containing that trace_id.

Example LogQL:

```logql
{service_name="checkout"} |= "TRACE_ID_HERE"
```

Replace TRACE_ID_HERE with the actual trace ID.

Look for:

- Database connection-pool exhaustion.
- Retry storms.
- Lock timeouts.
- Slow queries.
- External service timeouts.
- Authentication or configuration errors.

Correlate timestamps across metrics, logs and traces.

## Step 5 — Mitigate First, Root Cause Second

The immediate priority is to restore service reliability.

Possible mitigations:

1. Roll back a bad release if evidence links the incident
   to that release.
2. Scale application replicas using the Horizontal Pod Autoscaler
   if application capacity is insufficient.
3. Shed non-critical traffic if the service is overloaded.
4. Reduce retry amplification or disable a problematic feature
   when a safe feature flag is available.
5. Communicate incident status and monitor recovery.

After service recovery:

- Preserve logs, traces and deployment information.
- Identify the actual root cause.
- Fix the application, query, configuration or capacity issue.
- Add regression tests and monitoring.
- Write a postmortem with corrective actions.

## Final Incident Summary

A good investigation correlates Golden Signals, recent changes,
Kubernetes resource usage, distributed traces and matching logs.

Mitigate the customer impact first. Perform detailed root-cause
analysis after the service is stable.
