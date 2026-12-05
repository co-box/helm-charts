# cnpg-cluster

A small [CloudNativePG](https://cloudnative-pg.io/) chart that renders a
`Cluster` plus one `ScheduledBackup` per configured schedule. Common cluster
settings are exposed as values with production-ready defaults.

## Usage

```bash
helm install my-db oci://ghcr.io/co-box/helm-charts/cnpg-cluster --version 0.2.0 \
  --namespace my-db --create-namespace \
  --set name=my-db \
  --set namespace=my-db
```

## Backups

Backups use Barman Cloud (`spec.backup.barmanObjectStore`). WAL files are archived
continuously and base backups are scheduled through `ScheduledBackup` resources.
Set `backups.enabled=true` and configure an object store; credentials are read
from existing Secrets, which the chart does not create.

```yaml
backups:
  enabled: true
  retentionPolicy: "30d" # <n>d, <n>w or <n>m
  target: prefer-standby

  barmanObjectStore:
    provider: s3
    destinationPath: s3://my-bucket/postgres/
    endpointURL: https://minio.example.com # omit for AWS S3
    endpointCA:
      name: minio-ca
      key: ca.crt
    s3:
      region:
        name: postgres-backup
        key: AWS_REGION
      accessKeyId:
        name: postgres-backup
        key: ACCESS_KEY_ID
      secretAccessKey:
        name: postgres-backup
        key: ACCESS_SECRET_KEY

  scheduledBackups:
    - name: daily-backup
      schedule: "0 0 0 * * *" # six fields: seconds are first
      backupOwnerReference: self
```

`provider` selects the credentials block: `s3`, `azure` or `google`. For
S3-compatible stores without static keys, set
`barmanObjectStore.s3.inheritFromIAMRole=true`; Azure supports
`inheritFromAzureAD` and `useDefaultAzureCredentials`, and GCS supports
`gkeEnvironment`. S3 also accepts `s3AddressingStyle` and an SSE-C key under
`s3.sseCustomerKey`. Additional Barman fields can be passed through
`barmanObjectStore.extra` and are merged last.

Each `scheduledBackups` entry also accepts `immediate`, `suspend`, `target`,
`labels` and `annotations`. Set `scheduledBackups: []` to keep WAL archiving and
manual base backups working without a schedule.
