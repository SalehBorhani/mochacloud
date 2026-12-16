# vpc

A VPC with one public and one private subnet per AZ.

- Public subnets route `0.0.0.0/0` to an internet gateway.
- Private subnets have no internet access unless `enable_nat_gateway = true`,
  which adds a single NAT gateway in the first AZ (cheap, but not highly available).

```hcl
module "vpc" {
  source = "../../core/vpc"

  name                 = "mochacloud-dev"
  cidr_block           = "10.0.0.0/16"
  azs                  = ["eu-central-1a", "eu-central-1b"]
  public_subnet_cidrs  = ["10.0.0.0/24", "10.0.1.0/24"]
  private_subnet_cidrs = ["10.0.10.0/24", "10.0.11.0/24"]
}
```

| Input | Default | Notes |
|---|---|---|
| `name` | (required) | Prefix for `Name` tags |
| `cidr_block` | (required) | |
| `azs` | (required) | |
| `public_subnet_cidrs` | (required) | One per AZ |
| `private_subnet_cidrs` | (required) | One per AZ |
| `enable_nat_gateway` | `false` | About $35/month plus traffic |
| `tags` | `{}` | |

Outputs: `vpc_id`, `vpc_cidr_block`, `public_subnet_ids`, `private_subnet_ids`, `nat_gateway_id`.
