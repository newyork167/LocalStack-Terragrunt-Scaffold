include {
  path = find_in_parent_folders("environments/production/terragrunt.hcl")
}

terraform {
  source = "../../../modules//lambda_functions"
}

dependency "sqs" {
  config_path = "../sqs_queues"
}

inputs = {
  queue1_arn = dependency.sqs.outputs.queue1_arn
  queue2_arn = dependency.sqs.outputs.queue2_arn
  queue3_arn = dependency.sqs.outputs.queue3_arn
  queue2_url = dependency.sqs.outputs.queue2_url
}
