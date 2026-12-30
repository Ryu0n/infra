{{/*
<APP_SLUG> Helm chart 헬퍼 템플릿.
<APP_SLUG> 를 실제 앱 슬러그로 치환한다.
*/}}

{{- define "<APP_SLUG>.fullname" -}}
{{- .Release.Name | trunc 63 | trimSuffix "-" }}
{{- end }}

{{- define "<APP_SLUG>.labels" -}}
helm.sh/chart: {{ .Chart.Name }}-{{ .Chart.Version }}
{{ include "<APP_SLUG>.selectorLabels" . }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
{{- end }}

{{- define "<APP_SLUG>.selectorLabels" -}}
app.kubernetes.io/name: {{ .Chart.Name }}
app.kubernetes.io/instance: {{ .Release.Name }}
{{- end }}
