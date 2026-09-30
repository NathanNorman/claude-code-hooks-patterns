# Deployment notes for this cluster

- Production and staging share one cluster. The namespace decides where a change lands.
- `kubectl diff -f <file>` shows what an apply will change.
- Every Deployment sets CPU and memory limits and a readiness probe.
- Image tags are pinned to a version. `latest` is never deployed.
- `kubectl rollout undo deployment/<name>` restores the previous revision.
