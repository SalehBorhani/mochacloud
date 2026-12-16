# s3-bucket

A private S3 bucket with safe defaults: public access blocked, ACLs disabled,
SSE-S3 encryption, versioning on.

```hcl
module "artifacts" {
  source = "../../core/s3-bucket"

  name = "mochacloud-dev-artifacts"
  tags = { Environment = "dev" }
}
```

| Input | Default | Notes |
|---|---|---|
| `name` | (required) | Must be globally unique |
| `versioning_enabled` | `true` | |
| `force_destroy` | `false` | Set `true` in sandboxes so `tofu destroy` can empty the bucket |
| `tags` | `{}` | |

Outputs: `id`, `arn`.
