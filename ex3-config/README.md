# Exercise 3: configuration, health, and limits

This exercise runs the FastAPI app with configuration supplied by Kubernetes:

- `GREETING` comes from a ConfigMap key as an environment variable.
- `config.yaml` comes from the same ConfigMap as a mounted file.
- `API_TOKEN` comes from a Secret (the app does not expose it).
- startup, readiness, and liveness probes protect and monitor the app.
- resource requests and limits make scheduling and failure behavior visible.

## Build and apply

```bash
docker build -t k8s-ex-app:dev ex3-config/app
kind load docker-image k8s-ex-app:dev --name k8s-exercises
cp ex3-config/secret.example.yaml /tmp/ex3-secret.yaml
# Edit /tmp/ex3-secret.yaml and replace the placeholder token.
kubectl apply -f ex3-config/namespace.yaml
kubectl apply -f ex3-config/configmap.yaml
kubectl apply -f /tmp/ex3-secret.yaml
kubectl apply -f ex3-config/deployment.yaml
kubectl apply -f ex3-config/service.yaml
kubectl rollout status deployment/ex3-deploy -n ex3
```

The repository also contains `apply_all.sh` for the non-Secret resources, but
the Secret must be created separately so a real token never enters Git.

## Observe the app

```bash
kubectl get pods -n ex3 -o wide
kubectl port-forward -n ex3 service/ex3-service 8080:80
curl localhost:8080/
curl localhost:8080/healthz
```

The `/` response should show the ConfigMap value in `greeting` and the
multiline ConfigMap value in `config_file`. The first rollout takes about ten
seconds because `STARTUP_DELAY` gives the startup probe something to protect.

## Experiments

Change and reapply `configmap.yaml`, then compare the mounted file with the
already-running `GREETING` environment variable. The file is projected into
the Pod and can refresh; environment variables are fixed when the container
starts. Update the Deployment's `checksum/config` annotation and reapply it to
roll out new Pods with the new environment value.

To test health handling:

```bash
pod=$(kubectl get pod -n ex3 -l app=ex3-app -o jsonpath='{.items[0].metadata.name}')
kubectl exec -n ex3 "$pod" -- kill -USR1 1
kubectl get endpointslice -n ex3 -l kubernetes.io/service-name=ex3-service -w
kubectl describe pod -n ex3 "$pod"
```

Readiness should remove the unhealthy Pod from Service endpoints; liveness
should eventually restart it. For the memory experiment, call `/leak` until a
Pod crosses its 128Mi memory limit and inspect `Last State` for `OOMKilled`.

The optional `quota.yaml` limits the namespace to three Pods. Apply it, scale
the Deployment to five, and inspect ReplicaSet Events. Remove the quota before
running `job.yaml`, whose five completions use two Pods in parallel. The
CronJob is suspended by default and is safe to inspect without scheduling work.
