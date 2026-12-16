provider "aws" {
  region = var.region

  default_tags {
    tags = {
      Project     = "mochacloud"
      Environment = "dev"
      ManagedBy   = "opentofu"
    }
  }
}
