---
type: Usage
title: Using the web-app blueprint
description: Installing the web-app blueprint as a composition or with helm, and registering, validating and sandbox-testing it with the blueprint rollout.
resource: web-app
tags:
  - krateo
  - usage
  - install
  - sandbox
timestamp: 2026-12-12T00:00:00+00:00
---
# Usage

## As a composition

Register `oci://ghcr.io/krateo-blueprints/charts/web-app` (the release publishes it with its
`compositiondefinition.yaml`), then create a `WebApp`:

```yaml
apiVersion: composition.krateo.io/v0-1-0   # v<chart version, dots as dashes>
kind: WebApp
metadata:
  name: site
  namespace: my-team
spec:
  title: Our site
  message: Hello from the team.
  replicas: 2
```

## With helm

```sh
helm install site oci://ghcr.io/krateo-blueprints/charts/web-app --version 0.1.0 \
  --namespace my-team --set title="Our site"
kubectl -n my-team port-forward svc/site 8080:80
```

## Registering and testing it in a platform that runs the blueprint rollout

A blueprint is registered by its chart URL and version, validated, tested in a sandbox and approved by a
second administrator. The record is named after the chart, `web-app`, and the sandbox requires the chart's name to
equal it.

- **Register:** chart URL `oci://ghcr.io/krateo-blueprints/charts/web-app`, a published version (the release tag).
- **Validate:** the chart is pulled by digest and its `values.yaml` must satisfy its closed schema. This chart's does.
- **Sandbox test:** the chart is installed by digest into a confined namespace with its own defaults, and the
  test waits for the Deployment to become Available. This chart ships only namespaced objects, no
  NetworkPolicy, no Secret and a public image, so none of the sandbox's refusals applies.

The chart declares no usage metering, so it is metered `host`: the sandbox tests install and readiness only, and a
pass is recorded as `Passed (install-only)`. A blueprint that meters its usage through a telemetry adapter is
tested against that telemetry and records a plain `Passed`.
