# bootstrap

Creates the place where Terraform keeps its state. Run it once per AWS account before any environment.

## What it creates

| Resource | Why |
|---|---|
| S3 bucket | Stores the state files. Versioned, encrypted, private, HTTPS only |
| DynamoDB table | Locks the state so two runs cannot change it at the same time |

The bucket name is `<project_name>-tfstate-<account_id>`, so it is unique without any manual work.

## Flow

```mermaid
flowchart LR
    A["terraform apply in bootstrap"] --> B["S3 bucket"]
    A --> C["DynamoDB lock table"]
    B --> D["Environments store state here"]
    C --> D
```

## Use

```bash
terraform init
terraform apply
terraform output
```

Use the output values in the `-backend-config` flags of every environment and in the GitLab CI variables `TF_STATE_BUCKET` and `TF_LOCK_TABLE`.

This stack keeps its own state locally. Do not delete the bucket while environments still use it.
