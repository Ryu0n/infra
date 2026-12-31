{{/*
deep-learner umbrella chart 공통 헬퍼.
*/}}

{{- define "deep-learner.labels" -}}
helm.sh/chart: {{ .Chart.Name }}-{{ .Chart.Version }}
app.kubernetes.io/instance: {{ .Release.Name }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
app.kubernetes.io/part-of: {{ .Chart.Name }}
{{- end }}

{{/*
fe 가 be 를 호출할 때 쓰는 cluster-internal URL.
values.fe.apiBaseUrl 이 비어있으면 Service DNS 를 자동 생성.
*/}}
{{- define "deep-learner.be.internalUrl" -}}
{{- if .Values.fe.apiBaseUrl -}}
{{ .Values.fe.apiBaseUrl }}
{{- else -}}
http://{{ .Release.Name }}-be:{{ .Values.be.service.port }}
{{- end -}}
{{- end }}
