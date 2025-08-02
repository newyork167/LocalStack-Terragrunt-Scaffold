include {
  path = find_in_parent_folders("environments/production/terragrunt.hcl")
}

terraform {
  source = "../../../modules//sqs_queues"
}

inputs = {}
