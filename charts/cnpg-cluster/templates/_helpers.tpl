{{/*
Build the spec.backup.barmanObjectStore block from chart values.

The structured values cover the common Barman Cloud options. `extra` is merged
last so any unmodelled field (for example `data.additionalCommandArgs`) can be
supplied and can also override the generated values.
*/}}
{{- define "cnpg-cluster.barmanObjectStore" -}}
{{- $b := .Values.backups.barmanObjectStore -}}
{{- $provider := default "s3" $b.provider -}}
{{- if not (has $provider (list "s3" "azure" "google")) -}}
{{- fail (printf "backups.barmanObjectStore.provider must be one of s3, azure or google (got %q)" $provider) -}}
{{- end -}}

{{- $store := dict "destinationPath" (required "backups.barmanObjectStore.destinationPath is required when backups.enabled is true" $b.destinationPath) -}}
{{- with $b.serverName -}}
{{- $_ := set $store "serverName" . -}}
{{- end -}}
{{- with $b.endpointURL -}}
{{- $_ := set $store "endpointURL" . -}}
{{- end -}}
{{- with $b.s3AddressingStyle -}}
{{- $_ := set $store "s3AddressingStyle" . -}}
{{- end -}}

{{- $endpointCA := default (dict) $b.endpointCA -}}
{{- if $endpointCA.name -}}
{{- $_ := set $store "endpointCA" (dict "name" $endpointCA.name "key" (required "backups.barmanObjectStore.endpointCA.key is required when endpointCA.name is set" $endpointCA.key)) -}}
{{- end -}}

{{- with $b.tags -}}
{{- $_ := set $store "tags" . -}}
{{- end -}}
{{- with $b.historyTags -}}
{{- $_ := set $store "historyTags" . -}}
{{- end -}}

{{- $wal := default (dict) $b.wal -}}
{{- $walConfig := dict -}}
{{- with $wal.compression -}}
{{- $_ := set $walConfig "compression" . -}}
{{- end -}}
{{- with $wal.encryption -}}
{{- $_ := set $walConfig "encryption" . -}}
{{- end -}}
{{- with $wal.maxParallel -}}
{{- $_ := set $walConfig "maxParallel" (int .) -}}
{{- end -}}
{{- if $walConfig -}}
{{- $_ := set $store "wal" $walConfig -}}
{{- end -}}

{{- $data := default (dict) $b.data -}}
{{- $dataConfig := dict -}}
{{- with $data.compression -}}
{{- $_ := set $dataConfig "compression" . -}}
{{- end -}}
{{- with $data.encryption -}}
{{- $_ := set $dataConfig "encryption" . -}}
{{- end -}}
{{- with $data.jobs -}}
{{- $_ := set $dataConfig "jobs" (int .) -}}
{{- end -}}
{{- if $data.immediateCheckpoint -}}
{{- $_ := set $dataConfig "immediateCheckpoint" true -}}
{{- end -}}
{{- if $dataConfig -}}
{{- $_ := set $store "data" $dataConfig -}}
{{- end -}}

