include {
  path = find_in_parent_folders("environments/local/terragrunt.hcl")
}

terraform {
  source = "../../../modules//s3_buckets"
}

inputs = {}
