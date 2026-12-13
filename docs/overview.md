---
type: Architecture
title: web-app-blueprint architecture
description: What the web-app chart renders, the security posture of its one container, and why the chart is shaped to be installable as a composition and testable in a sandbox.
resource: web-app
tags:
  - krateo
  - architecture
  - nginx
  - security
timestamp: 2026-12-12T00:00:00+00:00
---
# Architecture

The chart is in `chart/` and is named `web-app`. It renders four kinds of object, all namespaced, all in the
release namespace (no object sets its own):

| object | name | what it is |
|---|---|---|
| Deployment | `<release>` | one container, `web`, running an unprivileged nginx on port 8080 |
| Service | `<release>` | `ClusterIP`, port 80 to the container's `http` port |
| ConfigMap | `<release>-content` | `index.html`, the page, mounted read-only over nginx's document root |
| HorizontalPodAutoscaler | `<release>` | only when `autoscaling.enabled` is true (off by default) |

## The container

- The image is pinned by digest (`image.repository@image.digest`) and the digest is checked by a schema pattern: a tag
  is refused, so the image that runs is the image that was reviewed. The default is the public
  `nginx-unprivileged` image on Amazon ECR Public, which pulls anonymously.
- It runs as a fixed non-root user (101) with the `RuntimeDefault` seccomp profile, drops every capability,
  forbids privilege escalation and has a read-only root filesystem. Its one writable path is an `emptyDir`
  at `/tmp` (16Mi), where nginx keeps its pid file and temporary files.
- It mounts no service account token.
- Requests and limits are always set. Liveness and readiness probes both `GET /` on the named port.
- A changed page rolls the pods: the pod template carries a checksum of the rendered page.
- The pod template carries `krateo.io/composition-id`, the composition's UID (`global.compositionId`, injected by Krateo and defaulting to empty), so the platform can list this composition's pods and record the images they run. It is not part of the selector.

## Why it is shaped this way

- **Installable as a composition.** The chart carries a closed `values.schema.json`, from which core-provider
  generates the `WebApp` CRD, and a `compositiondefinition.yaml` that registers it. The schema declares `global`
  because Krateo injects it at install.
- **Testable in a sandbox.** Everything the chart creates is namespaced and in the release namespace, it
  ships no NetworkPolicy, and its image is public. The Deployment becomes Available with no outside
  dependency, which is what a sandbox run waits for.
- **One definition of every default.** `values.yaml` and the schema's `default` entries agree at every path, so
  the chart behaves the same under `helm install` as a composition.
