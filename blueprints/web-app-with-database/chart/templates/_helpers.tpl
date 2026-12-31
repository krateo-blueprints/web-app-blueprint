{{- /*
The name of every object. Krateo's release name is the typed name plus a random ending. A Service and a database need a name
that starts with a letter, has no dot and is short; a name that had to be changed gets a checksum, so two never become one.
*/ -}}
{{- define "app.name" -}}
{{- $n := .Release.Name | lower | replace "." "-" -}}
{{- if not (regexMatch "^[a-z]" $n) -}}{{- $n = printf "app-%s" $n -}}{{- end -}}
{{- if or (ne $n .Release.Name) (gt (len $n) 40) -}}
{{- printf "%s-%s" ($n | trunc 31 | trimSuffix "-") (.Release.Name | sha256sum | trunc 8) -}}
{{- else -}}
{{- $n -}}
{{- end -}}
{{- end -}}

{{- define "app.selectorLabels" -}}
app.kubernetes.io/name: web-app-with-database
app.kubernetes.io/instance: {{ include "app.name" . | quote }}
{{- end -}}

{{- define "app.labels" -}}
{{ include "app.selectorLabels" . }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
helm.sh/chart: {{ printf "%s-%s" .Chart.Name .Chart.Version | replace "+" "_" | trunc 63 | trimSuffix "-" }}
{{- end -}}

{{- /* The example app: Memos 26.11.3, a notes app that keeps everything in PostgreSQL. */ -}}
{{- define "app.exampleImage" -}}
docker.io/neosmemo/memos@sha256:544d36b5f2a0747addb16e320bd601fddf626e29d71ddcbd371c3443c2636274
{{- end -}}

{{- define "app.postgresImage" -}}
ghcr.io/cloudnative-pg/postgresql:18.7-minimal-trixie@sha256:f438b123b736732a3632dd6475336f28f5ba6f0ae947f0a857d554b03d4d980d
{{- end -}}

{{- /* The connection, always from the Secret CloudNativePG creates for the database, never from a value. */ -}}
{{- define "app.connection" -}}
{{- $secret := printf "%s-db-app" (include "app.name" .) -}}
{{- range $variable, $key := dict "PGHOST" "host" "PGPORT" "port" "PGDATABASE" "dbname" "PGUSER" "username" "PGPASSWORD" "password" }}
- name: {{ $variable }}
  valueFrom:
    secretKeyRef:
      name: {{ $secret | quote }}
      key: {{ $key }}
{{- end }}
{{- end -}}
