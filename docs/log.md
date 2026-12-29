---
type: Log
title: web-app changelog
description: Notable changes to the web-app blueprint, with the decisions behind each.
resource: web-app
tags:
  - krateo
  - changelog
  - log
timestamp: 2026-12-12T00:00:00+00:00
---
# Log

## 0.1.2

- Text fields are checked and quoted: `title`, `message` and `image.repository` refuse control characters. Messages with several lines
  work as before, and the page stays the same.

## 0.1.1

- The Marketplace lists the chart: it carries `krateo.io/kind: outcome` and the marks that go with it (title, category, maturity, where it
  runs, what it creates).
- The pods carry `krateo.io/composition-id`, the composition's UID, so the platform can find a composition's pods. Existing pods are
  replaced once when a composition is updated from 0.1.0.

## 0.1.0: initial

Created 2026-12-12.

A small web application blueprint: nginx-unprivileged by digest, a Service, a ConfigMap with the page and an
optional autoscaler.

### Decisions

**The image is pinned by digest and the schema refuses a tag.** What runs is what was reviewed, and the sandbox
that tests the chart pulls by digest too.

**The root filesystem is read-only with one `/tmp` volume.** Measured with the pinned image run as user 101 with
`--read-only`, a 16Mi tmpfs on `/tmp`, all capabilities dropped and the page mounted read-only: nginx starts and
serves the page with HTTP 200.

**The chart declares no usage metering.** It is a plain web server with no telemetry of its own, so declaring a
usage metric would be a claim nothing backs. It is metered `host`.
