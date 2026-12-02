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

- Live run: the rollout produced two `1/1` Pods. `/` returned `greeting: hello`
  and the mounted ConfigMap text; `/healthz` returned `status: healthy`.
- Live probe run: signaling one Pod made it `0/1` and its endpoint not ready;
  Events showed both readiness failures and a liveness-triggered restart.
- Live ConfigMap run: after reapplying the ConfigMap, the environment greeting
  stayed `hello`. The file was still old after roughly 40 seconds in this
  cluster, so the checksum rollout was used to make the new file deterministic.
- Live Job run: `ex3-check-app` completed `5/5` requests with two Pods in
  parallel.
- Live quota run: with `pods: "3"`, scaling the Deployment to five produced
  three current Pods and ReplicaSet `FailedCreate` Events stating that the
  quota was exceeded. The Deployment was restored to two replicas afterward.
- Live memory run: the first `/leak?mb=64` request succeeded; the next request
  lost its connection and the Pod showed `RESTARTS=1` with `Last State:
  OOMKilled`, confirming the 128Mi limit was enforced.