{{- if eq $provider "s3" -}}
{{- $s3 := default (dict) $b.s3 -}}
{{- $creds := dict -}}
{{- $accessKeyId := default (dict) $s3.accessKeyId -}}
{{- if $accessKeyId.name -}}
{{- $_ := set $creds "accessKeyId" (dict "name" $accessKeyId.name "key" (required "backups.barmanObjectStore.s3.accessKeyId.key is required when name is set" $accessKeyId.key)) -}}
{{- end -}}
{{- $secretAccessKey := default (dict) $s3.secretAccessKey -}}
{{- if $secretAccessKey.name -}}
{{- $_ := set $creds "secretAccessKey" (dict "name" $secretAccessKey.name "key" (required "backups.barmanObjectStore.s3.secretAccessKey.key is required when name is set" $secretAccessKey.key)) -}}
{{- end -}}
{{- $sessionToken := default (dict) $s3.sessionToken -}}
{{- if $sessionToken.name -}}
{{- $_ := set $creds "sessionToken" (dict "name" $sessionToken.name "key" (required "backups.barmanObjectStore.s3.sessionToken.key is required when name is set" $sessionToken.key)) -}}
{{- end -}}
{{- $region := default (dict) $s3.region -}}
{{- if $region.name -}}
{{- $_ := set $creds "region" (dict "name" $region.name "key" (required "backups.barmanObjectStore.s3.region.key is required when name is set" $region.key)) -}}
{{- end -}}
{{- $sseCustomerKey := default (dict) $s3.sseCustomerKey -}}
{{- if $sseCustomerKey.name -}}
{{- $_ := set $creds "sseCustomerKey" (dict "name" $sseCustomerKey.name "key" (required "backups.barmanObjectStore.s3.sseCustomerKey.key is required when name is set" $sseCustomerKey.key)) -}}
{{- end -}}
{{- if $s3.inheritFromIAMRole -}}
{{- $_ := set $creds "inheritFromIAMRole" true -}}
{{- end -}}
{{- if $creds -}}
{{- $_ := set $store "s3Credentials" $creds -}}
{{- end -}}
{{- end -}}

{{- if eq $provider "azure" -}}
{{- $azure := default (dict) $b.azure -}}
{{- $creds := dict -}}
{{- $connectionString := default (dict) $azure.connectionString -}}
{{- if $connectionString.name -}}
{{- $_ := set $creds "connectionString" (dict "name" $connectionString.name "key" (required "backups.barmanObjectStore.azure.connectionString.key is required when name is set" $connectionString.key)) -}}
{{- end -}}
{{- $storageAccount := default (dict) $azure.storageAccount -}}
{{- if $storageAccount.name -}}
{{- $_ := set $creds "storageAccount" (dict "name" $storageAccount.name "key" (required "backups.barmanObjectStore.azure.storageAccount.key is required when name is set" $storageAccount.key)) -}}
{{- end -}}
{{- $storageKey := default (dict) $azure.storageKey -}}
{{- if $storageKey.name -}}
{{- $_ := set $creds "storageKey" (dict "name" $storageKey.name "key" (required "backups.barmanObjectStore.azure.storageKey.key is required when name is set" $storageKey.key)) -}}
{{- end -}}
{{- $storageSasToken := default (dict) $azure.storageSasToken -}}
{{- if $storageSasToken.name -}}
{{- $_ := set $creds "storageSasToken" (dict "name" $storageSasToken.name "key" (required "backups.barmanObjectStore.azure.storageSasToken.key is required when name is set" $storageSasToken.key)) -}}
{{- end -}}
{{- if $azure.inheritFromAzureAD -}}
{{- $_ := set $creds "inheritFromAzureAD" true -}}
{{- end -}}
{{- if $azure.useDefaultAzureCredentials -}}
{{- $_ := set $creds "useDefaultAzureCredentials" true -}}
{{- end -}}
{{- if $creds -}}
{{- $_ := set $store "azureCredentials" $creds -}}
{{- end -}}
{{- end -}}

{{- if eq $provider "google" -}}
{{- $google := default (dict) $b.google -}}
{{- $creds := dict -}}
{{- $applicationCredentials := default (dict) $google.applicationCredentials -}}
{{- if $applicationCredentials.name -}}
{{- $_ := set $creds "applicationCredentials" (dict "name" $applicationCredentials.name "key" (required "backups.barmanObjectStore.google.applicationCredentials.key is required when name is set" $applicationCredentials.key)) -}}
{{- end -}}
{{- if $google.gkeEnvironment -}}
{{- $_ := set $creds "gkeEnvironment" true -}}
{{- end -}}
{{- if $creds -}}
{{- $_ := set $store "googleCredentials" $creds -}}
{{- end -}}
{{- end -}}

{{- $store = mergeOverwrite $store (deepCopy (default (dict) $b.extra)) -}}
{{- toYaml $store -}}
{{- end -}}
