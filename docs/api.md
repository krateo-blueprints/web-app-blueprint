---
type: API
title: web-app API
description: The WebApp CRD that core-provider generates from this chart's values.schema.json, and how its served version follows the chart version.
resource: web-app
tags:
  - krateo
  - api
  - crd
  - schema
timestamp: 2026-12-12T00:00:00+00:00
---
# API

core-provider generates a CRD from this chart's `values.schema.json`:

| | |
|---|---|
| kind | `WebApp` |
| group | `composition.krateo.io` |
| served version | `composition.krateo.io/v<chart version, dots as dashes>`, for example `v0-1-0` for `0.1.0` |
| scope | namespaced |

The chart version is the release tag, and the served version follows it, so a new release serves a new
version next to the old ones. See [configuration.md](configuration.md) for the fields of `spec`, which are
the chart's values.

The schema is closed: an unknown field is rejected by the API server instead of being ignored.
