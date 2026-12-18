# Kubernetes Incident Troubleshooting Playbooks

## Scenario A — CrashLoopBackOff

1. Find the Pod:
   kubectl get pods -n <namespace>

2. Describe the Pod:
   kubectl describe pod <pod-name> -n <namespace>

3. Inspect current logs:
   kubectl logs <pod-name> -n <namespace>

4. Inspect previous logs:
   kubectl logs <pod-name> -n <namespace> --previous

5. Check exit code and Last State.
   Exit 137: investigate OOMKilled.
   Exit 1: inspect application errors.

6. Check resource usage:
   kubectl top pod <pod-name> -n <namespace>

7. Check ConfigMaps, Secrets, environment variables,
   application configuration, and probes.

8. Fix the root cause and verify Pod readiness.

## Scenario B — Pending Pod

1. Find Pending Pods:
   kubectl get pods -n <namespace>

2. Describe the Pod:
   kubectl describe pod <pod-name> -n <namespace>

3. Inspect FailedScheduling events.

4. Check node capacity:
   kubectl describe nodes

5. Check Pod resource requests and limits.

6. Check PVCs:
   kubectl get pvc -n <namespace>

7. Check node taints and tolerations.

8. Check node labels, nodeSelector, and affinity.

9. Check ResourceQuota:
   kubectl describe resourcequota -n <namespace>

10. Fix the scheduling constraint and verify placement.

## Scenario C — Service / Ingress Failure

1. Check Pods:
   kubectl get pods -n <namespace> -o wide

2. Check Service:
   kubectl get svc -n <namespace>

3. Describe Service:
   kubectl describe svc <service-name> -n <namespace>

4. Check Endpoints:
   kubectl get endpoints <service-name> -n <namespace>

5. Check EndpointSlices:
   kubectl get endpointslices -n <namespace>

6. Compare Service selectors with Pod labels.

7. Verify port and targetPort.

8. Test the Service from inside the cluster.

9. Check Ingress:
   kubectl describe ingress <ingress-name> -n <namespace>

10. Verify Ingress class, host/path rules, and TLS Secret.

11. Inspect Ingress controller logs.

12. Fix the root cause and test the full traffic path.
