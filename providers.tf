provider "aws" {
  region = var.region

  # Every resource gets the same cost / ownership tags.
  default_tags {
    tags = local.tags
  }
}
