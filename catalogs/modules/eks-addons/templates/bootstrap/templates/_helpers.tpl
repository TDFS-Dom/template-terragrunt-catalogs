{{/*
Usage: {{ include "bootstrap.annotations" (dict  "value" .Values.path.value "global" $.Values.global.value) }}
*/}}
{{- define "bootstrap.annotations" -}}
{{- $annotations := deepCopy .global | mustMergeOverwrite .value  }}
{{- range $key, $value := $annotations }}
{{ $key | indent 4 }}: {{ $value | quote }}
{{- end -}}
{{- end -}}

{{/*
Usage: {{ include "bootstrap.labels" (dict  "value" .Values.path.value "global" $.Values.global.value) }}
*/}}
{{- define "bootstrap.labels" -}}
{{- $labels := deepCopy .global | mustMergeOverwrite .value  }}
{{ toYaml $labels | indent 4 }}
{{- end -}}

{{/*
Usage: {{ include "bootstrap.labels" (dict "name" .Values.name "value" .Values.path.value "global" $.Values.global.value) }}
*/}}
{{- define "bootstrap.template" -}}
{{- $value :=  .value }}
{{- $name := mustDeepCopy .name }}
{{- $global := mustDeepCopy .global }}
    metadata:
    {{- with or $value.annotations $global.annotations }}
      annotations:
        {{- range $key, $value := . }}
        {{ $key }}: {{ $value | squote }}
        {{- end }}
    {{- end }}       
    {{- with or $value.labels }}
      labels:
        {{- toYaml . | nindent 8 }}
    {{- end }}
    {{- if $value.name }}
    {{- $fullname := printf "%s" $value.name }}
      name: {{ $fullname | squote }}
    {{- else }}
      {{- $fullname := printf "%s-%s" $global.name $name }}
      name: {{ $fullname | squote }}
    {{- end -}}
    {{- if $value.namespace }}
      namespace: {{ $value.namespace  }}
    {{- else }}
      namespace: {{ $global.namespace  }}
    {{- end -}}
    {{- with or $value.finalizers }}
      finalizers:
        {{- toYaml . | nindent 6 }}
    {{- end }}
    spec:
    {{- with or $value.project $global.project }}
      project: {{ . | squote }}
    {{- end -}}
    {{/* Check source of value exist */}}
    {{- if $value.source }}  
    {{- $source := (mustMergeOverwrite (dict) (mustMergeOverwrite (dict) $global.source) (mustMergeOverwrite (dict) .value.source)) }}
    {{- if .value.source.path }}
      {{- $source := set $source "path" (printf "%s" $source.path) }}
    {{- else }}
      {{- $source := set $source "path" (printf "%s/%s" $source.path $name) }}
    {{- end }}
      source:
        {{- toYaml $source | nindent 8 }}
    {{- else }}
      source:
        {{- $source := deepCopy  $global.source }}
        {{- $source := set $source "path" (printf "%s/%s" $source.path $name) }}
        {{- toYaml $source | nindent 8 }}
    {{- end -}}
    {{/* Check destination of value exist */}}
    {{- if $value.destination }}
    {{- $destination := (mustMergeOverwrite (dict) (mustMergeOverwrite (dict) $global.destination) (mustMergeOverwrite (dict) $value.destination)) }}
      destination:
        {{- toYaml $destination | nindent 8 }}
    {{- else }}
      destination:
        {{- toYaml $global.destination | nindent 8 }}
    {{- end -}}
    {{/* Check syncPolicy of value exist */}}
    {{- if $value.syncPolicy }}
    {{- $syncPolicy := (mustMergeOverwrite (dict) (mustMergeOverwrite (dict) $value.syncPolicy) (mustMergeOverwrite (dict) $global.syncPolicy)) }}
      syncPolicy:
        {{- toYaml $syncPolicy | nindent 8 }}
    {{- else }}
      syncPolicy:
        {{- toYaml $global.syncPolicy | nindent 8 }}
    {{- end }}
    {{- with or $value.ignoreDifferences }}
      ignoreDifferences:
        {{- toYaml . | nindent 6 }}
    {{- end }}
    {{- with or $value.info }}
      info:
        {{- toYaml . | nindent 8 }}
    {{- end }}
{{- end -}}


{{/*
Usage: {{ include "bootstrap.generators" (dict "value" .Values.path.value "global" $.Values.global.value) }}
*/}}
{{- define "bootstrap.generators" -}}
{{- $global := deepCopy .global }}
{{- $value := .value }}
{{- $generators := (mustMergeOverwrite (dict) (mustMergeOverwrite (dict) $global) (mustMergeOverwrite (dict) $value)) }}
{{- if $generators.merge }}
{{- $merge := $generators.merge }}
  {{- with $merge.mergeKeys }}
  - merge:
      mergeKeys:
      {{- toYaml . | nindent 8 }}
    {{- end }}
      generators:
    {{- if $merge.clusters }}
      - clusters:
      {{- toYaml $merge.clusters | nindent 10 }}
    {{- else }}
      - clusters: {}
    {{- end }}
    {{- with $merge.elements }}
      - list:
          elements:
      {{- toYaml . | nindent 10 }}
    {{- end }}
{{- else if $generators.clusters }}
  generators:
  - clusters:
{{- toYaml $generators.clusters | nindent 6 }}
{{- else if $generators.list }}
{{- $list := $generators.list }}
  generators:
  - list:
  {{- toYaml $list | nindent 6 }}
{{- end -}}
{{- end -}}
