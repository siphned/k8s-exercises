# Exercise 3: observations and takeaways

## Configuration

- `configMapKeyRef` copies one ConfigMap key into the container environment at
  startup. Changing the ConfigMap does not change `GREETING` in an existing
  container; a rollout is needed.
- A ConfigMap volume exposes `config.yaml` as a file. Kubernetes can refresh a
  projected file after synchronization, so this is different from an env var.
- The Deployment has a config checksum annotation as a deliberate rollout
  trigger. It is currently a placeholder and should be replaced with the
  checksum of the committed ConfigMap before a config-change rollout.

## Secrets

- `secret.example.yaml` is a template only. Base64 in a Secret is encoding,
  not encryption, so real values stay outside Git and access should be limited
  with RBAC and encryption at rest.

## Health and resources

- The startup probe allows the app's ten-second startup delay without treating
  it as a failure. Readiness controls whether the Service sends traffic; the
  liveness probe restarts a container that stays unhealthy.
- The `/leak` endpoint intentionally retains memory. The 128Mi memory limit is
  expected to produce an `OOMKilled` restart when the experiment crosses it.
  CPU limits throttle rather than kill a container, so they have a different
  failure mode.

## Live observations

- Pending: record `kubectl get pods`, `/`, `/healthz`, probe Events, ConfigMap
  refresh timing, and the OOMKilled result after the cluster is reachable.
