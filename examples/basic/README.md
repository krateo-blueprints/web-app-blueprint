---
type: Example
title: Basic web-app example
description: A WebApp composition with a custom page and two replicas.
resource: web-app
tags:
  - krateo
  - example
timestamp: 2026-12-12T00:00:00+00:00
---
# Basic example

[composition.yaml](composition.yaml) is a `WebApp` named `site` with a custom title and message and two replicas.

```sh
kubectl create namespace my-team
kubectl apply -f composition.yaml
kubectl -n my-team get webapps.composition.krateo.io
kubectl -n my-team port-forward svc/site 8080:80
```

Replace `v0-1-0` with the served version of the release you installed (the chart version with dots as dashes).
