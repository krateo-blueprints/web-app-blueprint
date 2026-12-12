---
type: Component
title: web-app-blueprint
description: A small Krateo blueprint that deploys a web application: an unprivileged nginx serving a page you configure, behind a ClusterIP Service, with an optional autoscaler.
resource: web-app
tags:
  - krateo
  - blueprint
  - web
  - nginx
timestamp: 2026-12-12T00:00:00+00:00
---
# web-app-blueprint

A small, ready-to-use Krateo blueprint for a web application.

| | |
|---|---|
| published | `oci://ghcr.io/krateo-blueprints/charts/web-app` |
| channel | blueprints |
| chart version | the release tag (`CHART_VERSION` in the source, stamped at release) |
| generated kind | `WebApp`, served at `composition.krateo.io/v<version, dots as dashes>` |

It deploys one Deployment (an unprivileged nginx, pinned by digest), one ClusterIP Service, one ConfigMap
holding the page, and, only when asked, a HorizontalPodAutoscaler. Nothing else: no Secret, no
NetworkPolicy, no cluster-scoped object, no private image.

## Where to go next

- [overview.md](overview.md): what the chart renders and why it is built the way it is
- [configuration.md](configuration.md): every value, its limits and its default
- [usage.md](usage.md): installing it, and registering and testing it as a blueprint
- [api.md](api.md): the generated `WebApp` CRD
- [examples.md](examples.md): a composition to copy
- [release.md](release.md): how a version is released
- [log.md](log.md): what changed and why
