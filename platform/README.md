# platform

Infrastructure as code for mochacloud on AWS, written for OpenTofu.

```
platform/
├── core/                 # Reusable modules. No provider config, no state.
│   ├── vpc/
│   └── s3/
└── live/                 # Root modules: one folder = one state = one deployable env.
    └── dev/
```

**Core modules** describe *how* to build something (inputs, resources, outputs).
They never configure a provider or a backend, so any environment can reuse them.

**Live environments** describe *what* exists where: they configure the provider and
the region, call modules with concrete values, and own the state file.

## Prerequisites

- OpenTofu >= 1.8 (`brew install opentofu`)
- AWS credentials for a sandbox account, e.g. `aws configure sso` or
  `export AWS_PROFILE=...`. Check with `aws sts get-caller-identity`.

## Usage

```sh
cd live/dev
tofu init
tofu plan
tofu apply
tofu destroy   # when you are done, to stop paying
```

Before committing:

```sh
tofu fmt -recursive
tofu validate          # run inside each live / core folder
```

## Adding a module

Create `core/<name>/` with:

| File | Contents |
|---|---|
| `versions.tf` | `required_version` and `required_providers` (minimum versions only) |
| `variables.tf` | Inputs, each with `description` and `type` |
| `main.tf` | Resources |
| `outputs.tf` | Everything a caller might need (IDs, ARNs) |
| `README.md` | What it builds, an example call |

Then call it from an environment with `source = "../../core/<name>"` while you
develop it, and switch to a released version once it is tagged (below).

## Pull request checks

Every pull request that touches `platform/` runs
[`.github/workflows/validate.yml`](../.github/workflows/validate.yml):
`tofu fmt -check` on everything, then `tofu init -backend=false` and
`tofu validate` in every `core/*` module and every `live/*` environment.
Make it required in **Settings → Branches → branch protection for `master`**
(status check `validate`) so a red check blocks the merge.

## Versioning and releases

Every push to `master` that touches `platform/core/**` runs
[`.github/workflows/release-modules.yml`](../.github/workflows/release-modules.yml):

1. The same checks as on pull requests (it reuses `validate.yml`).
2. For each module that changed since its last tag, a new tag and GitHub release
   `<module>/v<major>.<minor>.<patch>`, e.g. `vpc/v1.2.0`.

The version bump comes from [Conventional Commits](https://www.conventionalcommits.org)
that touched the module:

| Commit message | Bump | Example |
|---|---|---|
| `feat!: ...` or a `BREAKING CHANGE:` line in the body | major | `feat(vpc)!: rename cidr input` |
| `feat: ...` | minor | `feat(vpc): add flow logs` |
| anything else (`fix:`, `refactor:`, ...) | patch | `fix(s3): correct tag` |
| only `docs:`, `chore:`, `ci:`, `test:`, `style:` | no release | `docs(vpc): typo` |

Use the module name as the scope. It is only for readability: what decides
which module is released is the files the commit changed.

Pin a released version in `live/`:

```hcl
module "vpc" {
  source = "git::https://github.com/SalehBorhani/mochacloud.git//platform/core/vpc?ref=vpc/v0.1.0"
  # ...
}
```

Then run `tofu init -upgrade`. Each release's notes contain this line ready to copy.

Preview what the next run would release:

```sh
DRY_RUN=true .github/scripts/release-modules.sh   # from the repo root
```

## Next steps (learning path)

1. **Remote state.** Create an S3 bucket for state (with this repo's `s3`
   module in a separate `bootstrap/` root), then add to `live/dev/versions.tf`:
   ```hcl
   backend "s3" {
     bucket       = "<state-bucket>"
     key          = "dev/terraform.tfstate"
     region       = "eu-central-1"
     use_lockfile = true
   }
   ```
   and run `tofu init -migrate-state`.
2. **State encryption.** OpenTofu can encrypt state client-side
   (`terraform { encryption { ... } }`), a feature Terraform does not have.
3. **More modules:** security groups, an EC2 bastion or SSM-managed instance,
   ECR, ECS/EKS, RDS, IAM roles for GitHub Actions OIDC.
4. **A second environment** (`live/prod`) to feel the value of modules.
5. **CI:** `tofu fmt -check`, `tofu validate`, `tflint`, `trivy config`/`checkov`,
   and `tofu plan` on pull requests.
6. **Tests:** `tofu test` with `*.tftest.hcl` files inside each module.
