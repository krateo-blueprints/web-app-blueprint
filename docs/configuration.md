---
type: Configuration
title: web-app configuration
description: Every value of the web-app blueprint with its type, limits and default. The schema is closed: an unknown key is refused.
resource: web-app
tags:
  - krateo
  - configuration
  - values
  - schema
timestamp: 2026-12-12T00:00:00+00:00
---
# Configuration

`values.schema.json` is closed at every level (`additionalProperties: false`): a key that is not listed here is
refused at admission as a composition and at render time under `helm`. The defaults below are the ones in
`values.yaml`.

| value | type | default | limits |
|---|---|---|---|
| `replicas` | integer | `1` | 1 to 20. Ignored while autoscaling is enabled |
| `image.repository` | string | `public.ecr.aws/nginx/nginx-unprivileged` | not empty, no spaces, no tag or digest |
| `image.digest` | string | `sha256:169b0696...2607` | `sha256:` and 64 lowercase hex digits; a tag is refused |
| `image.pullPolicy` | string | `IfNotPresent` | `IfNotPresent`, `Always`, `Never` |
| `title` | string | `Welcome` | 1 to 80 characters, no control characters. Heading of the page |
| `message` | string | `This page is served by a Krateo web application blueprint.` | 1 to 500 characters, several lines allowed, no control characters. Text of the page |
| `resources.requests.cpu`, `.memory` | string | `25m`, `32Mi` | Kubernetes quantities |
| `resources.limits.cpu`, `.memory` | string | `100m`, `64Mi` | Kubernetes quantities |
| `autoscaling.enabled` | boolean | `false` | creates a HorizontalPodAutoscaler |
| `autoscaling.minReplicas` | integer | `1` | 1 to 20 |
| `autoscaling.maxReplicas` | integer | `3` | 1 to 20, and at least `minReplicas` (the render fails otherwise) |
| `autoscaling.targetCPUUtilizationPercentage` | integer | `80` | 1 to 100, of the CPU request |
| `global` | object | not set | injected by Krateo at install; do not set it |

`title` and `message` are HTML-escaped: they are text on the page, never markup.

Autoscaling measures CPU against the request, so a cluster needs a metrics source (metrics-server) for the
autoscaler to act. With it off, the autoscaler object is not rendered at all.

## Using another image

Any unprivileged image that serves static files on port 8080, reads its pages from `/usr/share/nginx/html`
and writes only under `/tmp` works. Set `image.repository` and `image.digest`. The image must be pullable by the
cluster without credentials if you want to test the blueprint in a sandbox.
