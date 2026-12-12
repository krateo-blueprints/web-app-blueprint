{{- define "web-app.name" -}}
{{- .Release.Name | trunc 63 | trimSuffix "-" -}}
{{- end -}}

{{- define "web-app.labels" -}}
app.kubernetes.io/name: web-app
app.kubernetes.io/instance: {{ .Release.Name | quote }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
helm.sh/chart: {{ printf "%s-%s" .Chart.Name .Chart.Version | replace "+" "_" | trunc 63 | trimSuffix "-" }}
{{- end -}}

{{- define "web-app.selectorLabels" -}}
app.kubernetes.io/name: web-app
app.kubernetes.io/instance: {{ .Release.Name | quote }}
{{- end -}}

{{- /* The page. One definition, used by the ConfigMap and by the pod checksum. title and message are HTML-escaped: a value is text on the page, never markup. */ -}}
{{- define "web-app.page" -}}
<!doctype html>
<html lang="en">
  <head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>{{ html .Values.title }}</title>
  </head>
  <body>
    <main>
      <h1>{{ html .Values.title }}</h1>
      <p>{{ html .Values.message }}</p>
    </main>
  </body>
</html>
{{- end -}}
