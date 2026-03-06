# Deployment Checklist

Before applying changes to the cluster:

- [ ] Verify you're targeting the correct namespace and context
- [ ] Run `kubectl diff` to preview changes
- [ ] Check that resource limits (CPU, memory) are set
- [ ] Confirm health checks (readiness/liveness probes) are configured
- [ ] Verify image tag is pinned (no `latest`)
- [ ] Review any ConfigMap or Secret changes
- [ ] Check rollback strategy: can you `kubectl rollout undo` if needed?
