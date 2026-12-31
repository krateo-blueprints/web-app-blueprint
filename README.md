# web-app-blueprint

## What is this

A small, ready-to-use [Krateo](https://krateo.io) blueprint that deploys a web application: an unprivileged
nginx serving a page you configure.

- one Deployment: a public `nginx-unprivileged` image pinned by digest, non-root, read-only root filesystem,
  all capabilities dropped, resource requests and limits, liveness and readiness probes
- one Service (`ClusterIP`)
- one ConfigMap with the page
- a HorizontalPodAutoscaler, only when you turn it on

No Secret, no NetworkPolicy, no cluster-scoped object, no private image.

The folder [blueprints/web-app-with-database](blueprints/web-app-with-database) holds a second blueprint, your app with a PostgreSQL
database of its own. It is not published yet, and it changes nothing about `web-app`.

## Install

Published to `oci://ghcr.io/krateo-blueprints/charts/web-app`, on the marketplace channel `blueprints`.

```sh
helm install site oci://ghcr.io/krateo-blueprints/charts/web-app --version <version> \
  --namespace my-team --create-namespace --set title="Our site"
```

As a composition, core-provider generates the `WebApp` kind from the chart's schema; see [docs/usage.md](docs/usage.md).

## Configure

| value | default | what it is |
|---|---|---|
| `replicas` | `1` | pod replicas (ignored when autoscaling is on) |
| `image.repository`, `image.digest` | nginx-unprivileged, by digest | the image; a tag is refused |
| `title`, `message` | `Welcome`, a sentence | the page |
| `resources` | 25m/32Mi requests, 100m/64Mi limits | container resources |
| `autoscaling.*` | off | CPU-based autoscaling |

The schema is closed: an unknown value is refused. See [docs/configuration.md](docs/configuration.md).

## Examples

[examples/basic](examples/basic) is a `WebApp` with a custom page and two replicas.

## Docs

- [docs/overview.md](docs/overview.md): what the chart renders and why
- [docs/configuration.md](docs/configuration.md): every value, its limits and default
- [docs/usage.md](docs/usage.md): installing, registering and sandbox-testing it
- [docs/api.md](docs/api.md): the generated kind and served version
- [docs/examples.md](docs/examples.md): the examples
- [docs/release.md](docs/release.md): how to release, and the tag rule
- [docs/log.md](docs/log.md): what changed and why

## Develop & release

```sh
helm plugin install https://github.com/helm-unittest/helm-unittest --version 1.2.1
helm unittest "$(hack/stamp.sh)"      # the chart's tests, on a copy with the version stamped
helm lint --strict "$(hack/stamp.sh)" --set global.x=1
```

`lint.yaml` must pass on a commit before `release-oci.yaml` will publish it. Then tag `X.Y.Z` on `main`: the tag is
the published chart version, stamped into `Chart.yaml` and the CompositionDefinition. See [docs/release.md](docs/release.md).

Licensed under the Apache License 2.0.
